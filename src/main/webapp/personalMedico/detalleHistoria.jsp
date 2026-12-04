<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%--
    Reemplazada por listaHistorias.jsp (misma info, con buscador propio).
    Se deja este redirect por si algo la enlaza directo por la URL .jsp.
--%>
<% response.sendRedirect(request.getContextPath() + "/personalMedico/detalleHistoria"); %>
