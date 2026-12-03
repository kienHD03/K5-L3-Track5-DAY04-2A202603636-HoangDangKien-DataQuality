# Charter quản trị dữ liệu CaseCo · v0 · Cá nhân (kế thừa FTS4)

> Charter này lớn dần qua 13 ngày. Ngày 4 bắt buộc mục "Lineage và chất lượng dữ liệu" (mốc trước buổi Ngày 5). Mục "Glossary & catalog" chép từ repo Ngày 3. Các mục khác để nguyên dòng "Điền ở Ngày …".

## Phạm vi và mục tiêu

Điền ở Ngày 12.

## Vai trò

Chép bảng RACI nhóm làm ở Ngày 2 vào đây ở Ngày 12.

## Glossary & catalog

- Ai sở hữu chương trình catalog (chức danh): Giám đốc Dữ liệu (CDO). Steward dữ liệu giữ file catalog và glossary hằng ngày; Data Engineering chỉ là custodian của bảng, không đứng tên owner.
- Baseline độ phủ "đủ cả ba" (owner, mô tả đã duyệt, dữ liệu cá nhân) trên các dòng catalog, ngày đo (lấy từ `python3 -m labkit`): 11/11 dòng (100%) đủ cả ba, đo ngày 2026-12-02 (owner 11/11, mô tả đã duyệt 11/11, dữ liệu cá nhân 11/11).
- Mục tiêu sau 90 ngày (số, hạn và một chỉ số chất lượng đi kèm): đến hết 2027-03-02 (90 ngày kể từ 2026-12-02), giữ độ phủ “đủ cả ba” ở 100% trên mọi bộ dữ liệu có trong catalog, kể cả bộ dữ liệu mới thêm vào trong thời gian đó. Chỉ số chất lượng đi kèm: cộng dồn 3 lần kiểm mẫu hằng tháng (15 dòng), không quá 1 dòng bị bác (owner không xác nhận, hoặc cột dữ liệu cá nhân sai so với cột thực tế), tức tỷ lệ bị bác không quá 10%.
- Quy tắc mô tả do AI viết: mở đầu bằng `[AI, chưa duyệt]`; chỉ được tính là đã có mô tả sau khi steward của bộ dữ liệu đọc, sửa và ký duyệt.
- Luồng duyệt thuật ngữ (ai đề xuất, ai duyệt, trạng thái nào): steward đề xuất (Nháp) → trưởng khối dùng nhiều nhất góp ý (Chờ duyệt) → Giám đốc Dữ liệu (CDO) ký nếu thuật ngữ dùng cho nhiều khối hoặc vào báo cáo cho cơ quan quản lý (Đã duyệt); đổi định nghĩa thì tăng phiên bản và ghi chú số liệu đã công bố theo bản cũ.
- Nhịp rà lại catalog và glossary: mỗi tháng một lần, và ngay khi một định nghĩa hoặc cấu trúc bảng đổi.
- Chỉ số này có thể bị "làm đẹp" thế nào, và nhóm chặn bằng cách nào: chỉ số "đủ cả ba" có thể được đẩy lên bằng cách (1) ghi owner là chức danh cho có, không ai thật sự nhận trách nhiệm; (2) bỏ nhãn `[AI, chưa duyệt]` mà chưa có steward đọc; (3) ghi “Không” cho cột dữ liệu cá nhân mà không kiểm cột thật. Cách chặn: `python3 -m labkit` không tính dòng còn nhãn `[AI, chưa duyệt]` hay owner là Data Engineering/IT; mỗi tháng người ngoài nhóm steward lấy ngẫu nhiên 5 dòng, đối chiếu owner có xác nhận bằng văn bản và cột dữ liệu cá nhân với cột thực tế của bảng; chỉ số độ phủ luôn được báo cùng một chỉ số chất lượng (tỷ lệ dòng bị bác khi kiểm mẫu).

## Lineage và chất lượng dữ liệu

- Owner chương trình chất lượng dữ liệu (chức danh): Giám đốc Dữ liệu (CDO)
- CDE trọng yếu và số quy tắc của mỗi CDE: tổng cộng 15 quy tắc trong `capstone/chat-luong/quy-tac-cde.md` và `capstone/chat-luong/dq_rules.sql`, gồm `chuyen_di.gia_cuoc_vnd` (3 quy tắc: DQ-R01, DQ-R02, DQ-R03), `chuyen_di.trang_thai` (2 quy tắc: DQ-R04, DQ-R05), `chuyen_di.tai_xe_id` (2 quy tắc: DQ-R06, DQ-R07), `chuyen_di.kenh` (1 quy tắc: DQ-R08), `chuyen_di.chuyen_id` (1 quy tắc: DQ-R09), `chuyen_di.ket_thuc_luc` (2 quy tắc: DQ-R10, DQ-R11), `chuyen_di.ghi_nhan_luc` (1 quy tắc: DQ-R12), `thanh_toan.don_vi` (1 quy tắc: DQ-R13), `thanh_toan.so_tien` (1 quy tắc: DQ-R14), và `thanh_toan.thoi_diem` (1 quy tắc: DQ-R15); Giám đốc vận hành là Owner của nhóm CDE `chuyen_di` và Giám đốc tài chính là Owner của nhóm CDE `thanh_toan`.
- Mức sự cố 1/2/3 và SLA khoanh vùng: theo `capstone/chat-luong/sla.csv`, Mức 1 (sai lệch báo cáo doanh thu, đối soát tiền bạc, rủi ro dừng quyết định cấp công ty) có SLA khoanh vùng 2 giờ; Mức 2 (ảnh hưởng đặc trưng mô hình tài xế hoặc sai lệch cục bộ ở vài dòng) có SLA khoanh vùng 8 giờ; Mức 3 (trễ ghi nhận dữ liệu hoặc sai lệch thời gian nhỏ chưa làm đảo quyết định tuần) có SLA khoanh vùng 24 giờ.
- Quy tắc nào chặn pipeline, quy tắc nào chỉ cảnh báo, và vì sao: 5 quy tắc chặn (`DQ-R04`, `DQ-R05`, `DQ-R09`, `DQ-R13`, `DQ-R14`) dừng bước tổng hợp vì lỗi danh mục trạng thái, nhân bản khóa chuyến hoặc sai đơn vị `nghin_VND` làm méo trực tiếp tổng doanh thu toàn kênh; 7 quy tắc cách ly (`DQ-R01`, `DQ-R02`, `DQ-R03`, `DQ-R06`, `DQ-R08`, `DQ-R10`, `DQ-R11`) tách riêng vài dòng bẩn vào bảng cách ly để phần lớn dữ liệu sạch vẫn kịp phục vụ báo cáo; 3 quy tắc chỉ cảnh báo (`DQ-R07`, `DQ-R12`, `DQ-R15`) không dừng pipeline hằng ngày vì mã tài xế `-B` có thể ánh xạ qua bảng Golden Record và độ trễ đồng bộ cần theo dõi xu hướng hạ tầng thay vì khóa báo cáo mỗi sáng.
- Lineage cột và thay đổi nguồn nguy hiểm nhất: chi tiết 27 cạnh trong [lineage-cot.md](../chat-luong/lineage-cot.md). Số tiền theo nghìn đồng đi qua `stg_thanh_toan.so_tien` và bị cộng như VND vào `doanh_thu_theo_kenh.doanh_thu_vnd`, làm hụt 99,9% giá trị các giao dịch đó. Nhãn `'hoan thanh'` làm chuyến bị loại ở bước 01 và bị bỏ qua khi tính `gia_tb_vnd` ở bước 04. Nếu dữ liệu huấn luyện đã chuẩn hoá nhãn, `gia_tb_vnd` lúc chạy sẽ được tính trên phạm vi khác.
- Hợp đồng với bên cung cấp: báo trước tối thiểu 14 ngày khi đổi kiểu hoặc đơn vị theo [hop-dong-chat-luong.md](../chat-luong/hop-dong-chat-luong.md).
- Chi phí một lỗi theo quy tắc 1-10-100 (phòng ngừa, sửa, để lọt): lấy ví dụ thực tế lỗi 15 giao dịch `nghin_VND` của đối tác `HK02` ở tuần 48 (làm hụt 1.510.488 đồng doanh thu kênh đối tác): mức **1 (phòng ngừa ở nguồn)** tốn khoảng **500.000 đồng** (1 giờ công kỹ sư gắn kiểm tra `don_vi = 'VND'` ngay tại cổng API nhận dữ liệu đối tác); mức **10 (sửa sau khi vào kho)** tốn khoảng **5.000.000 đồng** (10 giờ công của Steward Tài chính, Steward Vận hành và Data Engineering để điều tra sự cố `DQ-1`, đối soát với `HK02`, cách ly và chạy lại bảng doanh thu/đặc trưng tài xế); mức **100 (để lọt tới quyết định)** tốn khoảng **50.000.000 đồng** (Giám đốc marketing phân bổ lệch ngân sách quảng cáo tuần kế tiếp do tưởng kênh đối tác sụt doanh thu, cộng chi phí xử lý khiếu nại thưởng tuần của tài xế bị kéo tụt `gia_tb_vnd` và mất uy tín số liệu điều hành).
- Kết quả do trợ lý AI nháp được duyệt thế nào (skill caseco-dq-rule, caseco-dq-incident): mọi thẻ quy tắc, ngưỡng đề xuất, truy vấn SQL và chuỗi 5 Whys do AI sinh qua skill chỉ được coi là bản nháp, bắt buộc ghi rõ trường `Nguồn` (tên công cụ AI và phần người dùng chỉnh sửa), đối chiếu Owner với `owners.md`, chạy kiểm chứng không báo động giả trên dữ liệu mẫu (như ca `FREE100`), và phải được Steward cùng Owner nghiệp vụ ký duyệt trước khi đưa vào `dq_rules.sql` hoặc đóng sự cố.
- Nhịp rà quy tắc và ngưỡng: rà soát định kỳ mỗi tháng một lần cùng kỳ rà catalog (xem tỷ lệ báo động giả và sự cố lọt lưới), và rà đột xuất ngay khi có thay đổi hợp đồng dữ liệu từ nguồn (báo trước 14 ngày), ra mắt chương trình khuyến mãi mới hoặc sau mỗi sự cố chất lượng Mức 1–2.

## Bảo vệ dữ liệu cá nhân

Điền ở Ngày 6.

## Vòng đời và lưu giữ

Điền ở Ngày 8.
