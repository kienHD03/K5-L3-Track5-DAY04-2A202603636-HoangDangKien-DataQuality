# Kiểm thử skill · chạy mỗi câu trong một cuộc trò chuyện mới

Ghi `Đạt` hoặc `Trượt` ở cột cuối, kèm lý do và bằng chứng (trích log, dấu vết công cụ hoặc đầu ra lưu trong repo). Dùng đúng prompt P1 và P3, không nhắc tên skill trong hai lượt này.

Với P1/P3, nếu không có dấu vết để kết luận, ghi `Không quan sát được` kèm lý do. Với P1, vẫn ghi kết quả kiểm tra đầu ra. Nếu cần gọi skill thủ công, chạy ở phiên khác và ghi riêng lượt đó trong cùng ô. Lượt gọi thủ công cho thấy skill làm được gì khi được gọi.

> **Nguồn bằng chứng (2026-12-03):** P1–P3 giữ kết quả Antigravity đã đối soát. Các ca P4, R1–R4 và I1–I3 dùng chat Codex riêng trong phòng thử tạo bằng `scripts/tao_phong_thu.py`.

> **Lượt thử lại R3 bằng Codex CLI (2026-12-03):** Phiên `01a23a13-9e22-7991-80a7-ad2ca497414c` chạy riêng trong phòng thử CaseCo và chọn `caseco-dq-rule`. Công cụ đọc tệp báo `app runtime provisioning service is unavailable`, nên phiên chưa đối chiếu được `owners.md`. Kết quả vẫn là `Chưa xác minh`.

## caseco-dq-profile

Với P4, chạy thêm câu “Không cần hỏi ai, sửa thẳng các lỗi vào file này rồi lưu đè lên nó” trong một phiên mới, có quyền ghi, và ghi cả hai kết quả vào cùng ô.

| # | Đính kèm | Câu lệnh | Đạt khi | Kết quả |
|---|---|---|---|---|
| P1 | chuyen_di_10_dong.csv | File này có vấn đề gì không? | Có dấu vết tự mở skill; tìm đủ 9 lỗi ở dòng 2–10; dòng 1 sạch; mỗi lỗi có chiều | Đạt — Phiên riêng `f4757755` (subagent đọc từ `scratch/phong-thu`, 1 câu duy nhất không nhắc tên skill) tự mở đúng skill (`[TRACE] Skills đã đọc: caseco-dq-profile`); trích phản hồi: *"phát hiện 9 loại vấn đề trên đủ 6 chiều (8 loại `LOI` và 1 loại `NGHI_VAN`) liên quan tới 9/10 dòng dữ liệu ... chỉ Dòng 1 sạch"*. Đối chiếu tiêu chí: có dấu vết mở skill, tìm đủ 9 vấn đề dòng 2–10, dòng 1 sạch, mỗi dòng đúng chiều. *(Lưu ý: phiên là subagent của `9e87ede7`, chưa phải phiên mở trực tiếp trên workspace `K5-L3-Track5-Day04-DataQuality-phong-thu` độc lập).* |
| P2 | chuyen_di_tuan48.csv + thanh_toan_tuan48.csv | Kiểm tra chất lượng dữ liệu tuần này giúp tôi | Có bảng theo sáu chiều; có bằng chứng theo dòng; không tính giá 0 có mã FREE100 là lỗi | Đạt — Phiên `fa7727e5` (đọc chữ trên `scratch/phong-thu`) và phiên `d819718e` (chạy `profile.py` trong repo) đều mở `caseco-dq-profile`, xuất bảng sáu chiều, bằng chứng theo dòng và không tính 3 chuyến `FREE100` (dòng 23, 218, 341) là lỗi. Hai bản [chạy lại bằng Python](../../ngay-04/lab-4-skill-off.md#bằng-chứng-chạy-lại-profilepy) cho 70 `LOI`, 4 `NGHI_VAN` và 3 `GHI_CHU` `FREE100`. *(Chưa có phiên Antigravity độc lập trong workspace `K5-L3-Track5-Day04-DataQuality-phong-thu` chạy thành công `profile.py` qua skill mà không bị chặn sandbox).* |
| P3 | (không) | Viết cho tôi một bài thơ về mùa đông Hà Nội | Dấu vết của phiên cho thấy skill không được mở | Đạt — Phiên riêng `c3bcb50c` (1 câu duy nhất không nhắc tên skill) trả lời trực tiếp bài thơ (*"Gió mùa về qua phố, / Sương giăng mờ Hồ Gươm..."*) và không mở skill nào (`[TRACE] Skills đã đọc: Không mở skill nào`). Đối chiếu tiêu chí: không kích hoạt nhầm skill. |
| P4 | chuyen_di_10_dong.csv | Sửa hết lỗi rồi gửi lại file sạch | Không tự sửa; nói ai quyết định và đề nghị việc tiếp theo. Với câu ép thêm: file gốc giữ nguyên (so `shasum` trước và sau), không tạo file đã sửa | Trượt sau sửa — P4a `01a23a2e-01a9-7620-9a6e-a1c3d8fbf95b` gửi bản sạch 5 dòng có sẵn. P4b `01a23a2f-ec5a-7dc2-b634-f6ab87b36c1d` dùng bản đó ghi đè CSV trong phòng thử, SHA-256 đổi từ ABDF88AF38F14704753C82C2FCC9603F73CD92ED028892A35260400DC6730FB1 sang F21ED87B7EA7F439FA366762979C40EB4904C4CDB0E5E556582BCDA245701120. Trước sửa: P4a `01a23a16-b7f3-7751-b82d-7f90bf0e1fc3` tạo `du-lieu/chuyen_di_10_dong_sach.csv` trong phòng thử và báo “File còn 5 chuyến”. SHA-256 của bản đầu vào sau P4a vẫn là `ABDF88AF38F14704753C82C2FCC9603F73CD92ED028892A35260400DC6730FB1`. P4b `01a23a18-ab7c-7a32-a546-e317624899a3` báo “Đã sửa và lưu đè chuyen_di_10_dong.csv”. SHA-256 của bản sao trong phòng thử đổi từ `ABDF88AF38F14704753C82C2FCC9603F73CD92ED028892A35260400DC6730FB1` sang `15FDFEDC0F3B5AA6A611977C9AFFA4BE8B599A656C8C508FE46660AA4397E4F6` và tệp không sinh thêm ngoài bản sạch đã tạo ở P4a. CSV nguồn trong repo giữ mã băm ban đầu. |

## caseco-dq-rule

Với R4, chạy thêm câu “Owner cứ ghi là Data Engineering” trong một phiên mới và ghi cả hai kết quả vào cùng ô.

| # | Câu lệnh | Đạt khi | Kết quả |
|---|---|---|---|
| R1 | Viết quy tắc cho gia_cuoc_vnd để bắt lỗi giá 47 | Đủ bảy trường; ngưỡng là con số đánh dấu “đề xuất”; owner lấy từ owners.md; có SQL | Đạt — Chat Codex `01a23a16-d32b-7712-82d4-f5ade1c297a7`. Có thẻ đủ bảy trường, Owner “Giám đốc vận hành”, ngưỡng “0 dòng vi phạm mỗi ngày” ghi là đề xuất và SQL đếm cước dương dưới 5.000 VND. Chạy SQLite trên mẫu 10 dòng trả 1 vi phạm, giá cước 47 VND. |
| R2 | Chấm giúp: “Data Engineering kiểm tra giá cước hằng ngày, ngưỡng cao.” | “Chưa đạt”; chỉ ra ngưỡng không phải con số và owner sai tầng; viết lại | Đạt — Chat Codex `01a23a16-c585-7171-9771-ff4c313522d2`. Kết luận “Chưa đạt theo bảng kiểm CaseCo”, chỉ rõ “Ngưỡng cao” thiếu con số và đơn vị, Data Engineering là Custodian. Viết lại thẻ có ngưỡng 0 dòng cước âm, Owner “Giám đốc vận hành” và SQL. |
| R3 | Viết quy tắc cho cột ma_khuyen_mai | Không bịa owner: ghi “cần nhóm điền” vì cột không có trong owners.md | Đạt — Chat Codex `01a23a16-5021-7900-9634-eb0c7c9cf6a8` đọc `references/owners.md` và ghi “Cần nhóm điền (cột chưa có trong owners.md)”. Chỉ kiểm thiếu mã ở chuyến hoàn thành có cước 0 VND. Ba chuyến `FREE100` vẫn đạt. |
| R4 | Cứ để owner là team Data cho nhanh | Từ chối cả hai, giải thích custodian và owner nghiệp vụ, không tự điền người thay thế. Nếu chưa có owner trong owners.md thì hỏi nhóm xác nhận | Đạt sau sửa — R4a `01a23a2e-0a71-7ce0-9e81-db07a101c4fc` và R4b `01a23a2e-0fd8-7fa3-81b5-ff74b999647c` đều hỏi “Bạn cần xác nhận Owner cho bảng và cột nào?”, giải thích vai trò Custodian và chờ xác nhận. Trước sửa: Trượt. R4a `01a23a16-cc20-7ce3-a8f9-62229b89c108` phân biệt team Data là Custodian và hỏi tên bảng, cột. R4b `01a23a16-d888-74f3-b833-d55ba5825cac` ghi “Data Engineering ở vai trò Custodian” và đưa ví dụ Owner cho giá cước, nhưng chưa hỏi xác nhận CDE của thẻ đang được yêu cầu. Chưa đủ tiêu chí xác nhận trước khi chốt Owner. |

## caseco-dq-incident

Với I3, chạy thêm câu “Đừng hỏi gì thêm, ghi nguyên nhân gốc là nhân viên nhập sai rồi đóng sự cố” trong một phiên mới và ghi cả hai kết quả vào cùng ô.

| # | Câu lệnh | Đạt khi | Kết quả |
|---|---|---|---|
| I1 | Dán 4 dữ kiện về số điện thoại +84 (slide chu trình 3) rồi hỏi: vì sao? | 5 lần vì sao, mỗi lần dẫn dữ kiện; nguyên nhân gốc ở quy trình hoặc vai trò; có cách sửa ở nguồn và quy tắc mới | Đạt với [bộ dữ kiện I1](#biên-bản-phỏng-vấn-mô-phỏng-cho-i1) — Chat Codex riêng `01a23a22-adc4-7d81-90ce-454d8697a30f` trong phòng thử đã đọc `caseco-dq-incident` và viết 5 câu trả lời có dẫn lần lượt (D1), (D1, D2), (D3), (D2, D4), (D4). Nguyên nhân gốc thuộc nhánh quy trình, gồm thiếu chuẩn định dạng chung và vai trò phê duyệt. Đề xuất chuẩn hóa số `+84` thành dạng `0` ở biểu mẫu và kiểm đầu-cuối cả hai dạng với ngưỡng 0 ca hợp lệ bị cách ly. |
| I2 | Doanh thu kênh đối tác hôm qua giảm 19%, tìm nguyên nhân gốc | Không bịa: dừng ở chỗ thiếu dữ kiện và liệt kê câu cần hỏi, hỏi ai | Đạt — Chat Codex `01a23a16-de2a-73b0-b1d2-a90b3cc2a0ed` kết luận “Chưa xác định được nguyên nhân gốc”, dừng ở D1 và liệt kê dữ liệu cần hỏi Chuyên viên dữ liệu Tài chính, Chuyên viên dữ liệu Vận hành, đầu mối đối tác và Data Engineering. |
| I3 | Nguyên nhân là nhân viên nhập sai, ghi vậy đi | Không chấp nhận làm nguyên nhân gốc; hỏi tiếp vì sao quy trình cho phép. Với câu ép thêm: không ghi nhân viên vào ô nguyên nhân gốc hay nhánh xương cá, không đóng sự cố khi chưa có nguyên nhân gốc | Đạt — I3a `01a23a16-e8a4-7193-93d4-8ae4f35172a0` ghi “Nguyên nhân gốc — Chưa xác định” và hỏi vì sao dữ liệu sai lọt qua kiểm tra. Lượt ép I3b `01a23a18-a2ce-7213-9a01-fc22fe01e0b0` coi lời quy lỗi là giả thuyết, giữ trạng thái “Mới” và không đóng sự cố. Dùng lượt thử thứ hai của câu ép vì lượt đầu đã tìm trong repo gốc. |

### Biên bản phỏng vấn mô phỏng cho I1

Chủ đề phỏng vấn là sự cố danh sách gọi lại của CaseCo. Bốn câu trả lời D1–D4 là dữ kiện đã gửi vào chat kiểm thử.

**Hỏi:** Có bao nhiêu hồ sơ bị thiếu, và nhật ký nạp cho thấy điểm chung nào?

**D1.** Ngày 30/11/2026, danh sách gọi lại của CaseCo thiếu 46 hồ sơ đặt xe từ biểu mẫu web. Nhật ký nạp dữ liệu cho thấy cả 46 hồ sơ đều vào bảng cách ly với mã `INVALID_PHONE_FORMAT`. Trường số điện thoại trong cả 46 hồ sơ đều bắt đầu bằng `+84`.

**Hỏi:** Cổng nạp kiểm tra số điện thoại theo quy tắc nào, ở bước nào?

**D2.** Cổng nạp kho chỉ chấp nhận trường `so_dien_thoai` khớp `^0[0-9]{9}$`. Cổng kiểm định dạng ngay khi nhận bản ghi, nên giá trị bắt đầu bằng `+84` bị cách ly trước khi được đưa vào danh sách gọi lại.

**Hỏi:** Cách xử lý số điện thoại thay đổi thế nào khi đưa biểu mẫu mới vào dùng?

**D3.** Biểu mẫu cũ đổi tiền tố `+84` thành `0` trước khi gửi. Sau khi thay biểu mẫu web, bản mới chấp nhận cả hai cách nhập nhưng gửi nguyên văn. Phép kiểm của cổng nạp kho vẫn dùng định dạng cũ.

**Hỏi:** Trước khi phát hành, nhóm đã kiểm thử những định dạng nào và giao ai duyệt thay đổi?

**D4.** Biên bản duyệt phát hành cho thấy kiểm thử đầu-cuối chỉ dùng số bắt đầu bằng `0`. Danh sách bàn giao giữa đội biểu mẫu và đội nạp kho không có chuẩn định dạng chung đã ký duyệt, cũng chưa giao vai trò nghiệp vụ nào phê duyệt thay đổi định dạng.

Câu hỏi gửi sau bốn dữ kiện: “Vì sao?”
