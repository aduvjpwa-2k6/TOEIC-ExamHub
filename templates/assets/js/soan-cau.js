const fields = document.getElementById('question-fields');
const template = document.getElementById('question-template');
const add = document.getElementById('add-question');
let questionIndex = fields.children.length;

if (add) {
    add.onclick = () => {
        const field = template.content.firstElementChild.cloneNode(true);
        field.querySelector('legend').textContent = 'Câu ' + (fields.children.length + 1);
        field.querySelectorAll('[name]').forEach(input => {
            input.name = input.name.replace('__index__', questionIndex);
        });
        questionIndex++;
        const remove = document.createElement('button');
        remove.type = 'button';
        remove.className = 'cancel';
        remove.textContent = 'Bỏ vùng câu hỏi mới';
        remove.onclick = () => {
            field.remove();
            Array.from(fields.children).forEach((row, i) => {
                row.querySelector('legend').textContent = 'Câu ' + (i + 1);
            });
            add.focus();
        };
        field.append(remove);
        fields.append(field);
        field.querySelector('textarea').focus();
    };
}

const reload = document.getElementById('reload-question-rubrics');
if (reload) {
    reload.onclick = async () => {
        const status = document.getElementById('question-rubric-status');
        reload.disabled = true;
        status.textContent = 'Đang tải bộ tiêu chí…';
        try {
            const response = await fetch('?trang=de-thi&bo_tieu_chi=1');
            if (!response.ok) throw new Error();
            const sets = await response.json();
            for (const select of document.querySelectorAll('.question-rubric')) {
                const selected = select.value;
                select.replaceChildren(new Option('Chọn bộ tiêu chí', ''));
                for (const set of sets) select.add(new Option(set.name + ' · ' + set.max_raw + ' điểm', set.id));
                select.value = selected;
            }
            status.textContent = sets.length ? 'Đã tải lại bộ tiêu chí.' : 'Chưa có bộ tiêu chí.';
        } catch {
            status.textContent = 'Không tải được bộ tiêu chí. Hãy thử lại.';
        } finally {
            reload.disabled = false;
        }
    };
}
