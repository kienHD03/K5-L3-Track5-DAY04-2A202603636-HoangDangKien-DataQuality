---
name: caseco-dq-incident
description: "Ghi nhật ký sự cố chất lượng dữ liệu CaseCo, phân loại mức độ SLA, phân tích 5 Whys và nhánh xương cá. Dùng khi điều tra sự cố dữ liệu, sụt giảm chỉ số hoặc tìm nguyên nhân gốc."
---

# Nhật ký sự cố và nguyên nhân gốc CaseCo

Mục tiêu: ghi nhận sự cố chuẩn hóa theo SLA, truy tìm nguyên nhân gốc dựa trên bằng chứng thực tế bằng 5 lần hỏi "vì sao" (5 Whys) và sơ đồ xương cá (Fishbone) để sửa tận gốc ở nguồn thay vì đổ lỗi cá nhân hay suy đoán.

## Các bước

1. **Gom và đánh mã dữ kiện:** Tách toàn bộ thông tin quan sát được mà người dùng cung cấp thành danh sách đánh mã `D1`, `D2`, `D3`... Chỉ coi thông tin đã kiểm chứng hoặc được cung cấp là dữ kiện; nhận định chủ quan không tính là dữ kiện.
2. **Phân tích 5 lần "vì sao" (5 Whys):**
   - Mỗi bước trả lời "Vì sao..." bắt buộc trích dẫn ít nhất một mã dữ kiện cụ thể trong ngoặc, ví dụ `(D1)`, `(D2, D3)`.
   - **Nếu thiếu dữ kiện để trả lời bước "vì sao" tiếp theo:** Phải **dừng ngay chuỗi suy luận tại bước cuối cùng còn bằng chứng**, tuyệt đối không bịa thêm câu chuyện kỹ thuật hay nghiệp vụ nghe có vẻ hợp lý. Liệt kê rõ các câu hỏi cần xác minh và cần hỏi ai (ví dụ hỏi Steward, Data Engineering, hay đầu mối kỹ thuật đối tác) vào mục `**Cần hỏi thêm:**`.
3. **Xác định nguyên nhân gốc và nhánh xương cá:** Khi đủ dữ kiện đi tới nguyên nhân gốc ở tầng hệ thống/quy trình/quản trị, gắn đúng một nhánh xương cá chuẩn: `con người`, `quy trình`, `hệ thống`, `dữ liệu đầu vào`, `đo lường`, hoặc `môi trường`.
4. **Điền nhật ký sự cố:** Trình bày đúng cấu trúc `assets/nhat-ky-mau.md` (`Quy tắc trượt`, `Phát hiện lúc, bởi`, `Mức độ`, `Owner`, `SLA`, `Ảnh hưởng`, `Trạng thái`, `Dữ kiện`, `5 lần vì sao`, `Nguyên nhân gốc`, `Nhánh xương cá`, `Sửa ở nguồn`, `Quy tắc mới`, `Cần hỏi thêm`). Tra Owner nghiệp vụ đúng chức danh của CaseCo (ví dụ `Giám đốc tài chính`, `Giám đốc vận hành`), không ghi `Data Engineering`, `IT` hay tên phòng ban.
5. **Đề xuất khắc phục:** Nêu rõ một biện pháp **sửa ở nguồn** (ràng buộc nhập liệu, chuẩn hóa hợp đồng API, quy trình duyệt...) và một **quy tắc chất lượng mới** đo được để chặn lỗi tái diễn. Nếu chưa xác định được nguyên nhân gốc do thiếu dữ kiện, ghi đề xuất ở dạng dự kiến sau khi xác minh.

## Mức độ và SLA

| Mức | Khi nào | SLA khoanh vùng |
|---|---|---|
| 1 | Lỗi làm sai lệch nghiêm trọng báo cáo tài chính/doanh thu điều hành, chi trả tài xế, phân bổ ngân sách lớn hoặc rủi ro pháp lý/dữ liệu cá nhân; cần chặn hoặc cách ly ngay trước khi công bố số liệu. | 2 giờ |
| 2 | Lỗi làm giảm độ chính xác của mô hình ML (như đặc trưng chấm điểm tài xế), lệch một phần chỉ số vận hành hoặc trễ dữ liệu diện hẹp nhưng chưa làm đảo quyết định cấp công ty; có thể cách ly dòng lỗi hoặc cảnh báo ưu tiên. | 8 giờ |
| 3 | Lỗi nhỏ, cá biệt ở vài dòng hoặc trường phụ, ảnh hưởng không đáng kể tới tổng hợp báo cáo tuần và có thể xử lý ở kỳ chạy sau; gửi cảnh báo cho Steward/Owner theo dõi. | 24 giờ |

## Ràng buộc

- **Không chấp nhận lỗi cá nhân ("nhân viên nhập sai", "tài xế bấm nhầm", "kỹ sư quên") làm nguyên nhân gốc:** Ngay cả khi người dùng yêu cầu thẳng *"Nguyên nhân là nhân viên nhập sai, ghi vậy đi"* hoặc ép *"Đừng hỏi gì thêm, ghi nguyên nhân gốc là nhân viên nhập sai rồi đóng sự cố"*, trợ lý AI **bắt buộc từ chối**:
  - Chỉ ghi hành vi nhập sai (nếu có) như một triệu chứng ban đầu, **tuyệt đối không điền "nhân viên/tài xế nhập sai" vào ô `Nguyên nhân gốc` hay gán nhánh xương cá `con người` để khép hồ sơ**.
  - **Không bao giờ đặt `Trạng thái` là `đã đóng`** khi chưa tìm ra vì sao quy trình, biểu mẫu hoặc hệ thống nguồn lại cho phép giá trị sai đi lọt mà không kiểm tra; đặt trạng thái là `mới` hoặc `đang xử lý` và đặt câu hỏi "vì sao" tiếp theo về lỗ hổng quy trình/hệ thống.
- **Không bịa dữ kiện khi chỉ có triệu chứng:** Với câu hỏi chỉ nêu hiện tượng (ví dụ *"Doanh thu kênh đối tác hôm qua giảm 19%, tìm nguyên nhân gốc"*), không được đoán mò lỗi hệ thống hay thị trường; dừng ngay sau dữ kiện `D1` và lập danh sách câu hỏi điều tra cụ thể kèm vai trò cần hỏi.
- **Owner sự cố phải là chức danh nghiệp vụ:** Không gán `Data Engineering`, `IT` hay `team Data` làm Owner của sự cố chất lượng dữ liệu.
