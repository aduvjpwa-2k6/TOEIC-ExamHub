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
    const mode = rubric.elements.kieu_cham.value;
    const average = mode === 'trung-binh';
    const detailed = mode === 'chi-tiet' || average;
    components.hidden = !detailed;
    for (const input of rows.querySelectorAll('input, textarea')) {
        input.disabled = !detailed;
    }
    const instructions = {
        'tong-the': 'Người chấm nhập một điểm chung cho cả câu.',
        'theo-muc': 'Người chấm chọn một mức điểm nguyên cho cả câu.',
        'chi-tiet': 'Tổng các mục phải bằng điểm tối đa của bộ.',
        'trung-binh': 'Từng tiêu chí dùng cùng thang điểm nguyên. Điểm câu là trung bình các mức.'
    };
    help.textContent = instructions[mode];
    points.step = average || mode === 'theo-muc' ? '1' : '0.01';
    points.min = points.step;
    const maxima = [...rows.querySelectorAll('[name$="[diem]"]')];
    let total = 0;
    for (const input of maxima) {
        input.step = average ? '1' : '0.01';
        input.min = input.step;
        total += Math.round(Number(input.value) * 100);
    }
    const limit = Math.round(Number(points.value) * 100);
    if (average) {
        const complete = limit > 0 && maxima.length >= 2 && maxima.every(input => Number(input.value) * 100 === limit);
        score.textContent = complete ? 'Mỗi tiêu chí tối đa ' + limit / 100 + ' điểm.'
            : 'Cần ít nhất hai tiêu chí có điểm tối đa bằng điểm tối đa của bộ.';
        return {detailed, complete, average};
    }
    let difference = '';
    if (total < limit) difference = ' · Còn thiếu ' + (limit - total) / 100 + ' điểm';
    if (total > limit) difference = ' · Vượt ' + (total - limit) / 100 + ' điểm';
    score.textContent = 'Đã phân bổ ' + total / 100 + '/' + limit / 100 + ' điểm' + difference;
    return {detailed, complete: total === limit && limit > 0, average};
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
    const {detailed, complete, average} = updateRubric();
    if (!detailed || complete) return;
    event.preventDefault();
    sumError.textContent = average ? 'Cần ít nhất hai tiêu chí có cùng thang điểm với bộ.' : rows.children.length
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
