<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Iniciar Sesión — Clínica UPN</title>
        <%@include file="bootstrap.jsp"%>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/login.css">
    </head>
    <body>

        <!-- Back Button -->
        <div class="login-nav">
            <a href="${pageContext.request.contextPath}/index.jsp" class="btn-back">
                <i class="bi bi-arrow-left"></i> Volver a la página principal
            </a>
        </div>

        <!-- Background Decoration -->
        <div class="blob-1"></div>
        <div class="blob-2"></div>

        <div class="login-card text-center">
            <div class="brand-icon">
                <i class="bi bi-shield-plus"></i>
            </div>

            <h1 class="login-title">Iniciar Sesión</h1>
            <p class="login-subtitle">Ingresa tus credenciales para acceder al sistema</p>

            <div class="d-flex gap-2 mb-4" role="group">
                <button type="button" id="btnTipoPaciente" class="btn btn-gold flex-fill" onclick="seleccionarTipo('paciente')">
                    <i class="bi bi-person me-1"></i>Soy Paciente
                </button>
                <button type="button" id="btnTipoPersonal" class="btn btn-outline-secondary flex-fill" onclick="seleccionarTipo('personal')">
                    <i class="bi bi-briefcase me-1"></i>Soy Personal
                </button>
            </div>

            <form action="loginServlet" method="post" class="text-start">
                <input type="hidden" name="tipoSeleccionado" id="inputTipoSeleccionado" value="paciente">

                <div class="mb-4">
                    <label class="form-label">Usuario</label>
                    <div class="input-group">
                        <span class="input-group-text"><i class="bi bi-person" id="iconoUsuario"></i></span>
                        <input type="text" name="login" id="inputLogin" class="form-control with-icon"
                               placeholder="Tu número de DNI" maxlength="8" required>
                    </div>
                    <div class="form-text" id="ayudaUsuario">Ingresa tu DNI para acceder a tus citas y resultados.</div>
                </div>

                <div class="mb-4">
                    <label class="form-label">Contraseña</label>
                    <div class="input-group">
                        <span class="input-group-text"><i class="bi bi-lock"></i></span>
                        <input type="password" name="password" class="form-control with-icon" placeholder="••••••••" maxlength="50" required>
                    </div>
                </div>

                <button type="submit" class="btn btn-gold w-100">
                    Ingresar al Sistema <i class="bi bi-arrow-right ms-2"></i>
                </button>

            </form>

            <% if (request.getAttribute("error") != null) { %>
            <div class="alert-error mt-4">
                <i class="bi bi-exclamation-triangle-fill"></i>
                <span>${error}</span>
            </div>
            <% }%>

        </div>

        <script>
            function seleccionarTipo(tipo) {
                const btnPaciente = document.getElementById('btnTipoPaciente');
                const btnPersonal = document.getElementById('btnTipoPersonal');
                const icono = document.getElementById('iconoUsuario');
                const input = document.getElementById('inputLogin');
                const ayuda = document.getElementById('ayudaUsuario');
                document.getElementById('inputTipoSeleccionado').value = tipo;

                if (tipo === 'paciente') {
                    btnPaciente.className = 'btn btn-gold flex-fill';
                    btnPersonal.className = 'btn btn-outline-secondary flex-fill';
                    icono.className = 'bi bi-person';
                    input.placeholder = 'Tu número de DNI';
                    input.maxLength = 8;
                    ayuda.textContent = 'Ingresa tu DNI para acceder a tus citas y resultados.';
                } else {
                    btnPersonal.className = 'btn btn-gold flex-fill';
                    btnPaciente.className = 'btn btn-outline-secondary flex-fill';
                    icono.className = 'bi bi-briefcase';
                    input.placeholder = 'Correo institucional o código';
                    input.maxLength = 50;
                    ayuda.textContent = '';
                }
            }
        </script>

    </body>
</html>
