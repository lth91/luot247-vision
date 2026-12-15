-- 15/12: 2 sửa lỗi DB (anh Long đồng ý trong chat).
--
-- 1) Job crawl-queue-maintenance (1h sáng) lỗi LIÊN TỤC từ 03/12 (lẻ tẻ từ
--    22/10): xoá tin tự động bị loại → FK ON DELETE SET NULL phải quét toàn
--    bộ submission_log (1,25 triệu dòng) và review_log vì cột news_id KHÔNG
--    có index → quá 2 phút bị cắt, cả 3 việc của job bị huỷ (2.244 tin loại
--    không được dọn, 9 nguồn không được bật lại). Thêm 2 index (đã tạo
--    CONCURRENTLY trực tiếp). Chạy lại job thủ công: xong < 1 phút, dọn hết.
--
-- 2) crawl-news dò trùng bằng find_similar_news_scored /
--    find_similar_published_scored: trigram % trên TOÀN BỘ news (~800k) với
--    ngưỡng 0,45 → >10s/lần, crawl bị gateway cắt 150s (34/92 lần/ngày) và DB
--    có truy vấn bị cắt suốt đêm. Chuyển sang bảng phụ news_recent_titles
--    (30 ngày, có GIN riêng — xem 20261105100000) rồi lọc 7 ngày như cũ.
--    Đối chiếu 3 tiêu đề thật với cách dò thô: cùng tin, cùng sim; 0,4–0,5s.
--
-- Đã chạy trực tiếp 15/12.

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_submission_log_news_id ON public.submission_log (news_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_review_log_news_id ON public.review_log (news_id);

CREATE OR REPLACE FUNCTION public.find_similar_news_scored(_title text, _threshold real DEFAULT 0.45)
 RETURNS TABLE(id uuid, title text, sim real)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_norm text;
BEGIN
  v_norm := public.normalize_title_for_similarity(_title);
  IF v_norm IS NULL OR length(v_norm) < 20 THEN
    RETURN;
  END IF;

  PERFORM set_limit(_threshold);

  -- Dò trên bảng phụ 30 ngày (GIN riêng), lọc 7 ngày như cũ.
  RETURN QUERY
  SELECT n.id, n.title,
         extensions.similarity(rt.title_normalized, v_norm) AS sim
  FROM public.news_recent_titles rt
  JOIN public.news n ON n.id = rt.news_id
  WHERE rt.created_at > now() - interval '7 days'
    AND rt.title_normalized % v_norm
    AND extensions.similarity(rt.title_normalized, v_norm) >= _threshold
  ORDER BY sim DESC
  LIMIT 1;
END;
$function$;

CREATE OR REPLACE FUNCTION public.find_similar_published_scored(_title text, _threshold real DEFAULT 0.45)
 RETURNS TABLE(id uuid, title text, sim real, created_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_norm text;
BEGIN
  v_norm := public.normalize_title_for_similarity(_title);
  IF v_norm IS NULL OR length(v_norm) < 20 THEN
    RETURN;
  END IF;
  PERFORM set_limit(_threshold);
  RETURN QUERY
  SELECT n.id, n.title,
         extensions.similarity(rt.title_normalized, v_norm) AS sim,
         n.created_at
  FROM public.news_recent_titles rt
  JOIN public.news n ON n.id = rt.news_id
  WHERE rt.created_at > now() - interval '7 days'
    AND n.is_approved = true
    AND rt.title_normalized % v_norm
    AND extensions.similarity(rt.title_normalized, v_norm) >= _threshold
  ORDER BY sim DESC
  LIMIT 1;
END;
$function$;
