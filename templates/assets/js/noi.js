// Mỗi lần chỉ mở một micro. Dừng trước hạn chung để còn thời gian tải tệp.
for (const o of document.querySelectorAll('.noi')) {
    const nut = o.querySelector('.ghi');
    const pha = o.querySelector('.pha');
    const goiY = o.querySelector('.tro-giup');
    let mayGhi;
    let luong;
    let hen;
    let goiGhi = 0;
    if (o.dataset.luu) nut.textContent = 'Record again';

    function baoLoi(nhan, huongDan) {
        pha.textContent = nhan;
        goiY.textContent = huongDan;
    }

    function dongMicro() {
        clearInterval(hen);
        o.classList.remove('dang-ghi');
        if (luong) {
            for (const kenh of luong.getTracks()) kenh.stop();
            luong = null;
        }
        dangNoi = false;
        nut.textContent = o.dataset.luu ? 'Record again' : 'Start task';
        khoaNut();
    }
    function dung() {
        clearInterval(hen);
        if (mayGhi && mayGhi.state === 'recording') {
            nut.disabled = true;
            mayGhi.stop();
        } else {
            goiGhi++;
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
            baoLoi('Could not start recording', 'Check that another app is not using the microphone and try again.');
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
        if (!window.isSecureContext) {
            baoLoi('Microphone requires HTTPS or localhost',
                'On this computer, open ExamHub at http://localhost/TOEIC-ExamHub/ and sign in there.');
            return;
        }
        if (typeof MediaRecorder === 'undefined' || !navigator.mediaDevices?.getUserMedia) {
            baoLoi('Recording is unavailable in this browser', 'Open the exam in Chrome or Edge.');
            return;
        }
        const dinhDang = ['audio/webm;codecs=opus', 'audio/webm'].find(loai => MediaRecorder.isTypeSupported(loai));
        if (!dinhDang) {
            baoLoi('This browser cannot record WebM audio', 'Open the exam in Chrome or Edge.');
            return;
        }
        if (han - Date.now() < 3000) {
            baoLoi('Not enough time to record', 'The speaking section is closing.');
            return;
        }
        if (dangPhat) dangPhat.pause();
        dangNoi = true;
        khoaNut();
        nut.textContent = 'Cancel microphone request';
        pha.textContent = 'Waiting for microphone permission…';
        goiY.textContent = 'Choose Allow when your browser asks to use the microphone.';
        const lanGhi = ++goiGhi;
        try {
            const luongMoi = await navigator.mediaDevices.getUserMedia({audio:true});
            if (lanGhi !== goiGhi || han - Date.now() < 3000) {
                for (const kenh of luongMoi.getTracks()) kenh.stop();
                if (lanGhi === goiGhi) {
                    dongMicro();
                    baoLoi('Not enough time to record', 'The speaking section is closing.');
                }
                return;
            }
            luong = luongMoi;
            mayGhi = new MediaRecorder(luong, {mimeType:dinhDang, audioBitsPerSecond:48000});
            const cacDoan = [];
            mayGhi.ondataavailable = e => { if (e.data.size) cacDoan.push(e.data); };
            mayGhi.onerror = () => {
                goiGhi++;
                dongMicro();
                baoLoi('Recording stopped unexpectedly', 'Check the microphone connection and try again.');
            };
            mayGhi.onstop = () => {
                if (lanGhi !== goiGhi) return;
                const tep = new Blob(cacDoan, {type:dinhDang});
                if (!tep.size || tep.size > 2097152) {
                    dongMicro();
                    baoLoi(tep.size ? 'Recording exceeds 2 MB' : 'No audio was captured', 'Try recording again.');
                    return;
                }
                pha.textContent = 'Saving recording…';
                oGhi = o;
                banGhi = tep;
                dongMicro();
                luu();
            };
            nut.disabled = false;
            nut.textContent = 'Cancel preparation';
            goiY.textContent = 'Recording starts automatically after preparation.';
            if (Number(o.dataset.doc) > 0) demPha('Read the schedule', Number(o.dataset.doc), chuanBi);
            else chuanBi();
        } catch (loi) {
            if (lanGhi !== goiGhi) return;
            dongMicro();
            if (loi.name === 'NotAllowedError') {
                baoLoi('Microphone access was blocked', 'Allow the microphone in your browser’s site settings, then try again.');
            } else if (loi.name === 'NotFoundError') {
                baoLoi('No microphone found', 'Connect or enable a microphone, then try again.');
            } else {
                baoLoi('Could not open the microphone', 'Check the input device in system settings and close other apps using it.');
            }
        }
    };
}
