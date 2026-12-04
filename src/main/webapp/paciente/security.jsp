<%@page pageEncoding="UTF-8"%>
<%-- Verificación de sesión y rol (seguridad a nivel JSP) --%>
<%
    String rolCheck = (String) session.getAttribute("rol");
    if (rolCheck == null || !"PACIENTE".equals(rolCheck)) {
        response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
        return;
    }
    String nombreAdmin = (String) request.getAttribute("nombreAdmin");
    if (nombreAdmin == null)
        nombreAdmin = (String) session.getAttribute("nombreUsuario");
%>