const express = require('express');
const { query, withTransaction } = require('../db');
const {
  authenticate,
  authorize,
  getMemberProfile
} = require('../middleware/auth');

const router = express.Router();

function createError(statusCode, message) {
  const error = new Error(message);
  error.statusCode = statusCode;
  return error;
}

/**
 * GET /api/dat-cho/cua-toi
 * Get the booking list of the currently logged-in member.
 */
router.get(
  '/cua-toi',
  authenticate,
  authorize('HOI_VIEN'),
  async (req, res, next) => {
    try {
      const member = await getMemberProfile(req.user.id);

      if (!member) {
        return res.status(404).json({
          error: 'Không tìm thấy hồ sơ hội viên'
        });
      }

      const params = [member.id];
      let statusCondition = '';

      if (req.query.trang_thai) {
        params.push(String(req.query.trang_thai));
        statusCondition = `AND dc.trang_thai = $${params.length}`;
      }

      const result = await query(
        `SELECT
           dc.id, dc.buoi_hoc_id, dc.hoi_vien_id, dc.trang_thai, dc.dat_luc,
           bh.ngay_hoc, bh.trang_thai AS trang_thai_buoi,
           lh.ten_lop, lh.thu_trong_tuan, lh.gio_bat_dau, lh.gio_ket_thuc,
           pt.ten_phong, cs.ten AS ten_co_so,
           h.ho_ten AS ten_hlv, bm.ten AS ten_bo_mon
         FROM dat_cho dc
         JOIN buoi_hoc bh ON dc.buoi_hoc_id = bh.id
         JOIN lop_hoc lh ON bh.lop_hoc_id = lh.id
         JOIN phong_tap pt ON lh.phong_tap_id = pt.id
         JOIN co_so cs ON pt.co_so_id = cs.id
         JOIN hlv h ON lh.hlv_id = h.id
         JOIN bo_mon bm ON lh.bo_mon_id = bm.id
         WHERE dc.hoi_vien_id = $1 ${statusCondition}
         ORDER BY bh.ngay_hoc DESC, lh.gio_bat_dau ASC, dc.id DESC`,
        params
      );

      return res.status(200).json({
        total: result.rowCount,
        data: result.rows
      });
    } catch (error) {
      return next(error);
    }
  }
);

/**
 * POST /api/dat-cho
 * BR-01: Prevent overbooking using FOR UPDATE OF pt
 * and automatically add members to the waiting list.
 */
router.post(
  '/',
  authenticate,
  authorize('HOI_VIEN'),
  async (req, res, next) => {
    try {
      const sessionId = Number(req.body.buoi_hoc_id);

      if (!Number.isInteger(sessionId) || sessionId <= 0) {
        return res.status(400).json({
          error: 'buoi_hoc_id không hợp lệ'
        });
      }

      const result = await withTransaction(async (client) => {
        const member = await getMemberProfile(req.user.id, client);

        if (!member) {
          throw createError(404, 'Không tìm thấy hồ sơ hội viên');
        }

        // 1 & 4. Lock the training room row to prevent race conditions.
        const sessionResult = await client.query(
          `SELECT
             bh.id AS buoi_hoc_id,
             bh.ngay_hoc,
             (bh.ngay_hoc >= CURRENT_DATE) AS chua_qua_ngay,
             bh.trang_thai,
             pt.id AS phong_tap_id,
             pt.suc_chua
           FROM buoi_hoc bh
           JOIN lop_hoc lh ON bh.lop_hoc_id = lh.id
           JOIN phong_tap pt ON lh.phong_tap_id = pt.id
           WHERE bh.id = $1
           FOR UPDATE OF pt`,
          [sessionId]
        );

        if (sessionResult.rowCount === 0) {
          throw createError(404, 'Không tìm thấy buổi học');
        }

        const session = sessionResult.rows[0];

        if (!session.chua_qua_ngay || session.trang_thai !== 'SAP_DIEN_RA') {
          throw createError(
            400,
            'Buổi học đã diễn ra, đã hoàn thành hoặc đã bị hủy'
          );
        }

        // 2. Check for duplicate bookings (DA_DAT or CHO).
        const duplicateResult = await client.query(
          `SELECT id, trang_thai
           FROM dat_cho
           WHERE buoi_hoc_id = $1
             AND hoi_vien_id = $2
             AND trang_thai IN ('DA_DAT', 'CHO')`,
          [sessionId, member.id]
        );

        if (duplicateResult.rowCount > 0) {
          throw createError(
            409,
            'Bạn đã đặt chỗ hoặc đang trong danh sách chờ của buổi học này'
          );
        }

        // 3. Check whether the member has at least one valid subscription
        // with remaining sessions.
        const subscriptionResult = await client.query(
          `SELECT id, ket_thuc, so_buoi_con
           FROM dang_ky_goi
           WHERE hoi_vien_id = $1
             AND ket_thuc >= CURRENT_DATE
             AND so_buoi_con > 0
             AND trang_thai = 'CON_HIEU_LUC'
           ORDER BY ket_thuc ASC
           LIMIT 1`,
          [member.id]
        );

        if (subscriptionResult.rowCount === 0) {
          throw createError(
            400,
            'Bạn chưa có gói tập còn hiệu lực hoặc đã hết số buổi tập'
          );
        }

        // 4. Count current confirmed bookings while holding the lock.
        const bookingCountResult = await client.query(
          `SELECT COUNT(*)::int AS da_dat
           FROM dat_cho
           WHERE buoi_hoc_id = $1 AND trang_thai = 'DA_DAT'`,
          [sessionId]
        );

        const confirmedBookingCount =
          bookingCountResult.rows[0].da_dat;

        const newStatus =
          confirmedBookingCount < session.suc_chua
            ? 'DA_DAT'
            : 'CHO';

        let waitingListPosition = null;

        if (newStatus === 'CHO') {
          const waitingListResult = await client.query(
            `SELECT COUNT(*)::int AS dang_cho
             FROM dat_cho
             WHERE buoi_hoc_id = $1 AND trang_thai = 'CHO'`,
            [sessionId]
          );

          waitingListPosition =
            waitingListResult.rows[0].dang_cho + 1;
        }

        const insertResult = await client.query(
          `INSERT INTO dat_cho (buoi_hoc_id, hoi_vien_id, trang_thai)
           VALUES ($1, $2, $3)
           RETURNING *`,
          [sessionId, member.id, newStatus]
        );

        return {
          booking: insertResult.rows[0],
          capacity: session.suc_chua,
          confirmedBookingsAfter:
            newStatus === 'DA_DAT'
              ? confirmedBookingCount + 1
              : confirmedBookingCount,
          waitingListPosition
        };
      });

      const message =
        result.booking.trang_thai === 'DA_DAT'
          ? 'Đặt chỗ thành công'
          : `Lớp đã đầy, bạn được xếp vào danh sách chờ ở vị trí thứ ${result.waitingListPosition}`;

      return res.status(201).json({
        message,
        data: result.booking,
        capacity: result.capacity,
        confirmedBookings: result.confirmedBookingsAfter,
        waitingListPosition: result.waitingListPosition
      });
    } catch (error) {
      return next(error);
    }
  }
);

/**
 * DELETE /api/dat-cho/:id
 * Cancel a booking:
 * - Check booking ownership.
 * - Apply late cancellation penalty (< 2 hours).
 * - Automatically promote the first waiting-list member.
 */
router.delete(
  '/:id',
  authenticate,
  authorize('HOI_VIEN'),
  async (req, res, next) => {
    try {
      const bookingId = Number(req.params.id);

      if (!Number.isInteger(bookingId) || bookingId <= 0) {
        return res.status(400).json({
          error: 'ID đặt chỗ không hợp lệ'
        });
      }

      const result = await withTransaction(async (client) => {
        const member = await getMemberProfile(req.user.id, client);

        if (!member) {
          throw createError(404, 'Không tìm thấy hồ sơ hội viên');
        }

        // 1. Lock the booking record.
        const bookingResult = await client.query(
          `SELECT
             dc.*,
             bh.ngay_hoc,
             lh.gio_bat_dau,
             ((bh.ngay_hoc + lh.gio_bat_dau) -
               (NOW() AT TIME ZONE 'Asia/Ho_Chi_Minh')
               < INTERVAL '2 hours') AS huy_muon
           FROM dat_cho dc
           JOIN buoi_hoc bh ON dc.buoi_hoc_id = bh.id
           JOIN lop_hoc lh ON bh.lop_hoc_id = lh.id
           WHERE dc.id = $1
           FOR UPDATE OF dc`,
          [bookingId]
        );

        if (bookingResult.rowCount === 0) {
          throw createError(404, 'Không tìm thấy phiếu đặt chỗ');
        }

        const booking = bookingResult.rows[0];

        if (booking.hoi_vien_id !== member.id) {
          throw createError(
            403,
            'Bạn không có quyền hủy phiếu đặt chỗ của hội viên khác'
          );
        }

        if (!['DA_DAT', 'CHO'].includes(booking.trang_thai)) {
          throw createError(
            400,
            'Chỉ có thể hủy phiếu đặt chỗ đang ở trạng thái DA_DAT hoặc CHO'
          );
        }

        const previousStatus = booking.trang_thai;

        // 3. Update booking status to cancelled.
        const cancelResult = await client.query(
          `UPDATE dat_cho
           SET trang_thai = 'HUY'
           WHERE id = $1
           RETURNING *`,
          [bookingId]
        );

        // 4. Apply late cancellation penalty
        // (< 2 hours before the session starts) for confirmed bookings.
        let sessionDeducted = false;
        let updatedSubscription = null;

        if (booking.huy_muon && previousStatus === 'DA_DAT') {
          const subscriptionResult = await client.query(
            `SELECT id, so_buoi_con
             FROM dang_ky_goi
             WHERE hoi_vien_id = $1
               AND ket_thuc >= CURRENT_DATE
               AND so_buoi_con > 0
               AND trang_thai = 'CON_HIEU_LUC'
             ORDER BY ket_thuc ASC
             LIMIT 1
             FOR UPDATE`,
            [member.id]
          );

          if (subscriptionResult.rowCount > 0) {
            const subscription = subscriptionResult.rows[0];

            const remainingSessions = subscription.so_buoi_con - 1;

            const subscriptionStatus =
              remainingSessions === 0
                ? 'HET_BUOI'
                : 'CON_HIEU_LUC';

            const updateSubscriptionResult = await client.query(
              `UPDATE dang_ky_goi
               SET so_buoi_con = $1, trang_thai = $2
               WHERE id = $3
               RETURNING id, so_buoi_con, trang_thai`,
              [
                remainingSessions,
                subscriptionStatus,
                subscription.id
              ]
            );

            sessionDeducted = true;
            updatedSubscription =
              updateSubscriptionResult.rows[0];
          }
        }

        // 5. Automatically promote the first waiting-list member
        // to a confirmed booking.
        let promotedMember = null;

        if (previousStatus === 'DA_DAT') {
          const waitingListResult = await client.query(
            `SELECT id, hoi_vien_id
             FROM dat_cho
             WHERE buoi_hoc_id = $1 AND trang_thai = 'CHO'
             ORDER BY dat_luc ASC, id ASC
             LIMIT 1
             FOR UPDATE`,
            [booking.buoi_hoc_id]
          );

          if (waitingListResult.rowCount > 0) {
            const promoteResult = await client.query(
              `UPDATE dat_cho
               SET trang_thai = 'DA_DAT'
               WHERE id = $1
               RETURNING id, hoi_vien_id, buoi_hoc_id, trang_thai`,
              [waitingListResult.rows[0].id]
            );

            promotedMember = promoteResult.rows[0];
          }
        }

        return {
          booking: cancelResult.rows[0],
          sessionDeducted,
          subscriptionAfterDeduction: updatedSubscription,
          promotedWaitingListMember: promotedMember
        };
      });

      const additionalNote = result.sessionDeducted
        ? ' (Hủy muộn dưới 2 tiếng: đã trừ 1 buổi vào gói tập hiện tại)'
        : '';

      return res.status(200).json({
        message: `Hủy đặt chỗ thành công${additionalNote}`,
        ...result
      });
    } catch (error) {
      return next(error);
    }
  }
);

module.exports = router;