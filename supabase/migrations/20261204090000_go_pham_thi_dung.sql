-- 04/12: gỡ Phạm Thị Dung (anh Long yêu cầu) — cùng cách các lượt nghỉ việc trước.
--
-- HAI tài khoản đăng nhập (email_alias), khoá cả hai:
--   pham.phuong.dung.denco@gmail.com (b092c028-…) — 31.922 tin
--   phuong.dung.denco@gmail.com      (faf8fb22-…) — 0 tin
--
-- Gỡ quyền, đóng 6 phiên, xoá dòng bảng công (thành viên 26 → 25), khoá đăng
-- nhập, xoá dòng khỏi bảng Thống kê tính sẵn. Tin đã gửi KHÔNG mất
-- (news.submitted_by giữ nguyên). Đã chạy trực tiếp 04/12.
--
-- KHÔI PHỤC (nếu gỡ nhầm):
--   UPDATE auth.users SET banned_until = NULL
--    WHERE id IN ('b092c028-fb12-40f5-a11d-2def62fdd9d2', 'faf8fb22-530e-4b0d-bfd4-8e9a527aa844');
--   INSERT INTO public.user_roles (user_id, role) VALUES
--     ('b092c028-fb12-40f5-a11d-2def62fdd9d2', 'user'),
--     ('faf8fb22-530e-4b0d-bfd4-8e9a527aa844', 'user');
--   INSERT INTO public.submission_whitelist (email, email_alias, full_name, created_at)
--     VALUES ('pham.phuong.dung.denco@gmail.com', 'phuong.dung.denco@gmail.com', 'Phạm Thị Dung',
--             '2026-07-02 04:22:00.002547+00')
--     ON CONFLICT (email) DO NOTHING;

DELETE FROM public.user_roles
 WHERE user_id IN ('b092c028-fb12-40f5-a11d-2def62fdd9d2', 'faf8fb22-530e-4b0d-bfd4-8e9a527aa844');

DELETE FROM auth.sessions
 WHERE user_id IN ('b092c028-fb12-40f5-a11d-2def62fdd9d2', 'faf8fb22-530e-4b0d-bfd4-8e9a527aa844');

DELETE FROM public.submission_whitelist
 WHERE email = 'pham.phuong.dung.denco@gmail.com';

UPDATE auth.users
   SET banned_until = now() + interval '100 years'
 WHERE id IN ('b092c028-fb12-40f5-a11d-2def62fdd9d2', 'faf8fb22-530e-4b0d-bfd4-8e9a527aa844');

DELETE FROM public.submission_dashboard_cache
 WHERE email = 'phuong.dung.denco@gmail.com';
