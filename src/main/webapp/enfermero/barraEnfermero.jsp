<%@page pageEncoding="UTF-8"%>
<%
    String uriEnf = request.getRequestURI();
    String ctxEnf = request.getContextPath();
%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/sidebarCompact.css?v=2">
<script src="${pageContext.request.contextPath}/js/sidebarToggle.js?v=2"></script>
<div class="sidebar">
    <div class="sidebar-header">
        <button onclick="toggleSidebar()" class="sidebar-toggle-btn mb-2" title="Fijar/ocultar menú">
            <i class="bi bi-list" style="font-size:1.3rem;"></i>
        </button>
        <div style="width:56px;height:56px;border-radius:50%;background:linear-gradient(135deg,#c4880a,#f0a830);display:flex;align-items:center;justify-content:center;margin:0 auto 12px;">
            <i class="bi bi-heart-pulse" style="font-size:1.4rem;color:#0d1f3c;"></i>
        </div>
        <h4 style="color:#c4880a;font-size:1.2rem;margin-bottom:4px;">Clínica UPN</h4>
        <small class="badge bg-secondary rounded-pill">ENFERMERÍA</small>
        <div class="small mt-1 opacity-75"><%= nombreEnf != null ? nombreEnf : "" %></div>
    </div>

    <div class="sidebar-section-label"><span class="link-text">Principal</span></div>
    <a href="<%=ctxEnf%>/enfermero/home" class="<%= uriEnf.contains("/enfermero/home") ? "active" : "" %>">
        <i class="bi bi-house-door me-2"></i><span class="link-text">Panel Enfermería</span>
    </a>

    <div class="sidebar-section-label"><span class="link-text">Enfermería</span></div>
    <a href="<%=ctxEnf%>/enfermero/triaje" class="<%= uriEnf.contains("/enfermero/triaje") || uriEnf.contains("/enfermero/atender") ? "active" : "" %>">
        <i class="bi bi-clipboard2-pulse me-2"></i><span class="link-text">Agenda / Triaje (Hoy)</span>
    </a>
    <a href="<%=ctxEnf%>/enfermero/agendaFecha" class="<%= uriEnf.contains("/enfermero/agendaFecha") ? "active" : "" %>">
        <i class="bi bi-calendar3 me-2"></i><span class="link-text">Agenda por Fecha</span>
    </a>
    <a href="<%=ctxEnf%>/enfermero/historial" class="<%= uriEnf.contains("/enfermero/historial") ? "active" : "" %>">
        <i class="bi bi-graph-up me-2"></i><span class="link-text">Historial de Pacientes</span>
    </a>

    <div class="sidebar-section-label"><span class="link-text">Cuenta</span></div>
    <a href="<%=ctxEnf%>/enfermero/perfil" class="<%= uriEnf.contains("/enfermero/perfil") ? "active" : "" %>">
        <i class="bi bi-person-circle me-2"></i><span class="link-text">Mi Perfil</span>
    </a>
    <a href="<%=ctxEnf%>/LogoutServlet" class="text-danger mt-2">
        <i class="bi bi-box-arrow-right me-2"></i><span class="link-text">Cerrar Sesión</span>
    </a>
</div>
