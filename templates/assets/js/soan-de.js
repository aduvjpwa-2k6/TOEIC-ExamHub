(() => {
    const byId = id => document.getElementById(id);
    const [chosen, sets, skills, parts] = JSON.parse(byId('test-data').textContent);
    const dialog = byId('picker');
    const rubrics = byId('rubrics');
    const search = byId('search');
    const size = 10;
    let current = 1;
    let request = 0;
    let filters;
    let rubricQuestions = [];
    const rubricDraft = new Map();

    function element(tag, text = '') {
        const node = document.createElement(tag);
        node.textContent = text;
        return node;
    }

    function button(text, click) {
        const node = element('button', text);
        node.type = 'button';
        node.className = 'cancel';
        node.onclick = click;
        return node;
    }

    function pages(id, page, more, go) {
        const bar = byId(id);
        bar.replaceChildren();
        if (page === 1 && !more) return;
        if (page > 1) bar.append(button('Trang trước', () => go(page - 1)));
        bar.append(element('span', 'Trang ' + page));
        if (more) bar.append(button('Trang sau', () => go(page + 1)));
    }

    function description(q) {
        const box = element('div', q.question_text || 'Nghe đoạn ghi âm');
        box.prepend(element('small', '#' + q.question_id + ' · ' + q.skill_name +
            ' · Phần ' + q.part_number + ' · Nhóm ' + q.question_group_id));
        if (q.passage || q.image_url || q.audio_url) {
            const preview = element('details');
            preview.append(element('summary', 'Xem ngữ liệu'));
            if (q.passage) preview.append(element('p', q.passage));
            if (q.image_url) {
                const image = element('img');
                image.loading = 'lazy';
                image.alt = 'Hình minh họa';
                image.src = q.image_url;
                preview.append(image);
            }
            if (q.audio_url) {
                const audio = element('audio');
                audio.controls = true;
                audio.preload = 'none';
                audio.src = q.audio_url;
                preview.append(audio);
            }
            box.append(preview);
        }
        return box;
    }

    function manual(q) {
        return ['writing', 'speaking'].includes(q.skill_code);
    }

    function rubricFor(id) {
        return sets.find(set => String(set.id) === String(id));
    }

    function render(page) {
        current = Math.max(1, Math.min(page, Math.ceil(chosen.length / size)));
        const start = (current - 1) * size;
        const list = byId('chosen');
        list.replaceChildren();
        byId('chosen-count').textContent = 'Đã chọn ' + chosen.length + ' câu';
        const pending = chosen.filter(q => manual(q) && !q.criteria_set_id).length;
        byId('open-rubrics').hidden = !chosen.some(manual);
        byId('open-rubrics').textContent = pending ? 'Gán bộ tiêu chí (' + pending + ' câu chưa gán)' : 'Gán bộ tiêu chí';
        chosen.slice(start, start + size).forEach((q, i) => {
            const index = start + i;
            const row = element('div');
            row.className = 'question-row';
            const order = element('input');
            order.type = 'number';
            order.min = 1;
            order.max = chosen.length;
            order.value = index + 1;
            order.setAttribute('aria-label', 'Thứ tự câu ' + q.question_id);
            order.onchange = () => {
                if (!order.value || !order.validity.valid) {
                    order.value = index + 1;
                    return;
                }
                chosen.splice(index, 1);
                chosen.splice(order.value - 1, 0, q);
                render(Math.ceil(order.value / size));
            };
            row.append(order, description(q));
            if (manual(q)) {
                const set = rubricFor(q.criteria_set_id);
                const controls = element('div');
                controls.append(element('small', set ? set.name + ' · ' + set.max_raw + ' điểm' : 'Chưa gán bộ tiêu chí'));
                const action = set ? 'Thay đổi bộ tiêu chí' : 'Gán bộ tiêu chí';
                const change = button(action, () => openRubrics(q));
                change.setAttribute('aria-label', action + ' cho câu #' + q.question_id);
                controls.append(change);
                row.append(controls);
            }
            row.append(button('Bỏ', () => {
                chosen.splice(index, 1);
                render(current);
            }));
            list.append(row);
        });
        pages('chosen-pages', current, start + size < chosen.length, render);
    }

    async function load(page) {
        const token = ++request;
        const results = byId('results');
        results.textContent = 'Đang tải…';
        byId('result-pages').replaceChildren();
        try {
            const response = await fetch('?trang=de-thi&tim_cau=1&page=' + page + '&' + filters);
            const data = await response.json();
            if (token !== request) return;
            results.textContent = data.items.length ? '' : 'Không tìm thấy câu hỏi.';
            for (const q of data.items) {
                const row = element('div');
                row.className = 'question-row';
                const check = element('input');
                check.type = 'checkbox';
                check.setAttribute('aria-label', 'Chọn câu ' + q.question_id);
                row.onclick = event => {
                    if (!event.target.closest('input, details')) check.click();
                };
                check.checked = chosen.some(item => item.question_id === q.question_id);
                check.onchange = () => {
                    if (check.checked) chosen.push(q);
                    else chosen.splice(chosen.findIndex(item => item.question_id === q.question_id), 1);
                    updateCount();
                };
                row.append(check, description(q));
                results.append(row);
            }
            pages('result-pages', page, data.more, load);
            dialog.scrollTop = 0;
        } catch {
            if (token === request) results.textContent = 'Không tải được câu hỏi. Hãy thử tìm lại.';
        }
    }

    function updateCount() {
        byId('picker-count').textContent = 'Đã chọn ' + chosen.length + ' câu';
    }

    search.onsubmit = event => {
        event.preventDefault();
        filters = new URLSearchParams(new FormData(search));
        load(1);
    };
    for (const trigger of document.querySelectorAll('[data-pick-skill]')) {
        trigger.onclick = () => {
            const skill = trigger.dataset.pickSkill;
            search.reset();
            search.elements.skill.value = skill;
            search.elements.part.replaceChildren(new Option('Tất cả', ''));
            for (const part of parts.filter(item => String(item.skill_id) === skill)) {
                search.elements.part.add(new Option('Part ' + part.part_number, part.part_number));
            }
            byId('picker-heading').textContent = 'Chọn câu ' + skills[skill];
            updateCount();
            dialog.showModal();
            search.requestSubmit();
        };
    }
    byId('close-picker').onclick = () => dialog.close();
    dialog.onclose = () => {
        request++;
        byId('results').replaceChildren();
        render(current);
    };

    function updateRubricSummary() {
        const missing = rubricQuestions.filter(q => !rubricDraft.get(q)).length;
        byId('rubrics-summary').textContent = sets.length
            ? missing + ' / ' + rubricQuestions.length + ' câu chưa chọn bộ tiêu chí'
            : 'Chưa có bộ tiêu chí nào.';
        byId('apply-rubrics').disabled = !rubricQuestions.some(q => rubricDraft.get(q) !== String(q.criteria_set_id || ''));
    }

    function renderRubrics() {
        const list = byId('rubrics-list');
        list.replaceChildren();
        for (const q of rubricQuestions) {
            const row = element('div');
            row.className = 'question-row';
            const label = element('label', 'Bộ tiêu chí cho câu #' + q.question_id);
            const select = element('select');
            select.id = 'rubric-' + q.question_id;
            label.htmlFor = select.id;
            select.add(new Option('Chọn bộ tiêu chí', ''));
            for (const set of sets) select.add(new Option(set.name + ' · ' + set.max_raw + ' điểm', set.id));
            select.value = rubricDraft.get(q);
            select.disabled = !sets.length;
            select.onchange = () => {
                rubricDraft.set(q, select.value);
                updateRubricSummary();
            };
            label.append(select);
            row.append(description(q), label);
            list.append(row);
        }
        updateRubricSummary();
    }

    function openRubrics(question) {
        rubricQuestions = question ? [question] : chosen.filter(manual);
        rubricDraft.clear();
        for (const q of rubricQuestions) rubricDraft.set(q, String(q.criteria_set_id || ''));
        const title = question && rubricFor(question.criteria_set_id) ? 'Thay đổi bộ tiêu chí' : 'Gán bộ tiêu chí';
        byId('rubrics-heading').textContent = question ? title + ' cho câu #' + question.question_id : title + ' cho câu Viết và Nói';
        byId('rubrics-status').hidden = true;
        renderRubrics();
        rubrics.showModal();
        if (question && sets.length) byId('rubric-' + question.question_id).focus();
    }

    byId('open-rubrics').onclick = () => openRubrics();
    byId('close-rubrics').onclick = () => rubrics.close();
    byId('apply-rubrics').onclick = () => {
        for (const q of rubricQuestions) q.criteria_set_id = rubricDraft.get(q);
        rubrics.close();
    };
    rubrics.onclose = () => render(current);
    byId('reload-rubrics').onclick = async event => {
        const trigger = event.currentTarget;
        const status = byId('rubrics-status');
        trigger.disabled = true;
        status.hidden = false;
        status.textContent = 'Đang tải bộ tiêu chí…';
        try {
            const response = await fetch('?trang=de-thi&bo_tieu_chi=1');
            if (!response.ok) throw new Error();
            const updated = await response.json();
            sets.splice(0, sets.length, ...updated);
            for (const q of chosen.filter(manual)) {
                if (!rubricFor(q.criteria_set_id)) q.criteria_set_id = '';
            }
            for (const q of rubricQuestions) {
                if (!rubricFor(rubricDraft.get(q))) rubricDraft.set(q, '');
            }
            renderRubrics();
            render(current);
            status.textContent = 'Đã tải lại bộ tiêu chí.';
        } catch {
            status.textContent = 'Không tải được bộ tiêu chí. Hãy thử lại.';
        } finally {
            trigger.disabled = false;
        }
    };

    byId('test-editor').onsubmit = event => {
        if (event.submitter?.value === 'xoa') return;
        const missing = chosen.findIndex(q => manual(q) && !q.criteria_set_id);
        if (!chosen.length || missing !== -1) {
            event.preventDefault();
            if (!chosen.length) alert('Hãy chọn câu hỏi.');
            else openRubrics(chosen[missing]);
            return;
        }
        const fields = byId('fields');
        fields.replaceChildren();
        function field(name, value) {
            const input = element('input');
            input.type = 'hidden';
            input.name = name;
            input.value = value;
            fields.append(input);
        }
        chosen.forEach((q, i) => {
            field('cau[' + q.question_id + ']', i + 1);
            if (manual(q)) field('bo[' + q.question_id + ']', q.criteria_set_id);
        });
        field('du_bieu_mau', 1);
    };
    render(1);
})();
