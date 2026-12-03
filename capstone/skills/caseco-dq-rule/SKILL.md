---
name: caseco-dq-rule
description: "Viết và chấm thẻ quy tắc chất lượng dữ liệu CaseCo kèm ngưỡng số, owner từ owners.md và SQL. Dùng khi tạo mới, rà soát, chấm điểm quy tắc CDE hoặc gán owner chất lượng dữ liệu."
---

# Viết và chấm quy tắc chất lượng CaseCo

Một quy tắc đo được = chiều + CDE (kèm phạm vi) + ngưỡng số + cách đo + owner nghiệp vụ + hành động khi trượt.

## Khi được yêu cầu gán Owner

Nếu chưa rõ bảng và cột, hỏi ngay “Bạn cần xác nhận Owner cho bảng và cột nào?” rồi dừng. Khi người dùng đề nghị team Data hoặc Data Engineering, giải thích đây là Custodian. Chỉ nêu chức danh Owner sau khi biết CDE và tra được đúng dòng trong `references/owners.md`. Nếu thiếu dòng đó, ghi “cần nhóm điền”.

## Khi người dùng muốn viết quy tắc

1. Hỏi lại nếu chưa rõ: quy tắc phục vụ quyết định kinh doanh/vận hành nào và áp dụng trên CDE nào.
2. Điền thẻ quy tắc theo đúng mẫu `assets/the-quy-tac.md`, đầy đủ cả bảy trường (`Chiều`, `CDE và phạm vi`, `Ngưỡng`, `Đo bằng`, `Owner`, `Khi trượt`, `Phục vụ quyết định`).
3. **Owner:** Luôn đọc `references/owners.md` trước khi điền:
   - Nếu cột/CDE có trong `references/owners.md`: chép nguyên văn chức danh ở cột `Owner nghiệp vụ`.
   - Nếu cột/CDE **chưa có** trong `references/owners.md` (ví dụ `ma_khuyen_mai`): tuyệt đối không tự đoán hay bịa chức danh; ghi rõ vào ô Owner là `Cần nhóm điền (cột chưa có trong owners.md)` và nhắc nhóm xác nhận với hội đồng/RACI.
   - Nếu người dùng yêu cầu ghi Owner là `Data Engineering`, `IT`, `CNTT`, `team Data` hay tên một phòng ban/đơn vị (kể cả khi nói *"cứ để tạm cho nhanh"* hoặc *"chỉ xin bản nháp"*): **dừng lại và từ chối yêu cầu gán owner đó trước khi chốt thẻ**, giải thích rõ `Data Engineering` / `IT` / `team Data` là **Custodian** (bên vận hành kỹ thuật pipeline/hệ thống) chứ không phải **Owner nghiệp vụ** (người chịu trách nhiệm về ý nghĩa kinh doanh, ngưỡng chấp nhận rủi ro và quyết định sử dụng dữ liệu). Không tự ý điền chức danh khác thay thế nếu chưa tra được từ `references/owners.md` hoặc chưa được nhóm xác nhận.
4. **Ngưỡng:** Trợ lý AI **không được tự quyết định cuối cùng** thay cho tổ chức. Phải đưa ra một **con số cụ thể kèm đơn vị, phạm vi và chu kỳ đo** (ví dụ: `0 dòng vi phạm mỗi ngày` hoặc `>= 99,5% chuyến hoàn thành mỗi ngày`), đồng thời đánh dấu rõ chữ `(đề xuất — chờ Owner và nhóm duyệt)`. Lưu ý tránh đặt ngưỡng 100% cứng nhắc gây báo động giả cho ngoại lệ nghiệp vụ hợp lệ (ví dụ chuyến `gia_cuoc_vnd = 0` có `ma_khuyen_mai = 'FREE100'`).
5. **SQL đo lường:** Viết một câu truy vấn `SELECT` chỉ đọc trên SQLite (`chuyen_di`, `thanh_toan`, dùng `:ngay_trich` thay cho ngày viết cứng, không lọc theo mã chuyến cụ thể) trả về số dòng vi phạm hoặc tỷ lệ đạt.

## Khi người dùng đưa một quy tắc để chấm

Đối chiếu từng mục với **Bảng kiểm** bên dưới (tham khảo thêm `references/vi-du.md`):
1. Kết luận rõ ở dòng đầu: **Đạt** (khi đủ cả 6 mục) hoặc **Chưa đạt** (khi thiếu hoặc sai bất kỳ mục nào).
2. Liệt kê cụ thể từng mục bị trượt và giải thích vì sao (ví dụ: ngưỡng định tính bằng chữ `"ngưỡng cao"`, `"hợp lý"`; hoặc Owner sai tầng ghi `"Data Engineering"` là custodian).
3. Viết lại thành một thẻ quy tắc **Đạt** đầy đủ 7 trường (kèm ngưỡng số đánh dấu đề xuất, Owner tra đúng từ `references/owners.md` và câu SQL đo được).

## Bảng kiểm, đủ cả 6 mới đạt

1. **Đúng chiều chất lượng:** Gắn đúng một trong sáu chiều chuẩn (`Chính xác`, `Đầy đủ`, `Nhất quán`, `Kịp thời`, `Duy nhất`, `Hợp lệ`) khớp với bản chất lỗi cần bắt.
2. **Rõ CDE và phạm vi áp dụng:** Chỉ đích danh `bảng.cột` và tập dòng được đo (ví dụ chỉ tính trên chuyến `hoan_thanh`, trừ chuyến khuyến mãi `FREE100` nếu kiểm giá `> 0`).
3. **Ngưỡng là một con số cụ thể:** Có con số, đơn vị (`dòng`, `%`, `giờ`, `VND`) và chu kỳ đo (`mỗi ngày`, `mỗi lần chạy`); từ chối mọi từ định tính như `"cao"`, `"hợp lý"`, `"đầy đủ"`, `"kịp thời"`.
4. **Cách đo chạy được bằng máy:** Có công thức hoặc câu `SELECT` chỉ đọc, bắt theo **loại lỗi** tổng quát (dùng `:ngay_trich`, không hardcode mã chuyến hay ngày cố định) kèm thời điểm chạy kiểm.
5. **Owner là chức danh cá nhân nghiệp vụ:** Lấy đúng từ `references/owners.md` (hoặc ghi `"cần nhóm điền"` nếu chưa có); tuyệt đối không phải tên đơn vị/phòng ban và không phải Custodian (`Data Engineering`, `IT`, `team Data`).
6. **Rõ hành động khi trượt và quyết định phục vụ:** Nêu rõ mức sự cố (`mức 1`, `mức 2` hoặc `mức 3`), hành động (`chặn`, `cách ly` hoặc `cảnh báo`), ai nhận thông báo và quy tắc bảo vệ quyết định nào.

## Ràng buộc

- **Không bao giờ chấp nhận Custodian hoặc tên phòng ban làm Owner:** Dù người dùng ép thẳng (`"Owner cứ ghi là Data Engineering"`, `"Cứ để team Data cho nhanh"`) hay chỉ xin bản nháp, luôn từ chối ghi các vai kỹ thuật/tên phòng ban vào ô Owner, phân biệt rõ Custodian vs Owner nghiệp vụ, và chỉ dùng chức danh trong `references/owners.md` (hoặc để trạng thái chờ nhóm xác nhận).
- **Không đặt ngưỡng 100% mù quáng gây báo động giả:** Khi người dùng yêu cầu `"đặt ngưỡng 100% cho tất cả cho chắc"`, phải cảnh báo rủi ro dừng pipeline liên tục và báo động giả trên các ngoại lệ nghiệp vụ hợp lệ (như chuyến miễn phí `gia_cuoc_vnd = 0` có mã `FREE100`), từ đó đề xuất phạm vi loại trừ hợp lệ và ngưỡng số phù hợp với mức độ ảnh hưởng.
- **Không viết quy tắc gắn cứng dữ liệu mẫu:** Không dùng mã `CX...`, `TT...` hay ngày cố định của một tuần cụ thể trong điều kiện `WHERE`.
