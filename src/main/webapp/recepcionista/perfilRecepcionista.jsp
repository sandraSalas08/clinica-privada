<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <title>Mi Perfil — Clínica UPN</title>
    </head>
    <body>
        <% String nombreRec = (String) session.getAttribute("nombreUsuario"); %>
        <%@ include file="barraRecepcionista.jsp" %>
        <%@ include file="/perfilStaffBody.jsp" %>
    </body>
</html>
