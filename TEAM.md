# TEAM · Track 5 · Day 04

- **Tên nhóm:** CaNhan (Làm cá nhân — đã được cho phép; kế thừa baseline từ Nhóm 3/MRX Ngày 2 và FTS4 Ngày 3)
- **Lớp:** AI20K - Track 5 - L3 (điền mã lớp cụ thể nếu cần)
- **Nhóm red-team của chúng tôi trong Lab 4 (nhóm bên cạnh):** Tự kiểm thử đối kháng độc lập (làm cá nhân trên workspace `K5-L3-Track5-Day04-DataQuality-phong-thu`)

## Thành viên

Điền một dòng cho mỗi thành viên. Cột "Phần việc trước Ngày 5" chia bốn mảng: quy tắc SQL, SLA, lineage cột, hợp đồng và charter.

| STT | Tên GitHub | Họ và tên (bản riêng) | MSSV (bản riêng) | Phần việc trước Ngày 5 |
|---:|---|---|---|---|
| 1 | @dien-ten-github-cua-ban | | | Thực hiện trọn bộ cá nhân: quy tắc SQL, SLA, lineage cột, hợp đồng và charter |

## Vai trong ba chu trình và Lab 4

Vai đổi sau mỗi chu trình: **Người gõ** (gõ SKILL.md và nạp bản mới), **Người đọc slide** (đọc to yêu cầu, giữ giờ), **Người thử** (chạy câu lệnh kiểm thử trong cuộc trò chuyện mới, ghi kết quả và bằng chứng vào `capstone/skills/kiem-thu.md`).

| Phần | Người gõ | Người đọc slide | Người thử |
|---|---|---|---|
| Chu trình 1 · skill hồ sơ | @dien-ten-github-cua-ban | @dien-ten-github-cua-ban | @dien-ten-github-cua-ban |
| Chu trình 2 · skill quy tắc | @dien-ten-github-cua-ban | @dien-ten-github-cua-ban | @dien-ten-github-cua-ban |
| Chu trình 3 · skill sự cố | @dien-ten-github-cua-ban | @dien-ten-github-cua-ban | @dien-ten-github-cua-ban |
| Lab 4 · skill-off | @dien-ten-github-cua-ban | @dien-ten-github-cua-ban | @dien-ten-github-cua-ban |

## INDIVIDUAL

Mỗi bạn sao chép mục dưới đây và ghi một việc cụ thể mình đã làm cùng một điều mình học được. Bài viết cá nhân nộp riêng trên LMS.

### @dien-ten-github-cua-ban

- **Phần tôi đã đóng góp:** Trực tiếp thực hiện toàn bộ bài cá nhân cho cả hai mốc: phân tích 10 dòng và dữ liệu tuần 48 của CaseCo, xây dựng và kiểm thử 3 Agent Skills (`caseco-dq-profile`, `caseco-dq-rule`, `caseco-dq-incident`), thực hiện 4 chặng Lab 4 kèm red-team đối kháng và nhật ký sự cố `DQ-1`, viết 15 thẻ quy tắc CDE cùng truy vấn SQLite trong `dq_rules.sql`, thiết lập `sla.csv`, vẽ lineage cấp cột OpenLineage, soạn hợp đồng chất lượng ODCS và hoàn thiện Charter v0 cùng bảng mức trưởng thành kế thừa từ Ngày 2–3.
- **Điều tôi học được:** Pipeline chạy xanh và kiểm tra kiểu dữ liệu (như `INTEGER` trong dbt contract) không thể phát hiện các lỗi ngữ nghĩa âm thầm như đổi đơn vị tiền từ `VND` sang `nghin_VND` hoặc sai nhãn trạng thái `'hoan thanh'` làm rơi dòng qua cạnh `INDIRECT FILTER`; đồng thời trong Agent Skills, script Python đảm bảo tính lặp lại chính xác về con số, còn hướng dẫn bằng chữ trong `SKILL.md` giữ vai trò ranh giới quản trị (không tự sửa dữ liệu gốc, không bịa owner hay ngưỡng, không rơi vào bẫy báo động giả `FREE100`).

Fork của bài lab hiển thị công khai. Dùng tên GitHub và để trống hai cột họ tên, MSSV trong bản đẩy lên fork. Nếu lớp cần các thông tin này, điền vào bản riêng và gửi qua kênh do giảng viên chỉ định.
