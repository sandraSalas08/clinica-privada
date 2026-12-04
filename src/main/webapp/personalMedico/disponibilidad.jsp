<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%--
    El doctor ya no configura su propio horario semanal (lo asigna el
    administrador). Esta pagina queda deshabilitada a proposito, incluso si
    se entra directo por la URL .jsp sin pasar por el servlet.
--%>
<% response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp"); %>
