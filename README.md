# Quản lý hàng ký gửi (Consignment) và chiết khấu thưởng doanh số NCC

> **Nhóm chuyên môn:** Bán lẻ, POS, Kho vận & Chuỗi cung ứng | **Kho độc lập:** `vbc-official/rtl-supplier-rebate-consignment` | **Giấy phép:** MIT

Thiết lập hệ thống theo dõi tồn kho, đối soát bán hàng và thanh toán đối với hàng ký gửi (bán bao nhiêu trả tiền bấy nhiêu) cũng như tính toán, thu hồi các khoản chiết khấu thương mại, thưởng doanh số (Rebate) từ nhà cung cấp.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Quản lý hàng ký gửi (Consignment) và chiết khấu thưởng doanh số NCC** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Doanh nghiệp nhận hàng ký gửi từ nhà cung cấp hoặc gửi hàng ký gửi tại các đại lý/cửa hàng đối tác nhưng không theo dõi tách bạch với hàng mua đứt.
- Cuối quý/cuối năm bỏ sót tiền thưởng đạt doanh số (Volume Rebate), hỗ trợ trưng bày hoặc không biết chính xác mức chiết khấu đạt được để cấn trừ công nợ.
- Cần hạch toán đúng bản chất kế toán và thuế GTGT cho hàng ký gửi và khoản chiết khấu thương mại.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `rtl-supplier-rebate-consignment` để thực hiện: Quản lý hàng ký gửi (Consignment) và chiết khấu thưởng doanh số NCC."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Quản lý hàng ký gửi (Consignment) và chiết khấu thưởng doanh số NCC."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Quản lý hàng ký gửi (Consignment) và chiết khấu thưởng doanh số NCC."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Luật Thương mại 2005 (Mục 3 Chương V về Giao nhận đại lý/ký gửi hàng hóa) và Bộ luật Dân sự 2015.
- Thông tư 200/2014/TT-BTC và Nghị định 123/2020/NĐ-CP (Nghị định 70/2025/NĐ-CP) về xuất hóa đơn khi bán hàng ký gửi và lập hóa đơn điều chỉnh/hóa đơn chiết khấu thương mại.
- Chuẩn mực kế toán VAS 02 (hàng nhận giữ hộ/ký gửi theo dõi ngoài bảng cân đối hoặc tài khoản theo dõi riêng, không ghi nhận là tài sản sở hữu của bên nhận ký gửi).

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Hợp đồng Ký gửi / Thỏa thuận Thương mại** | Các điều khoản về quyền sở hữu hàng, chu kỳ đối soát bán hàng, thời hạn trả hàng tồn không bán được và các bậc thưởng Rebate. |
| **Cấu trúc bậc thưởng (Rebate Tiers)** | Mốc doanh số mua vào (Sell-in) hoặc bán ra (Sell-out) theo tháng/quý/năm và % chiết khấu tương ứng từng bậc. |
| **Dữ liệu nhập xuất tồn & Mua hàng** | Số lượng hàng ký gửi nhập vào, số lượng đã bán trong kỳ, số lượng trả lại và tổng giá trị đơn hàng đã mua từ NCC. |
| **Chứng từ hóa đơn liên quan** | Phiếu xuất kho kiêm vận chuyển nội bộ/Phiếu gửi hàng ký gửi và Hóa đơn GTGT đối soát cuối kỳ. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Hợp đồng Ký gửi / Thỏa thuận Thương mại": "<Các điều khoản về quyền sở hữu hàng, chu kỳ đối >",
  "Cấu trúc bậc thưởng (Rebate Tiers)": "<Mốc doanh số mua vào (Sell-in) hoặc bán ra (Sell>",
  "Dữ liệu nhập xuất tồn & Mua hàng": "<Số lượng hàng ký gửi nhập vào, số lượng đã bán t>",
  "Chứng từ hóa đơn liên quan": "<Phiếu xuất kho kiêm vận chuyển nội bộ/Phiếu gửi >"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Tách bạch mã kho và quy trình nhập xuất hàng ký gửi
  - Tạo kho riêng hoặc gắn thuộc tính 'Hàng Ký gửi (Consignment)' trên phần mềm POS/ERP để tách biệt hoàn toàn với hàng mua đứt (không cộng nhầm vào giá trị tài sản tồn kho công ty).
  - Khi nhận hàng ký gửi: lập Biên bản giao nhận/Phiếu nhập kho ký gửi ghi rõ số lượng, giá bán quy định hoặc giá vốn đối soát, chưa ghi nhận công nợ phải trả.

### Bước 2: Đối soát sản lượng bán hàng ký gửi và xuất hóa đơn định kỳ
  - Cuối kỳ đối soát (tuần/tháng), xuất báo cáo số lượng hàng ký gửi đã bán thực tế (Sell-out) và tồn kho ký gửi còn lại.
  - Gửi bảng kê đối soát cho NCC xác nhận; NCC xuất Hóa đơn GTGT đúng theo số lượng đã bán để làm căn cứ ghi nhận công nợ và thanh toán; hàng bán không hết trả lại theo thỏa thuận.

### Bước 3: Thiết lập bảng theo dõi lũy kế Thưởng doanh số (Rebate Tracker)
  - Số hóa toàn bộ các điều khoản thưởng doanh số (Rebate theo bậc lũy tiến hoặc toàn phần), hỗ trợ marketing/trưng bày (Display Fee) của từng NCC vào bảng theo dõi tập trung.
  - Cập nhật doanh số mua vào/bán ra lũy kế hàng tháng và tính toán khoảng cách còn thiếu để đạt mốc thưởng cao hơn (Gap-to-Next-Tier).

### Bước 4: Tối ưu đặt hàng gần ngưỡng bậc thưởng và chốt số liệu Rebate
  - Trước khi kết thúc quý/năm 15 ngày, báo cáo cho bộ phận Mua hàng các NCC sắp chạm mốc thưởng kế tiếp để cân nhắc gom đơn (nếu hàng bán chạy) nhằm hưởng mức chiết khấu cao hơn.
  - Cuối kỳ, lập Bảng tính Rebate đối chiếu với NCC và thống nhất hình thức chi trả (cấn trừ công nợ, chuyển khoản tiền mặt hoặc trừ bằng hàng hóa).

### Bước 5: Hoàn thiện hóa đơn chiết khấu và hạch toán kế toán
  - Yêu cầu NCC xuất hóa đơn điều chỉnh giảm giá/chiết khấu thương mại (hoặc lập biên bản thỏa thuận cấn trừ theo đúng quy định thuế hiện hành) để hạch toán giảm giá vốn/tăng thu nhập khác.
  - Theo dõi công nợ khoản phải thu Rebate cho đến khi thu hồi đủ tiền hoặc cấn trừ xong.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Công thức đối soát hàng ký gửi: Tồn ký gửi cuối kỳ = Tồn ký gửi đầu kỳ + Nhập ký gửi trong kỳ - Số lượng đã bán (Sell-out) - Số lượng trả lại NCC. Mọi chênh lệch mất mát hàng ký gửi bên nhận phải bồi thường cho NCC theo hợp đồng.
- Tính chiết khấu bậc toàn phần (Retroactive Rebate): Khi Doanh số đạt >= Mốc M, Tiền thưởng = Tổng doanh số toàn kỳ * %Thưởng_M.
- Tính chiết khấu bậc lũy tiến (Incremental Rebate): Tiền thưởng = Tổng((Doanh số trong từng bậc i) * %Thưởng_i).

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Trộn lẫn hàng ký gửi với hàng mua đứt trên cùng một mã kho khiến báo cáo tài chính ghi nhận sai giá trị hàng tồn kho và công nợ phải trả.
- [!] Quên theo dõi tiến độ doanh số nên đến cuối năm bị thiếu vài triệu đồng để đạt mốc thưởng 3-5% trên tổng doanh số cả năm.
- [!] Nhận tiền thưởng/chiết khấu từ NCC nhưng không lập chứng từ hóa đơn điều chỉnh đúng quy định dẫn đến rủi ro bị truy thu thuế khi thanh tra.

### Checklist đầu ra bắt buộc
- [ ] Quy trình quản lý nhập - bán - kiểm kê - trả lại đối với Hàng ký gửi (Consignment SOP).
- [ ] Mẫu Bảng kê đối soát hàng ký gửi định kỳ gửi Nhà cung cấp.
- [ ] Bảng theo dõi tiến độ và tính toán Chiết khấu thương mại / Thưởng doanh số (Rebate Tracker).
- [ ] Checklist chứng từ hóa đơn đối với hàng ký gửi và khoản chiết khấu thương mại.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/rtl-supplier-rebate-consignment.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\rtl-supplier-rebate-consignment` (Windows) hoặc `~/.gemini/config/plugins/rtl-supplier-rebate-consignment` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/rtl-supplier-rebate-consignment/` vào `.agents/skills/rtl-supplier-rebate-consignment` hoặc `.claude/skills/rtl-supplier-rebate-consignment`.

### Cấu trúc tệp trong Repository
```text
rtl-supplier-rebate-consignment/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/rtl-supplier-rebate-consignment/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
