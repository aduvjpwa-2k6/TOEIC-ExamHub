const rubric = document.getElementById('rubric-editor');
const components = document.getElementById('rubric-components');
const rows = document.getElementById('criteria-rows');
const score = document.getElementById('total-score');
const help = document.getElementById('rubric-mode-help');
const add = document.getElementById('add-criterion');
const points = rubric.elements.toi_da;
const sumError = document.getElementById('tong-diem');
let index = rows.children.length;

function updateRubric() {
    const detailed = rubric.elements.kieu_cham.value === 'chi-tiet';
    components.hidden = !detailed;
    for (const input of rows.querySelectorAll('input, textarea')) {
        input.disabled = !detailed;
    }
    help.textContent = detailed
        ? 'Nhập điểm tối đa của từng tiêu chí. Tổng các mục phải bằng điểm tối đa của bộ.'
        : 'Người chấm nhập một điểm chung cho cả câu.';
    let total = 0;
    for (const input of rows.querySelectorAll('[name$="[diem]"]')) {
        total += Math.round(Number(input.value) * 100);
    }
    const limit = Math.round(Number(points.value) * 100);
    let difference = '';
    if (total < limit) difference = ' · Còn thiếu ' + (limit - total) / 100 + ' điểm';
    if (total > limit) difference = ' · Vượt ' + (total - limit) / 100 + ' điểm';
    score.textContent = 'Đã phân bổ ' + total / 100 + '/' + limit / 100 + ' điểm' + difference;
    score.dataset.complete = String(total === limit && limit > 0);
    return {detailed, total, limit};
}

function clearSumError() {
    sumError.hidden = true;
    sumError.textContent = '';
}

add.addEventListener('click', () => {
    const row = document.getElementById('criterion-template').content.firstElementChild.cloneNode(true);
    let position = 0;
    for (const input of rows.querySelectorAll('[name$="[thu_tu]"]')) {
        position = Math.max(position, Number(input.value));
    }
    for (const input of row.querySelectorAll('[name]')) {
        input.name = input.name.replace('__index__', index);
        if (input.id) input.id = input.id.replace('__index__', index);
    }
    index++;
    row.querySelector('[name$="[thu_tu]"]').value = position + 1;
    rows.append(row);
    row.querySelector('[name$="[ten]"]').focus();
    clearSumError();
    updateRubric();
});

rows.addEventListener('click', event => {
    if (!event.target.matches('.remove-criterion')) return;
    event.target.closest('.rubric-component').remove();
    add.focus();
    clearSumError();
    updateRubric();
});
rubric.addEventListener('input', event => {
    if (event.target.matches('[name="toi_da"], [name="kieu_cham"], [name$="[diem]"]')) {
        clearSumError();
    }
    updateRubric();
});

rubric.addEventListener('submit', event => {
    if (event.submitter?.value === 'xoa') return;
    const {detailed, total, limit} = updateRubric();
    if (!detailed || (limit > 0 && total === limit)) return;
    event.preventDefault();
    sumError.textContent = rows.children.length
        ? 'Tổng điểm các tiêu chí phải bằng điểm tối đa của bộ. Hãy chỉnh phần điểm rồi lưu lại.'
        : 'Hãy thêm ít nhất một tiêu chí hoặc chọn Chấm tổng thể.';
    sumError.hidden = false;
    sumError.focus();
});

updateRubric();
if (rubric.dataset.loi) {
    const field = document.getElementById(rubric.dataset.loi);
    if (field) {
        if (field !== sumError) {
            field.setAttribute('aria-invalid', 'true');
            field.setAttribute('aria-describedby', 'rubric-save-error');
            field.addEventListener('input', () => {
                field.removeAttribute('aria-invalid');
                field.removeAttribute('aria-describedby');
            }, {once: true});
        }
        field.focus();
    }
}
