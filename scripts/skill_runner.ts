import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
  "id": "219",
  "slug": "rtl-supplier-rebate-consignment",
  "title": "Quản lý hàng ký gửi (Consignment) và chiết khấu thưởng doanh số NCC",
  "description": "Thiết lập hệ thống theo dõi tồn kho, đối soát bán hàng và thanh toán đối với hàng ký gửi (bán bao nhiêu trả tiền bấy nhiêu) cũng như tính toán, thu hồi các khoản chiết khấu thương mại, thưởng doanh số (Rebate) từ nhà cung cấp.",
  "category": "Bán lẻ, POS, Kho vận & Chuỗi cung ứng",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Hợp đồng Ký gửi / Thỏa thuận Thương mại",
      "detail": "Các điều khoản về quyền sở hữu hàng, chu kỳ đối soát bán hàng, thời hạn trả hàng tồn không bán được và các bậc thưởng Rebate."
    },
    {
      "field": "Cấu trúc bậc thưởng (Rebate Tiers)",
      "detail": "Mốc doanh số mua vào (Sell-in) hoặc bán ra (Sell-out) theo tháng/quý/năm và % chiết khấu tương ứng từng bậc."
    },
    {
      "field": "Dữ liệu nhập xuất tồn & Mua hàng",
      "detail": "Số lượng hàng ký gửi nhập vào, số lượng đã bán trong kỳ, số lượng trả lại và tổng giá trị đơn hàng đã mua từ NCC."
    },
    {
      "field": "Chứng từ hóa đơn liên quan",
      "detail": "Phiếu xuất kho kiêm vận chuyển nội bộ/Phiếu gửi hàng ký gửi và Hóa đơn GTGT đối soát cuối kỳ."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Tách bạch mã kho và quy trình nhập xuất hàng ký gửi",
      "actions": [
        "Tạo kho riêng hoặc gắn thuộc tính 'Hàng Ký gửi (Consignment)' trên phần mềm POS/ERP để tách biệt hoàn toàn với hàng mua đứt (không cộng nhầm vào giá trị tài sản tồn kho công ty).",
        "Khi nhận hàng ký gửi: lập Biên bản giao nhận/Phiếu nhập kho ký gửi ghi rõ số lượng, giá bán quy định hoặc giá vốn đối soát, chưa ghi nhận công nợ phải trả."
      ]
    },
    {
      "stepTitle": "Đối soát sản lượng bán hàng ký gửi và xuất hóa đơn định kỳ",
      "actions": [
        "Cuối kỳ đối soát (tuần/tháng), xuất báo cáo số lượng hàng ký gửi đã bán thực tế (Sell-out) và tồn kho ký gửi còn lại.",
        "Gửi bảng kê đối soát cho NCC xác nhận; NCC xuất Hóa đơn GTGT đúng theo số lượng đã bán để làm căn cứ ghi nhận công nợ và thanh toán; hàng bán không hết trả lại theo thỏa thuận."
      ]
    },
    {
      "stepTitle": "Thiết lập bảng theo dõi lũy kế Thưởng doanh số (Rebate Tracker)",
      "actions": [
        "Số hóa toàn bộ các điều khoản thưởng doanh số (Rebate theo bậc lũy tiến hoặc toàn phần), hỗ trợ marketing/trưng bày (Display Fee) của từng NCC vào bảng theo dõi tập trung.",
        "Cập nhật doanh số mua vào/bán ra lũy kế hàng tháng và tính toán khoảng cách còn thiếu để đạt mốc thưởng cao hơn (Gap-to-Next-Tier)."
      ]
    },
    {
      "stepTitle": "Tối ưu đặt hàng gần ngưỡng bậc thưởng và chốt số liệu Rebate",
      "actions": [
        "Trước khi kết thúc quý/năm 15 ngày, báo cáo cho bộ phận Mua hàng các NCC sắp chạm mốc thưởng kế tiếp để cân nhắc gom đơn (nếu hàng bán chạy) nhằm hưởng mức chiết khấu cao hơn.",
        "Cuối kỳ, lập Bảng tính Rebate đối chiếu với NCC và thống nhất hình thức chi trả (cấn trừ công nợ, chuyển khoản tiền mặt hoặc trừ bằng hàng hóa)."
      ]
    },
    {
      "stepTitle": "Hoàn thiện hóa đơn chiết khấu và hạch toán kế toán",
      "actions": [
        "Yêu cầu NCC xuất hóa đơn điều chỉnh giảm giá/chiết khấu thương mại (hoặc lập biên bản thỏa thuận cấn trừ theo đúng quy định thuế hiện hành) để hạch toán giảm giá vốn/tăng thu nhập khác.",
        "Theo dõi công nợ khoản phải thu Rebate cho đến khi thu hồi đủ tiền hoặc cấn trừ xong."
      ]
    }
  ],
  "rules": [
    "Công thức đối soát hàng ký gửi: Tồn ký gửi cuối kỳ = Tồn ký gửi đầu kỳ + Nhập ký gửi trong kỳ - Số lượng đã bán (Sell-out) - Số lượng trả lại NCC. Mọi chênh lệch mất mát hàng ký gửi bên nhận phải bồi thường cho NCC theo hợp đồng.",
    "Tính chiết khấu bậc toàn phần (Retroactive Rebate): Khi Doanh số đạt >= Mốc M, Tiền thưởng = Tổng doanh số toàn kỳ * %Thưởng_M.",
    "Tính chiết khấu bậc lũy tiến (Incremental Rebate): Tiền thưởng = Tổng((Doanh số trong từng bậc i) * %Thưởng_i)."
  ],
  "pitfalls": [
    "Trộn lẫn hàng ký gửi với hàng mua đứt trên cùng một mã kho khiến báo cáo tài chính ghi nhận sai giá trị hàng tồn kho và công nợ phải trả.",
    "Quên theo dõi tiến độ doanh số nên đến cuối năm bị thiếu vài triệu đồng để đạt mốc thưởng 3-5% trên tổng doanh số cả năm.",
    "Nhận tiền thưởng/chiết khấu từ NCC nhưng không lập chứng từ hóa đơn điều chỉnh đúng quy định dẫn đến rủi ro bị truy thu thuế khi thanh tra."
  ],
  "checklist": [
    "Quy trình quản lý nhập - bán - kiểm kê - trả lại đối với Hàng ký gửi (Consignment SOP).",
    "Mẫu Bảng kê đối soát hàng ký gửi định kỳ gửi Nhà cung cấp.",
    "Bảng theo dõi tiến độ và tính toán Chiết khấu thương mại / Thưởng doanh số (Rebate Tracker).",
    "Checklist chứng từ hóa đơn đối với hàng ký gửi và khoản chiết khấu thương mại."
  ]
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
