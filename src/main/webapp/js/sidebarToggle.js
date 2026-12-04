// Sidebar con clic para fijar abierto/cerrado (en vez de hover), con la
// preferencia guardada en localStorage. Compartido por los 6 paneles.
(function () {
    if (localStorage.getItem('sidebarExpanded') === '1') {
        document.body.classList.add('sidebar-expanded');
    }
})();

function toggleSidebar() {
    document.body.classList.toggle('sidebar-expanded');
    localStorage.setItem('sidebarExpanded', document.body.classList.contains('sidebar-expanded') ? '1' : '0');
}

// Barra superior + fondo oscuro solo para movil (ver media query en
// sidebarCompact.css) — el boton vive fuera de .sidebar para que se pueda
// seguir tocando aunque el sidebar este colapsado a width:0.
document.addEventListener('DOMContentLoaded', function () {
    var topbar = document.createElement('div');
    topbar.className = 'mobile-topbar';
    topbar.innerHTML =
        '<button type="button" onclick="toggleSidebar()" aria-label="Abrir menú">' +
        '<i class="bi bi-list" style="font-size:1.3rem;"></i></button>' +
        '<span class="mobile-topbar-brand">Clínica UPN</span>';
    document.body.prepend(topbar);

    var backdrop = document.createElement('div');
    backdrop.className = 'sidebar-backdrop';
    backdrop.onclick = function () {
        document.body.classList.remove('sidebar-expanded');
        localStorage.setItem('sidebarExpanded', '0');
    };
    document.body.appendChild(backdrop);
});
