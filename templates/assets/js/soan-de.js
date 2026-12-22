(() => {
    const byId = id => document.getElementById(id);
    const [chosen, sets] = JSON.parse(byId('test-data').textContent);
    const dialog = byId('picker');
    const search = byId('search');
    const size = 10;
    let current = 1;
    let request = 0;
    let filters;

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

    function render(page) {
        current = Math.max(1, Math.min(page, Math.ceil(chosen.length / size)));
        const start = (current - 1) * size;
        const list = byId('chosen');
        list.replaceChildren();
        byId('chosen-count').textContent = 'Đã chọn ' + chosen.length + ' câu';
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
                const select = element('select');
                select.setAttribute('aria-label', 'Bộ chấm câu ' + q.question_id);
                select.add(new Option('Chọn bộ chấm', ''));
                for (const set of sets) select.add(new Option(set.name + ' (' + set.max_raw + ')', set.id));
                select.value = q.criteria_set_id || '';
                select.onchange = () => q.criteria_set_id = select.value;
                row.append(select);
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
        byId('close-picker').textContent = 'Xong (' + chosen.length + ')';
    }

    search.onsubmit = event => {
        event.preventDefault();
        filters = new URLSearchParams(new FormData(search));
        load(1);
    };
    byId('open-picker').onclick = () => {
        updateCount();
        dialog.showModal();
        search.requestSubmit();
    };
    byId('close-picker').onclick = () => dialog.close();
    dialog.onclose = () => {
        byId('results').replaceChildren();
        render(current);
    };
    byId('test-editor').onsubmit = event => {
        if (event.submitter?.value === 'xoa') return;
        const missing = chosen.findIndex(q => manual(q) && !q.criteria_set_id);
        if (!chosen.length || missing !== -1) {
            event.preventDefault();
            render(Math.floor(missing / size) + 1);
            alert(!chosen.length ? 'Hãy chọn câu hỏi.' : 'Chọn bộ chấm cho câu #' + chosen[missing].question_id);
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
