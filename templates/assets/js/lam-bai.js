// PHP dựng sẵn nội dung. JavaScript chỉ đổi trang và xử lý thao tác tại trình duyệt.
const form = document.getElementById('bai-thi');
const mon = form.dataset.mon;
const trang = Array.from(document.querySelectorAll('.trang'));
const cau = Array.from(document.querySelectorAll('article'));
const dongHo = document.getElementById('dong-ho');
const trangThai = document.getElementById('tinh-trang');
const truoc = document.getElementById('truoc');
const sau = document.getElementById('sau');
const ketThuc = document.getElementById('ket-thuc');
const danhSach = document.getElementById('danh-sach');
const bang = document.getElementById('bang');
const xacNhan = document.getElementById('xac-nhan');
const thuLai = document.getElementById('thu-lai');
const han = Date.now() + Number(dongHo.dataset.ms);
const khoa = 'examhub-' + form.dataset.ma + '-';
let viTri = 0;
let hetGio = false;
let soDaLam = 0;
let dangNoi = false;
let dangGui = false;
let canLuu = false;
let henLuu;
let chuaGui = false;
let banGhi = null;
let oGhi = null;
let dangPhat = null;
let coChu = 17;

// 1. Chỉ lưu vị trí và cờ đánh dấu trong tab. Đáp án lấy từ MySQL.
function nho(ten, giaTri) {
    try { sessionStorage.setItem(khoa + ten, giaTri); } catch {}
}
function doc(ten) {
    try { return sessionStorage.getItem(khoa + ten); } catch { return null; }
}
function phutGiay(so) {
    const giay = Math.max(0, Math.ceil(so));
    return Math.floor(giay / 60) + ':' + String(giay % 60).padStart(2, '0');
}
function daLam(muc) {
    const o = muc.querySelector('textarea');
    if (o) return o.value.trim() !== '';
    if (mon === 'speaking') return muc.querySelector('.noi').dataset.luu === '1';
    return muc.querySelector('input:checked') !== null;
}
function demCau() {
    soDaLam = cau.filter(daLam).length;
    document.getElementById('dem').textContent = soDaLam + ' / ' + cau.length + ' answered';
    document.querySelector('progress').value = soDaLam;
}
function demTu(o) {
    const chu = o.value.trim();
    let so = 0;
    if (chu) so = chu.split(/\s+/).length;
    o.parentElement.querySelector('.so-tu').textContent = so + (so === 1 ? ' word' : ' words');
}
function khoaNut() {
    const ban = dangNoi || banGhi !== null;
    truoc.disabled = ban || viTri === 0;
    sau.disabled = ban;
    danhSach.disabled = ban;
    ketThuc.disabled = ban || dangGui;
    for (const nut of document.querySelectorAll('.ghi')) {
        const o = nut.closest('.noi');
        nut.disabled = banGhi !== null || (o.dataset.daBatDau === '1' && !o.classList.contains('dang-ghi'));
    }
}
function moTrang(i) {
    if (!trang[i] || dangNoi || banGhi) return;
    if (dangPhat && i !== viTri) dangPhat.pause();
    trang[viTri].hidden = true;
    viTri = i;
    nho('trang', i);
    const muc = trang[i];
    const nhieuCau = muc.querySelectorAll('article').length > 1;
    muc.hidden = false;
    document.getElementById('part').textContent = 'Part ' + muc.dataset.part;
    document.getElementById('ten').textContent = muc.dataset.ten;
    sau.textContent = i === trang.length - 1 ? 'Review' : 'Next →';
    if (nhieuCau && i < trang.length - 1) sau.textContent = 'Next set →';
    khoaNut();
    window.scrollTo(0, 0);
}
truoc.onclick = function () { moTrang(viTri - 1); };
sau.onclick = function () {
    if (viTri === trang.length - 1) moBang();
    else moTrang(viTri + 1);
};
for (const nut of document.querySelectorAll('.co')) {
    const ten = 'co-' + nut.closest('article').dataset.so;
    nut.setAttribute('aria-pressed', doc(ten) === 'true');
    nut.onclick = function () {
        const bat = nut.getAttribute('aria-pressed') !== 'true';
        nut.setAttribute('aria-pressed', bat);
        nho(ten, bat);
    };
}
for (const nut of document.querySelectorAll('.tang, .giam')) {
    nut.onclick = function () {
        if (nut.classList.contains('tang')) coChu++;
        else coChu--;
        coChu = Math.min(24, Math.max(14, coChu));
        document.body.style.setProperty('--chu', coChu + 'px');
    };
}

// 2. Bảng câu hỏi chỉ chứa các câu của kỹ năng hiện tại.
function moBang() {
    const luoi = document.getElementById('luoi');
    luoi.replaceChildren();
    let part = '';
    let dong;
    for (const muc of cau) {
        const the = muc.closest('.trang');
        if (the.dataset.part !== part) {
            part = the.dataset.part;
            const ten = document.createElement('h3');
            ten.textContent = 'Part ' + part + ' · ' + the.dataset.ten;
            dong = document.createElement('div');
            luoi.append(ten, dong);
        }
        const nut = document.createElement('button');
        nut.type = 'button';
        nut.textContent = muc.dataset.so;
        if (daLam(muc)) nut.classList.add('xong');
        if (muc.querySelector('.co[aria-pressed=true]')) nut.classList.add('danh-dau');
        if (!the.hidden) nut.classList.add('hien-tai');
        nut.onclick = function () {
            bang.close();
            moTrang(trang.indexOf(the));
            muc.scrollIntoView({block:'nearest'});
        };
        dong.append(nut);
    }
    document.getElementById('thong-ke').textContent = thongKe();
    bang.showModal();
}
function thongKe() {
    const co = document.querySelectorAll('.co[aria-pressed=true]').length;
    return soDaLam + ' answered · ' + (cau.length - soDaLam) + ' unanswered · ' + co + ' flagged';
}
danhSach.onclick = moBang;
ketThuc.onclick = function () {
    document.getElementById('canh-bao').textContent = thongKe();
    xacNhan.showModal();
};
for (const nut of document.querySelectorAll('.dong')) {
    nut.onclick = function () { nut.closest('dialog').close(); };
}

// 3. Tự lưu tuần tự để bản cũ không ghi đè bản mới.
async function luu() {
    if (dangGui) {
        canLuu = true;
        return;
    }
    clearTimeout(henLuu);
    chuaGui = false;
    dangGui = true;
    canLuu = false;
    thuLai.hidden = true;
    trangThai.textContent = 'Saving…';
    khoaNut();
    const duLieu = new FormData(form);
    const banGhiDangGui = banGhi ? oGhi : null;
    duLieu.set('thao_tac', 'tu-luu');
    if (banGhiDangGui) {
        banGhiDangGui.querySelector('.bo-ghi').hidden = true;
        banGhiDangGui.querySelector('.pha').textContent = 'Saving recording…';
        duLieu.set('cau_ghi_am', banGhiDangGui.dataset.id);
        duLieu.set('luot_ghi_am', banGhiDangGui.dataset.luot);
        duLieu.set('ghi_am', banGhi, 'response.webm');
    }
    try {
        const ketQua = await fetch(location.href, {method:'POST', body:duLieu});
        if (ketQua.status === 409 || (banGhiDangGui && ketQua.status === 423)) {
            hetGio = true;
            location.reload();
            return;
        }
        const chu = await ketQua.text();
        if (!ketQua.ok || chu !== 'Đã lưu') {
            const lyDo = ketQua.status === 422 ? chu : ketQua.status === 413
                ? 'The recording exceeds the server upload limit.' : '';
            throw new Error(lyDo);
        }
        if (banGhiDangGui) {
            banGhiDangGui.dataset.luu = '1';
            banGhiDangGui.querySelector('.pha').textContent = 'Recording saved';
            banGhiDangGui.querySelector('.tro-giup').textContent = 'You can move to the next question.';
            banGhi = null;
            oGhi = null;
            demCau();
        }
        trangThai.textContent = 'All changes saved';
    } catch (loi) {
        trangThai.textContent = banGhiDangGui ? 'Recording not saved' : 'Not saved · Check connection';
        if (banGhiDangGui) {
            banGhiDangGui.querySelector('.pha').textContent = 'Recording not saved';
            banGhiDangGui.querySelector('.tro-giup').textContent = loi.message || 'Select Retry to upload the same recording.';
            banGhiDangGui.querySelector('.bo-ghi').hidden = false;
        }
        thuLai.hidden = false;
    }
    dangGui = false;
    khoaNut();
    if (canLuu) luu();
}
thuLai.onclick = luu;
for (const nut of document.querySelectorAll('.bo-ghi')) {
    nut.onclick = () => {
        const cauGhi = nut.closest('.noi');
        if (dangGui || !banGhi || oGhi !== cauGhi) return;
        if (!window.confirm('Discard the unsaved recording?')) return;
        banGhi = null;
        oGhi = null;
        nut.hidden = true;
        thuLai.hidden = true;
        cauGhi.querySelector('.pha').textContent = 'Recording attempt used';
        cauGhi.querySelector('.tro-giup').textContent = 'You can move to the next question.';
        trangThai.textContent = 'Unsaved recording discarded';
        khoaNut();
    };
}
form.oninput = function (e) {
    clearTimeout(henLuu);
    demCau();
    if (e.target.type === 'radio') {
        luu();
    } else if (e.target.tagName === 'TEXTAREA') {
        demTu(e.target);
        trangThai.textContent = 'Unsaved changes';
        chuaGui = true;
        henLuu = setTimeout(luu, 300);
    }
};
form.onchange = function (e) {
    if (e.target.tagName === 'TEXTAREA' && chuaGui) luu();
};
form.onsubmit = function (e) {
    if (dangGui || dangNoi || banGhi) {
        e.preventDefault();
        return;
    }
    clearTimeout(henLuu);
    chuaGui = false;
    thuLai.hidden = true;
};
window.addEventListener('beforeunload', function (e) {
    if (hetGio) return;
    if (dangNoi || banGhi || dangGui || chuaGui || !thuLai.hidden) {
        e.preventDefault();
        e.returnValue = true;
    }
});

// 4. Đề Nghe phát một lượt mỗi đoạn trong tab, không có nút tua.
for (const am of document.querySelectorAll('audio')) {
    const hop = am.parentElement;
    const nut = hop.querySelector('button');
    const ten = hop.querySelector('strong');
    const maAm = 'nghe-' + trang.indexOf(am.closest('.trang'));
    function daNghe() {
        ten.textContent = 'Recording complete';
        nut.textContent = '✓';
        nut.disabled = true;
        hop.querySelector('progress').value = 1;
    }
    if (mon === 'listening' && doc(maAm)) daNghe();
    nut.onclick = async function () {
        if (dangPhat && dangPhat !== am) dangPhat.pause();
        dangPhat = am;
        try {
            await am.play();
            nut.disabled = true;
            ten.textContent = 'Playing…';
        } catch {
            ten.textContent = 'Cannot play · Try again';
        }
    };
    am.ontimeupdate = function () {
        if (am.duration) hop.querySelector('progress').value = am.currentTime / am.duration;
        hop.querySelector('span').textContent = phutGiay(am.currentTime);
    };
    am.onpause = function () {
        nut.disabled = false;
        ten.textContent = 'Resume recording';
    };
    am.onended = function () {
        if (mon === 'listening') {
            nho(maAm, '1');
            daNghe();
        } else {
            ten.textContent = 'Play recording';
        }
    };
}

// 5. Cửa sổ thời gian Viết lấy từ PHP. Không gửi lại các ô đã khóa.
let mocCu = -1;
function capNhatViet(daQua) {
    let dangMo = -1;
    const oViet = document.querySelectorAll('.viet');
    for (let i = 0; i < oViet.length; i++) {
        const o = oViet[i];
        const tu = Number(o.dataset.tu);
        const den = Number(o.dataset.den);
        const nhan = o.querySelector('.gio-viet');
        const bai = o.querySelector('textarea');
        bai.disabled = daQua < tu || daQua >= den;
        if (daQua < tu) nhan.textContent = 'Opens in ' + phutGiay(tu - daQua);
        else if (daQua >= den) nhan.textContent = 'Task closed';
        else {
            if (dangMo === -1) dangMo = i;
            nhan.textContent = 'Time left · ' + phutGiay(den - daQua);
            if (den - daQua < 2 && chuaGui && !dangGui) luu();
        }
    }
    if (dangMo !== mocCu) {
        if (dangMo >= 0 && oViet[viTri].querySelector('textarea').disabled) moTrang(dangMo);
        mocCu = dangMo;
    }
    if (dangMo < 0 && thuLai.hidden) trangThai.textContent = 'Writing closed · Submit your test';
}
function xemGio() {
    const con = (han - Date.now()) / 1000;
    dongHo.textContent = phutGiay(con);
    dongHo.classList.toggle('gap', con <= 60);
    if (mon === 'writing') capNhatViet(Number(form.dataset.giay) - con);
    // Hết giờ, máy chủ sẽ mở phần kế tiếp dù người dùng không thao tác.
    if (con <= 0) {
        hetGio = true;
        location.reload();
    }
}
// Part 6 dùng mẫu (131) ____ . Bấm vào chỗ trống để cuộn đến câu tương ứng.
if (mon === 'reading') {
    for (const vanBan of document.querySelectorAll('[data-part="6"] .noi-dung')) {
        const cacDoan = vanBan.textContent.split(/(\(\d+\) *_+)/g);
        vanBan.replaceChildren();
        for (const doan of cacDoan) {
            const so = doan.match(/^\((\d+)\) *_+$/);
            if (!so) {
                vanBan.append(doan);
                continue;
            }
            const nut = document.createElement('button');
            nut.type = 'button';
            nut.textContent = doan;
            nut.className = 'trong';
            const muc = vanBan.closest('.trang').querySelector('article[data-so="' + so[1] + '"]');
            if (!muc) {
                vanBan.append(doan);
                continue;
            }
            nut.onclick = function () {
                muc.scrollIntoView({block:'start'});
                muc.querySelector('input').focus({preventScroll:true});
            };
            const capNhat = function () {
                const daChon = muc.querySelector('input:checked');
                if (daChon) nut.textContent = '(' + so[1] + ') ' + daChon.parentElement.querySelector('span').textContent;
            };
            muc.addEventListener('change', capNhat);
            capNhat();
            vanBan.append(nut);
        }
    }
}
for (const o of document.querySelectorAll('textarea')) demTu(o);
moTrang(Math.min(trang.length - 1, Number(doc('trang')) || 0));
demCau();
xemGio();
setInterval(xemGio, 300);
window.addEventListener('pageshow', function (e) {
    if (e.persisted) location.reload();
});
