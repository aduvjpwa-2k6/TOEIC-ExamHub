const password = document.getElementById('mat_khau');
const toggle = document.getElementById('show-password');
toggle.hidden = false;
toggle.addEventListener('click', function () {
    const visible = password.type === 'password';
    password.type = visible ? 'text' : 'password';
    toggle.textContent = visible ? 'Ẩn' : 'Hiện';
    toggle.setAttribute('aria-label', visible ? 'Ẩn mật khẩu' : 'Hiện mật khẩu');
});

// Chỉ lưu tên tài khoản trên trình duyệt khi người dùng chọn ghi nhớ.
const username = document.getElementById('ten');
const remember = document.getElementById('remember-name');
try {
    const savedName = localStorage.getItem('examhub.username');
    remember.checked = Boolean(savedName);
    if (savedName && !username.value && !document.querySelector('[role="alert"]')) {
        username.value = savedName;
    }
    remember.parentElement.hidden = false;
    remember.addEventListener('change', function () {
        if (!remember.checked) localStorage.removeItem('examhub.username');
    });
    username.form.addEventListener('submit', function () {
        if (remember.checked) localStorage.setItem('examhub.username', username.value.trim());
    });
} catch {
    // Biểu mẫu vẫn hoạt động khi trình duyệt chặn bộ nhớ cục bộ.
}
