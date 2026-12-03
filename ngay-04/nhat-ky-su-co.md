# Nhật ký sự cố chất lượng dữ liệu · Cá nhân (kế thừa FTS4)

> Mỗi sự cố một mục, đánh mã DQ-1, DQ-2… theo thứ tự. Lab 4 cần ít nhất một mục cho lỗi nặng nhất của tuần 48.
> Skill 3 nháp, nhóm duyệt. Mỗi lần "vì sao" dẫn một dữ kiện trong danh sách, ví dụ "(D2)". Thiếu dữ kiện thì dừng và ghi **Cần hỏi thêm:**, không bịa.
> Nhánh xương cá chọn một trong: con người, quy trình, hệ thống, dữ liệu đầu vào, đo lường, môi trường.
> Owner là chức danh nghiệp vụ trong `references/owners.md`, không phải Data Engineering hay IT.

### DQ-1 · Sai lệch đơn vị tiền tệ (`nghin_VND`) từ đối tác HK02 làm hụt doanh thu kênh `doi_tac` và tụt đặc trưng tài xế tuần 48

| Trường | Giá trị |
|---|---|
| Quy tắc trượt | Chưa có quy tắc chạy tự động trước tuần 48 (dự kiến bổ sung `DQ-R13` cho `thanh_toan.don_vi` và `DQ-R02` cho `chuyen_di.gia_cuoc_vnd`) |
| Phát hiện lúc, bởi | 06:00 ngày 30/11/2026 (dữ liệu tuần 48: 23–29/11/2026) · chạy `scripts/profile.py` qua skill `caseco-dq-profile` (Chặng 2 Lab 4) và đối chiếu `scripts/chay_pipeline.py` |
| Mức độ | 1 · Làm sai lệch trực tiếp báo cáo doanh thu điều hành (kênh `doi_tac` bị hụt 1.510.488 đồng) và làm tụt chỉ số `gia_tb_vnd` của tài xế, cần chặn và khoanh vùng ngay trước khi công bố số liệu |
| Owner | Giám đốc tài chính |
| SLA | 2 giờ |
| Ảnh hưởng | Bảng `doanh_thu_theo_kenh` (doanh thu kênh `doi_tac` còn 6.436.512 đ thay vì 7.947.000 đ, hụt 1.510.488 đ, kéo lệch phân bổ ngân sách Marketing tuần sau) và bảng `dac_trung_tai_xe` (tụt `gia_tb_vnd` của tài xế chạy cuốc `HK02`, như `TX0017` còn 48.837 đ, `TX0046` còn 62.021 đ) |
| Trạng thái | đang xử lý |

**Dữ kiện:** (D1) Kết quả chạy `profile.py` trên dữ liệu tuần 48 phát hiện 15/322 giao dịch trong `thanh_toan_tuan48.csv` ghi `don_vi = 'nghin_VND'` kèm `so_tien` bị chia 1.000 (tổng 1.512 thay vì 1.512.000 VND), đồng thời 4 chuyến trong `chuyen_di_tuan48.csv` (`CX48150`, `CX48192`, `CX48230`, `CX48306`) có `gia_cuoc_vnd` nhỏ bất thường từ 26 đến 107; (D2) Toàn bộ 15 giao dịch `nghin_VND` và cả 4 chuyến `gia_cuoc_vnd < 5000` đều phát sinh từ duy nhất đối tác `HK02` trên kênh `doi_tac`; (D3) Câu lệnh `du-lieu/sql/02_stg_thanh_toan.sql` chỉ lọc `WHERE trang_thai = 'thanh_cong'` mà không kiểm tra `don_vi = 'VND'` hay quy đổi đơn vị, nên `03_doanh_thu_theo_kenh.sql` cộng thẳng `SUM(t.so_tien)` làm kênh `doi_tac` hụt 1.510.488 đồng và `04_dac_trung_tai_xe.sql` tính tụt `gia_tb_vnd` tài xế; (D4) Trước tuần 48 chưa có hợp đồng chất lượng bắt buộc `don_vi = 'VND'` kèm quy tắc SQL tự động chặn ở cổng staging và cơ chế báo trước 14 ngày khi đối tác đổi payload API, trong khi `so_tien` vẫn là kiểu `INTEGER` nên pipeline chạy xanh không báo lỗi kỹ thuật.

**5 lần vì sao**

1. Vì sao doanh thu kênh `doi_tac` tuần 48 bị hụt 1.510.488 đồng và `gia_tb_vnd` của các tài xế chạy cuốc `HK02` bị tính tụt? Vì `03_doanh_thu_theo_kenh.sql` cộng thẳng `SUM(t.so_tien)` trên 15 giao dịch ghi `don_vi = 'nghin_VND'` (tổng 1.512 thay vì 1.512.000 VND) và `04_dac_trung_tai_xe.sql` tính trung bình trực tiếp trên 4 chuyến `gia_cuoc_vnd` từ 26–107 (D1, D3).
2. Vì sao 15 giao dịch `nghin_VND` đi qua bước staging vào bảng tổng hợp mà pipeline vẫn chạy xanh không báo lỗi? Vì `02_stg_thanh_toan.sql` chỉ lọc `WHERE trang_thai = 'thanh_cong'` không kiểm tra `don_vi = 'VND'`, đồng thời `so_tien` đã chia 1.000 vẫn hợp lệ về kiểu dữ liệu `INTEGER` (D3, D4).
3. Vì sao cổng staging trước `02_stg_thanh_toan.sql` không có quy tắc kiểm tra và chặn `don_vi != 'VND'`? Vì trước tuần 48 CaseCo chưa ban hành hợp đồng chất lượng dữ liệu kèm quy tắc SQL tự động chặn đơn vị sai ở cổng tiếp nhận (D4).
4. Vì sao payload đơn vị `nghin_VND` từ đối tác `HK02` xuất hiện đột ngột trong tuần 48 mà không được ngăn chặn từ trước khi nạp? Vì toàn bộ bản ghi lỗi phát sinh từ duy nhất đối tác `HK02` (D2) nhưng CaseCo chưa có điều khoản ràng buộc đối tác thông báo trước 14 ngày trước khi thay đổi đơn vị payload API (D4).
5. Vì sao đối tác `HK02` đổi cấu hình payload API sang `nghin_VND` từ đầu tuần 48 và có áp dụng đồng thời cho 4 chuyến trong bảng `chuyen_di` không? Dừng chuỗi suy luận tại bước 4 do thiếu dữ kiện xác minh từ phía `HK02`, không suy đoán nguyên nhân bên ngoài và chuyển sang mục Cần hỏi thêm (D1, D2, D4).

**Nguyên nhân gốc:** Thiếu hợp đồng chất lượng dữ liệu bắt buộc `don_vi = 'VND'` (kèm điều khoản đối tác báo trước 14 ngày khi đổi payload API) và thiếu quy tắc SQL tự động chặn đơn vị sai ở cổng staging trước `02_stg_thanh_toan.sql` (D3, D4) · **Nhánh xương cá:** quy trình

**Sửa ở nguồn:** Ký phụ lục hợp đồng chất lượng (`capstone/chat-luong/hop-dong-chat-luong.md`) bắt buộc đối tác `HK02` gửi thống nhất `don_vi = 'VND'` và báo trước 14 ngày trước khi đổi schema/đơn vị, đồng thời yêu cầu `HK02` chuẩn hóa lại payload gốc và cấu hình cổng chặn/cách ly trước bước 02 · **Quy tắc mới:** Ban hành `DQ-R13` (`thanh_toan.don_vi != 'VND'`, ngưỡng 0 dòng, hành động `chặn`, SLA 2 giờ, Owner Giám đốc tài chính) và `DQ-R02` (`0 < chuyen_di.gia_cuoc_vnd < 5000`, ngưỡng 0 dòng, hành động `cách ly`, Owner Giám đốc vận hành) · **Cần hỏi thêm:** Hỏi đầu mối kỹ thuật đối tác `HK02` lý do và thời điểm chính xác đổi cấu hình API sang `nghin_VND`, vì sao 4 chuyến `CX48150`/`CX48192`/`CX48230`/`CX48306` cũng gửi theo nghìn đồng trong luồng chuyến đi và mốc thời gian hoàn tất khôi phục về `VND`; hỏi Data Engineering và Chuyên viên dữ liệu Tài chính xem bảng doanh thu tuần 48 đã xuất cho Marketing chưa để kịp thu hồi và chạy lại sau khi xử lý.
