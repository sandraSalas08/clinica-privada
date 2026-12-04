/* Sidebar compartido por los paneles. Conserva el rail compacto en escritorio
   y abre un drawer superpuesto en móvil. */
(function () {
    'use strict';

    if (window.__clinicaSidebarToggleBound) return;
    window.__clinicaSidebarToggleBound = true;

    var initialized = false;
    var mobileQuery = window.matchMedia('(max-width: 768px)');

    function readPreference() {
        try {
            return window.localStorage.getItem('sidebarExpanded') === '1';
        } catch (ignore) {
            return false;
        }
    }

    function savePreference(expanded) {
        if (mobileQuery.matches) return;
        try {
            window.localStorage.setItem('sidebarExpanded', expanded ? '1' : '0');
        } catch (ignore) {
            // El menú sigue funcionando si el navegador bloquea el almacenamiento.
        }
    }

    function syncControls() {
        var expanded = document.body.classList.contains('sidebar-expanded');
        var sidebar = document.querySelector('.sidebar');
        if (sidebar) sidebar.inert = mobileQuery.matches && !expanded;
        document.querySelectorAll('.sidebar-toggle-btn, .mobile-topbar-toggle').forEach(function (button) {
            button.setAttribute('aria-expanded', String(expanded));
            button.setAttribute('aria-label', expanded ? 'Contraer menú' : 'Expandir menú');
        });
    }

    function setExpanded(expanded, persist) {
        if (!document.body) return;
        document.body.classList.toggle('sidebar-expanded', Boolean(expanded));
        if (persist) savePreference(Boolean(expanded));
        syncControls();
    }

    window.toggleSidebar = function () {
        setExpanded(!document.body.classList.contains('sidebar-expanded'), true);
    };

    function markCurrentLink(sidebar) {
        var current = new URL(window.location.href);
        var links = Array.prototype.slice.call(sidebar.querySelectorAll('a[href]'));
        var serverActive = links.find(function (link) { return link.classList.contains('active'); });
        var candidates = links.map(function (link) {
            try {
                if (link.getAttribute('href').startsWith('#') || link.hasAttribute('data-bs-toggle')) return null;
                var target = new URL(link.getAttribute('href'), current.href);
                if (target.origin !== current.origin || target.pathname.replace(/\/$/, '') !== current.pathname.replace(/\/$/, '')) return null;
                var queryMatches = 0;
                var queryCount = 0;
                target.searchParams.forEach(function (value, key) {
                    queryCount++;
                    if (current.searchParams.get(key) === value) queryMatches++;
                });
                return {link: link, score: queryMatches * 10 - queryCount};
            } catch (ignore) {
                return null;
            }
        }).filter(Boolean);

        var active = candidates.sort(function (a, b) { return b.score - a.score; })[0]
                || (serverActive ? {link: serverActive} : null);
        links.forEach(function (link) {
            link.classList.toggle('active', Boolean(active && active.link === link));
            if (active && active.link === link) link.setAttribute('aria-current', 'page');
            else link.removeAttribute('aria-current');
        });
    }

    function initialize() {
        if (initialized || !document.body) return;
        initialized = true;

        var sidebar = document.querySelector('.sidebar');
        if (sidebar) {
            if (!sidebar.id) sidebar.id = 'app-sidebar';
            sidebar.setAttribute('role', 'navigation');
            if (!sidebar.hasAttribute('aria-label')) sidebar.setAttribute('aria-label', 'Navegación principal');
            markCurrentLink(sidebar);
            sidebar.querySelectorAll('a[href]').forEach(function (link) {
                var text = link.querySelector('.link-text');
                if (text && !link.hasAttribute('title')) link.title = text.textContent.trim();
            });
            sidebar.querySelectorAll('.sidebar-toggle-btn').forEach(function (button) {
                button.type = 'button';
                button.setAttribute('aria-controls', sidebar.id);
                button.setAttribute('aria-expanded', 'false');
                if (!button.hasAttribute('aria-label')) button.setAttribute('aria-label', 'Expandir menú');
            });
        }

        var topbar = document.createElement('div');
        topbar.className = 'mobile-topbar';
        topbar.setAttribute('aria-label', 'Barra de navegación móvil');
        var toggle = document.createElement('button');
        toggle.type = 'button';
        toggle.className = 'mobile-topbar-toggle';
        toggle.setAttribute('aria-controls', sidebar ? sidebar.id : 'app-sidebar');
        toggle.setAttribute('aria-expanded', 'false');
        toggle.setAttribute('aria-label', 'Expandir menú');
        var icon = document.createElement('i');
        icon.className = 'bi bi-list';
        icon.setAttribute('aria-hidden', 'true');
        toggle.appendChild(icon);
        var brand = document.createElement('span');
        brand.className = 'mobile-topbar-brand';
        brand.textContent = 'Clínica UPN';
        topbar.append(toggle, brand);
        document.body.prepend(topbar);

        var backdrop = document.createElement('div');
        backdrop.className = 'sidebar-backdrop';
        backdrop.setAttribute('aria-hidden', 'true');
        document.body.appendChild(backdrop);

        toggle.addEventListener('click', window.toggleSidebar);
        backdrop.addEventListener('click', function () { setExpanded(false, true); });
        document.addEventListener('keydown', function (event) {
            if (event.key === 'Escape' && mobileQuery.matches && document.body.classList.contains('sidebar-expanded')) {
                setExpanded(false, true);
                toggle.focus();
            }
        });
        if (sidebar) sidebar.addEventListener('click', function (event) {
            var link = event.target instanceof Element && event.target.closest('a[href]');
            if (mobileQuery.matches && link && link.getAttribute('data-bs-toggle') !== 'collapse') {
                setExpanded(false, true);
                toggle.focus();
            }
        });

        var onViewportChange = function (event) {
            if (event.matches) setExpanded(false, false);
            else setExpanded(readPreference(), false);
        };
        if (mobileQuery.addEventListener) mobileQuery.addEventListener('change', onViewportChange);
        else mobileQuery.addListener(onViewportChange);

        setExpanded(mobileQuery.matches ? false : readPreference(), false);
    }

    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', initialize, {once: true});
    else initialize();
}());
