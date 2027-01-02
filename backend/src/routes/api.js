const express = require('express');
const { truyVan } = require('../db');

const router = express.Router();

router.get('/content', async (req, res, next) => {
  try {
    const [branchesRes, packagesRes, trainersRes, membersRes] = await Promise.allSettled([
      truyVan('SELECT * FROM public.co_so ORDER BY id'),
      truyVan('SELECT * FROM public.goi_tap ORDER BY id'),
      truyVan('SELECT * FROM public.hlv ORDER BY id'),
      truyVan(
        `SELECT hv.id, nd.ho_ten AS name, nd.email AS code, nd.vai_tro AS status
         FROM public.hoi_vien hv
         LEFT JOIN public.nguoi_dung nd ON nd.id = hv.nguoi_dung_id
         ORDER BY hv.id`
      ),
    ]);

    const rawBranches = branchesRes.status === 'fulfilled' ? branchesRes.value.rows : [];
    const rawPackages = packagesRes.status === 'fulfilled' ? packagesRes.value.rows : [];

    const branches = rawBranches.map((r) => r.ten || r.ten_co_so || r.name || `Cơ sở #${r.id}`);
    const packages = rawPackages.map((r) => r.ten || r.ten_goi || r.name || `Gói #${r.id}`);

    const facilities = rawBranches.map((r) => ({
      ...r,
      name: r.ten || r.ten_co_so || r.name || `Cơ sở #${r.id}`,
      address: r.dia_chi || r.address || '',
      condition: r.tinh_trang || 'Hoạt động',
    }));

    const members = membersRes.status === 'fulfilled' ? membersRes.value.rows : [];
    const trainers = trainersRes.status === 'fulfilled'
      ? trainersRes.value.rows.map((t) => ({
          ...t,
          name: t.ho_ten || t.name || `HLV #${t.id}`,
          specialty: t.chuyen_mon || t.chung_chi || '',
        }))
      : [];

    res.json({
      content: {
        branches,
        packages,
        schedules: [],
        promotions: [],
        facilities,
        members,
        trainers,
      },
    });
  } catch (err) {
    next(err);
  }
});

router.put('/content', async (req, res, next) => {
  try {
    res.json({ ok: true, content: req.body || {} });
  } catch (err) {
    next(err);
  }
});

router.get('/bookings/sessions', async (req, res, next) => {
  try {
    const joined = await truyVan(
      `SELECT bh.*,
              lh.ten_lop,
              lh.gio_bat_dau,
              lh.thoi_luong,
              lh.suc_chua,
              hlv.ho_ten AS ten_hlv,
              cs.ten AS ten_co_so
       FROM public.buoi_hoc bh
       LEFT JOIN public.lop_hoc lh ON lh.id = bh.lop_hoc_id
       LEFT JOIN public.hlv hlv ON hlv.id = bh.hlv_id
       LEFT JOIN public.co_so cs ON cs.id = bh.co_so_id
       ORDER BY bh.id DESC`
    );
    return res.json({ sessions: joined.rows });
  } catch (err) {
    try {
      const plain = await truyVan('SELECT * FROM public.buoi_hoc ORDER BY id DESC');
      return res.json({ sessions: plain.rows, warning: err.message });
    } catch (_) {
      // Nếu bảng buoi_hoc chưa có hoặc tên khác, trả danh sách lớp từ lop_hoc để Client không 500
      try {
        const classesRes = await truyVan(
          `SELECT lh.id,
                  lh.ten_lop AS class_name,
                  lh.gio_bat_dau AS start_time,
                  lh.suc_chua AS capacity,
                  0 AS booked_count,
                  hlv.ho_ten AS trainer_name
           FROM public.lop_hoc lh
           LEFT JOIN public.hlv hlv ON hlv.id = lh.hlv_id
           ORDER BY lh.id`
        );
        return res.json({ sessions: classesRes.rows, fallback: 'lop_hoc' });
      } catch (lastErr) {
        next(lastErr);
      }
    }
  }
});

router.get('/trainers', async (req, res, next) => {
  try {
    const { rows } = await truyVan('SELECT * FROM public.hlv ORDER BY id');
    const trainers = rows.map((t) => ({
      ...t,
      name: t.ho_ten || t.name || `HLV #${t.id}`,
      specialty: t.chuyen_mon || t.chung_chi || '',
    }));
    res.json({ trainers, reviews: [] });
  } catch (err) {
    next(err);
  }
});

router.get('/trainers/assignments', async (req, res, next) => {
  try {
    res.json({ assignments: [] });
  } catch (err) {
    next(err);
  }
});

router.get('/management', async (req, res, next) => {
  try {
    const [branches, rooms, plans, classes] = await Promise.allSettled([
      truyVan('SELECT * FROM public.co_so ORDER BY id'),
      truyVan('SELECT * FROM public.phong_tap ORDER BY id'),
      truyVan('SELECT * FROM public.goi_tap ORDER BY id'),
      truyVan('SELECT * FROM public.lop_hoc ORDER BY id'),
    ]);

    res.json({
      management: {
        branches: branches.status === 'fulfilled' ? branches.value.rows : [],
        rooms: rooms.status === 'fulfilled' ? rooms.value.rows : [],
        plans: plans.status === 'fulfilled' ? plans.value.rows : [],
        classes: classes.status === 'fulfilled'
          ? classes.value.rows.map((c) => ({
              ...c,
              name: c.ten_lop || c.name || `Lớp #${c.id}`,
              schedule: c.thu_trong_tuan
                ? `Thứ ${c.thu_trong_tuan} • ${c.gio_bat_dau || ''}`
                : (c.gio_bat_dau || ''),
            }))
          : [],
      },
    });
  } catch (err) {
    next(err);
  }
});

router.get('/alerts/members', async (req, res, next) => {
  try {
    res.json({ alerts: [] });
  } catch (err) {
    next(err);
  }
});

router.get('/bookings', async (req, res, next) => {
  try {
    const sessionId = req.query.buoi_hoc_id;
    const result = sessionId
      ? await truyVan('SELECT * FROM public.dat_cho WHERE buoi_hoc_id = $1 ORDER BY id DESC', [sessionId])
      : await truyVan('SELECT * FROM public.dat_cho ORDER BY id DESC');
    res.json({ bookings: result.rows });
  } catch (err) {
    next(err);
  }
});

router.post('/bookings', async (req, res, next) => {
  try {
    const { buoi_hoc_id, hoi_vien_id } = req.body || {};
    const { rows } = await truyVan(
      `INSERT INTO public.dat_cho (buoi_hoc_id, hoi_vien_id, trang_thai)
       VALUES ($1, $2, 'DA_DAT')
       RETURNING *`,
      [buoi_hoc_id, hoi_vien_id]
    );
    res.status(201).json({ booking: rows[0] });
  } catch (err) {
    next(err);
  }
});

router.patch('/bookings/:id/cancel', async (req, res, next) => {
  try {
    const { rows } = await truyVan(
      `UPDATE public.dat_cho SET trang_thai = 'DA_HUY' WHERE id = $1 RETURNING *`,
      [req.params.id]
    );
    res.json({ booking: rows[0] || null });
  } catch (err) {
    next(err);
  }
});

router.post('/check-ins/qr', async (req, res, next) => {
  try {
    const { ma_qr, co_so_id = 1 } = req.body || {};
    const { rows } = await truyVan(
      `INSERT INTO public.check_in (ma_qr, co_so_id) VALUES ($1, $2) RETURNING *`,
      [ma_qr, co_so_id]
    );
    res.status(201).json({ checkIn: rows[0] });
  } catch (err) {
    next(err);
  }
});

router.get('/personal/workouts', async (req, res, next) => {
  try {
    const memberId = req.query.member_id || 1;
    const { rows } = await truyVan(
      'SELECT * FROM public.nhat_ky_tap WHERE hoi_vien_id = $1 ORDER BY id DESC',
      [memberId]
    );
    res.json({ workouts: rows });
  } catch (err) {
    next(err);
  }
});

router.get('/personal/metrics', async (req, res, next) => {
  try {
    const memberId = req.query.member_id || 1;
    const { rows } = await truyVan(
      'SELECT * FROM public.chi_so_co_the WHERE hoi_vien_id = $1 ORDER BY id DESC',
      [memberId]
    );
    res.json({ metrics: rows });
  } catch (err) {
    next(err);
  }
});

router.get('/personal/bookings', async (req, res, next) => {
  try {
    const memberId = req.query.member_id || 1;
    const { rows } = await truyVan(
      'SELECT * FROM public.dat_cho WHERE hoi_vien_id = $1 ORDER BY id DESC',
      [memberId]
    );
    res.json({ bookings: rows });
  } catch (err) {
    next(err);
  }
});

module.exports = router;