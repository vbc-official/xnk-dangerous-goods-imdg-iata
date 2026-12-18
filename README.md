# Quy chuẩn đóng gói, MSDS và khai báo hàng nguy hiểm (IMDG/IATA)

> **Nhóm chuyên môn:** Xuất Nhập Khẩu, Hải quan & Logistics | **Kho độc lập:** `vbc-official/xnk-dangerous-goods-imdg-iata` | **Giấy phép:** MIT

Hướng dẫn đọc hiểu Bảng chỉ dẫn an toàn hóa chất (MSDS - 16 mục), phân loại 9 nhóm hàng nguy hiểm theo Bộ luật IMDG (đường biển) và IATA DGR (đường hàng không), chuẩn hóa bao bì UN và khai báo DG Declaration.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Quy chuẩn đóng gói, MSDS và khai báo hàng nguy hiểm (IMDG/IATA)** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Khi xuất khẩu hoặc nhập khẩu hóa chất, pin Lithium, sơn, dung môi, bình xịt khí nén, mỹ phẩm có cồn, hoặc phân bón.
- Khi hãng tàu hoặc hãng hàng không yêu cầu nộp MSDS để xét duyệt Booking hàng nguy hiểm (DG).
- Khi cần phân biệt hàng nguy hiểm (Dangerous Goods) với hàng hóa thông thường hoặc hàng miễn trừ số lượng giới hạn (Limited Quantity).

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `xnk-dangerous-goods-imdg-iata` để thực hiện: Quy chuẩn đóng gói, MSDS và khai báo hàng nguy hiểm (IMDG/IATA)."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Quy chuẩn đóng gói, MSDS và khai báo hàng nguy hiểm (IMDG/IATA)."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Quy chuẩn đóng gói, MSDS và khai báo hàng nguy hiểm (IMDG/IATA)."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Bộ luật Hàng hải Quốc tế về Hàng nguy hiểm (IMDG Code) của Tổ chức Hàng hải Quốc tế (IMO).
- Quy định về Hàng nguy hiểm của Hiệp hội Vận tải Hàng không Quốc tế (IATA DGR).
- Hệ thống hài hòa toàn cầu về phân loại và ghi nhãn hóa chất (GHS) cho MSDS 16 mục.

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **MSDS / SDS (Material Safety Data Sheet)** | Bản MSDS đầy đủ 16 mục (đặc biệt Mục 14 - Transport Information ghi rõ UN Number, Class, Packing Group). |
| **Phương thức vận chuyển** | Đường biển (IMDG) hay Đường hàng không (IATA - kiểm soát khắt khe hơn rất nhiều, đặc biệt với pin Lithium). |
| **Quy cách đóng gói & Trọng lượng** | Loại bao bì (thùng phuy, can nhựa, carton), dung tích mỗi đơn vị và tổng trọng lượng. |
| **Cảng đi / Cảng đến & Quy định chuyển tải** | Tuyến vận chuyển để kiểm tra hãng tàu hoặc cảng trung chuyển có hạn chế nhận nhóm hàng nguy hiểm (Class) đó không. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "MSDS / SDS (Material Safety Data Sheet)": "<Bản MSDS đầy đủ 16 mục (đặc biệt Mục 14 - Transp>",
  "Phương thức vận chuyển": "<Đường biển (IMDG) hay Đường hàng không (IATA - k>",
  "Quy cách đóng gói & Trọng lượng": "<Loại bao bì (thùng phuy, can nhựa, carton), dung>",
  "Cảng đi / Cảng đến & Quy định chuyển tải": "<Tuyến vận chuyển để kiểm tra hãng tàu hoặc cảng >"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Kiểm tra và chuẩn hóa MSDS 16 mục theo chuẩn GHS
  - Kiểm tra Mục 14 (Transport Information) trên MSDS để xác định: Số UN (UN Number - 4 chữ số), Tên vận chuyển chuẩn (Proper Shipping Name), Nhóm nguy hiểm (Class 1 đến 9) và Nhóm đóng gói (Packing Group I, II, III).
  - Nếu MSDS thiếu Mục 14 hoặc quá cũ, yêu cầu nhà sản xuất cập nhật lại đúng chuẩn GHS.

### Bước 2: Xác định yêu cầu đóng gói chuẩn UN và dán nhãn cảnh báo
  - Sử dụng bao bì đạt chứng nhận UN (UN-certified packaging) tương ứng với Packing Group (I: nguy hiểm cao nhất, II: trung bình, III: thấp).
  - Dán đầy đủ nhãn cảnh báo nguy hiểm (Hazard Labels) hình thoi và ký hiệu UN lên 4 mặt thùng/container theo quy chuẩn.

### Bước 3: Lập Tờ khai hàng nguy hiểm (Dangerous Goods Declaration - DGD)
  - Lập bản DGD (IMO Dangerous Goods Declaration cho đường biển hoặc Shipper's Declaration for Dangerous Goods cho đường Air) có chữ ký của nhân sự đã qua đào tạo chứng chỉ DG.
  - Gửi MSDS + DGD cho hãng tàu/hãng bay duyệt trước khi đóng hàng (thường mất 2-5 ngày làm việc).

### Bước 4: Kiểm tra điều kiện riêng đối với Pin Lithium và Hóa chất tại Việt Nam
  - Với Pin Lithium (UN3480, UN3481, UN3090, UN3091): Bắt buộc phải có báo cáo thử nghiệm UN 38.3 Summary.
  - Với hóa chất nhập khẩu vào Việt Nam: Kiểm tra danh mục khai báo hóa chất theo Nghị định 113/2017/NĐ-CP và Nghị định 82/2022/NĐ-CP trên Cổng thông tin một cửa.

### Bước 5: Đóng hàng an toàn và giám sát bàn giao cảng/sân bay
  - Chèn lót, cố định hàng chắc chắn trong container (lashing) và gắn biển báo nguy hiểm (Placards) lên 4 mặt container.
  - Bàn giao bản cứng DGD và MSDS cho đại lý hãng tàu/hãng bay đúng giờ Cut-off hàng nguy hiểm (thường sớm hơn hàng thường).

## 6. Công thức, Định mức & Quy tắc kiểm soát

- 9 nhóm hàng nguy hiểm (DG Classes): Class 1 (Chất nổ), Class 2 (Chất khí), Class 3 (Chất lỏng dễ cháy), Class 4 (Chất rắn dễ cháy), Class 5 (Chất oxy hóa), Class 6 (Chất độc/lây nhiễm), Class 7 (Phóng xạ), Class 8 (Chất ăn mòn), Class 9 (Nguy hiểm khác - gồm Pin Lithium).
- Khai gian hàng nguy hiểm thành hàng thường (Misdeclaration of DG) bị hãng tàu phạt rất nặng (lên tới 15.000 - 30.000 USD/container) và bị tịch thu hàng.
- Nhóm đóng gói (Packing Group): PG I (nguy hiểm cao nhất), PG II (nguy hiểm trung bình), PG III (nguy hiểm thấp) quyết định tiêu chuẩn độ bền bao bì UN.

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Gửi hàng có chứa pin Lithium (loa bluetooth, thiết bị cầm tay) hoặc nam châm qua đường hàng không nhưng khai là hàng thường, bị máy soi an ninh sân bay giữ lại và phạt.
- [!] Dùng MSDS tự viết sơ sài thiếu thông tin Mục 14 (UN Number/Packing Group) khiến hãng tàu từ chối cấp Booking.
- [!] Quên làm thủ tục Khai báo hóa chất nhập khẩu trên hệ thống Một cửa trước khi thông quan tại Việt Nam.

### Checklist đầu ra bắt buộc
- [ ] Checklist kiểm tra MSDS 16 mục (tập trung Mục 2, 3, 9, 14).
- [ ] Hướng dẫn tra cứu mã UN, Class và Packing Group tương ứng yêu cầu bao bì UN.
- [ ] Quy trình xin duyệt Booking hàng nguy hiểm (DG) và lập tờ khai DGD.
- [ ] Danh mục kiểm tra riêng cho Pin Lithium (UN 38.3) và Khai báo hóa chất Việt Nam.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/xnk-dangerous-goods-imdg-iata.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\xnk-dangerous-goods-imdg-iata` (Windows) hoặc `~/.gemini/config/plugins/xnk-dangerous-goods-imdg-iata` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/xnk-dangerous-goods-imdg-iata/` vào `.agents/skills/xnk-dangerous-goods-imdg-iata` hoặc `.claude/skills/xnk-dangerous-goods-imdg-iata`.

### Cấu trúc tệp trong Repository
```text
xnk-dangerous-goods-imdg-iata/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/xnk-dangerous-goods-imdg-iata/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
