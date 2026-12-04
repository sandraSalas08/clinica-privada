<%@page pageEncoding="UTF-8"%>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%
    HttpSession sesEnf = request.getSession(false);
    String rolEnf = sesEnf != null ? (String) sesEnf.getAttribute("rol") : null;
    if (sesEnf == null || rolEnf == null) {
        response.sendRedirect(request.getContextPath() + "/loginServlet");
        return;
    }
    if (!"ENFERMERO".equals(rolEnf) && !"ADMIN".equals(rolEnf)) {
        response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
        return;
    }
    String nombreEnf = (String) sesEnf.getAttribute("nombreUsuario");
%>
