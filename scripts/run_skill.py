#!/usr/bin/env python3
"""Python runner and input validator for xnk-dangerous-goods-imdg-iata."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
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
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
