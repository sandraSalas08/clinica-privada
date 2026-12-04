<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ include file="/paciente/security.jsp" %>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <title>Editar Perfil — Clínica UPN</title>
    </head>
    <body>

        <%@ include file="barraPaciente.jsp" %>
        <div class="main-content">

            <div class="container py-5" style="margin-top:80px;">
                <div class="row justify-content-center">
                    <div class="col-lg-7">

                        <div class="mb-4">
                            <a href="<%=request.getContextPath()%>/paciente/perfil"
                               class="btn btn-outline-secondary rounded-pill btn-sm mb-3">
                                <i class="bi bi-arrow-left me-1"></i>Volver al perfil
                            </a>
                            <h3 class="logo-name mb-1">Editar mis datos</h3>
                            <p class="text-muted">Actualiza tu información. Deja la contraseña en blanco si no deseas cambiarla.</p>
                        </div>

                        <% if (request.getAttribute("editError") != null) { %><div class="alert alert-danger" role="alert"><%= pe.edu.util.Html.escape((String) request.getAttribute("editError")) %></div><% } %><%-- MENSAJES --%>
                        <% if ("error".equals(request.getParameter("msg"))) { %>
                        <div class="alert alert-danger rounded-3 mb-4">
                            <i class="bi bi-x-circle me-2"></i>Error al guardar los cambios. Intenta de nuevo.
                        </div>
                        <% }%>

                        <div class="card p-4">
                            <form data-edit-form method="post"
                                  action="<%=request.getContextPath()%>/paciente/perfil"
                                  novalidate>

                                <%-- DATOS PERSONALES --%>
                                <h6 class="text-muted mb-3 small text-uppercase fw-semibold"
                                    style="letter-spacing:.08em;">
                                    <i class="bi bi-person me-1"></i>Datos personales
                                </h6>

                                <div class="row g-3 mb-4">

                                    <div class="col-12">
                                        <label class="form-label fw-semibold small">Nombre completo *</label>
                                        <input type="text" name="nombre" class="form-control"
                                               value="<%= pe.edu.util.EditForm.value(request, "nombre", request.getAttribute("nombre")) %>" required
                                               placeholder="Tu nombre completo">
                                    </div>

                                    <div class="col-md-6">
                                        <label class="form-label fw-semibold small">DNI *</label>
                                        <input type="text" name="dni" class="form-control"
                                               value="<%= pe.edu.util.EditForm.value(request, "dni", request.getAttribute("dni")) %>" required
                                               maxlength="8" pattern="\d{8}"
                                               placeholder="12345678">
                                    </div>

                                    <div class="col-md-6">
                                        <label class="form-label fw-semibold small">Fecha de nacimiento</label>
                                        <input type="date" name="fechaNacimiento" class="form-control"
                                               value="<%= pe.edu.util.EditForm.value(request, "fechaNacimiento", request.getAttribute("fechaNacimiento")) %>">
                                    </div>

                                    <div class="col-md-6">
                                        <label class="form-label fw-semibold small">Sexo</label>
                                        <select name="sexo" class="form-select">
                                            <option value="">-- Seleccionar --</option>
                                            <option value="M" <%= "M".equals(pe.edu.util.EditForm.value(request, "sexo", request.getAttribute("sexo"))) ? "selected" : "" %>>Masculino</option>
                                            <option value="F" <%= "F".equals(pe.edu.util.EditForm.value(request, "sexo", request.getAttribute("sexo"))) ? "selected" : "" %>>Femenino</option>
                                        </select>
                                    </div>

                                    <div class="col-md-6">
                                        <label class="form-label fw-semibold small">Teléfono</label>
                                        <input type="tel" name="telefono" class="form-control"
                                               value="<%= pe.edu.util.EditForm.value(request, "telefono", request.getAttribute("telefono")) %>"
                                               placeholder="987654321" maxlength="9" pattern="\d{9}" title="9 dígitos">
                                    </div>

                                    <div class="col-12">
                                        <label class="form-label fw-semibold small">Dirección</label>
                                        <input type="text" name="direccion" class="form-control"
                                               value="<%= pe.edu.util.EditForm.value(request, "direccion", request.getAttribute("direccion")) %>"
                                               placeholder="Av. Lima 123, Miraflores">
                                    </div>

                                </div>

                                <%-- DATOS MÉDICOS --%>
                                <h6 class="text-muted mb-3 small text-uppercase fw-semibold"
                                    style="letter-spacing:.08em;">
                                    <i class="bi bi-clipboard2-pulse me-1"></i>Datos médicos
                                </h6>

                                <div class="row g-3 mb-4">

                                    <div class="col-md-4">
                                        <label class="form-label fw-semibold small">Peso (kg)</label>
                                        <input type="number" name="peso" class="form-control"
                                               value="<%= pe.edu.util.EditForm.value(request, "peso", request.getAttribute("peso")) %>" step="0.1" min="0" max="400"
                                               placeholder="70.5">
                                    </div>

                                    <div class="col-md-4">
                                        <label class="form-label fw-semibold small">Talla (cm)</label>
                                        <input type="number" name="talla" class="form-control"
                                               value="<%= pe.edu.util.EditForm.value(request, "talla", request.getAttribute("talla")) %>" step="0.1" min="0" max="250"
                                               placeholder="170">
                                    </div>

                                    <div class="col-md-4">
                                        <label class="form-label fw-semibold small">Tipo de sangre</label>
                                        <select name="tipoSangre" class="form-select">
                                            <option value="">-- Seleccionar --</option>
                                            <%
                                                String tipoSangreActual = pe.edu.util.EditForm.value(request, "tipoSangre", request.getAttribute("tipoSangre"));
                                                for (String tipoOpt : new String[]{"O+","O-","A+","A-","B+","B-","AB+","AB-"}) {
                                                    String sel = tipoOpt.equals(tipoSangreActual) ? "selected" : "";
                                            %>
                                            <option value="<%= tipoOpt %>" <%= sel %>><%= tipoOpt %></option>
                                            <% } %>
                                        </select>
                                    </div>

                                    <div class="col-12">
                                        <label class="form-label fw-semibold small">Alergias conocidas</label>
                                        <input type="text" name="alergias" class="form-control"
                                               value="<%= pe.edu.util.EditForm.value(request, "alergias", request.getAttribute("alergias")) %>"
                                               placeholder="Ej: Penicilina, polen, ninguna...">
                                    </div>

                                </div>

                                <%-- DATOS DE ACCESO --%>
                                <h6 class="text-muted mb-3 small text-uppercase fw-semibold"
                                    style="letter-spacing:.08em;">
                                    <i class="bi bi-shield-lock me-1"></i>Datos de acceso
                                </h6>

                                <div class="row g-3 mb-4">

                                    <div class="col-12">
                                        <label class="form-label fw-semibold small">
                                            Correo electrónico *
                                        </label>
                                        <input type="email" name="email" class="form-control"
                                               value="<%= pe.edu.util.EditForm.value(request, "email", request.getAttribute("email")) %>" required
                                               placeholder="correo@ejemplo.com">
                                    </div>

                                    <div class="col-12">
                                        <label class="form-label fw-semibold small">
                                            Nueva contraseña
                                        </label>
                                        <div class="input-group">
                                            <input type="password" name="password" id="pwInput"
                                                   class="form-control"
                                                   placeholder="Dejar en blanco para no cambiar"
                                                   minlength="6" autocomplete="new-password">
                                            <button class="btn btn-outline-secondary" type="button"
                                                    onclick="togglePw()">
                                                <i class="bi bi-eye" id="pwIcon"></i>
                                            </button>
                                        </div>
                                        <div class="mt-2 p-2 rounded-3 d-flex align-items-center gap-2"
                                             style="background:rgba(196,136,10,.07);
                                             border:1px solid rgba(196,136,10,.18);">
                                            <i class="bi bi-info-circle"
                                               style="color:var(--gold); flex-shrink:0;"></i>
                                            <small class="text-muted">
                                                Si lo dejas en blanco se conserva tu contraseña actual.
                                            </small>
                                        </div>
                                    </div>

                                </div>

                                <div class="d-flex gap-3">
                                    <button type="submit" class="btn btn-gold px-4">
                                        <i class="bi bi-check2-circle me-1"></i>Guardar cambios
                                    </button>
                                    <a href="<%=request.getContextPath()%>/paciente/perfil"
                                       class="btn btn-outline-secondary rounded-pill px-4">
                                        Cancelar
                                    </a>
                                </div>

                            </form>
                        </div>

                    </div>
                </div>
            </div>
            <footer class="py-4 text-center mt-4 footer-dark rounded-4">
                <small>© 2026 Clínica Privada del Norte</small>
            </footer>
        </div>
        <script>
            function togglePw() {
                const inp = document.getElementById('pwInput');
                const icon = document.getElementById('pwIcon');
                inp.type = inp.type === 'password' ? 'text' : 'password';
                icon.className = inp.type === 'password' ? 'bi bi-eye' : 'bi bi-eye-slash';
            }
        </script>

    <script src="<%=request.getContextPath()%>/js/edit-form-guard.js?v=1"></script></body>
</html>
