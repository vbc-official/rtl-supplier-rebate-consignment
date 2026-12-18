#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="219"
SKILL_SLUG="rtl-supplier-rebate-consignment"
REPO_URL="https://github.com/vbc-official/rtl-supplier-rebate-consignment.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Hợp đồng Ký gửi / Thỏa thuận Thương mại" "Các điều khoản về quyền sở hữu hàng, chu kỳ đối soát bán hàng, thời hạn trả hàng tồn không bán được và các bậc thưởng Rebate."
  printf '  - %s: %s\n' "Cấu trúc bậc thưởng (Rebate Tiers)" "Mốc doanh số mua vào (Sell-in) hoặc bán ra (Sell-out) theo tháng/quý/năm và % chiết khấu tương ứng từng bậc."
  printf '  - %s: %s\n' "Dữ liệu nhập xuất tồn & Mua hàng" "Số lượng hàng ký gửi nhập vào, số lượng đã bán trong kỳ, số lượng trả lại và tổng giá trị đơn hàng đã mua từ NCC."
  printf '  - %s: %s\n' "Chứng từ hóa đơn liên quan" "Phiếu xuất kho kiêm vận chuyển nội bộ/Phiếu gửi hàng ký gửi và Hóa đơn GTGT đối soát cuối kỳ."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Quy trình quản lý nhập - bán - kiểm kê - trả lại đối với Hàng ký gửi (Consignment SOP)."
  printf '%s\n' "2. [ ] Mẫu Bảng kê đối soát hàng ký gửi định kỳ gửi Nhà cung cấp."
  printf '%s\n' "3. [ ] Bảng theo dõi tiến độ và tính toán Chiết khấu thương mại / Thưởng doanh số (Rebate Tracker)."
  printf '%s\n' "4. [ ] Checklist chứng từ hóa đơn đối với hàng ký gửi và khoản chiết khấu thương mại."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Tách bạch mã kho và quy trình nhập xuất hàng ký gửi"
  printf '   - %s\n' "Tạo kho riêng hoặc gắn thuộc tính 'Hàng Ký gửi (Consignment)' trên phần mềm POS/ERP để tách biệt hoàn toàn với hàng mua đứt (không cộng nhầm vào giá trị tài sản tồn kho công ty)."
  printf '   - %s\n' "Khi nhận hàng ký gửi: lập Biên bản giao nhận/Phiếu nhập kho ký gửi ghi rõ số lượng, giá bán quy định hoặc giá vốn đối soát, chưa ghi nhận công nợ phải trả."
  printf '%s\n' "2. Đối soát sản lượng bán hàng ký gửi và xuất hóa đơn định kỳ"
  printf '   - %s\n' "Cuối kỳ đối soát (tuần/tháng), xuất báo cáo số lượng hàng ký gửi đã bán thực tế (Sell-out) và tồn kho ký gửi còn lại."
  printf '   - %s\n' "Gửi bảng kê đối soát cho NCC xác nhận; NCC xuất Hóa đơn GTGT đúng theo số lượng đã bán để làm căn cứ ghi nhận công nợ và thanh toán; hàng bán không hết trả lại theo thỏa thuận."
  printf '%s\n' "3. Thiết lập bảng theo dõi lũy kế Thưởng doanh số (Rebate Tracker)"
  printf '   - %s\n' "Số hóa toàn bộ các điều khoản thưởng doanh số (Rebate theo bậc lũy tiến hoặc toàn phần), hỗ trợ marketing/trưng bày (Display Fee) của từng NCC vào bảng theo dõi tập trung."
  printf '   - %s\n' "Cập nhật doanh số mua vào/bán ra lũy kế hàng tháng và tính toán khoảng cách còn thiếu để đạt mốc thưởng cao hơn (Gap-to-Next-Tier)."
  printf '%s\n' "4. Tối ưu đặt hàng gần ngưỡng bậc thưởng và chốt số liệu Rebate"
  printf '   - %s\n' "Trước khi kết thúc quý/năm 15 ngày, báo cáo cho bộ phận Mua hàng các NCC sắp chạm mốc thưởng kế tiếp để cân nhắc gom đơn (nếu hàng bán chạy) nhằm hưởng mức chiết khấu cao hơn."
  printf '   - %s\n' "Cuối kỳ, lập Bảng tính Rebate đối chiếu với NCC và thống nhất hình thức chi trả (cấn trừ công nợ, chuyển khoản tiền mặt hoặc trừ bằng hàng hóa)."
  printf '%s\n' "5. Hoàn thiện hóa đơn chiết khấu và hạch toán kế toán"
  printf '   - %s\n' "Yêu cầu NCC xuất hóa đơn điều chỉnh giảm giá/chiết khấu thương mại (hoặc lập biên bản thỏa thuận cấn trừ theo đúng quy định thuế hiện hành) để hạch toán giảm giá vốn/tăng thu nhập khác."
  printf '   - %s\n' "Theo dõi công nợ khoản phải thu Rebate cho đến khi thu hồi đủ tiền hoặc cấn trừ xong."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Công thức đối soát hàng ký gửi: Tồn ký gửi cuối kỳ = Tồn ký gửi đầu kỳ + Nhập ký gửi trong kỳ - Số lượng đã bán (Sell-out) - Số lượng trả lại NCC. Mọi chênh lệch mất mát hàng ký gửi bên nhận phải bồi thường cho NCC theo hợp đồng."
  printf '  * %s\n' "Tính chiết khấu bậc toàn phần (Retroactive Rebate): Khi Doanh số đạt >= Mốc M, Tiền thưởng = Tổng doanh số toàn kỳ * %Thưởng_M."
  printf '  * %s\n' "Tính chiết khấu bậc lũy tiến (Incremental Rebate): Tiền thưởng = Tổng((Doanh số trong từng bậc i) * %Thưởng_i)."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
