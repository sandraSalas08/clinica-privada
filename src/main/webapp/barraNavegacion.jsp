<%@page pageEncoding="UTF-8"%>
<%--
    Document   : barraNavegacion
    Created on : 24 abr 2026, 7:52:26 p.m.
    Author     : xyw
--%>

<nav class="navbar navbar-expand-lg fixed-top">
    <div class="container">
        <span class="logo-name">Clínica UPN</span>

        <div class="collapse navbar-collapse " id="menu">
            <ul class="navbar-nav ms-auto ">
                <li class="nav-item"><a class="nav-link" href="#">Inicio</a></li>
                <li class="nav-item"><a class="nav-link" href="#">Servicios</a></li>
                <li class="nav-item"><a class="nav-link" href="#">Contacto</a></li>
            </ul>
            <a id="iconLogin" href="${pageContext.request.contextPath}/loginServlet" class="btn ms-1 d-flex align-items-center justify-content-center">
                <img src="assets/avatar.png">
            </a>
        </div>
    </div>
</nav>