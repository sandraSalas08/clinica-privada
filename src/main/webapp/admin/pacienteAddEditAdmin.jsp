<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="pe.edu.clases.Paciente" %>

<%@ include file="/admin/security.jsp" %>
<%    Paciente p = (Paciente) request.getAttribute("paciente");
    boolean editando = (p != null);
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <title><%= editando ? "Editar Paciente" : "Nuevo Paciente"%> — Admin</title>
    </head>

    <body>
        <%@ include file="sidebar.jsp" %>
        <div class="main-content">

            <div class="container py-5" style="margin-top:80px;">
                <div class="row justify-content-center">
                    <div class="col-lg-6">

                        <div class="mb-4">
                            <a href="<%=request.getContextPath()%>/admin/usuarios?tipo=paciente"
                               class="btn btn-outline-secondary rounded-pill btn-sm mb-3">
                                <i class="bi bi-arrow-left me-1"></i>Volver al listado
                            </a>
                            <div class="d-flex align-items-center gap-3">
                                <div class="d-flex align-items-center justify-content-center rounded-circle"
                                     style="width:52px;height:52px;background:rgba(13,31,60,.08);">
                                    <i class="bi bi-person-heart" style="font-size:1.5rem;color:var(--navy);"></i>
                                </div>
                                <div>
                                    <h3 class="logo-name mb-0"><%= editando ? "Editar Paciente" : "Nuevo Paciente"%></h3>
                                    <p class="text-muted small mb-0">Datos personales y de contacto</p>
                                </div>
                            </div>
                        </div>

                        <% if (request.getAttribute("editError") != null) { %>
                        <div class="alert alert-danger" role="alert"><%= pe.edu.util.Html.escape((String) request.getAttribute("editError")) %></div>
                        <% } %>
                        <%-- MENSAJES --%>
                        <% String msg = request.getParameter("msg"); %>
                        <% if ("error".equals(msg)) { %>
                        <div class="alert alert-danger alert-dismissible fade show rounded-3">
                            <i class="bi bi-x-circle me-2"></i>Error al guardar. El email o DNI pueden estar en uso.
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                        <% } else if ("dni_duplicado".equals(msg)) { %>
                        <div class="alert alert-warning alert-dismissible fade show rounded-3">
                            <i class="bi bi-exclamation-triangle me-2"></i>
                            Ese DNI ya está registrado a nombre de: <strong><%= pe.edu.util.Html.escape(request.getParameter("dniOwner")) %></strong>
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                        <% } %>

                        <div class="card p-4">
                            <form data-edit-form method="post" action="<%=request.getContextPath()%>/admin/gestionPacientes">

                                <input type="hidden" name="action" value="<%= editando ? "actualizar" : "insertar"%>">
                                <% if (editando) {%>
                                <input type="hidden" name="idPaciente" value="<%= p.getIdPaciente()%>">
                                <input type="hidden" name="idUsuario" value="<%= p.getIdUsuario()%>">
                                <% }%>

                                <h6 class="text-muted mb-3 small text-uppercase fw-semibold" style="letter-spacing:.08em;">
                                    <i class="bi bi-person me-1"></i>Datos personales
                                </h6>
                                <div class="row g-3 mb-4">
                                    <div class="col-md-8">
                                        <label class="form-label fw-semibold small">Nombre completo *</label>
                                        <input class="form-control" name="nombre" placeholder="Ej: Pablo Pérez Gómez"
                                               value="<%= pe.edu.util.EditForm.value(request, "nombre", editando ? p.getNombre() : "")%>" required>
                                    </div>
                                    <div class="col-md-4">
                                        <label class="form-label fw-semibold small">DNI *</label>
                                        <input class="form-control" name="dni" placeholder="12345678"
                                               value="<%= pe.edu.util.EditForm.value(request, "dni", editando ? p.getDni() : "")%>"
                                               required maxlength="8" pattern="[0-9]{8}"
                                               title="El DNI debe tener 8 dígitos"
                                               oninput="this.value=this.value.replace(/[^0-9]/g,'')">
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label fw-semibold small">Fecha de nacimiento *</label>
                                        <input type="date" class="form-control" name="fechaNacimiento"
                                               value="<%= pe.edu.util.EditForm.value(request, "fechaNacimiento", editando ? p.getFechaNacimiento() : "")%>" required>
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label fw-semibold small">Sexo *</label>
                                        <select class="form-select" name="sexo" required>
                                            <option value="">-- Seleccionar --</option>
                                            <option value="F" <%= editando && "F".equalsIgnoreCase(pe.edu.util.EditForm.value(request, "sexo", p.getSexo())) ? "selected" : ""%>>Femenino</option>
                                            <option value="M" <%= editando && "M".equalsIgnoreCase(pe.edu.util.EditForm.value(request, "sexo", p.getSexo())) ? "selected" : ""%>>Masculino</option>
                                        </select>
                                    </div>
                                </div>

                                <h6 class="text-muted mb-3 small text-uppercase fw-semibold" style="letter-spacing:.08em;">
                                    <i class="bi bi-telephone me-1"></i>Contacto
                                </h6>
                                <div class="row g-3 mb-4">
                                    <div class="col-md-6">
                                        <label class="form-label fw-semibold small">Teléfono *</label>
                                        <input class="form-control" name="telefono" placeholder="987654321" maxlength="9" pattern="\d{9}" title="9 dígitos"
                                               value="<%= pe.edu.util.EditForm.value(request, "telefono", editando ? p.getTelefono() : "")%>" required>
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label fw-semibold small">Email *</label>
                                        <input type="email" class="form-control" name="email" placeholder="correo@gmail.com"
                                               value="<%= pe.edu.util.EditForm.value(request, "email", editando ? p.getEmail() : "")%>" required>
                                    </div>
                                    <div class="col-12">
                                        <label class="form-label fw-semibold small">Dirección *</label>
                                        <input class="form-control" name="direccion" placeholder="Av. Los Olivos 123"
                                               value="<%= pe.edu.util.EditForm.value(request, "direccion", editando ? p.getDireccion() : "")%>" required>
                                    </div>
                                </div>

                                <h6 class="text-muted mb-3 small text-uppercase fw-semibold" style="letter-spacing:.08em;">
                                    <i class="bi bi-key me-1"></i>Acceso al sistema
                                </h6>
                                <div class="row g-3">
                                    <div class="col-12">
                                        <label class="form-label fw-semibold small">
                                            Contraseña <%= editando ? "" : "*"%>
                                            <% if (editando) { %><span class="text-muted fw-normal small">(déjalo vacío para no cambiarla)</span><% }%>
                                        </label>
                                        <div class="input-group">
                                            <input type="password" class="form-control" name="password" id="passwordInput"
                                                   placeholder="Mínimo 6 caracteres" minlength="6"
                                                   <%= editando ? "" : "required"%>>
                                            <button type="button" class="btn btn-outline-secondary" onclick="togglePassword('passwordInput', this)">
                                                <i class="bi bi-eye"></i>
                                            </button>
                                        </div>
                                        <div class="form-text">El usuario para iniciar sesión es el DNI.</div>
                                    </div>
                                </div>

                                <div class="d-flex gap-3 mt-4">
                                    <button type="submit" class="btn btn-gold px-4">
                                        <i class="bi bi-check2-circle me-1"></i><%= editando ? "Guardar Cambios" : "Registrar Paciente"%>
                                    </button>
                                    <a href="<%=request.getContextPath()%>/admin/usuarios?tipo=paciente"
                                       class="btn btn-outline-secondary rounded-pill px-4">Cancelar</a>
                                </div>

                            </form>
                        </div>

                        <footer class="py-4 text-center mt-4">
                            <small class="text-muted">© 2026 Clínica UPN — Panel Administrativo</small>
                        </footer>
                    </div>
                </div>
            </div>
        </div>
        <% if (!editando) { %>
        <button type="button" class="btn btn-outline-secondary rounded-pill px-3"
                style="position:fixed; bottom:24px; right:24px; z-index:1050;"
                onclick="llenarDatosPrueba()" title="Solo para pruebas">
            <i class="bi bi-magic me-1"></i>Datos de prueba
        </button>
        <% } %>
        <script>
            async function llenarDatosPrueba() {
                const r = await fetch('<%=request.getContextPath()%>/generarDatosPrueba?tipo=paciente');
                const d = await r.json();
                document.querySelector('[name="nombre"]').value = d.nombre;
                document.querySelector('[name="email"]').value = d.email;
                document.querySelector('[name="dni"]').value = d.dni;
                document.querySelector('[name="password"]').value = d.password;
                document.querySelector('[name="telefono"]').value = d.telefono;
                document.querySelector('[name="direccion"]').value = d.direccion;
                document.querySelector('[name="sexo"]').value = d.sexo;
                document.querySelector('[name="fechaNacimiento"]').value = d.fechaNacimiento;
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
    <script src="<%=request.getContextPath()%>/js/edit-form-guard.js?v=1"></script></body>
</html>
