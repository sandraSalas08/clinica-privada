<%@page pageEncoding="UTF-8"%>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%
    HttpSession sesFar = request.getSession(false);
    String rolFar = sesFar != null ? (String) sesFar.getAttribute("rol") : null;
    if (sesFar == null || rolFar == null) {
        response.sendRedirect(request.getContextPath() + "/loginServlet");
        return;
    }
    if (!"FARMACEUTICO".equals(rolFar) && !"ADMIN".equals(rolFar)) {
        response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
        return;
    }
    String nombreFar = (String) sesFar.getAttribute("nombreUsuario");
%>
