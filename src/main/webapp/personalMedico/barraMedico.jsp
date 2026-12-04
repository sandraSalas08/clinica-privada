<%@page pageEncoding="UTF-8"%>
<%-- sidebarMedico.jsp — Navegacion lateral del personal medico --%>
<%
    String tipoMedico = (String) session.getAttribute("tipoMedico");
    boolean esDoctor = "DOCTOR".equalsIgnoreCase(tipoMedico);
    String uri = request.getRequestURI();
    String ctx = request.getContextPath();

    int badgeCitasMedico = 0;
    Object idMedObj = session.getAttribute("idPersonalMedico");
    if (idMedObj != null) {
        try (java.sql.Connection conBadge = new pe.edu.conexion.Conexion().conecta();
             java.sql.PreparedStatement psBadge = conBadge.prepareStatement(
                 "SELECT COUNT(*) FROM cita WHERE idPersonalMedico = ? AND estado = 'Pendiente' AND fecha = CURDATE()")) {
            psBadge.setInt(1, (int) idMedObj);
            try (java.sql.ResultSet rsBadge = psBadge.executeQuery()) {
                if (rsBadge.next()) badgeCitasMedico = rsBadge.getInt(1);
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
        <small class="badge bg-secondary rounded-pill"><%= esDoctor ? "DOCTOR" : "PRACTICANTE"%></small>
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
    <a href="<%=ctx%>/personalMedico/home" class="<%= uri.equals(ctx + "/personalMedico/home") ? "active" : ""%>">
        <i class="bi bi-house-door me-2"></i><span class="link-text">Panel</span>
    </a>
    <a href="<%=ctx%>/personalMedico/agenda" class="d-flex justify-content-between align-items-center <%= uri.equals(ctx + "/personalMedico/agenda") ? "active" : ""%>">
        <span><i class="bi bi-calendar3 me-2"></i><span class="link-text">Agenda</span></span>
        <% if (badgeCitasMedico > 0) { %><span class="badge bg-danger rounded-pill"><%= badgeCitasMedico %></span><% } %>
    </a>
    <% if (esDoctor) { %>
    <a href="<%=ctx%>/personalMedico/horarios" class="<%= uri.equals(ctx + "/personalMedico/horarios") ? "active" : ""%>">
        <i class="bi bi-calendar-x me-2"></i><span class="link-text">Horarios Bloqueados</span>
    </a>
    <% } %>

    <div class="sidebar-section-label"><span class="link-text">Atenci&#243;n</span></div>
    <a href="<%=ctx%>/personalMedico/teleconsulta" class="<%= uri.equals(ctx + "/personalMedico/teleconsulta") ? "active" : ""%>">
        <i class="bi bi-camera-video me-2"></i><span class="link-text">Teleconsulta</span>
    </a>
    <a href="<%=ctx%>/personalMedico/detalleHistoria" class="<%= uri.equals(ctx + "/personalMedico/detalleHistoria") ? "active" : ""%>">
        <i class="bi bi-folder2-open me-2"></i><span class="link-text">Historias</span>
    </a>
    <a href="<%=ctx%>/personalMedico/receta" class="<%= uri.equals(ctx + "/personalMedico/receta") ? "active" : ""%>">
        <i class="bi bi-prescription2 me-2"></i><span class="link-text">Recetas</span>
    </a>
    <% if (esDoctor) { %>
    <a href="<%=ctx%>/personalMedico/registroHoras" class="<%= uri.equals(ctx + "/personalMedico/registroHoras") ? "active" : ""%>">
        <i class="bi bi-clock-history me-2"></i><span class="link-text">Horas Practicantes</span>
    </a>
    <% } else { %>
    <a href="<%=ctx%>/personalMedico/misNotas" class="<%= uri.equals(ctx + "/personalMedico/misNotas") ? "active" : ""%>">
        <i class="bi bi-journal-check me-2"></i><span class="link-text">Mis Notas</span>
    </a>
    <% } %>

    <div class="sidebar-section-label"><span class="link-text">Reportes</span></div>
    <% if (esDoctor) {%>
    <a href="<%=ctx%>/personalMedico/supervisarPracticante" class="<%= uri.equals(ctx + "/personalMedico/supervisarPracticante") ? "active" : ""%>">
        <i class="bi bi-graph-up me-2"></i><span class="link-text">Supervisi&#243;n</span>
    </a>
    <% }%>
    <a href="<%=ctx%>/personalMedico/reportes" class="<%= uri.equals(ctx + "/personalMedico/reportes") ? "active" : ""%>">
        <i class="bi bi-file-earmark-bar-graph me-2"></i><span class="link-text">Reportes</span>
    </a>

    <a href="<%=ctx%>/personalMedico/perfil" class="mt-5"><i class="bi bi-person-circle me-2"></i><span class="link-text">Mi Perfil</span></a>
    <a href="<%=ctx%>/LogoutServlet" class="text-danger mt-2"><i class="bi bi-box-arrow-right me-2"></i><span class="link-text">Cerrar Sesi&#243;n</span></a>
</div>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/asistente.css?v=6">
<%@ include file="../asistente.jsp" %>
