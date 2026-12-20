const menuButton = document.getElementById('menu-toggle');
menuButton.addEventListener('click', function () {
    const collapsed = document.body.classList.toggle('menu-collapsed');
    menuButton.title = collapsed ? 'Mở menu' : 'Thu gọn menu';
    menuButton.setAttribute('aria-label', menuButton.title);
    menuButton.setAttribute('aria-expanded', String(!collapsed));
});
