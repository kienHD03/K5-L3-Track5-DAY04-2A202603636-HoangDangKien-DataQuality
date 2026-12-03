# Phiếu săn lỗi · 10 dòng · Chu trình 1 · Cá nhân (kế thừa FTS4)

> File: `du-lieu/chuyen_di_10_dong.csv`. Làm theo cặp trong 8 phút, rồi đổi phiếu với cặp bên cạnh để chấm chéo.
> Mỗi dòng ghi đúng một trong ba chữ: **Lỗi** (chắc chắn sai theo một quy tắc đã biết), **Nghi vấn** (bất thường, cần nghiệp vụ xác nhận), **Sạch**.
> Dòng Lỗi hoặc Nghi vấn ghi một trong sáu chiều: Chính xác, Đầy đủ, Nhất quán, Kịp thời, Duy nhất, Hợp lệ. Bằng chứng là cột và giá trị cụ thể, không viết "trông lạ".
> Cột "Phe thấy đau nhất" ghi Marketing, Tài chính hoặc Data Science: lỗi này làm hỏng quyết định của ai.

| Dòng | Chuyến | Lỗi hay nghi vấn | Chiều | Bằng chứng | Phe thấy đau nhất |
|---|---|---|---|---|---|
| 1 | CX1001 | Sạch | — | Đủ cột bắt buộc, `kenh = 'ung_dung'`, `trang_thai = 'hoan_thanh'`, `dat_luc` (08:02) < `ket_thuc_luc` (08:31) < `ghi_nhan_luc` (08:32), `gia_cuoc_vnd = 64000` hợp lệ | — |
| 2 | CX1002 | Lỗi | Đầy đủ | `trang_thai = 'hoan_thanh'` nhưng cột `gia_cuoc_vnd` bị bỏ trống (`NULL`) | Tài chính |
| 3 | CX1003 | Lỗi | Hợp lệ | `kenh = 'Doi tac'` (có khoảng trắng, viết hoa, không dấu gạch dưới) nằm ngoài miền giá trị chuẩn `{ung_dung, doi_tac, doanh_nghiep}` | Marketing |
| 4 | CX1004 | Lỗi | Nhất quán | `ket_thuc_luc = '2026-11-22 08:05'` xảy ra trước `dat_luc = '2026-11-22 08:20'` (âm 15 phút) | Data Science |
| 5 | CX1005 | Lỗi | Kịp thời | `ghi_nhan_luc = '2026-11-25 10:15'` vào kho trễ 73,2 giờ (> 3 ngày) so với `ket_thuc_luc = '2026-11-22 09:01'`, trễ kỳ chốt báo cáo ngày | Tài chính |
| 6 | CX1005 | Lỗi | Duy nhất | `chuyen_id = 'CX1005'` trùng lặp với dòng 5 (cùng `tai_xe_id = 'TX0044'`, cùng giờ đi và `gia_cuoc_vnd = 112000`, chỉ khác `ghi_nhan_luc`) | Tài chính |
| 7 | CX1007 | Nghi vấn | Chính xác | `gia_cuoc_vnd = 47` đồng cho chuyến hoàn thành dài 22 phút trên `kenh = 'doi_tac'`; nghi đối tác gửi theo đơn vị nghìn đồng (`47.000` VND), cần nghiệp vụ xác nhận | Tài chính |
| 8 | CX1008 | Lỗi | Duy nhất | `tai_xe_id = 'TX0023-B'` sai định dạng `TX` + 4 chữ số; hậu tố `-B` là tài xế `TX0023` đăng ký hai tài khoản làm tách đôi đặc trưng tài xế | Data Science |
| 9 | CX1009 | Lỗi | Hợp lệ | `ket_thuc_luc = '2026-12-22 09:05'` nằm ở tương lai (tháng 12/2026), lớn hơn thời điểm ghi nhận `ghi_nhan_luc = '2026-11-22 09:06'` đúng 1 tháng | Tài chính |
| 10 | CX1010 | Lỗi | Hợp lệ | `gia_cuoc_vnd = -45000` là số âm, vi phạm miền giá trị không âm (`>= 0`) của giá cước chuyến đi | Tài chính |

**Cặp chấm chéo là:** Làm cá nhân (được phép) — tự đối chiếu chéo 2 vòng độc lập (vòng 1 rà thủ công theo 6 câu hỏi chiều chất lượng, vòng 2 đối chiếu với `bo-thuc-hanh/bo-sung/scripts/profile.py`).
**Một dòng hai cặp ghi khác nhau, và nhóm chốt thế nào:** Dòng 7 (`CX1007`, `gia_cuoc_vnd = 47`): vòng rà tay ban đầu phân vân giữa **Lỗi · Hợp lệ** (dưới mức cước mở cửa tối thiểu 5.000đ) và **Nghi vấn · Chính xác** (sai lệch so với thực tế do ghi theo đơn vị nghìn đồng); chốt là **Nghi vấn · Chính xác** vì `47` vẫn là số nguyên dương hợp lệ về kiểu, cần nghiệp vụ và đối tác xác nhận quy ước đơn vị trước khi kết luận lỗi.
