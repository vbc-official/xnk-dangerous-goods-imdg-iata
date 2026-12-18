#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="274"
SKILL_SLUG="xnk-dangerous-goods-imdg-iata"
REPO_URL="https://github.com/vbc-official/xnk-dangerous-goods-imdg-iata.git"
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
  printf '  - %s: %s\n' "MSDS / SDS (Material Safety Data Sheet)" "Bản MSDS đầy đủ 16 mục (đặc biệt Mục 14 - Transport Information ghi rõ UN Number, Class, Packing Group)."
  printf '  - %s: %s\n' "Phương thức vận chuyển" "Đường biển (IMDG) hay Đường hàng không (IATA - kiểm soát khắt khe hơn rất nhiều, đặc biệt với pin Lithium)."
  printf '  - %s: %s\n' "Quy cách đóng gói & Trọng lượng" "Loại bao bì (thùng phuy, can nhựa, carton), dung tích mỗi đơn vị và tổng trọng lượng."
  printf '  - %s: %s\n' "Cảng đi / Cảng đến & Quy định chuyển tải" "Tuyến vận chuyển để kiểm tra hãng tàu hoặc cảng trung chuyển có hạn chế nhận nhóm hàng nguy hiểm (Class) đó không."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Checklist kiểm tra MSDS 16 mục (tập trung Mục 2, 3, 9, 14)."
  printf '%s\n' "2. [ ] Hướng dẫn tra cứu mã UN, Class và Packing Group tương ứng yêu cầu bao bì UN."
  printf '%s\n' "3. [ ] Quy trình xin duyệt Booking hàng nguy hiểm (DG) và lập tờ khai DGD."
  printf '%s\n' "4. [ ] Danh mục kiểm tra riêng cho Pin Lithium (UN 38.3) và Khai báo hóa chất Việt Nam."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Kiểm tra và chuẩn hóa MSDS 16 mục theo chuẩn GHS"
  printf '   - %s\n' "Kiểm tra Mục 14 (Transport Information) trên MSDS để xác định: Số UN (UN Number - 4 chữ số), Tên vận chuyển chuẩn (Proper Shipping Name), Nhóm nguy hiểm (Class 1 đến 9) và Nhóm đóng gói (Packing Group I, II, III)."
  printf '   - %s\n' "Nếu MSDS thiếu Mục 14 hoặc quá cũ, yêu cầu nhà sản xuất cập nhật lại đúng chuẩn GHS."
  printf '%s\n' "2. Xác định yêu cầu đóng gói chuẩn UN và dán nhãn cảnh báo"
  printf '   - %s\n' "Sử dụng bao bì đạt chứng nhận UN (UN-certified packaging) tương ứng với Packing Group (I: nguy hiểm cao nhất, II: trung bình, III: thấp)."
  printf '   - %s\n' "Dán đầy đủ nhãn cảnh báo nguy hiểm (Hazard Labels) hình thoi và ký hiệu UN lên 4 mặt thùng/container theo quy chuẩn."
  printf '%s\n' "3. Lập Tờ khai hàng nguy hiểm (Dangerous Goods Declaration - DGD)"
  printf '   - %s\n' "Lập bản DGD (IMO Dangerous Goods Declaration cho đường biển hoặc Shipper's Declaration for Dangerous Goods cho đường Air) có chữ ký của nhân sự đã qua đào tạo chứng chỉ DG."
  printf '   - %s\n' "Gửi MSDS + DGD cho hãng tàu/hãng bay duyệt trước khi đóng hàng (thường mất 2-5 ngày làm việc)."
  printf '%s\n' "4. Kiểm tra điều kiện riêng đối với Pin Lithium và Hóa chất tại Việt Nam"
  printf '   - %s\n' "Với Pin Lithium (UN3480, UN3481, UN3090, UN3091): Bắt buộc phải có báo cáo thử nghiệm UN 38.3 Summary."
  printf '   - %s\n' "Với hóa chất nhập khẩu vào Việt Nam: Kiểm tra danh mục khai báo hóa chất theo Nghị định 113/2017/NĐ-CP và Nghị định 82/2022/NĐ-CP trên Cổng thông tin một cửa."
  printf '%s\n' "5. Đóng hàng an toàn và giám sát bàn giao cảng/sân bay"
  printf '   - %s\n' "Chèn lót, cố định hàng chắc chắn trong container (lashing) và gắn biển báo nguy hiểm (Placards) lên 4 mặt container."
  printf '   - %s\n' "Bàn giao bản cứng DGD và MSDS cho đại lý hãng tàu/hãng bay đúng giờ Cut-off hàng nguy hiểm (thường sớm hơn hàng thường)."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "9 nhóm hàng nguy hiểm (DG Classes): Class 1 (Chất nổ), Class 2 (Chất khí), Class 3 (Chất lỏng dễ cháy), Class 4 (Chất rắn dễ cháy), Class 5 (Chất oxy hóa), Class 6 (Chất độc/lây nhiễm), Class 7 (Phóng xạ), Class 8 (Chất ăn mòn), Class 9 (Nguy hiểm khác - gồm Pin Lithium)."
  printf '  * %s\n' "Khai gian hàng nguy hiểm thành hàng thường (Misdeclaration of DG) bị hãng tàu phạt rất nặng (lên tới 15.000 - 30.000 USD/container) và bị tịch thu hàng."
  printf '  * %s\n' "Nhóm đóng gói (Packing Group): PG I (nguy hiểm cao nhất), PG II (nguy hiểm trung bình), PG III (nguy hiểm thấp) quyết định tiêu chuẩn độ bền bao bì UN."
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
