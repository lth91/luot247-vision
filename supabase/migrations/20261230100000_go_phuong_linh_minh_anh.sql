-- 30/12: gỡ Nguyễn Ngọc Phương Linh + Vũ Hoàng Minh Anh (anh Long yêu cầu) —
-- cùng cách các lượt nghỉ việc trước.
--
-- BỐN tài khoản đăng nhập, khoá cả bốn (đều quyền user):
--   nguyen.ngoc.phuong.linh.denco@gmail.com (b9a50e6b-…) — 39.112 tin
--   phuong.linh.denco@gmail.com             (b42f32ed-…) — 0 tin (email_alias)
--   vu.hoang.minh.anh.denco@gmail.com       (6aa72ce3-…) — 106.606 tin
--   minh.anh.denco@gmail.com                (92d2e229-…) — 0 tin (không có trong
--     whitelist; anh Long xác nhận cũng của Vũ Hoàng Minh Anh)
-- vu.anh.denco@gmail.com chỉ là email_alias, không có tài khoản đăng nhập.
--
-- Gỡ quyền, đóng phiên, xoá dòng bảng công (thành viên 24 → 22), khoá đăng
-- nhập, xoá dòng khỏi bảng Thống kê tính sẵn. Tin đã gửi KHÔNG mất
-- (news.submitted_by giữ nguyên). Đã chạy trực tiếp 30/12.
--
-- KHÔI PHỤC (nếu gỡ nhầm):
--   UPDATE auth.users SET banned_until = NULL
--    WHERE id IN ('b9a50e6b-ba28-4f2e-8f78-bf11098d190e', 'b42f32ed-2782-406e-a160-15e4b5f3f453',
--                 '6aa72ce3-7b6e-44f9-8803-ba9cd511712e', '92d2e229-266f-4216-aabf-cdb51619d80f');
--   INSERT INTO public.user_roles (user_id, role) VALUES
--     ('b9a50e6b-ba28-4f2e-8f78-bf11098d190e', 'user'),
--     ('b42f32ed-2782-406e-a160-15e4b5f3f453', 'user'),
--     ('6aa72ce3-7b6e-44f9-8803-ba9cd511712e', 'user'),
--     ('92d2e229-266f-4216-aabf-cdb51619d80f', 'user');
--   INSERT INTO public.submission_whitelist (email, email_alias, full_name, created_at) VALUES
--     ('nguyen.ngoc.phuong.linh.denco@gmail.com', 'phuong.linh.denco@gmail.com',
--      'Nguyễn Ngọc Phương Linh', '2026-07-03 02:34:27.727761+00'),
--     ('vu.hoang.minh.anh.denco@gmail.com', 'vu.anh.denco@gmail.com',
--      'Vũ Hoàng Minh Anh', '2026-07-03 02:34:27.727761+00')
--     ON CONFLICT (email) DO NOTHING;

DELETE FROM public.user_roles
 WHERE user_id IN ('b9a50e6b-ba28-4f2e-8f78-bf11098d190e', 'b42f32ed-2782-406e-a160-15e4b5f3f453',
                   '6aa72ce3-7b6e-44f9-8803-ba9cd511712e', '92d2e229-266f-4216-aabf-cdb51619d80f');

DELETE FROM auth.sessions
 WHERE user_id IN ('b9a50e6b-ba28-4f2e-8f78-bf11098d190e', 'b42f32ed-2782-406e-a160-15e4b5f3f453',
                   '6aa72ce3-7b6e-44f9-8803-ba9cd511712e', '92d2e229-266f-4216-aabf-cdb51619d80f');

DELETE FROM public.submission_whitelist
 WHERE email IN ('nguyen.ngoc.phuong.linh.denco@gmail.com', 'vu.hoang.minh.anh.denco@gmail.com');

UPDATE auth.users
   SET banned_until = now() + interval '100 years'
 WHERE id IN ('b9a50e6b-ba28-4f2e-8f78-bf11098d190e', 'b42f32ed-2782-406e-a160-15e4b5f3f453',
              '6aa72ce3-7b6e-44f9-8803-ba9cd511712e', '92d2e229-266f-4216-aabf-cdb51619d80f');

DELETE FROM public.submission_dashboard_cache
 WHERE email IN ('phuong.linh.denco@gmail.com', 'vu.anh.denco@gmail.com');
