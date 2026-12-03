# Hợp đồng chất lượng dữ liệu · nguồn chuyến đi và thanh toán · Cá nhân (kế thừa FTS4)

> Mốc: trước buổi Ngày 5. Hợp đồng là cam kết giữa bên sinh dữ liệu (ứng dụng, hệ thống thanh toán) và bên dùng
> (Data Engineering, báo cáo doanh thu, mô hình tài xế). Mỗi cột ghi kiểu, đơn vị hoặc định dạng, miền giá trị hợp lệ,
> mã quy tắc trong `quy-tac-cde.md` kiểm cột đó, và chiều theo chuẩn ODCS (Open Data Contract Standard):
> `accuracy`, `completeness`, `conformity`, `consistency`, `coverage`, `timeliness`, `uniqueness` (có thể ghi nhiều, cách nhau dấu phẩy).

**Bên cung cấp:** Đội phát triển Ứng dụng đặt xe CaseCo & Cổng tích hợp đối tác (bảng `chuyen_di`); Đội Hệ thống thanh toán (bảng `thanh_toan`)
**Bên sử dụng:** Khối Tài chính (báo cáo doanh thu và đối soát), Khối Vận hành, Khối Marketing (phân bổ ngân sách kênh), Nhóm Khoa học dữ liệu (mô hình chấm điểm tài xế) và Data Engineering (vận hành pipeline)
**Owner hợp đồng (chức danh):** Giám đốc Dữ liệu (CDO) (cùng Giám đốc vận hành ký cho nguồn `chuyen_di` và Giám đốc tài chính ký cho nguồn `thanh_toan`, kế thừa hợp đồng v1.0 Ngày 3)

| Cột | Kiểu | Đơn vị hoặc định dạng | Miền giá trị hợp lệ | Quy tắc (mã) | Chiều ODCS |
|---|---|---|---|---|---|
| chuyen_di.gia_cuoc_vnd | INTEGER | Đồng Việt Nam (VND), số nguyên | Bắt buộc khác `NULL` khi chuyến hoàn thành; `>= 5000` VND đối với chuyến hoàn thành thường, hoặc `= 0` chỉ khi có `ma_khuyen_mai` hợp lệ (như `FREE100`); `NULL` khi chuyến hủy | DQ-R01, DQ-R02, DQ-R03 | conformity, accuracy, completeness |
| chuyen_di.trang_thai | TEXT | Chuỗi mã danh mục ASCII chữ thường có gạch dưới | Bắt buộc là `'hoan_thanh'` hoặc `'huy'`. Chuyến hoàn thành có cước dương phải có thanh toán thành công, kể cả khi áp dụng khuyến mãi. Thanh toán thành công chỉ được gắn với chuyến hoàn thành. | DQ-R04, DQ-R05 | conformity, consistency |
| chuyen_di.tai_xe_id | TEXT | Chuỗi định dạng `TX` + 4 chữ số (`^TX[0-9]{4}$`) | Bắt buộc khác `NULL` với mọi chuyến hoàn thành; đúng mã Golden Record 1 tài khoản/tài xế, không chứa hậu tố đăng ký trùng như `-B` | DQ-R06, DQ-R07 | completeness, uniqueness, conformity |
| chuyen_di.kenh | TEXT | Chuỗi mã danh mục kênh đặt xe | Khác `NULL`; chỉ nhận `'ung_dung'`, `'doi_tac'` hoặc `'doanh_nghiep'`; khi `kenh = 'doi_tac'` bắt buộc có `doi_tac_id` khác rỗng | DQ-R08 | conformity, completeness |
| thanh_toan.so_tien | INTEGER | Đồng Việt Nam (VND), số nguyên dương | Với giao dịch thành công bằng VND, phải có `so_tien > 0` và mã chuyến tồn tại. Khi chuyến có giá cước, số tiền lệch tối đa `1000` VND so với `chuyen_di.gia_cuoc_vnd`. | DQ-R14 | consistency, accuracy |
| thanh_toan.don_vi | TEXT | Mã đơn vị tiền tệ chuẩn ISO/nội bộ | Khác `NULL`; bắt buộc đúng giá trị `'VND'` (không chấp nhận `'nghin_VND'` hoặc đơn vị chưa quy đổi) | DQ-R13 | conformity |

## Thay đổi và vi phạm

**Số ngày báo trước khi đổi kiểu hoặc đơn vị:** 14
**Khi bên cung cấp vi phạm hợp đồng, ai quyết định chặn pipeline:** Giám đốc tài chính (đối với vi phạm trên `thanh_toan.don_vi`, `thanh_toan.so_tien` làm sai lệch doanh thu) và Giám đốc vận hành (đối với vi phạm trên `chuyen_di.trang_thai`, `chuyen_di.chuyen_id`); Data Engineering cấu hình cơ chế tự động chặn ở cổng staging theo ngưỡng đã được hai Owner ký duyệt trong `sla.csv` và chỉ mở lại khi có xác nhận của Owner.
**dbt contract có bắt được đổi đơn vị không:** Không — `dbt model contract` chỉ kiểm tra tên cột, kiểu dữ liệu vật lý (ví dụ `INTEGER`, `TEXT`) và ràng buộc cấp schema như `not_null` tại thời điểm build; khi đối tác `HK02` đổi `so_tien` từ `160000` (VND) sang `160` (nghìn VND), giá trị `160` vẫn là số nguyên `INTEGER` hoàn toàn hợp lệ nên `dbt contract` vẫn báo xanh. Chỉ các điều khoản ngữ nghĩa trong hợp đồng chất lượng ở trên gồm kiểm tra danh mục `don_vi = 'VND'` (`DQ-R13`), kiểm tra miền giá trị tối thiểu `gia_cuoc_vnd >= 5000` (`DQ-R02`) và đối chiếu chéo `so_tien` với `gia_cuoc_vnd` (`DQ-R14`) mới phát hiện và chặn được lỗi đổi đơn vị này.
