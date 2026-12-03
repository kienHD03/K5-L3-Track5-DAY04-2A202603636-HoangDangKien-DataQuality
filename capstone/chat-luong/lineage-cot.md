# Lineage cấp cột · pipeline doanh thu và đặc trưng tài xế · Cá nhân (kế thừa FTS4)

> Mốc: trước buổi Ngày 5. Đọc bốn file `du-lieu/sql/01…04_*.sql` và chạy `python3 scripts/chay_pipeline.py` để xem các bảng phía sau.
> Mỗi dòng là **một cạnh**: cột đích lấy giá trị (hoặc bị ảnh hưởng) từ một cột nguồn. Viết cột dạng `bang.cot`, đúng tên trong pipeline.
> Loại và kiểu con theo OpenLineage (column lineage facet):
>
> - `DIRECT`: giá trị cột đích tính từ cột nguồn. Kiểu con `IDENTITY` (chép nguyên), `TRANSFORMATION` (biến đổi từng dòng), `AGGREGATION` (gộp nhiều dòng: SUM, AVG, COUNT, MAX).
> - `INDIRECT`: cột nguồn không vào giá trị nhưng quyết định dòng nào có mặt hoặc nhóm thế nào. Kiểu con `FILTER` (WHERE), `JOIN` (ON), `GROUP_BY`, `SORT`, `WINDOW`, `CONDITIONAL` (CASE WHEN).

| Cột đích | Cột nguồn | Loại | Kiểu con | Bước SQL |
|---|---|---|---|---|
| stg_chuyen_di.chuyen_id | chuyen_di.chuyen_id | DIRECT | IDENTITY | 01_stg_chuyen_di.sql |
| stg_chuyen_di.chuyen_id | chuyen_di.trang_thai | INDIRECT | FILTER | 01_stg_chuyen_di.sql |
| stg_chuyen_di.kenh | chuyen_di.kenh | DIRECT | IDENTITY | 01_stg_chuyen_di.sql |
| stg_chuyen_di.ket_thuc_luc | chuyen_di.ket_thuc_luc | DIRECT | IDENTITY | 01_stg_chuyen_di.sql |
| stg_chuyen_di.gia_cuoc_vnd | chuyen_di.gia_cuoc_vnd | DIRECT | IDENTITY | 01_stg_chuyen_di.sql |
| stg_chuyen_di.gia_cuoc_vnd | chuyen_di.trang_thai | INDIRECT | FILTER | 01_stg_chuyen_di.sql |
| stg_thanh_toan.chuyen_id | thanh_toan.chuyen_id | DIRECT | IDENTITY | 02_stg_thanh_toan.sql |
| stg_thanh_toan.so_tien | thanh_toan.so_tien | DIRECT | IDENTITY | 02_stg_thanh_toan.sql |
| stg_thanh_toan.don_vi | thanh_toan.don_vi | DIRECT | IDENTITY | 02_stg_thanh_toan.sql |
| stg_thanh_toan.so_tien | thanh_toan.trang_thai | INDIRECT | FILTER | 02_stg_thanh_toan.sql |
| doanh_thu_theo_kenh.ngay | stg_chuyen_di.ket_thuc_luc | DIRECT | TRANSFORMATION | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.kenh | stg_chuyen_di.kenh | DIRECT | IDENTITY | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.so_chuyen | stg_chuyen_di.chuyen_id | INDIRECT | JOIN | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.so_chuyen | stg_thanh_toan.chuyen_id | INDIRECT | JOIN | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.so_chuyen | stg_chuyen_di.ket_thuc_luc | INDIRECT | GROUP_BY | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.so_chuyen | stg_chuyen_di.kenh | INDIRECT | GROUP_BY | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.doanh_thu_vnd | stg_thanh_toan.so_tien | DIRECT | AGGREGATION | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.doanh_thu_vnd | stg_chuyen_di.chuyen_id | INDIRECT | JOIN | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.doanh_thu_vnd | stg_thanh_toan.chuyen_id | INDIRECT | JOIN | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.doanh_thu_vnd | stg_chuyen_di.kenh | INDIRECT | GROUP_BY | 03_doanh_thu_theo_kenh.sql |
| dac_trung_tai_xe.tai_xe_id | chuyen_di.tai_xe_id | DIRECT | IDENTITY | 04_dac_trung_tai_xe.sql |
| dac_trung_tai_xe.so_chuyen_dat | chuyen_di.tai_xe_id | INDIRECT | FILTER | 04_dac_trung_tai_xe.sql |
| dac_trung_tai_xe.so_chuyen_dat | chuyen_di.tai_xe_id | INDIRECT | GROUP_BY | 04_dac_trung_tai_xe.sql |
| dac_trung_tai_xe.ty_le_huy | chuyen_di.trang_thai | INDIRECT | CONDITIONAL | 04_dac_trung_tai_xe.sql |
| dac_trung_tai_xe.gia_tb_vnd | chuyen_di.gia_cuoc_vnd | DIRECT | AGGREGATION | 04_dac_trung_tai_xe.sql |
| dac_trung_tai_xe.gia_tb_vnd | chuyen_di.trang_thai | INDIRECT | CONDITIONAL | 04_dac_trung_tai_xe.sql |
| dac_trung_tai_xe.chuyen_cuoi_luc | chuyen_di.ket_thuc_luc | DIRECT | AGGREGATION | 04_dac_trung_tai_xe.sql |

`so_chuyen` dùng `COUNT(*)` trên tập dòng sau `LEFT JOIN`, theo nhóm ngày và kênh. `so_chuyen_dat` dùng `COUNT(*)` trên tập dòng có `tai_xe_id` theo từng tài xế. Một chuyến có nhiều dòng thanh toán khớp sẽ làm tăng `so_chuyen` ở bước 3.

## Phân tích tác động

> Chọn một thay đổi có thật ở nguồn (ví dụ hệ thống thanh toán bắt đầu ghi một phần `so_tien` theo nghìn đồng,
> hoặc ứng dụng thêm giá trị mới cho `trang_thai`). Lần theo bảng lineage ở trên tới các cột cuối cùng.

**Thay đổi:** Hệ thống tích hợp đối tác `HK02` gửi 15 giao dịch thanh toán theo đơn vị `thanh_toan.don_vi = 'nghin_VND'` với `thanh_toan.so_tien` chia cho 1.000 (ví dụ `160` thay vì `160000`), đồng thời 4 chuyến trong số đó cũng bị ghi `chuyen_di.gia_cuoc_vnd` theo nghìn đồng (`105`, `26`, `90`, `107`).
**Cột hạ nguồn bị ảnh hưởng:** `thanh_toan.so_tien` đi nguyên qua `stg_thanh_toan.so_tien` (vì `02_stg_thanh_toan.sql` chỉ lọc `WHERE trang_thai = 'thanh_cong'`, bỏ qua `don_vi`) rồi cộng thẳng bằng `SUM(t.so_tien)` vào cột cuối `doanh_thu_theo_kenh.doanh_thu_vnd` (làm kênh `doi_tac` tuần 48 chỉ còn `6.436.512` đồng thay vì `7.947.000` đồng — bốc hơi `1.510.488` đồng, kéo theo sai lệch tỷ lệ phân bổ ngân sách quảng cáo tuần sau); song song đó `chuyen_di.gia_cuoc_vnd` đi thẳng vào `dac_trung_tai_xe.gia_tb_vnd` ở bước 4 làm tụt giá cước trung bình của các tài xế chạy cuốc `HK02` (như `TX0017` tụt xuống `48.837` đồng, `TX0046` xuống `62.021` đồng).
**Báo cho:** Giám đốc tài chính (Owner `thanh_toan`), Giám đốc vận hành (Owner `chuyen_di`), Giám đốc marketing (người dùng dashboard doanh thu theo kênh để chia ngân sách), Nhóm Khoa học dữ liệu (vận hành mô hình chấm điểm tài xế) và các Chuyên viên dữ liệu Tài chính/Vận hành.
**Chặn, cảnh báo hay cách ly:** Chặn (`chan`) đối với bước tổng hợp doanh thu (`02_stg_thanh_toan.sql` → `03_doanh_thu_theo_kenh.sql`) theo quy tắc `DQ-R13`, và cách ly (`cach_ly`) dòng cước nhỏ bất thường trước bước 4 theo `DQ-R02`.
**Vì sao:** Đây là lỗi hệ thống làm sai lệch trực tiếp tiền bạc (hụt gần 19% doanh thu thực của kênh đối tác trong các lô `HK02`) nhưng pipeline SQL vẫn chạy xanh không báo lỗi kiểu dữ liệu; nếu chỉ cảnh báo mà cho số liệu lên dashboard lúc 06:00 sáng thứ Hai, Giám đốc marketing sẽ phân bổ sai ngân sách quảng cáo tuần mới và mô hình tài xế sẽ trừ nhầm điểm ưu tiên của tài xế.

## Chất lượng cho mô hình

> Bước 4 do nhóm Khoa học dữ liệu chạy mỗi thứ Hai để chấm điểm tài xế (xếp chuyến ưu tiên, thưởng tuần).

**Đặc trưng nào bị lỗi tuần 48 làm sai, và sai theo hướng nào:** (1) Hai dòng cước âm và bốn dòng cước theo nghìn đồng kéo thấp `gia_tb_vnd`. Sáu cước `NULL` và ba nhãn `'hoan thanh'` làm `AVG` bỏ qua các chuyến tương ứng. Muốn biết việc bỏ qua làm trung bình tăng hay giảm, cần có giá cước đúng của các chuyến đó. (2) Dòng hoàn thành bị nhân bản làm tăng mẫu số của `ty_le_huy`, kéo tỷ lệ xuống nếu tài xế có chuyến huỷ. Cả `'hoan thanh'` và `'hoan_thanh'` đều cho `0.0` trong công thức này. (3) `so_chuyen_dat` bị hụt ở bốn chuyến thiếu `tai_xe_id`, bị chia sang hai mã ở các cặp `TX0023`/`TX0023-B` và `TX0041`/`TX0041-B`, và tăng thừa ở ba chuyến nhân bản. (4) `chuyen_cuoi_luc` nhảy sang `2026-12-29` đối với `TX0002` và `TX0035`.
**Lệch giữa lúc huấn luyện và lúc chạy:** Lệch huấn luyện – lúc chạy (*train-serve skew*) xảy ra khi đặc trưng dùng lúc huấn luyện mô hình được tính trên dữ liệu lịch sử đã qua làm sạch/chuẩn hóa (ví dụ chuẩn hóa `'hoan thanh'` thành `'hoan_thanh'`, gộp mã `-B` về mã gốc theo Golden Record, lọc dòng lặp và quy đổi `gia_cuoc_vnd` về VND ở tầng kho/staging), trong khi lúc chạy chấm điểm thực tế lúc 07:00 sáng thứ Hai, `04_dac_trung_tai_xe.sql` lại **đọc thẳng bảng thô `chuyen_di`** chưa chuẩn hóa; hệ quả là cùng một hành vi tài xế nhưng phân phối `gia_tb_vnd`, `ty_le_huy` và `so_chuyen_dat` lúc suy luận khác hẳn lúc học, làm mô hình xếp hạng và chia thưởng sai.
**Quy tắc nào của nhóm nên chạy trước bước 4:** Cần chạy cổng kiểm tra gồm `DQ-R01` (cước không âm), `DQ-R02` (cước đúng đơn vị VND `>= 5000`), `DQ-R03` (đủ `gia_cuoc_vnd`), `DQ-R04` (`trang_thai` chuẩn `{'hoan_thanh', 'huy'}`), `DQ-R06` (đủ `tai_xe_id`), `DQ-R07` (không có mã trùng hậu tố `-B`), `DQ-R09` (không trùng `chuyen_id`), `DQ-R10` và `DQ-R11` (`ket_thuc_luc` hợp lệ `<= :ngay_trich`).
