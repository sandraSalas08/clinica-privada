<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ include file="/admin/security.jsp" %>
<!DOCTYPE html>
<html>
    <head>
        <%@ include file="/bootstrap.jsp" %>
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <link rel="stylesheet" href="<%=request.getContextPath()%>/css/main.css">
        <title>Nuevo Recepcionista</title>
    </head>
    <body>
        <%@ include file="sidebar.jsp" %>
        <div class="main-content">

            <div class="container py-5" style="margin-top:80px;" >

                <div class="row justify-content-center">
                    <div class="col-md-6">

                        <a href="<%=request.getContextPath()%>/admin/usuarios?tipo=recepcionista"
                           class="btn btn-outline-secondary rounded-pill btn-sm mb-3">
                            <i class="bi bi-arrow-left me-1"></i>Volver al listado
                        </a>
                        <div class="d-flex align-items-center gap-3 mb-4">
                            <div class="d-flex align-items-center justify-content-center rounded-circle"
                                 style="width:52px;height:52px;background:rgba(13,31,60,.08);">
                                <i class="bi bi-person-badge" style="font-size:1.5rem;color:var(--navy);"></i>
                            </div>
                            <div>
                                <h3 class="logo-name mb-0">Nuevo Recepcionista</h3>
                                <p class="text-muted small mb-0">Atención al público y caja</p>
                            </div>
                        </div>

                        <%
                            String msg = request.getParameter("msg");
                            if ("ok".equals(msg)) {
                        %>
                        <div class="alert alert-success alert-dismissible fade show">
                            Recepcionista creado correctamente.
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                        <%
                        } else if ("error".equals(msg)) {
                        %>
                        <div class="alert alert-danger alert-dismissible fade show">
                            Error al crear el recepcionista. Verifique los datos.
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                        <%
                        } else if ("dni_duplicado".equals(msg)) {
                        %>
                        <div class="alert alert-warning alert-dismissible fade show">
                            <i class="bi bi-exclamation-triangle me-2"></i>
                            Ese DNI ya está registrado a nombre de: <strong><%= request.getParameter("dniOwner") %></strong>
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                        <%
                            }
                        %>

                        <div class="card p-4">
                            <form action="<%=request.getContextPath()%>/admin/gestionRecepcionistas" method="post">
                                <input type="hidden" name="action" value="insertar">

                                <div class="mb-3">
                                    <label class="form-label">Nombre completo</label>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="bi bi-person"></i></span>
                                        <input type="text" name="nombre" class="form-control" required placeholder="Nombre y apellidos">
                                    </div>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label">DNI</label>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="bi bi-card-text"></i></span>
                                        <input type="text" name="dni" class="form-control" required
                                               maxlength="8" pattern="[0-9]{8}"
                                               title="El DNI debe tener 8 d&#237;gitos"
                                               placeholder="12345678"
                                               oninput="this.value=this.value.replace(/[^0-9]/g,'')">
                                    </div>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label">Email (contacto real)</label>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="bi bi-envelope"></i></span>
                                        <input type="email" name="email" class="form-control" required placeholder="recepcionista@clinica.pe">
                                    </div>
                                    <div class="form-text">El usuario para iniciar sesión se genera automáticamente (nombre.apellido@clinica.upn.pe).</div>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label">Contraseña</label>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="bi bi-lock"></i></span>
                                        <input type="password" name="password" id="passwordInput" class="form-control" required minlength="6">
                                        <button type="button" class="btn btn-outline-secondary" onclick="togglePassword('passwordInput', this)">
                                            <i class="bi bi-eye"></i>
                                        </button>
                                    </div>
                                </div>

                                <div class="d-flex gap-3 mt-2">
                                    <button type="submit" class="btn btn-gold px-4">
                                        <i class="bi bi-check2-circle me-1"></i>Crear Recepcionista
                                    </button>
                                    <a href="<%=request.getContextPath()%>/admin/usuarios?tipo=recepcionista"
                                       class="btn btn-outline-secondary rounded-pill px-4">Cancelar</a>
                                </div>
                            </form>
                        </div>

                    </div>
                </div>

            </div>
        </div>
        <button type="button" class="btn btn-outline-secondary rounded-pill px-3"
                style="position:fixed; bottom:24px; right:24px; z-index:1050;"
                onclick="llenarDatosPrueba()" title="Solo para pruebas">
            <i class="bi bi-magic me-1"></i>Datos de prueba
        </button>
        <script>
            async function llenarDatosPrueba() {
                const r = await fetch('<%=request.getContextPath()%>/generarDatosPrueba?tipo=recepcionista');
                const d = await r.json();
                document.querySelector('[name="nombre"]').value = d.nombre;
                document.querySelector('[name="email"]').value = d.email;
                document.querySelector('[name="dni"]').value = d.dni;
                document.querySelector('[name="password"]').value = d.password;
            }
            function togglePassword(inputId, btn) {
                const input = document.getElementById(inputId);
                const icon = btn.querySelector('i');
                const visible = input.type === 'text';
                input.type = visible ? 'password' : 'text';
                icon.classList.toggle('bi-eye', visible);
                icon.classList.toggle('bi-eye-slash', !visible);
            }
        </script>
    </body>
</html>
