<%@page pageEncoding="UTF-8"%>
<%
    String uriRec = request.getRequestURI();
    String ctxRec = request.getContextPath();
%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/sidebarCompact.css?v=4">
<script src="${pageContext.request.contextPath}/js/sidebarToggle.js?v=4"></script>
<div class="sidebar">
    <div class="sidebar-header">
        <button onclick="toggleSidebar()" class="sidebar-toggle-btn mb-2" title="Fijar/ocultar menú">
            <i class="bi bi-list" style="font-size:1.3rem;"></i>
        </button>
        <div style="width:56px;height:56px;border-radius:50%;background:linear-gradient(135deg,#c4880a,#f0a830);display:flex;align-items:center;justify-content:center;margin:0 auto 12px;">
            <i class="bi bi-person-badge" style="font-size:1.4rem;color:#0d1f3c;"></i>
        </div>
        <h4 style="color:#c4880a;font-size:1.2rem;margin-bottom:4px;">Clínica UPN</h4>
        <small class="badge bg-secondary rounded-pill">RECEPCIÓN</small>
        <div class="small mt-1 opacity-75">${sessionScope.nombreUsuario}</div>
    </div>

    <div class="sidebar-section-label"><span class="link-text">Principal</span></div>
    <a href="<%=ctxRec%>/recepcionista/home" class="<%= uriRec.contains("/recepcionista/home") ? "active" : "" %>">
        <i class="bi bi-house-door me-2"></i><span class="link-text">Panel Recepción</span>
    </a>

    <div class="sidebar-section-label"><span class="link-text">Recepción</span></div>
    <a href="<%=ctxRec%>/recepcionista/citas" class="<%= uriRec.contains("/recepcionista/citas") ? "active" : "" %>">
        <i class="bi bi-calendar3 me-2"></i><span class="link-text">Gestión de Citas</span>
    </a>
    <a href="<%=ctxRec%>/recepcionista/pacientes" class="<%= uriRec.contains("/recepcionista/pacientes") ? "active" : "" %>">
        <i class="bi bi-person-plus me-2"></i><span class="link-text">Registrar Paciente</span>
    </a>

    <div class="sidebar-section-label"><span class="link-text">Cuenta</span></div>
    <a href="<%=ctxRec%>/recepcionista/perfil" class="<%= uriRec.contains("/recepcionista/perfil") ? "active" : "" %>">
        <i class="bi bi-person-circle me-2"></i><span class="link-text">Mi Perfil</span>
    </a>
    <a href="<%=ctxRec%>/LogoutServlet" class="text-danger mt-2">
        <i class="bi bi-box-arrow-right me-2"></i><span class="link-text">Cerrar Sesión</span>
    </a>
</div>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/asistente.css?v=6">
<%@ include file="../asistente.jsp" %>
