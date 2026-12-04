<%@page pageEncoding="UTF-8"%>
<%-- sidebarPaciente.jsp — Navegacion lateral del portal de pacientes --%>
<%
    String uri = request.getRequestURI();
    String ctx = request.getContextPath();

    int badgeCitasPaciente = 0;
    Object idPacObj = session.getAttribute("idPaciente");
    if (idPacObj != null) {
        try (java.sql.Connection conBadge = new pe.edu.conexion.Conexion().conecta();
             java.sql.PreparedStatement psBadge = conBadge.prepareStatement(
                 "SELECT COUNT(*) FROM cita WHERE idPaciente = ? AND estado = 'Pendiente' AND fecha = CURDATE()")) {
            psBadge.setInt(1, (int) idPacObj);
            try (java.sql.ResultSet rsBadge = psBadge.executeQuery()) {
                if (rsBadge.next()) badgeCitasPaciente = rsBadge.getInt(1);
            }
        } catch (Exception e) { e.printStackTrace(); }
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
        <small class="badge bg-secondary rounded-pill">PACIENTE</small>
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

    <div class="sidebar-section-label"><span class="link-text">Principal</span></div>
    <a href="<%=ctx%>/CitaPacienteServlet" class="<%= uri.equals(ctx + "/CitaPacienteServlet") ? "active" : ""%>">
        <i class="bi bi-house-door me-2"></i><span class="link-text">Inicio</span>
    </a>
    <a href="<%=ctx%>/paciente/misCitas" class="d-flex justify-content-between align-items-center <%= uri.equals(ctx + "/paciente/misCitas") ? "active" : ""%>">
        <span><i class="bi bi-calendar3 me-2"></i><span class="link-text">Mis Citas</span></span>
        <% if (badgeCitasPaciente > 0) { %><span class="badge bg-danger rounded-pill"><%= badgeCitasPaciente %></span><% } %>
    </a>
    <a href="<%=ctx%>/paciente/teleconsulta" class="<%= uri.equals(ctx + "/paciente/teleconsulta") ? "active" : ""%>">
        <i class="bi bi-camera-video me-2"></i><span class="link-text">Teleconsulta</span>
    </a>

    <a href="<%=ctx%>/paciente/misResultados" class="<%= uri.contains("misResultados") ? "active" : ""%>">
        <i class="bi bi-file-medical me-2"></i><span class="link-text">Mis Resultados</span>
    </a>
    <a href="<%=ctx%>/paciente/misPagos" class="<%= uri.contains("misPagos") ? "active" : ""%>">
        <i class="bi bi-receipt me-2"></i><span class="link-text">Mis Pagos</span>
    </a>

    <div class="sidebar-section-label"><span class="link-text">Emergencia</span></div>
    <a href="#" style="color:#ff8f8f;" title="Ambulancia" data-bs-toggle="modal" data-bs-target="#modalAmbulancia" onclick="return false;">
        <i class="bi bi-truck me-2"></i><span class="link-text">Ambulancia</span>
    </a>

    <div class="sidebar-section-label"><span class="link-text">Cuenta</span></div>
    <a href="<%=ctx%>/paciente/perfil" class="<%= uri.equals(ctx + "/paciente/perfil") ? "active" : ""%>">
        <i class="bi bi-person-circle me-2"></i><span class="link-text">Perfil</span>
    </a>

    <a href="<%=ctx%>/LogoutServlet" class="text-danger mt-2"><i class="bi bi-box-arrow-right me-2"></i><span class="link-text">Cerrar Sesi&#243;n</span></a>
</div>

<%-- MODAL AMBULANCIA --%>
<div class="modal fade" id="modalAmbulancia" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content rounded-4" style="border:none; box-shadow:0 20px 50px rgba(0,0,0,.2);">
            <div class="modal-body p-4 text-center position-relative">
                <button type="button" class="btn-close position-absolute" style="top:1.2rem; right:1.2rem;" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                <div style="width:64px;height:64px;border-radius:50%;background:rgba(220,53,69,.1);
                            display:flex;align-items:center;justify-content:center;font-size:1.8rem;margin:0 auto 16px;">
                    🚑
                </div>
                <span class="badge rounded-pill px-3 py-2 mb-2" style="background:rgba(220,53,69,.1); color:#dc3545;">
                    Solo para emergencias
                </span>
                <h5 class="fw-bold mt-2 mb-2" style="color:var(--navy);">Servicio de Ambulancia</h5>
                <p class="text-muted mb-4">Este servicio no se agenda por el sistema. Si necesitas una ambulancia ahora mismo, llama de inmediato:</p>
                <a href="tel:+51987654321" class="btn btn-danger fw-bold px-4 rounded-pill">
                    <i class="bi bi-telephone-fill me-2"></i>+51 987 654 321
                </a>
                <div class="small text-muted mt-3">También disponible: (01) 123-4567 — Atención de emergencias 24/7</div>
            </div>
        </div>
    </div>
</div>

<link rel="stylesheet" href="<%=ctx%>/css/asistente.css?v=6">
<%@ include file="../asistente.jsp" %>
