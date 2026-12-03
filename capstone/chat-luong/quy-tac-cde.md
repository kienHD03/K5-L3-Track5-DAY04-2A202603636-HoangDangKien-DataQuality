# Quy tắc chất lượng cho CDE · Cá nhân (kế thừa FTS4)

> **Cuối buổi (phần capstone 2:25–2:45):** dùng skill `caseco-dq-rule` nháp ít nhất hai quy tắc cho mỗi CDE
> `chuyen_di.gia_cuoc_vnd`, `chuyen_di.trang_thai`, `chuyen_di.tai_xe_id`. Nhóm quyết ngưỡng và owner.
> Dòng **Nguồn:** ghi `Nhóm` nếu nhóm tự viết. Nếu dùng AI, ghi tên công cụ thực tế và phần nhóm chỉnh, ví dụ `Codex, nhóm sửa cách đo`. Đây là thói quen minh bạch về đóng góp của AI, dùng lại ở Ngày 13.
>
> **Trước buổi Ngày 5:** thêm thẻ tới ít nhất 12 quy tắc (DQ-R07 trở đi), phủ đủ sáu chiều, có `chuyen_di.kenh`
> và `thanh_toan.so_tien`/`thanh_toan.don_vi`, ít nhất một quy tắc đối chiếu hai bảng. Mỗi thẻ có
> **Hành động khi trượt:** `chặn`, `cảnh báo` hoặc `cách ly`, và một câu SQL cùng mã trong `dq_rules.sql`.
>
> Owner phải trùng `capstone/skills/caseco-dq-rule/references/owners.md`. Ngưỡng là con số.
> "Khi trượt" ghi "Mở sự cố mức 1/2/3, báo <ai>". Cách viết theo `capstone/skills/caseco-dq-rule/assets/the-quy-tac.md`.

### DQ-R01 · Giá cước không âm và để trống khi hủy

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · mọi dòng chuyến đi có ghi nhận giá cước (`gia_cuoc_vnd IS NOT NULL`) |
| Ngưỡng | 0 dòng vi phạm (cước âm hoặc chuyến hủy có ghi giá cước) mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R01 · chạy lúc 05:50 hằng ngày trước bước 01 và 04 |
| Owner | Giám đốc vận hành |
| Khi trượt | Mở sự cố mức 1, báo Chuyên viên dữ liệu Vận hành, Giám đốc tài chính và Nhóm Khoa học dữ liệu |
| Phục vụ quyết định | Chấm điểm đặc trưng `gia_tb_vnd` tài xế để xếp chuyến ưu tiên/thưởng tuần và đối soát cước chuyến đi |

**Nguồn:** Antigravity (nháp bằng skill caseco-dq-rule, cá nhân duyệt ngưỡng 0 dòng và hành động cách ly) · **Hành động khi trượt:** cách ly

### DQ-R02 · Giá cước chuyến hoàn thành đúng thang đơn vị VND

| Trường | Giá trị |
|---|---|
| Chiều | Chính xác |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · chuyến hoàn thành có giá cước, loại trừ chuyến khuyến mãi hợp lệ có `ma_khuyen_mai` (như `FREE100`) |
| Ngưỡng | 0 dòng vi phạm (`0 < gia_cuoc_vnd < 5000` hoặc `gia_cuoc_vnd = 0` không có mã khuyến mãi) mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R02 · chạy lúc 05:50 hằng ngày trước bước 01 và 04 |
| Owner | Giám đốc vận hành |
| Khi trượt | Mở sự cố mức 1, báo Chuyên viên dữ liệu Vận hành, Chuyên viên dữ liệu Tài chính và đầu mối tích hợp đối tác |
| Phục vụ quyết định | Đảm bảo cước chuyến đi từ kênh đối tác không bị ghi nhầm theo đơn vị nghìn đồng làm sai lệch `gia_tb_vnd` tài xế |

**Nguồn:** Antigravity (nháp bằng skill caseco-dq-rule, cá nhân bổ sung điều kiện loại trừ bẫy `FREE100`) · **Hành động khi trượt:** cách ly

### DQ-R03 · Chuyến hoàn thành có đầy đủ giá cước

| Trường | Giá trị |
|---|---|
| Chiều | Đầy đủ |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · mọi chuyến đã hoàn thành (`trang_thai` là `'hoan_thanh'` hoặc `'hoan thanh'`) |
| Ngưỡng | 0 dòng thiếu giá cước (`gia_cuoc_vnd IS NULL`) mỗi ngày (tương ứng đạt 100% trên bản sạch, cảnh báo khẩn nếu vượt 0,5% theo hợp đồng Ngày 3) |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R03 · chạy lúc 05:50 hằng ngày trước bước 01 |
| Owner | Giám đốc vận hành |
| Khi trượt | Mở sự cố mức 1, báo Chuyên viên dữ liệu Vận hành và Giám đốc tài chính |
| Phục vụ quyết định | Đối soát doanh thu chuyến hoàn thành và tính trung bình cước tài xế hàng tuần |

**Nguồn:** Antigravity (nháp bằng skill caseco-dq-rule, cá nhân mở rộng phạm vi bắt cả nhãn `'hoan thanh'` thiếu gạch dưới) · **Hành động khi trượt:** cách ly

### DQ-R04 · Trạng thái chuyến đi thuộc danh mục chuẩn

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.trang_thai` · toàn bộ bản ghi trong bảng `chuyen_di` |
| Ngưỡng | 0 dòng ngoài danh mục `{'hoan_thanh', 'huy'}` hoặc rỗng mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R04 · chạy lúc 05:50 hằng ngày trước `01_stg_chuyen_di.sql` |
| Owner | Giám đốc vận hành |
| Khi trượt | Mở sự cố mức 1, báo Chuyên viên dữ liệu Vận hành, Giám đốc tài chính và Nhóm Khoa học dữ liệu |
| Phục vụ quyết định | Tránh rơi dòng âm thầm ở bộ lọc `WHERE trang_thai = 'hoan_thanh'` làm hụt doanh thu báo cáo và tránh lệch train-serve ở mô hình tài xế |

**Nguồn:** Nhóm (cá nhân tự viết từ phát hiện lỗi `'hoan thanh'` làm mất chuyến ở bước 01) · **Hành động khi trượt:** chặn

### DQ-R05 · Nhất quán giữa trạng thái chuyến đi và giao dịch thanh toán

| Trường | Giá trị |
|---|---|
| Chiều | Nhất quán |
| CDE và phạm vi | `chuyen_di.trang_thai` · đối chiếu `chuyen_di` với `thanh_toan`. Chiều kiểm tra thiếu thanh toán áp dụng cho chuyến hoàn thành có `gia_cuoc_vnd > 0`, kể cả chuyến có mã khuyến mãi. DQ-R02 và DQ-R03 kiểm riêng cước 0 và cước thiếu. |
| Ngưỡng | 0 dòng chuyến hoàn thành có cước dương thiếu thanh toán thành công, hoặc chuyến có thanh toán thành công nhưng trạng thái khác `'hoan_thanh'` hay rỗng, mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R05 · chạy lúc 05:55 hằng ngày trước `03_doanh_thu_theo_kenh.sql` |
| Owner | Giám đốc vận hành |
| Khi trượt | Mở sự cố mức 1, báo Giám đốc tài chính, Chuyên viên dữ liệu Vận hành và Chuyên viên dữ liệu Tài chính |
| Phục vụ quyết định | Đối soát số chuyến hoàn thành và doanh thu thực thu theo kênh cho Giám đốc tài chính và Giám đốc marketing |

**Nguồn:** Antigravity (nháp truy vấn `EXISTS`), Codex (sửa điều kiện để kiểm cả chuyến có cước dương kèm khuyến mãi) · **Hành động khi trượt:** chặn

### DQ-R06 · Chuyến hoàn thành có đầy đủ mã tài xế

| Trường | Giá trị |
|---|---|
| Chiều | Đầy đủ |
| CDE và phạm vi | `chuyen_di.tai_xe_id` · mọi chuyến hoàn thành (`trang_thai` chuẩn hóa là `'hoan_thanh'`) |
| Ngưỡng | 0 dòng thiếu `tai_xe_id` trên các chuyến hoàn thành mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R06 · chạy lúc 06:45 mỗi ngày trước bước 04 |
| Owner | Giám đốc vận hành |
| Khi trượt | Mở sự cố mức 2, báo Chuyên viên dữ liệu Vận hành và Nhóm Khoa học dữ liệu |
| Phục vụ quyết định | Chấm điểm đặc trưng `so_chuyen_dat`, `ty_le_huy`, `gia_tb_vnd` để chia thưởng tuần và xếp chuyến ưu tiên cho tài xế |

**Nguồn:** Antigravity (nháp bằng skill caseco-dq-rule, cá nhân giới hạn phạm vi ở chuyến hoàn thành vì chuyến hủy sớm có thể chưa có tài xế) · **Hành động khi trượt:** cách ly

### DQ-R07 · Mã tài xế không mang hậu tố tài khoản đăng ký trùng

| Trường | Giá trị |
|---|---|
| Chiều | Duy nhất |
| CDE và phạm vi | `chuyen_di.tai_xe_id` · mọi dòng chuyến đi có `tai_xe_id` khác rỗng |
| Ngưỡng | 0 dòng sai mẫu chuẩn `TX` + 4 chữ số (như hậu tố `-B` do đăng ký trùng tài khoản) mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R07 · chạy lúc 06:45 hằng ngày trước `04_dac_trung_tai_xe.sql` |
| Owner | Giám đốc vận hành |
| Khi trượt | Mở sự cố mức 2, báo Chuyên viên dữ liệu Vận hành và Nhóm Khoa học dữ liệu để ánh xạ về Golden Record |
| Phục vụ quyết định | Ngăn tách đôi lịch sử chuyến đi của cùng một tài xế trên bảng đặc trưng mô hình chấm điểm tài xế |

**Nguồn:** Nhóm (cá nhân tự viết kế thừa quy tắc Golden Record tài xế ở Ngày 3) · **Hành động khi trượt:** cảnh báo

### DQ-R08 · Kênh đặt xe thuộc danh mục chuẩn và có mã đối tác khi qua đối tác

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.kenh` · toàn bộ bản ghi trong bảng `chuyen_di` (kèm kiểm `doi_tac_id` khi `kenh = 'doi_tac'`) |
| Ngưỡng | 0 dòng có `kenh` ngoài `{'ung_dung', 'doi_tac', 'doanh_nghiep'}` hoặc `kenh = 'doi_tac'` nhưng trống `doi_tac_id` mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R08 · chạy lúc 05:50 hằng ngày trước `03_doanh_thu_theo_kenh.sql` |
| Owner | Giám đốc vận hành |
| Khi trượt | Mở sự cố mức 2, báo Chuyên viên dữ liệu Vận hành và Giám đốc marketing |
| Phục vụ quyết định | Phân bổ ngân sách quảng cáo hàng tuần theo tỷ trọng doanh thu 3 kênh chính xác, không sinh dòng kênh rác (`Doi tac`, `app`) |

**Nguồn:** Antigravity (nháp SQL, cá nhân gộp thêm điều kiện bắt buộc `doi_tac_id` cho kênh `doi_tac`) · **Hành động khi trượt:** cách ly

### DQ-R09 · Mã chuyến đi duy nhất không bị nhân bản bản ghi

| Trường | Giá trị |
|---|---|
| Chiều | Duy nhất |
| CDE và phạm vi | `chuyen_di.chuyen_id` · toàn bộ bảng `chuyen_di` |
| Ngưỡng | 0 dòng thừa do trùng mã `chuyen_id` mỗi lần nạp |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R09 · chạy lúc 05:50 hằng ngày trước bước 01 |
| Owner | Giám đốc vận hành |
| Khi trượt | Mở sự cố mức 1, báo Chuyên viên dữ liệu Vận hành, Giám đốc tài chính và Giám đốc marketing |
| Phục vụ quyết định | Tránh nhân đôi cả `so_chuyen` lẫn `doanh_thu_vnd` khi `LEFT JOIN` bảng thanh toán ở bước 03 |

**Nguồn:** Nhóm (cá nhân tự viết theo cam kết khóa chính trong `hop-dong-chuyen-di.md` Ngày 3) · **Hành động khi trượt:** chặn

### DQ-R10 · Thứ tự thời gian kết thúc không sớm hơn thời gian đặt xe

| Trường | Giá trị |
|---|---|
| Chiều | Nhất quán |
| CDE và phạm vi | `chuyen_di.ket_thuc_luc` · mọi chuyến đi có cả `dat_luc` và `ket_thuc_luc` |
| Ngưỡng | 0 dòng có `ket_thuc_luc < dat_luc` mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R10 · chạy lúc 05:50 hằng ngày |
| Owner | Giám đốc vận hành |
| Khi trượt | Mở sự cố mức 2, báo Chuyên viên dữ liệu Vận hành và Nhóm Khoa học dữ liệu |
| Phục vụ quyết định | Tính thời lượng chuyến đi, xác định ngày kết thúc báo cáo doanh thu và `chuyen_cuoi_luc` của tài xế |

**Nguồn:** Antigravity (nháp truy vấn `julianday`, cá nhân rà soát điều kiện `IS NOT NULL`) · **Hành động khi trượt:** cách ly

### DQ-R11 · Thời điểm kết thúc chuyến không vượt quá thời điểm trích dữ liệu

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.ket_thuc_luc` · mọi dòng chuyến đi có `ket_thuc_luc` khác rỗng, so với `:ngay_trich` |
| Ngưỡng | 0 dòng có `ket_thuc_luc > :ngay_trich` mỗi lần trích |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R11 · chạy lúc 06:00 mỗi lần trích dữ liệu |
| Owner | Giám đốc vận hành |
| Khi trượt | Mở sự cố mức 2, báo Chuyên viên dữ liệu Vận hành và Chuyên viên dữ liệu Tài chính |
| Phục vụ quyết định | Ngăn đẩy nhầm doanh thu sang ngày/tháng tương lai trên bảng `doanh_thu_theo_kenh` và sai mốc `chuyen_cuoi_luc` |

**Nguồn:** Antigravity (nháp truy vấn tham số `:ngay_trich`, cá nhân kiểm chứng trên tuần 48) · **Hành động khi trượt:** cách ly

### DQ-R12 · Dữ liệu chuyến đi ghi nhận vào kho đúng hạn 2 giờ

| Trường | Giá trị |
|---|---|
| Chiều | Kịp thời |
| CDE và phạm vi | `chuyen_di.ghi_nhan_luc` · mọi chuyến đi có mốc sự kiện hợp lệ (`<= :ngay_trich`) |
| Ngưỡng | 0 dòng vào kho trễ quá 2 giờ sau `COALESCE(ket_thuc_luc, dat_luc)` mỗi ngày (cảnh báo khi có lô trễ hàng loạt) |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R12 · chạy lúc 06:00 hằng ngày, so `ghi_nhan_luc` với hạn ghi nhận bằng `datetime(mốc sự kiện, '+2 hours')`. Đúng hạn 2 giờ được tính là đạt. |
| Owner | Giám đốc vận hành |
| Khi trượt | Mở sự cố mức 3, báo Chuyên viên dữ liệu Vận hành và Data Engineering kiểm tra hàng đợi đồng bộ |
| Phục vụ quyết định | Đảm bảo báo cáo doanh thu 06:00 sáng hôm sau phản ánh đầy đủ số chuyến phát sinh của ngày hôm trước |

**Nguồn:** Antigravity (nháp kiểm độ trễ, cá nhân thêm điều kiện lọc mốc tương lai), Codex (sửa cách so hạn để tránh sai số ở mốc 2 giờ) · **Hành động khi trượt:** cảnh báo

### DQ-R13 · Đơn vị tiền tệ thanh toán bắt buộc là VND

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `thanh_toan.don_vi` · toàn bộ giao dịch trong bảng `thanh_toan` |
| Ngưỡng | 0 dòng có `don_vi` khác `'VND'` hoặc rỗng mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R13 · chạy lúc 05:50 hằng ngày trước `02_stg_thanh_toan.sql` |
| Owner | Giám đốc tài chính |
| Khi trượt | Mở sự cố mức 1, báo Giám đốc tài chính, Giám đốc marketing và đầu mối cổng thanh toán đối tác |
| Phục vụ quyết định | Ngăn cộng gộp trực tiếp `so_tien` ghi theo `nghin_VND` vào tổng `VND` làm bốc hơi 99,9% doanh thu của các giao dịch đối tác |

**Nguồn:** Nhóm (cá nhân tự viết từ sự cố `nghin_VND` của đối tác `HK02` phát hiện xuyên suốt Ngày 3 và Ngày 4) · **Hành động khi trượt:** chặn

### DQ-R14 · Số tiền thanh toán VND khớp với giá cước chuyến đi

| Trường | Giá trị |
|---|---|
| Chiều | Nhất quán |
| CDE và phạm vi | `thanh_toan.so_tien` · đối chiếu giao dịch `thanh_cong` có `don_vi = 'VND'` với `chuyen_di.gia_cuoc_vnd` theo `chuyen_id` |
| Ngưỡng | 0 dòng thiếu số tiền, có `so_tien <= 0`, mồ côi hoặc lệch quá 1.000 VND khi có `gia_cuoc_vnd` để đối chiếu, mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R14 · chạy lúc 05:55 hằng ngày trước `03_doanh_thu_theo_kenh.sql` |
| Owner | Giám đốc tài chính |
| Khi trượt | Mở sự cố mức 1, báo Giám đốc tài chính, Chuyên viên dữ liệu Tài chính và Chuyên viên dữ liệu Vận hành |
| Phục vụ quyết định | Đối soát tài chính giữa số tiền thực thu từ cổng thanh toán và giá cước ghi nhận trên ứng dụng đặt xe |

**Nguồn:** Antigravity (nháp `LEFT JOIN`, cá nhân dùng `GROUP BY chuyen_id` để tránh đếm trùng), Codex (bổ sung kiểm số tiền rỗng hoặc không dương) · **Hành động khi trượt:** chặn

### DQ-R15 · Thời điểm thanh toán không vượt quá thời điểm trích dữ liệu

| Trường | Giá trị |
|---|---|
| Chiều | Kịp thời |
| CDE và phạm vi | `thanh_toan.thoi_diem` · toàn bộ bản ghi trong bảng `thanh_toan`, so với `:ngay_trich` |
| Ngưỡng | 0 dòng có `thoi_diem > :ngay_trich` hoặc rỗng mỗi lần trích |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R15 · chạy lúc 06:00 mỗi lần trích dữ liệu |
| Owner | Giám đốc tài chính |
| Khi trượt | Mở sự cố mức 3, báo Chuyên viên dữ liệu Tài chính kiểm tra đồng bộ múi giờ/đồng hồ cổng thanh toán |
| Phục vụ quyết định | Đảm bảo kỳ hạch toán thanh toán và đối soát hoàn tiền 7 ngày không bị lệch sang kỳ tương lai |

**Nguồn:** Antigravity (nháp từ mẫu kiểm `:ngay_trich`, cá nhân bổ sung kiểm `thoi_diem IS NULL`) · **Hành động khi trượt:** cảnh báo
