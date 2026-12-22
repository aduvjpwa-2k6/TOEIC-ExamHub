// Mỗi lần chỉ mở một micro. Dừng trước hạn chung để còn thời gian tải tệp.
for (const o of document.querySelectorAll('.noi')) {
    const nut = o.querySelector('.ghi');
    const pha = o.querySelector('.pha');
    const goiY = o.querySelector('.tro-giup');
    let mayGhi;
    let luong;
    let hen;
    if (o.dataset.luu) nut.textContent = 'Record again';

    function dongMicro() {
        clearInterval(hen);
        if (luong) {
            for (const kenh of luong.getTracks()) kenh.stop();
        }
        dangNoi = false;
        nut.disabled = false;
        nut.textContent = 'Record again';
        khoaNut();
    }
    function dung() {
        clearInterval(hen);
        if (mayGhi && mayGhi.state === 'recording') {
            nut.disabled = true;
            mayGhi.stop();
        } else {
            dongMicro();
            pha.textContent = 'Preparation cancelled';
        }
    }
    function demPha(ten, giay, tiep) {
        const het = Date.now() + giay * 1000;
        pha.textContent = ten + ' · ' + phutGiay(giay);
        hen = setInterval(function () {
            const con = (het - Date.now()) / 1000;
            pha.textContent = ten + ' · ' + phutGiay(con);
            if (han - Date.now() < 3000) dung();
            else if (con <= 0) {
                clearInterval(hen);
                tiep();
            }
        }, 150);
    }
    function batDauGhi() {
        try {
            mayGhi.start();
            nut.textContent = 'Stop and save';
            o.classList.add('dang-ghi');
            demPha('Recording', Number(o.dataset.noi), dung);
        } catch {
            dongMicro();
            pha.textContent = 'Cannot record. Check your microphone.';
        }
    }
    function chuanBi() {
        demPha('Prepare', Number(o.dataset.chuanBi), batDauGhi);
    }
    nut.onclick = async function () {
        if (dangNoi) {
            dung();
            return;
        }
        if (dangPhat) dangPhat.pause();
        dangNoi = true;
        khoaNut();
        nut.disabled = true;
        try {
            luong = await navigator.mediaDevices.getUserMedia({audio:true});
            mayGhi = new MediaRecorder(luong, {mimeType:'audio/webm', audioBitsPerSecond:48000});
            mayGhi.ondataavailable = function (e) {
                dongMicro();
                o.classList.remove('dang-ghi');
                if (!e.data.size) {
                    pha.textContent = 'No audio captured. Try again.';
                    return;
                }
                pha.textContent = 'Saving recording…';
                oGhi = o;
                banGhi = e.data;
                luu();
            };
            nut.disabled = false;
            nut.textContent = 'Cancel preparation';
            goiY.textContent = 'Recording starts automatically after preparation.';
            if (Number(o.dataset.doc) > 0) demPha('Read the schedule', Number(o.dataset.doc), chuanBi);
            else chuanBi();
        } catch {
            dongMicro();
            pha.textContent = 'Microphone unavailable';
            goiY.textContent = 'Use Chrome or Edge on HTTPS or localhost and allow microphone access.';
        }
    };
}
