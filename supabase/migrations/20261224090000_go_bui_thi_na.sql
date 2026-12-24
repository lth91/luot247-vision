-- 24/12: gỡ Bùi Thị Na (anh Long yêu cầu) — cùng cách các lượt nghỉ việc trước.
--
-- HAI tài khoản đăng nhập (email_alias), khoá cả hai:
--   bui.thi.na.denco@gmail.com (3a4437fe-…) — 77.212 tin, quyền moderator
--   bui.na.denco@gmail.com     (063220e9-…) — 0 tin, quyền user
--
-- Gỡ quyền, đóng 3 phiên, xoá dòng bảng công, khoá đăng nhập, xoá dòng khỏi
-- bảng Thống kê tính sẵn. Tin đã gửi KHÔNG mất (news.submitted_by giữ nguyên).
-- Đã chạy trực tiếp 24/12.
--
-- KHÔI PHỤC (nếu gỡ nhầm):
--   UPDATE auth.users SET banned_until = NULL
--    WHERE id IN ('3a4437fe-e54c-45bc-bba9-46c33b4177e2', '063220e9-54bb-49ec-8504-4f0ce9661e6f');
--   INSERT INTO public.user_roles (user_id, role) VALUES
--     ('3a4437fe-e54c-45bc-bba9-46c33b4177e2', 'moderator'),
--     ('063220e9-54bb-49ec-8504-4f0ce9661e6f', 'user');
--   INSERT INTO public.submission_whitelist (email, email_alias, full_name, created_at)
--     VALUES ('bui.thi.na.denco@gmail.com', 'bui.na.denco@gmail.com', 'Bùi Thị Na',
--             '2026-07-02 04:22:00.002547+00')
--     ON CONFLICT (email) DO NOTHING;

DELETE FROM public.user_roles
 WHERE user_id IN ('3a4437fe-e54c-45bc-bba9-46c33b4177e2', '063220e9-54bb-49ec-8504-4f0ce9661e6f');

DELETE FROM auth.sessions
 WHERE user_id IN ('3a4437fe-e54c-45bc-bba9-46c33b4177e2', '063220e9-54bb-49ec-8504-4f0ce9661e6f');

DELETE FROM public.submission_whitelist
 WHERE email = 'bui.thi.na.denco@gmail.com';

UPDATE auth.users
   SET banned_until = now() + interval '100 years'
 WHERE id IN ('3a4437fe-e54c-45bc-bba9-46c33b4177e2', '063220e9-54bb-49ec-8504-4f0ce9661e6f');

DELETE FROM public.submission_dashboard_cache
 WHERE email = 'bui.na.denco@gmail.com';
