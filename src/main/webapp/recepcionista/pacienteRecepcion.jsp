<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ include file="/recepcionista/security.jsp" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <%@ include file="/bootstrap.jsp" %>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <title>Registrar Paciente — Recepción — Clínica UPN</title>
</head>
<body>
    <%@ include file="barraRecepcionista.jsp" %>
    <div class="main-content">

        <section class="hero-admin text-center mb-4">
            <div class="container">
                <h1 class="mb-1"><i class="bi bi-person-plus me-2"></i>Registrar Paciente</h1>
                <p class="mb-0 opacity-75">Alta rápida para pacientes que llegan sin cuenta en el sistema</p>
            </div>
        </section>

        <div class="container pb-5" style="padding-top:90px;">
            <div class="row justify-content-center">
                <div class="col-lg-7">

                    <%
                        String msg = request.getParameter("msg");
                        String alertClass = null, alertText = null;
                        if ("ok".equals(msg)) {
                            alertClass = "alert-success";
                            alertText = "Paciente registrado correctamente. Usuario de acceso (login): DNI "
                                    + request.getParameter("dni") + " — contraseña por defecto: 123456.";
                        } else if ("dniduplicado".equals(msg)) {
                            alertClass = "alert-warning"; alertText = "Ya existe un usuario registrado con ese DNI.";
                        } else if ("emailduplicado".equals(msg)) {
                            alertClass = "alert-warning"; alertText = "Ya existe un usuario registrado con ese email.";
                        } else if ("error".equals(msg)) {
                            alertClass = "alert-danger"; alertText = "No se pudo registrar al paciente. Verifica los datos.";
                        }
                    %>
                    <% if (alertClass != null) { %>
                    <div class="alert <%= alertClass %> alert-dismissible fade show">
                        <i class="bi bi-info-circle me-2"></i><%= alertText %>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                    <% } %>
                    <% if ("ok".equals(msg)) { %>
                    <div class="text-center mb-3">
                        <a href="<%=request.getContextPath()%>/recepcionista/citas" class="btn btn-gold px-4">
                            <i class="bi bi-calendar-plus me-1"></i>Agendar cita ahora
                        </a>
                    </div>
                    <% } %>

                    <div class="card p-4">
                        <form method="post" action="<%=request.getContextPath()%>/recepcionista/pacientes" id="formPaciente">

                            <h6 class="text-muted mb-3 small text-uppercase fw-semibold" style="letter-spacing:.08em;">
                                <i class="bi bi-person me-1"></i>Datos personales
                            </h6>
                            <div class="row g-3 mb-4">
                                <div class="col-md-8">
                                    <label class="form-label fw-semibold small">Nombre completo *</label>
                                    <input class="form-control" name="nombre" placeholder="Ej: Pablo Pérez Gómez" required>
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label fw-semibold small">DNI *</label>
                                    <input class="form-control" name="dni" placeholder="12345678"
                                           required maxlength="8" pattern="[0-9]{8}"
                                           title="El DNI debe tener 8 dígitos"
                                           oninput="this.value=this.value.replace(/[^0-9]/g,'')">
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label fw-semibold small">Fecha de nacimiento *</label>
                                    <input type="date" class="form-control" name="fechaNacimiento" required>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label fw-semibold small">Sexo *</label>
                                    <select class="form-select" name="sexo" required>
                                        <option value="">-- Seleccionar --</option>
                                        <option value="F">Femenino</option>
                                        <option value="M">Masculino</option>
                                    </select>
                                </div>
                            </div>

                            <h6 class="text-muted mb-3 small text-uppercase fw-semibold" style="letter-spacing:.08em;">
                                <i class="bi bi-telephone me-1"></i>Contacto <span class="text-muted fw-normal">(opcional)</span>
                            </h6>
                            <div class="row g-3">
                                <div class="col-md-6">
                                    <label class="form-label fw-semibold small">Teléfono</label>
                                    <input class="form-control" name="telefono" placeholder="987654321" maxlength="9" pattern="\d{9}" title="9 dígitos">
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label fw-semibold small">Email</label>
                                    <input type="email" class="form-control" name="email" placeholder="correo@gmail.com">
                                    <div class="form-text">Si no lo tiene a mano, se genera uno interno automáticamente.</div>
                                </div>
                                <div class="col-12">
                                    <label class="form-label fw-semibold small">Dirección</label>
                                    <input class="form-control" name="direccion" placeholder="Av. Los Olivos 123">
                                </div>
                            </div>

                            <div class="alert alert-light border small mt-4 mb-0">
                                <i class="bi bi-key me-1"></i>
                                El usuario para iniciar sesión será su <strong>DNI</strong> y la contraseña por defecto
                                será <strong>123456</strong> (el paciente puede cambiarla luego desde su perfil).
                            </div>

                            <div class="d-flex gap-3 mt-4">
                                <button type="submit" class="btn btn-gold px-4">
                                    <i class="bi bi-check2-circle me-1"></i>Registrar Paciente
                                </button>
                                <a href="<%=request.getContextPath()%>/recepcionista/home"
                                   class="btn btn-outline-secondary rounded-pill px-4">Cancelar</a>
                            </div>
                        </form>
                    </div>

                    <footer class="py-4 text-center mt-4">
                        <small class="text-muted">© 2026 Clínica UPN — Recepción</small>
                    </footer>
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
            const r = await fetch('<%=request.getContextPath()%>/generarDatosPrueba?tipo=paciente');
            const d = await r.json();
            document.querySelector('[name="nombre"]').value = d.nombre;
            document.querySelector('[name="dni"]').value = d.dni;
            document.querySelector('[name="email"]').value = d.email;
            document.querySelector('[name="telefono"]').value = d.telefono;
            document.querySelector('[name="direccion"]').value = d.direccion;
            document.querySelector('[name="sexo"]').value = d.sexo;
            document.querySelector('[name="fechaNacimiento"]').value = d.fechaNacimiento;
        }
    </script>
</body>
</html>
