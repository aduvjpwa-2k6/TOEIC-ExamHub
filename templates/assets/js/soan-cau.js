const questionForm = document.getElementById('question-editor');
const questionType = questionForm.elements.kieu;
const typeHelp = document.getElementById('mo-ta-kieu');
const existingGroup = document.getElementById('nhom-co-san');
const newMaterial = document.getElementById('nhom-moi');
const materialTitle = document.getElementById('tieu-de-ngu-lieu');
const addToGroup = document.getElementById('them-vao-nhom');

function updateQuestionForm() {
    const type = questionType.value;
    const reuseGroup = type === 'nhom-co-san';
    typeHelp.textContent = questionType.selectedOptions[0].dataset.help;
    existingGroup.hidden = existingGroup.disabled = !reuseGroup;
    newMaterial.hidden = newMaterial.disabled = reuseGroup;
    addToGroup.hidden = type === 'don';
    materialTitle.textContent = type === 'nhom-moi' ? 'Ngữ liệu dùng chung cho nhóm' : 'Ngữ liệu cho câu riêng lẻ';
}

questionType.addEventListener('change', updateQuestionForm);
updateQuestionForm();

const rubricSelect = document.getElementById('bo-tieu-chi-cau');
if (rubricSelect) {
    const reload = document.getElementById('tai-bo-tieu-chi');
    const status = document.getElementById('trang-thai-bo-tieu-chi');
    reload.onclick = async () => {
        reload.disabled = true;
        status.hidden = false;
        status.textContent = 'Đang tải danh sách…';
        try {
            const response = await fetch('?trang=de-thi&bo_tieu_chi=1');
            if (!response.ok) throw new Error();
            const sets = await response.json();
            const previous = rubricSelect.value;
            rubricSelect.replaceChildren(new Option('Chọn bộ tiêu chí', ''));
            for (const set of sets) {
                rubricSelect.add(new Option(set.name + ' · ' + set.max_raw + ' điểm', set.id));
            }
            if (sets.some(set => String(set.id) === previous)) rubricSelect.value = previous;
            status.textContent = sets.length ? 'Đã cập nhật danh sách bộ tiêu chí.' : 'Chưa có bộ tiêu chí nào.';
        } catch {
            status.textContent = 'Không tải được bộ tiêu chí. Hãy thử lại.';
        } finally {
            reload.disabled = false;
        }
    };
}
