<%@page pageEncoding="UTF-8"%>
<%-- sidebar.jsp — Navegacion lateral del panel de administracion --%>
<%
    String uri = request.getRequestURI();
    String ctx = request.getContextPath();
    String rolSidebar = (String) session.getAttribute("rol");
    boolean esAdmin = "ADMIN".equals(rolSidebar);
    boolean esFarmaceutico = "FARMACEUTICO".equals(rolSidebar);
    boolean esRecepcionista = "RECEPCIONISTA".equals(rolSidebar);
%>
<%
    int sidebarCitasHoy = 0;
    int sidebarTotalPendientes = 0;
    try (java.sql.Connection con = new pe.edu.conexion.Conexion().conecta()) {
        try (java.sql.PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM cita WHERE estado='Pendiente' AND fecha = CURDATE()"); java.sql.ResultSet rs = ps.executeQuery()) {
            if (rs.next()) sidebarCitasHoy = rs.getInt(1);
        }
        try (java.sql.PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM cita WHERE estado IN ('Pendiente','Confirmada','En Espera','En Atencion')"); java.sql.ResultSet rs = ps.executeQuery()) {
            if (rs.next()) sidebarTotalPendientes = rs.getInt(1);
        }
    } catch (Exception e) {
        e.printStackTrace();
    }
%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/sidebarCompact.css?v=4">
<script src="${pageContext.request.contextPath}/js/sidebarToggle.js?v=4"></script>

<div class="sidebar">
    <div class="sidebar-header">
        <button onclick="toggleSidebar()" class="sidebar-toggle-btn mb-2" title="Fijar/ocultar menú">
            <i class="bi bi-list" style="font-size:1.3rem;"></i>
        </button>
        <div class="sidebar-icon-badge"><i class="bi bi-hospital" style="font-size:1.4rem; color:#0d1f3c;"></i></div>
        <h4 class="logo-name" style="color:var(--gold, #c4880a); font-size:1.2rem; margin-bottom:6px;">Cl&#237;nica UPN</h4>
        <small class="badge bg-secondary rounded-pill">
            <%= esFarmaceutico ? "Panel Farmacéutico" : esRecepcionista ? "Panel Recepción" : "Panel Administrador" %>
        </small>
        <button onclick="toggleTheme()" style="background:rgba(255,255,255,.08); border:none; color:#fff; border-radius:50px; width:36px; height:36px; margin-top:10px;">
            <i class="bi bi-moon-stars" id="themeIcon"></i>
        </button>
        <script>
            (function () {
                if (localStorage.getItem('clinicaTheme') === 'dark') {
                    document.documentElement.setAttribute('data-theme', 'dark');
                }
            })();
            function toggleTheme() {
                const isDark = document.documentElement.getAttribute('data-theme') === 'dark';
                if (isDark) {
                    document.documentElement.removeAttribute('data-theme');
                    localStorage.setItem('clinicaTheme', 'light');
                } else {
                    document.documentElement.setAttribute('data-theme', 'dark');
                    localStorage.setItem('clinicaTheme', 'dark');
                }
                document.getElementById('themeIcon').className =
                        document.documentElement.getAttribute('data-theme') === 'dark' ? 'bi bi-sun' : 'bi bi-moon-stars';
            }
            document.addEventListener('DOMContentLoaded', function () {
                document.getElementById('themeIcon').className =
                        document.documentElement.getAttribute('data-theme') === 'dark' ? 'bi bi-sun' : 'bi bi-moon-stars';
            });
        </script>
    </div>
    <% if (esAdmin) { %>
    <%-- Antes este link filtraba solo por estado=Pendiente (cualquier fecha,
         pasada o futura) mientras el badge de al lado SI contaba solo las
         de hoy — dos cosas distintas bajo el mismo boton "Citas de Hoy".
         Ahora el link filtra exactamente lo mismo que cuenta el badge. --%>
    <a href="<%=ctx%>/admin/citas?estado=Pendiente&fechaDesde=<%=java.time.LocalDate.now()%>&fechaHasta=<%=java.time.LocalDate.now()%>" class="d-flex justify-content-between align-items-center">
        <span><i class="bi bi-bell me-2"></i><span class="link-text">Citas de Hoy</span></span>
        <% if (sidebarCitasHoy > 0) {%>
        <span class="badge rounded-pill" style="background:var(--gold, #c4880a);"><%= sidebarCitasHoy%></span>
        <% } else { %>
        <span class="badge rounded-pill" style="background:rgba(255,255,255,.15);">0</span>
        <% }%>
    </a>
    <% } %>
    <div class="sidebar-section-label"><span class="link-text">Principal</span></div>
    <a href="<%=ctx%>/<%= esFarmaceutico ? "farmaceutico/home" : esRecepcionista ? "recepcionista/home" : "admin/dashboard" %>"
       class="<%= (uri.equals(ctx + "/admin/homeAdmin") || uri.equals(ctx + "/admin/dashboard") || uri.equals(ctx + "/farmaceutico/home") || uri.equals(ctx + "/recepcionista/home")) ? "active" : ""%>">
        <i class="bi bi-house-door me-2"></i><span class="link-text">Panel Principal</span>
    </a>
    <% if (esAdmin) { %>
    <a href="<%=ctx%>/admin/citas" class="d-flex justify-content-between align-items-center <%= uri.equals(ctx + "/admin/citas") ? "active" : ""%>">
        <span><i class="bi bi-calendar3 me-2"></i><span class="link-text">Citas (Flujos)</span></span>
        <% if (sidebarTotalPendientes > 0) { %><span class="badge rounded-pill" style="background:rgba(255,255,255,.15);"><%= sidebarTotalPendientes %></span><% } %>
    </a>

    <a href="<%=ctx%>/admin/atencion-en-vivo" class="d-flex justify-content-between align-items-center <%= uri.endsWith("/atencion-en-vivo") ? "active" : ""%>"><span><i class="bi bi-headset me-2"></i><span class="link-text">Atencion en vivo</span></span><span id="soportePendientesBadge" class="badge rounded-pill" hidden>0</span></a>
    <div class="sidebar-section-label"><span class="link-text">Gesti&#243;n</span></div>
    <a href="<%=ctx%>/admin/usuarios" class="<%= uri.equals(ctx + "/admin/usuarios") ? "active" : ""%>">
        <i class="bi bi-people me-2"></i><span class="link-text">Usuarios</span>
    </a>

    <div class="sidebar-section-label"><span class="link-text">Reportes</span></div>
    <a href="<%=ctx%>/admin/historiaClinica" class="<%= uri.equals(ctx + "/admin/historiaClinica") ? "active" : ""%>">
        <i class="bi bi-folder2-open me-2"></i><span class="link-text">Historia Cl&#237;nica</span>
    </a>

    <div class="sidebar-section-label"><span class="link-text">Sistema</span></div>
    <a href="<%=ctx%>/admin/configuracion" class="<%= uri.equals(ctx + "/admin/configuracion") ? "active" : ""%>">
        <i class="bi bi-gear me-2"></i><span class="link-text">Configuraci&#243;n</span>
    </a>
    <% } %>

    <% if (esAdmin || esFarmaceutico) { %>
    <div class="sidebar-section-label"><span class="link-text">Farmacia</span></div>
    <a href="<%=ctx%>/admin/farmacia" class="<%= uri.equals(ctx + "/admin/farmacia") ? "active" : ""%>">
        <i class="bi bi-capsule me-2"></i><span class="link-text">Medicamentos</span>
    </a>
    <a href="<%=ctx%>/admin/ventas" class="<%= uri.equals(ctx + "/admin/ventas") ? "active" : ""%>">
        <i class="bi bi-cart3 me-2"></i><span class="link-text">Ventas</span>
    </a>
    <a href="<%=ctx%>/admin/comprobantes" class="<%= uri.equals(ctx + "/admin/comprobantes") ? "active" : ""%>">
        <i class="bi bi-receipt me-2"></i><span class="link-text">Comprobantes</span>
    </a>
    <% } %>

    <% if (esRecepcionista) { %>
    <div class="sidebar-section-label"><span class="link-text">Recepci&#243;n</span></div>
    <a href="<%=ctx%>/recepcionista/citas" class="<%= uri.equals(ctx + "/recepcionista/citas") ? "active" : ""%>">
        <i class="bi bi-calendar3 me-2"></i><span class="link-text">Gesti&#243;n de Citas</span>
    </a>
    <a href="<%=ctx%>/recepcionista/pacientes" class="<%= uri.equals(ctx + "/recepcionista/pacientes") ? "active" : ""%>">
        <i class="bi bi-person-plus me-2"></i><span class="link-text">Registrar Paciente</span>
    </a>
    <% } %>

    <% if (esAdmin) { %>
    <div class="sidebar-section-label"><span class="link-text">Supervisi&#243;n</span></div>
    <a href="<%=ctx%>/admin/asignaciones" class="<%= uri.equals(ctx + "/admin/asignaciones") ? "active" : ""%>">
        <i class="bi bi-link-45deg me-2"></i><span class="link-text">Asignaciones</span>
    </a>
    <a href="<%=ctx%>/admin/seguimiento" class="<%= uri.equals(ctx + "/admin/seguimiento") ? "active" : ""%>">
        <i class="bi bi-graph-up me-2"></i><span class="link-text">Seguimiento</span>
    </a>
    <a href="<%=ctx%>/admin/registroHoras" class="<%= uri.equals(ctx + "/admin/registroHoras") ? "active" : ""%>">
        <i class="bi bi-clock-history me-2"></i><span class="link-text">Control de Horas</span>
    </a>
    <% } %>

    <a href="<%=ctx%>/<%= esFarmaceutico ? "farmaceutico/perfil" : esRecepcionista ? "recepcionista/perfil" : "admin/perfil" %>" class="mt-5">
        <i class="bi bi-person-circle me-2"></i><span class="link-text">Mi Perfil</span>
    </a>
    <a href="<%=ctx%>/LogoutServlet" class="text-danger mt-2"><i class="bi bi-box-arrow-right me-2"></i><span class="link-text">Cerrar Sesi&#243;n</span></a>
</div>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/asistente.css?v=6">
<script src="/js/soporte-badge.js" defer></script>
<%@ include file="../asistente.jsp" %>


