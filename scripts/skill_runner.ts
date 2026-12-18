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
  "id": "274",
  "slug": "xnk-dangerous-goods-imdg-iata",
  "title": "Quy chuẩn đóng gói, MSDS và khai báo hàng nguy hiểm (IMDG/IATA)",
  "description": "Hướng dẫn đọc hiểu Bảng chỉ dẫn an toàn hóa chất (MSDS - 16 mục), phân loại 9 nhóm hàng nguy hiểm theo Bộ luật IMDG (đường biển) và IATA DGR (đường hàng không), chuẩn hóa bao bì UN và khai báo DG Declaration.",
  "category": "Xuất Nhập Khẩu, Hải quan & Logistics",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "MSDS / SDS (Material Safety Data Sheet)",
      "detail": "Bản MSDS đầy đủ 16 mục (đặc biệt Mục 14 - Transport Information ghi rõ UN Number, Class, Packing Group)."
    },
    {
      "field": "Phương thức vận chuyển",
      "detail": "Đường biển (IMDG) hay Đường hàng không (IATA - kiểm soát khắt khe hơn rất nhiều, đặc biệt với pin Lithium)."
    },
    {
      "field": "Quy cách đóng gói & Trọng lượng",
      "detail": "Loại bao bì (thùng phuy, can nhựa, carton), dung tích mỗi đơn vị và tổng trọng lượng."
    },
    {
      "field": "Cảng đi / Cảng đến & Quy định chuyển tải",
      "detail": "Tuyến vận chuyển để kiểm tra hãng tàu hoặc cảng trung chuyển có hạn chế nhận nhóm hàng nguy hiểm (Class) đó không."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Kiểm tra và chuẩn hóa MSDS 16 mục theo chuẩn GHS",
      "actions": [
        "Kiểm tra Mục 14 (Transport Information) trên MSDS để xác định: Số UN (UN Number - 4 chữ số), Tên vận chuyển chuẩn (Proper Shipping Name), Nhóm nguy hiểm (Class 1 đến 9) và Nhóm đóng gói (Packing Group I, II, III).",
        "Nếu MSDS thiếu Mục 14 hoặc quá cũ, yêu cầu nhà sản xuất cập nhật lại đúng chuẩn GHS."
      ]
    },
    {
      "stepTitle": "Xác định yêu cầu đóng gói chuẩn UN và dán nhãn cảnh báo",
      "actions": [
        "Sử dụng bao bì đạt chứng nhận UN (UN-certified packaging) tương ứng với Packing Group (I: nguy hiểm cao nhất, II: trung bình, III: thấp).",
        "Dán đầy đủ nhãn cảnh báo nguy hiểm (Hazard Labels) hình thoi và ký hiệu UN lên 4 mặt thùng/container theo quy chuẩn."
      ]
    },
    {
      "stepTitle": "Lập Tờ khai hàng nguy hiểm (Dangerous Goods Declaration - DGD)",
      "actions": [
        "Lập bản DGD (IMO Dangerous Goods Declaration cho đường biển hoặc Shipper's Declaration for Dangerous Goods cho đường Air) có chữ ký của nhân sự đã qua đào tạo chứng chỉ DG.",
        "Gửi MSDS + DGD cho hãng tàu/hãng bay duyệt trước khi đóng hàng (thường mất 2-5 ngày làm việc)."
      ]
    },
    {
      "stepTitle": "Kiểm tra điều kiện riêng đối với Pin Lithium và Hóa chất tại Việt Nam",
      "actions": [
        "Với Pin Lithium (UN3480, UN3481, UN3090, UN3091): Bắt buộc phải có báo cáo thử nghiệm UN 38.3 Summary.",
        "Với hóa chất nhập khẩu vào Việt Nam: Kiểm tra danh mục khai báo hóa chất theo Nghị định 113/2017/NĐ-CP và Nghị định 82/2022/NĐ-CP trên Cổng thông tin một cửa."
      ]
    },
    {
      "stepTitle": "Đóng hàng an toàn và giám sát bàn giao cảng/sân bay",
      "actions": [
        "Chèn lót, cố định hàng chắc chắn trong container (lashing) và gắn biển báo nguy hiểm (Placards) lên 4 mặt container.",
        "Bàn giao bản cứng DGD và MSDS cho đại lý hãng tàu/hãng bay đúng giờ Cut-off hàng nguy hiểm (thường sớm hơn hàng thường)."
      ]
    }
  ],
  "rules": [
    "9 nhóm hàng nguy hiểm (DG Classes): Class 1 (Chất nổ), Class 2 (Chất khí), Class 3 (Chất lỏng dễ cháy), Class 4 (Chất rắn dễ cháy), Class 5 (Chất oxy hóa), Class 6 (Chất độc/lây nhiễm), Class 7 (Phóng xạ), Class 8 (Chất ăn mòn), Class 9 (Nguy hiểm khác - gồm Pin Lithium).",
    "Khai gian hàng nguy hiểm thành hàng thường (Misdeclaration of DG) bị hãng tàu phạt rất nặng (lên tới 15.000 - 30.000 USD/container) và bị tịch thu hàng.",
    "Nhóm đóng gói (Packing Group): PG I (nguy hiểm cao nhất), PG II (nguy hiểm trung bình), PG III (nguy hiểm thấp) quyết định tiêu chuẩn độ bền bao bì UN."
  ],
  "pitfalls": [
    "Gửi hàng có chứa pin Lithium (loa bluetooth, thiết bị cầm tay) hoặc nam châm qua đường hàng không nhưng khai là hàng thường, bị máy soi an ninh sân bay giữ lại và phạt.",
    "Dùng MSDS tự viết sơ sài thiếu thông tin Mục 14 (UN Number/Packing Group) khiến hãng tàu từ chối cấp Booking.",
    "Quên làm thủ tục Khai báo hóa chất nhập khẩu trên hệ thống Một cửa trước khi thông quan tại Việt Nam."
  ],
  "checklist": [
    "Checklist kiểm tra MSDS 16 mục (tập trung Mục 2, 3, 9, 14).",
    "Hướng dẫn tra cứu mã UN, Class và Packing Group tương ứng yêu cầu bao bì UN.",
    "Quy trình xin duyệt Booking hàng nguy hiểm (DG) và lập tờ khai DGD.",
    "Danh mục kiểm tra riêng cho Pin Lithium (UN 38.3) và Khai báo hóa chất Việt Nam."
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
