<%@page pageEncoding="UTF-8"%>
<%
    String uriFar = request.getRequestURI();
    String ctxFar = request.getContextPath();
    int badgeRecetas = 0;
    try (java.sql.Connection conB = new pe.edu.conexion.Conexion().conecta();
         java.sql.PreparedStatement psB = conB.prepareStatement("SELECT COUNT(*) FROM receta WHERE estado='Pendiente'");
         java.sql.ResultSet rsB = psB.executeQuery()) {
        if (rsB.next()) badgeRecetas = rsB.getInt(1);
    } catch (Exception e) {}
%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/sidebarCompact.css?v=4">
<script src="${pageContext.request.contextPath}/js/sidebarToggle.js?v=4"></script>
<div class="sidebar">
    <div class="sidebar-header">
        <button onclick="toggleSidebar()" class="sidebar-toggle-btn mb-2" title="Fijar/ocultar menú">
            <i class="bi bi-list" style="font-size:1.3rem;"></i>
        </button>
        <div style="width:56px;height:56px;border-radius:50%;background:linear-gradient(135deg,#c4880a,#f0a830);display:flex;align-items:center;justify-content:center;margin:0 auto 12px;">
            <i class="bi bi-capsule" style="font-size:1.4rem;color:#0d1f3c;"></i>
        </div>
        <h4 style="color:#c4880a;font-size:1.2rem;margin-bottom:4px;">Clínica UPN</h4>
        <small class="badge bg-secondary rounded-pill">FARMACIA</small>
        <div class="small mt-1 opacity-75">${sessionScope.nombreUsuario}</div>
    </div>

    <div class="sidebar-section-label"><span class="link-text">Principal</span></div>
    <a href="<%=ctxFar%>/farmaceutico/home" class="<%= uriFar.contains("/farmaceutico/home") ? "active" : "" %>">
        <i class="bi bi-house-door me-2"></i><span class="link-text">Panel Farmacia</span>
    </a>

    <div class="sidebar-section-label"><span class="link-text">Farmacia</span></div>
    <a href="<%=ctxFar%>/farmaceutico/medicamentos" class="<%= uriFar.contains("medicamentos") ? "active" : "" %>">
        <i class="bi bi-capsule me-2"></i><span class="link-text">Medicamentos</span>
    </a>
    <a href="<%=ctxFar%>/farmaceutico/ventas" class="d-flex justify-content-between align-items-center <%= uriFar.contains("/ventas") ? "active" : "" %>">
        <span><i class="bi bi-cart me-2"></i><span class="link-text">Recetas / Ventas</span></span>
        <% if (badgeRecetas > 0) { %><span class="badge bg-danger rounded-pill"><%= badgeRecetas %></span><% } %>
    </a>
    <a href="<%=ctxFar%>/farmaceutico/ventaDirecta" class="<%= uriFar.contains("ventaDirecta") ? "active" : "" %>">
        <i class="bi bi-cart-plus me-2"></i><span class="link-text">Venta Directa</span>
    </a>
    <a href="<%=ctxFar%>/farmaceutico/comprobantes" class="<%= uriFar.contains("comprobantes") ? "active" : "" %>">
        <i class="bi bi-receipt me-2"></i><span class="link-text">Comprobantes</span>
    </a>

    <div class="sidebar-section-label"><span class="link-text">Cuenta</span></div>
    <a href="<%=ctxFar%>/farmaceutico/perfil" class="<%= uriFar.contains("/farmaceutico/perfil") ? "active" : "" %>">
        <i class="bi bi-person-circle me-2"></i><span class="link-text">Mi Perfil</span>
    </a>
    <a href="<%=ctxFar%>/LogoutServlet" class="text-danger mt-2">
        <i class="bi bi-box-arrow-right me-2"></i><span class="link-text">Cerrar Sesión</span>
    </a>
</div>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/asistente.css?v=6">
<%@ include file="../asistente.jsp" %>
