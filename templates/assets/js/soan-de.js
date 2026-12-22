(() => {
    const byId = id => document.getElementById(id);
    const [chosen, sets, skills, parts, outline, templates, deDaCo, chiXem, thangCham] = JSON.parse(byId('test-data').textContent);
    const skillIds = new Map(parts.map(part => [part.skill_code, part.skill_id]));
    const skillName = code => skills[skillIds.get(code)];
    const dialog = byId('picker');
    const rubrics = byId('rubrics');
    const search = byId('search');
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
        box.prepend(element('small', '#' + q.question_id + ' · ' + skillName(q.skill_code) +
            ' · Phần ' + q.part_number + (q.la_nhom ? ' · Nhóm ' + q.question_group_id : '')));
        appendMedia(box, q, true);
        return box;
    }

    function appendMedia(box, q, collapsed) {
        if (q.passage || q.image_url || q.audio_url) {
            const preview = collapsed ? element('details') : element('div');
            if (collapsed) preview.append(element('summary', 'Xem ngữ liệu'));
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
    }

    function manual(q) {
        return ['writing', 'speaking'].includes(q.skill_code);
    }

    function rubricFor(id) {
        return sets.find(set => String(set.id) === String(id));
    }

    function groupBy(items, key) {
        const groups = new Map();
        for (const item of items) {
            const id = String(item[key]);
            if (!groups.has(id)) groups.set(id, []);
            groups.get(id).push(item);
        }
        return [...groups.values()];
    }

    function structure() {
        return groupBy(chosen, 'skill_code').map(questions =>
            groupBy(questions, 'part_number').map(part => groupBy(part, 'question_group_id'))
        );
    }

    const partNames = {
        listening: ['Mô tả ảnh', 'Hỏi đáp', 'Hội thoại', 'Bài nói ngắn'],
        reading: ['Hoàn thành câu', 'Điền vào đoạn văn', 'Đọc hiểu'],
        speaking: ['Đọc thành tiếng', 'Mô tả ảnh', 'Trả lời câu hỏi', 'Trả lời dựa trên thông tin', 'Trình bày quan điểm'],
        writing: ['Viết câu theo ảnh', 'Phản hồi yêu cầu', 'Viết bài luận']
    };

    function partLabel(code, number) {
        const name = partNames[code]?.[number - (code === 'reading' ? 5 : 1)];
        return 'Part ' + number + (name ? ' · ' + name : '');
    }

    function moveControls(node, siblings, index, tree, label) {
        for (const [step, text] of [[-1, 'Lên'], [1, 'Xuống']]) {
            const mover = button(text, () => {
                const next = index + step;
                [siblings[index], siblings[next]] = [siblings[next], siblings[index]];
                chosen.splice(0, chosen.length, ...tree.flat(3));
                render();
                const moved = document.getElementById(node.id);
                const same = moved?.querySelector('[data-step="' + step + '"]');
                const other = moved?.querySelector('[data-step="' + -step + '"]');
                (same?.disabled ? other : same)?.focus();
            });
            mover.dataset.step = step;
            mover.disabled = index + step < 0 || index + step >= siblings.length;
            mover.setAttribute('aria-label', 'Chuyển ' + label + ' ' + text.toLowerCase());
            node.append(mover);
        }
    }

    const mauDe = byId('mau-de');
    const statusDe = byId('trang-thai-de');
    const timeGrid = byId('thoi-luong-de');
    const timeFields = [...timeGrid.children];
    let mauDangSoan = mauDe.value;
    let dangBoc = false;
    let nhomCanThay = null;

    function deTheoMau() {
        return Boolean(mauDangSoan) || !deDaCo;
    }

    function hienMau() {
        const overview = byId('cau-truc-mau');
        timeGrid.append(...timeFields);
        overview.replaceChildren();
        const codes = templates[mauDe.value] || [];
        byId('thoi-luong-rieng').hidden = codes.length > 0;
        for (const item of timeFields) {
            const active = codes.includes(item.dataset.timeSkill);
            item.hidden = codes.length > 0 && !active;
            item.querySelector('[data-skill-time-label]').textContent =
                active ? 'Thời lượng (giây)' : skillName(item.dataset.timeSkill) + ' (giây)';
            item.querySelector('[data-pick-skill]').hidden = chiXem || deTheoMau();
        }
        let saiSoCau = 0;
        let tongCan = 0;
        for (const code of codes) {
            const section = element('section');
            section.className = 'ui-card test-overview-skill';
            section.setAttribute('aria-label', skillName(code));
            const heading = element('div');
            heading.className = 'test-skill-heading';
            heading.append(element('h3', skillName(code)));
            const list = element('ul');
            let soDaChon = 0;
            let soCanChon = 0;
            for (const [number, [total]] of Object.entries(outline[code])) {
                const count = chosen.filter(q => q.skill_code === code && String(q.part_number) === number).length;
                soDaChon += count;
                soCanChon += total;
                if (count !== total) saiSoCau++;
                const line = element('li');
                const status = element('span', count + '/' + total);
                status.className = 'ui-badge' + (count === total ? ' da-cong-bo' : '');
                line.append(element('span', partLabel(code, Number(number))), status);
                list.append(line);
            }
            tongCan += soCanChon;
            const total = element('span', soDaChon + '/' + soCanChon + ' câu');
            total.className = 'ui-badge' + (soDaChon === soCanChon ? ' da-cong-bo' : '');
            heading.append(total);
            const timeField = timeFields.find(item => item.dataset.timeSkill === code);
            section.append(heading, list, timeField);
            overview.append(section);
        }
        byId('boc-de').disabled = dangBoc || !mauDe.value;
        const save = byId('luu-de-thi');
        if (save) {
            let lyDo = '';
            if (dangBoc) {
                lyDo = 'Đang tạo đề.';
            } else if (deTheoMau() && !mauDe.value) {
                lyDo = 'Chọn cấu hình đề để bắt đầu.';
            } else if (mauDe.value !== mauDangSoan) {
                lyDo = 'Bấm Tạo đề ngẫu nhiên để áp dụng mẫu đã chọn.';
            } else if (codes.length && (saiSoCau || chosen.length !== tongCan)) {
                lyDo = 'Đề phải đủ ' + tongCan + ' câu theo số lượng của từng Part.';
            } else if (!chosen.length) {
                lyDo = 'Chọn câu hỏi trước khi lưu.';
            } else if (chosen.some(q => manual(q) && !q.criteria_set_id)) {
                lyDo = 'Gán bộ tiêu chí cho các câu tự luận trước khi lưu.';
            }
            save.disabled = Boolean(lyDo);
            byId('trang-thai-luu').textContent = lyDo;
        }
    }

    function yeuCauBoc(them = {}) {
        return new URLSearchParams({trang: 'de-thi', boc_de: '1', mau: mauDe.value, ...them});
    }

    async function bocDe(code = '', part = '') {
        if (dangBoc || !mauDe.value) return;
        const template = mauDe.value;
        const params = yeuCauBoc({ma_ky_nang: code, so_part: part});
        dangBoc = true;
        hienMau();
        statusDe.textContent = 'Đang kiểm tra ngân hàng câu hỏi…';
        try {
            const response = await fetch('?' + params);
            const data = await response.json();
            if (!response.ok) throw new Error(data.loi || 'Không tạo được đề.');
            if (mauDe.value !== template) {
                statusDe.textContent = 'Bạn đã đổi mẫu đề. Bấm Tạo đề ngẫu nhiên để tiếp tục.';
                return;
            }
            if (code) {
                const group = chosen.filter(q => q.skill_code === code && q.part_number === part);
                if (!group.length) return;
                chosen.splice(chosen.indexOf(group[0]), group.length, ...data.items);
            } else {
                chosen.splice(0, chosen.length, ...data.items);
                closedParts.clear();
                if (data.items.length > 50) {
                    for (const q of data.items) closedParts.add(q.skill_code + '-' + q.part_number);
                }
            }
            mauDangSoan = template;
            statusDe.textContent = code ? 'Đã bốc lại Part.' : 'Đã tạo đủ ' + chosen.length + ' câu theo mẫu.';
            render();
        } catch (error) {
            statusDe.textContent = error.message;
        } finally {
            dangBoc = false;
            hienMau();
        }
    }

    function moThayNhom(group) {
        nhomCanThay = group;
        const first = group[0];
        search.reset();
        search.elements.skill.value = '';
        search.elements.part.replaceChildren();
        search.elements.part.closest('label').hidden = true;
        byId('picker-heading').textContent =
            (first.la_nhom ? 'Thay nhóm · ' : 'Thay câu · ') + partLabel(first.skill_code, first.part_number);
        byId('picker-count').textContent = group.length + ' câu tại vị trí này';
        dialog.showModal();
        search.requestSubmit();
    }

    async function taiNhomThay(page, token) {
        const replacement = nhomCanThay;
        const first = replacement[0];
        const results = byId('results');
        const part7 = first.skill_code === 'reading' && first.part_number === 7;
        let segments = 0;
        if (part7) {
            segments = first.passage?.trim()
                ? first.passage.replaceAll('\r', '').split('\n---\n').length
                : (first.image_url && replacement.length === 5 ? 2 : 1);
        }
        const response = await fetch('?' + yeuCauBoc({
            cong_viec: 'thay', page, q: search.elements.q.value, ma_ky_nang: first.skill_code,
            so_part: first.part_number, so_cau: replacement.length, so_doan: segments
        }));
        const data = await response.json();
        if (token !== request) return;
        if (!response.ok) throw new Error();
        results.replaceChildren();
        for (const group of data.nhom) {
            const current = group[0];
            const daChon = chosen.some(q => q.question_group_id === current.question_group_id);
            const row = element('div');
            row.className = 'question-row';
            const body = description(current);
            for (const question of group.slice(1)) body.append(element('p', question.question_text));
            row.append(body);
            const use = button(daChon ? 'Đã có trong đề' : 'Chọn để thay', () => {
                const index = chosen.indexOf(replacement[0]);
                if (index < 0) return;
                for (const q of group) q.la_nhom = first.la_nhom;
                chosen.splice(index, replacement.length, ...group);
                statusDe.textContent = 'Đã thay nội dung, số câu của Part được giữ nguyên.';
                dialog.close();
            });
            use.disabled = daChon;
            row.append(use);
            results.append(row);
        }
        if (!data.nhom.length) results.textContent = 'Không có nội dung cùng cấu trúc.';
        pages('result-pages', page, data.more, load);
    }

    mauDe.onchange = () => {
        statusDe.textContent = mauDe.value === mauDangSoan ? '' : 'Bấm Tạo đề ngẫu nhiên để áp dụng mẫu đã chọn.';
        hienMau();
    };
    byId('boc-de').onclick = () => {
        if (chosen.length && !confirm('Tạo lại nội dung theo mẫu đang chọn?')) return;
        bocDe();
    };

    const previewDialog = byId('candidate-preview');
    let previewPages = [];
    let previewIndex = 0;

    function hienTrangXemTruoc() {
        const page = previewPages[previewIndex];
        const q = page.group[0];
        const section = partLabel(q.skill_code, q.part_number);
        byId('preview-position').textContent = skillName(q.skill_code) + ' · ' + section +
            ' · ' + (previewIndex + 1) + '/' + previewPages.length;
        byId('preview-previous').disabled = previewIndex === 0;
        byId('preview-next').disabled = previewIndex === previewPages.length - 1;
        const query = new URLSearchParams({
            trang: 'cau-hoi', che_do: 'xem-truoc', nhung: '1', id: q.question_id,
            ds_cau: page.group.map(item => item.question_id).join(','),
            bat_dau: page.start, trong_part: page.partStart
        });
        byId('preview-page').src = '?' + query;
    }

    if (previewDialog) {
        byId('open-candidate-preview').onclick = () => {
            let start = 1;
            previewPages = [];
            for (const skill of structure()) {
                for (const part of skill) {
                    let partStart = 1;
                    const first = part[0][0];
                    const setting = parts.find(item => item.skill_code === first.skill_code &&
                        Number(item.part_number) === Number(first.part_number));
                    for (const group of part) {
                        const pages = setting?.ghep_trang ? [group] : group.map(q => [q]);
                        for (const page of pages) {
                            previewPages.push({group: page, start, partStart});
                            start += page.length;
                            partStart += page.length;
                        }
                    }
                }
            }
            if (!previewPages.length) return;
            previewIndex = 0;
            hienTrangXemTruoc();
            previewDialog.showModal();
        };
        byId('close-candidate-preview').onclick = () => previewDialog.close();
        byId('preview-previous').onclick = () => {
            previewIndex--;
            hienTrangXemTruoc();
        };
        byId('preview-next').onclick = () => {
            previewIndex++;
            hienTrangXemTruoc();
        };
        previewDialog.onclose = () => byId('preview-page').removeAttribute('src');
    }

    function renderTree(target, preview) {
        const tree = structure();
        let ordinal = 0;
        target.replaceChildren();
        tree.forEach((skill, skillIndex) => {
            const first = skill[0][0][0];
            const skillId = skillIds.get(first.skill_code);
            const label = skillName(first.skill_code);
            const section = element('section');
            section.className = 'test-skill';
            const heading = element('div');
            heading.id = target.id + '-skill-' + first.skill_code;
            heading.className = 'actions';
            const seconds = byId('time-' + skillId)?.value;
            heading.append(element('h3', label + ' · ' + skill.flat(2).length + ' câu' +
                (preview && seconds ? ' · ' + seconds + ' giây' : '')));
            if (!preview && !chiXem && !deTheoMau()) moveControls(heading, tree, skillIndex, tree, label);
            section.append(heading);
            skill.forEach((part, partIndex) => {
                const item = part[0][0];
                const title = partLabel(item.skill_code, item.part_number);
                const block = element('details');
                block.className = 'test-part';
                block.open = preview || !closedParts.has(item.skill_code + '-' + item.part_number);
                block.ontoggle = () => {
                    const key = item.skill_code + '-' + item.part_number;
                    if (!preview) block.open ? closedParts.delete(key) : closedParts.add(key);
                };
                const targetCount = outline[item.skill_code]?.[item.part_number];
                let countLabel = part.flat().length + ' câu';
                if (deTheoMau() && targetCount) {
                    countLabel = part.flat().length + '/' + targetCount[0] + ' câu';
                    if (item.la_nhom) countLabel = part.length + '/' + targetCount[1] + ' nhóm · ' + countLabel;
                }
                block.append(element('summary', title + ' · ' + countLabel));
                if (!preview && !chiXem) {
                    const tools = element('div');
                    tools.className = 'actions';
                    tools.id = heading.id + '-part-' + item.part_number;
                    if (deTheoMau()) {
                        tools.append(button('Bốc lại Part', () => {
                            if (mauDe.value === mauDangSoan && confirm('Bốc lại toàn bộ câu trong Part này?')) {
                                bocDe(item.skill_code, item.part_number);
                            }
                        }));
                    } else {
                        moveControls(tools, skill, partIndex, tree, title);
                        tools.append(button('Thêm câu vào Part', () => openPicker(skillId, item.part_number)));
                    }
                    block.append(tools);
                }
                part.forEach((group, groupIndex) => {
                    const source = group[0];
                    const panel = element('div');
                    panel.className = 'test-group';
                    const groupHeading = element('div');
                    groupHeading.className = 'actions';
                    groupHeading.id = target.id + '-group-' + source.question_group_id;
                    const groupLabel = 'cụm ' + (groupIndex + 1);
                    if (source.la_nhom || group.length > 1) {
                        groupHeading.append(element('strong', 'Nhóm ' + (groupIndex + 1) + ' · ' + group.length + ' câu'));
                    }
                    if (!preview && !chiXem && part.length > 1) moveControls(groupHeading, part, groupIndex, tree, groupLabel);
                    if (!preview && !chiXem && deTheoMau()) {
                        groupHeading.append(button(source.la_nhom ? 'Thay nhóm' : 'Thay câu', () => moThayNhom(group)));
                    }
                    panel.append(groupHeading);
                    appendMedia(panel, source, !preview);
                    group.forEach((q, index) => {
                        const row = element('div');
                        row.className = 'question-row';
                        row.id = target.id + '-question-' + q.question_id;
                        const summary = element('div', q.question_text || 'Nghe đoạn ghi âm');
                        summary.prepend(element('strong', 'Câu ' + ++ordinal));
                        row.append(summary);
                        if (!preview && !chiXem) {
                            if (group.length > 1 && !deTheoMau()) moveControls(row, group, index, tree, 'câu ' + ordinal);
                            if (manual(q)) {
                                const set = rubricFor(q.criteria_set_id);
                                row.append(button(set ? set.name + ' · ' + set.max_raw + ' điểm' : 'Gán bộ tiêu chí',
                                    () => openRubrics(q)));
                            }
                            if (!deTheoMau()) row.append(button('Bỏ câu', () => {
                                chosen.splice(chosen.indexOf(q), 1);
                                render();
                            }));
                        }
                        panel.append(row);
                    });
                    block.append(panel);
                });
                section.append(block);
            });
            target.append(section);
        });
    }

    const closedParts = new Set();

    function render() {
        byId('chosen-count').textContent = 'Đã chọn ' + chosen.length + ' câu';
        const pending = chosen.filter(q => manual(q) && !q.criteria_set_id).length;
        if (!chiXem) {
            byId('open-rubrics').hidden = !chosen.some(manual);
            byId('open-rubrics').textContent = pending ? 'Gán bộ tiêu chí (' + pending + ' câu chưa gán)' : 'Gán bộ tiêu chí';
            byId('open-preview').disabled = !chosen.length;
            byId('open-candidate-preview').disabled = !chosen.length;
            byId('preview-availability').textContent = chosen.length ? '' : 'Có thể xem trước sau khi đề có câu hỏi.';
        }
        renderTree(byId('chosen'), false);
        hienMau();
    }

    const structureDialog = byId('test-preview');
    if (structureDialog) {
        byId('open-preview').onclick = () => {
            renderTree(byId('preview-content'), true);
            structureDialog.showModal();
        };
        byId('close-preview').onclick = () => structureDialog.close();
    }

    async function load(page) {
        const token = ++request;
        const results = byId('results');
        results.textContent = 'Đang tải…';
        byId('result-pages').replaceChildren();
        try {
            if (nhomCanThay) {
                await taiNhomThay(page, token);
                return;
            }
            const response = await fetch('?trang=de-thi&tim_cau=1&page=' + page + '&' + filters);
            const data = await response.json();
            if (token !== request) return;
            results.textContent = data.items.length ? '' : 'Không tìm thấy câu hỏi.';
            for (const q of data.items) {
                const row = element('div');
                row.className = 'question-row';
                const check = element('input');
                check.type = 'checkbox';
                check.value = q.question_id;
                check.setAttribute('aria-label', 'Chọn câu ' + q.question_id);
                row.onclick = event => {
                    if (!event.target.closest('input, button, details')) check.click();
                };
                check.checked = chosen.some(item => item.question_id === q.question_id);
                check.onchange = () => {
                    if (check.checked) chosen.push(q);
                    else chosen.splice(chosen.findIndex(item => item.question_id === q.question_id), 1);
                    updateCount();
                };
                row.append(check, description(q));
                if (q.la_nhom && ![...results.children].some(item => item.dataset.group === String(q.question_group_id))) {
                    row.dataset.group = q.question_group_id;
                    const add = button('Thêm cả cụm', async () => {
                        add.disabled = true;
                        try {
                            const params = new URLSearchParams({
                                trang: 'de-thi', tim_cau: '1', nhom: q.question_group_id,
                                skill: search.elements.skill.value, part: q.part_number
                            });
                            const response = await fetch('?' + params);
                            if (!response.ok) throw new Error();
                            const data = await response.json();
                            if (token !== request) return;
                            for (const item of data.items) {
                                if (!chosen.some(selected => selected.question_id === item.question_id)) chosen.push(item);
                            }
                            updateCount();
                            results.querySelectorAll('input[type=checkbox]').forEach(input => {
                                input.checked = chosen.some(selected => String(selected.question_id) === input.value);
                            });
                            add.textContent = 'Đã thêm cụm';
                        } catch {
                            add.textContent = 'Thử thêm cụm lại';
                        } finally {
                            add.disabled = false;
                        }
                    });
                    row.append(add);
                }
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
    function openPicker(skill, partNumber = '') {
        nhomCanThay = null;
        search.reset();
        search.elements.part.closest('label').hidden = false;
        search.elements.skill.value = skill;
        search.elements.part.replaceChildren(new Option('Tất cả', ''));
        for (const part of parts.filter(item => String(item.skill_id) === String(skill))) {
            search.elements.part.add(new Option(partLabel(part.skill_code, part.part_number), part.part_number));
        }
        search.elements.part.value = partNumber;
        byId('picker-heading').textContent = 'Chọn câu ' + skills[skill];
        updateCount();
        dialog.showModal();
        search.requestSubmit();
    }
    for (const trigger of document.querySelectorAll('[data-pick-skill]')) {
        trigger.onclick = () => openPicker(trigger.dataset.pickSkill);
    }
    byId('close-picker').onclick = () => dialog.close();
    dialog.onclose = () => {
        request++;
        byId('results').replaceChildren();
        nhomCanThay = null;
        render();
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
            const ghiChu = element('small');
            ghiChu.id = select.id + '-thang-diem';
            select.setAttribute('aria-describedby', ghiChu.id);
            label.htmlFor = select.id;
            select.add(new Option('Chọn bộ tiêu chí', ''));
            for (const set of sets) select.add(new Option(set.name + ' · ' + set.max_raw + ' điểm', set.id));
            select.value = rubricDraft.get(q);
            select.disabled = !sets.length;
            function hienThangDiem() {
                const set = rubricFor(select.value);
                const toiDa = thangCham[q.skill_code][q.part_number];
                ghiChu.textContent = !set ? 'Mẫu TOEIC: tối đa ' + toiDa + ' điểm/câu.'
                    : Number(set.max_raw) === toiDa ? 'Thang của mẫu: ' + toiDa + ' điểm/câu.'
                    : 'Chấm trên ' + Number(set.max_raw) + ' điểm và chuẩn hóa về ' + toiDa + ' điểm khi quy đổi.';
            }
            select.onchange = () => {
                rubricDraft.set(q, select.value);
                hienThangDiem();
                updateRubricSummary();
            };
            hienThangDiem();
            label.append(select, ghiChu);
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

    if (!chiXem) byId('open-rubrics').onclick = () => openRubrics();
    byId('close-rubrics').onclick = () => rubrics.close();
    byId('apply-rubrics').onclick = () => {
        for (const q of rubricQuestions) q.criteria_set_id = rubricDraft.get(q);
        rubrics.close();
    };
    rubrics.onclose = () => render();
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
            render();
            status.textContent = 'Đã tải lại bộ tiêu chí.';
        } catch {
            status.textContent = 'Không tải được bộ tiêu chí. Hãy thử lại.';
        } finally {
            trigger.disabled = false;
        }
    };

    byId('test-editor').onsubmit = event => {
        if (chiXem) {
            event.preventDefault();
            return;
        }
        if (event.submitter?.value === 'xoa') return;
        if ((deTheoMau() || mauDe.value || event.submitter?.value === 'sao-chep')
            && (!mauDangSoan || mauDe.value !== mauDangSoan)) {
            event.preventDefault();
            statusDe.textContent = 'Chọn mẫu rồi tạo đề ngẫu nhiên trước khi lưu.';
            mauDe.focus();
            return;
        }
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
        structure().flat(3).forEach((q, i) => {
            field('cau[' + q.question_id + ']', i + 1);
            if (manual(q)) field('bo[' + q.question_id + ']', q.criteria_set_id);
        });
        field('du_bieu_mau', 1);
    };
    render();
})();
