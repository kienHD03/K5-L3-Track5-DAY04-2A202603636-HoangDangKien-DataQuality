-- Quy tắc chất lượng chạy được · CaseCo · Cá nhân (kế thừa FTS4)
-- Mốc: trước buổi Ngày 5. Chạy thử: python3 -m labkit --chay-luat
--
-- Quy ước (handout 10):
--   * Mỗi quy tắc mở đầu bằng MỘT dòng tiêu đề:  -- DQ-R01 | Chiều | bang.cot
--     Chiều là một trong: Chính xác, Đầy đủ, Nhất quán, Kịp thời, Duy nhất, Hợp lệ (và "Hợp lý" nếu cần).
--     Mã và chiều phải trùng thẻ trong quy-tac-cde.md.
--   * Sau tiêu đề là đúng MỘT câu SELECT (hoặc WITH ... SELECT) trả về MỘT số: số dòng vi phạm.
--   * Bảng có sẵn: chuyen_di, thanh_toan (tên cột như file CSV, ô trống là NULL).
--     gia_cuoc_vnd và so_tien là số nguyên; thời điểm là chữ 'YYYY-MM-DD HH:MM'.
--   * :ngay_trich là thời điểm trích dữ liệu ('2026-11-30 06:00'), dùng cho chiều Kịp thời / Hợp lệ thời gian.
--   * Chỉ đọc. Câu INSERT, UPDATE, DELETE, CREATE bị chặn.
--   * Quy tắc bắt LOẠI lỗi tổng quát, không gắn cứng mã chuyến hay ngày cụ thể, không báo động giả trên chuyến FREE100.

-- DQ-R01 | Hợp lệ | chuyen_di.gia_cuoc_vnd
-- Giá cước chuyến đi không được mang giá trị âm.
SELECT COUNT(*)
FROM chuyen_di
WHERE gia_cuoc_vnd IS NOT NULL
  AND (gia_cuoc_vnd < 0 OR trang_thai = 'huy');

-- DQ-R02 | Chính xác | chuyen_di.gia_cuoc_vnd
-- Giá cước chuyến hoàn thành đúng thang đơn vị VND (>= 5000), loại trừ chuyến khuyến mãi hợp lệ có ma_khuyen_mai.
SELECT COUNT(*)
FROM chuyen_di
WHERE REPLACE(TRIM(LOWER(trang_thai)), ' ', '_') = 'hoan_thanh'
  AND gia_cuoc_vnd IS NOT NULL
  AND (
    (gia_cuoc_vnd > 0 AND gia_cuoc_vnd < 5000)
    OR (gia_cuoc_vnd = 0 AND (ma_khuyen_mai IS NULL OR TRIM(ma_khuyen_mai) = ''))
  );

-- DQ-R03 | Đầy đủ | chuyen_di.gia_cuoc_vnd
-- Chuyến đã hoàn thành bắt buộc phải có giá cước.
SELECT COUNT(*)
FROM chuyen_di
WHERE REPLACE(TRIM(LOWER(trang_thai)), ' ', '_') = 'hoan_thanh'
  AND gia_cuoc_vnd IS NULL;

-- DQ-R04 | Hợp lệ | chuyen_di.trang_thai
-- Trạng thái chuyến đi phải thuộc danh mục chuẩn {'hoan_thanh', 'huy'}.
SELECT COUNT(*)
FROM chuyen_di
WHERE trang_thai IS NULL
   OR trang_thai NOT IN ('hoan_thanh', 'huy');

-- DQ-R05 | Nhất quán | chuyen_di.trang_thai
-- Đối chiếu trạng thái chuyến đi với bảng thanh toán: chuyến hoàn thành có phí phải có thanh toán thành công, và thanh toán thành công chỉ gắn với chuyến 'hoan_thanh'.
SELECT COUNT(*)
FROM chuyen_di AS c
WHERE (
  c.trang_thai = 'hoan_thanh'
  AND c.gia_cuoc_vnd > 0
  AND NOT EXISTS (
    SELECT 1 FROM thanh_toan AS t
    WHERE t.chuyen_id = c.chuyen_id
      AND t.trang_thai = 'thanh_cong'
  )
)
OR (
  (c.trang_thai IS NULL OR c.trang_thai != 'hoan_thanh')
  AND EXISTS (
    SELECT 1 FROM thanh_toan AS t
    WHERE t.chuyen_id = c.chuyen_id
      AND t.trang_thai = 'thanh_cong'
  )
);

-- DQ-R06 | Đầy đủ | chuyen_di.tai_xe_id
-- Chuyến đã hoàn thành bắt buộc có mã tài xế thực hiện.
SELECT COUNT(*)
FROM chuyen_di
WHERE REPLACE(TRIM(LOWER(trang_thai)), ' ', '_') = 'hoan_thanh'
  AND (tai_xe_id IS NULL OR TRIM(tai_xe_id) = '');

-- DQ-R07 | Duy nhất | chuyen_di.tai_xe_id
-- Mã tài xế phải theo chuẩn TX + 4 chữ số, không chứa hậu tố tài khoản đăng ký trùng (như -B).
SELECT COUNT(*)
FROM chuyen_di
WHERE tai_xe_id IS NOT NULL
  AND TRIM(tai_xe_id) != ''
  AND NOT (tai_xe_id GLOB 'TX[0-9][0-9][0-9][0-9]');

-- DQ-R08 | Hợp lệ | chuyen_di.kenh
-- Kênh đặt xe thuộc {'ung_dung', 'doi_tac', 'doanh_nghiep'} và kênh 'doi_tac' bắt buộc có doi_tac_id.
SELECT COUNT(*)
FROM chuyen_di
WHERE kenh IS NULL
   OR kenh NOT IN ('ung_dung', 'doi_tac', 'doanh_nghiep')
   OR (kenh = 'doi_tac' AND (doi_tac_id IS NULL OR TRIM(doi_tac_id) = ''));

-- DQ-R09 | Duy nhất | chuyen_di.chuyen_id
-- Mã chuyến đi không được trùng lặp (đếm tổng số bản ghi nhân bản thừa).
SELECT COALESCE(SUM(n - 1), 0)
FROM (
  SELECT COUNT(*) AS n
  FROM chuyen_di
  WHERE chuyen_id IS NOT NULL
  GROUP BY chuyen_id
  HAVING COUNT(*) > 1
);

-- DQ-R10 | Nhất quán | chuyen_di.ket_thuc_luc
-- Thời điểm kết thúc chuyến không được sớm hơn thời điểm đặt chuyến.
SELECT COUNT(*)
FROM chuyen_di
WHERE dat_luc IS NOT NULL
  AND ket_thuc_luc IS NOT NULL
  AND julianday(ket_thuc_luc) < julianday(dat_luc);

-- DQ-R11 | Hợp lệ | chuyen_di.ket_thuc_luc
-- Thời điểm kết thúc chuyến không được nằm ở tương lai sau thời điểm trích dữ liệu.
SELECT COUNT(*)
FROM chuyen_di
WHERE ket_thuc_luc IS NOT NULL
  AND ket_thuc_luc > :ngay_trich;

-- DQ-R12 | Kịp thời | chuyen_di.ghi_nhan_luc
-- So với hạn ghi nhận đúng 2 giờ sau ket_thuc_luc, lấy dat_luc nếu thiếu ket_thuc_luc.
SELECT COUNT(*)
FROM chuyen_di
WHERE ghi_nhan_luc IS NOT NULL
  AND COALESCE(ket_thuc_luc, dat_luc) IS NOT NULL
  AND COALESCE(ket_thuc_luc, dat_luc) <= :ngay_trich
  AND datetime(ghi_nhan_luc) > datetime(COALESCE(ket_thuc_luc, dat_luc), '+2 hours');

-- DQ-R13 | Hợp lệ | thanh_toan.don_vi
-- Đơn vị tiền tệ thanh toán bắt buộc là 'VND' (chặn các dòng ghi theo 'nghin_VND').
SELECT COUNT(*)
FROM thanh_toan
WHERE don_vi IS NULL
   OR don_vi != 'VND';

-- DQ-R14 | Nhất quán | thanh_toan.so_tien
-- Thanh toán thành công bằng VND phải có số tiền dương và gắn với một chuyến đi.
-- Khi có giá cước để đối chiếu, chênh lệch được phép tối đa 1000 VND.
SELECT COUNT(*)
FROM thanh_toan AS t
LEFT JOIN (
  SELECT chuyen_id, MAX(gia_cuoc_vnd) AS gia_cuoc_vnd
  FROM chuyen_di
  GROUP BY chuyen_id
) AS c ON c.chuyen_id = t.chuyen_id
WHERE t.trang_thai = 'thanh_cong'
  AND t.don_vi = 'VND'
  AND (
    t.so_tien IS NULL
    OR t.so_tien <= 0
    OR c.chuyen_id IS NULL
    OR (c.gia_cuoc_vnd IS NOT NULL AND ABS(t.so_tien - c.gia_cuoc_vnd) > 1000)
  );

-- DQ-R15 | Kịp thời | thanh_toan.thoi_diem
-- Thời điểm giao dịch thanh toán không được rỗng hoặc vượt quá thời điểm trích dữ liệu.
SELECT COUNT(*)
FROM thanh_toan
WHERE thoi_diem IS NULL
   OR thoi_diem > :ngay_trich;
