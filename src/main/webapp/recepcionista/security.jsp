<%@page pageEncoding="UTF-8"%>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%
    HttpSession sesRec = request.getSession(false);
    String rolRec = sesRec != null ? (String) sesRec.getAttribute("rol") : null;
    if (sesRec == null || rolRec == null) {
        response.sendRedirect(request.getContextPath() + "/loginServlet");
        return;
    }
    if (!"RECEPCIONISTA".equals(rolRec) && !"ADMIN".equals(rolRec)) {
        response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
        return;
    }
    String nombreRec = (String) sesRec.getAttribute("nombreUsuario");
%>
