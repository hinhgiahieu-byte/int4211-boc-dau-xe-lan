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

    const branches = branchesRes.status === 'fulfilled'
      ? branchesRes.value.rows.map((r) => r.ten_co_so || r.name || `Cơ sở #${r.id}`)
      : [];
    const packages = packagesRes.status === 'fulfilled'
      ? packagesRes.value.rows.map((r) => r.ten_goi || r.name || `Gói #${r.id}`)
      : [];
    const facilities = branchesRes.status === 'fulfilled' ? branchesRes.value.rows : [];
    const members = membersRes.status === 'fulfilled' ? membersRes.value.rows : [];

    res.json({
      content: {
        branches,
        packages,
        schedules: [],
        promotions: [],
        facilities,
        members,
        trainers: trainersRes.status === 'fulfilled' ? trainersRes.value.rows : [],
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
    const { rows } = await truyVan(
      `SELECT bh.*,
              lh.ten_lop,
              lh.bo_mon,
              hlv.ho_ten AS ten_hlv,
              cs.ten_co_so
       FROM public.buoi_hoc bh
       LEFT JOIN public.lop_hoc lh ON lh.id = bh.lop_hoc_id
       LEFT JOIN public.hlv hlv ON hlv.id = bh.hlv_id
       LEFT JOIN public.co_so cs ON cs.id = bh.co_so_id
       ORDER BY bh.id DESC`
    );
    res.json({ sessions: rows });
  } catch (err) {
    next(err);
  }
});

router.get('/trainers', async (req, res, next) => {
  try {
    const { rows } = await truyVan('SELECT * FROM public.hlv ORDER BY id');
    res.json({ trainers: rows, reviews: [] });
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
        classes: classes.status === 'fulfilled' ? classes.value.rows : [],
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