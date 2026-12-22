const baiThi = document.getElementById('bai-thi');
const dongHo = document.getElementById('dong-ho');
const tinhTrang = document.getElementById('tinh-trang');
const han = Date.now() + Number(dongHo.dataset.miliGiay);
let choGhi = false;
let dangGui = false;
let choGuiLai = false;
let henLuu;

function hienGio() {
    const conLai = Math.max(0, Math.ceil((han - Date.now()) / 1000));
    const phut = Math.floor(conLai / 60);
    const giay = String(conLai % 60).padStart(2, '0');
    dongHo.textContent = phut + ':' + giay;
    if (conLai === 0) {
        location.reload();
    }
}
hienGio();
setInterval(hienGio, 500);

function khoaNut(khoa) {
    for (const nut of baiThi.querySelectorAll('button')) {
        nut.disabled = khoa;
    }
}

// Chỉ gửi một lần tại một thời điểm. Nếu vẫn đang gõ, gửi bản mới sau đó.
async function tuLuu(tep, nut) {
    if (dangGui) {
        choGuiLai = true;
        return;
    }
    dangGui = true;
    khoaNut(true);
    tinhTrang.textContent = 'Đang lưu…';
    const duLieu = new FormData(baiThi);
    duLieu.set('thao_tac', 'tu-luu');
    if (tep) {
        duLieu.set('cau_ghi_am', nut.dataset.cau);
        duLieu.set('ghi_am', tep, 'tra-loi.webm');
    }
    try {
        const phanHoi = await fetch(location.href, {method: 'POST', body: duLieu});
        const chu = await phanHoi.text();
        if (phanHoi.status === 409) {
            location.reload();
            return;
        }
        if (chu !== 'Đã lưu') {
            if (phanHoi.status === 422) {
                throw new Error(chu);
            }
            throw new Error('Kiểm tra kết nối hoặc phiên đăng nhập.');
        }
        tinhTrang.textContent = 'Đã lưu';
        if (tep) {
            nut.nextElementSibling.textContent = 'Đã lưu bản ghi';
        }
    } catch (loi) {
        tinhTrang.textContent = 'Chưa lưu. ' + loi.message;
    }
    dangGui = false;
    khoaNut(false);
    if (choGuiLai) {
        choGuiLai = false;
        tuLuu();
    }
}

baiThi.addEventListener('input', function (suKien) {
    clearTimeout(henLuu);
    if (suKien.target.type === 'radio') {
        tuLuu();
    } else {
        tinhTrang.textContent = 'Chưa lưu';
        henLuu = setTimeout(tuLuu, 550);
    }
});
baiThi.addEventListener('submit', function () {
    clearTimeout(henLuu);
});

for (const nut of baiThi.querySelectorAll('[data-cau]')) {
    let mayGhi;
    nut.addEventListener('click', async function () {
        if (choGhi) {
            nut.disabled = true;
            mayGhi.stop();
            return;
        }
        khoaNut(true);
        let luong;
        try {
            luong = await navigator.mediaDevices.getUserMedia({audio: true});
            mayGhi = new MediaRecorder(luong, {mimeType: 'audio/webm', audioBitsPerSecond: 48000});
            mayGhi.ondataavailable = function (suKien) {
                for (const kenh of luong.getTracks()) {
                    kenh.stop();
                }
                choGhi = false;
                nut.textContent = 'Ghi âm lại';
                tuLuu(suKien.data, nut);
            };
            mayGhi.start();
            choGhi = true;
            nut.textContent = 'Dừng và lưu bản ghi';
            nut.disabled = false;
            tinhTrang.textContent = 'Đang ghi âm';
        } catch {
            if (luong) {
                for (const kenh of luong.getTracks()) {
                    kenh.stop();
                }
            }
            khoaNut(false);
            tinhTrang.textContent = 'Chưa ghi được. Dùng Chrome hoặc Edge trên localhost hoặc HTTPS và cho phép dùng micro.';
        }
    });
}
