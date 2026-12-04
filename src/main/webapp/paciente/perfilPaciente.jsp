<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ include file="/paciente/security.jsp" %>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <title>Mi Perfil — Clínica UPN</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/perfilPaciente.css">
    </head>
    <body>
        <%@ include file="barraPaciente.jsp" %>
        <div class="main-content">

            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Mi Perfil</h1>
                    <p class="mb-0 opacity-75">Tus datos personales y de contacto</p>
                </div>
            </section>

            <div class="container pb-5">

                <%-- MENSAJES --%>
                <% String msg = request.getParameter("msg"); %>
                <% if ("actualizado".equals(msg)) { %><div class="alert alert-success alert-dismissible fade show rounded-3 mb-4"><i class="bi bi-check-circle me-2"></i>Perfil actualizado correctamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div><% }%>

                <div class="row justify-content-center">
                    <div class="col-lg-7">

                        <%-- TARJETA PERFIL --%>
                        <div class="card p-4 mb-4">
                            <div class="text-center mb-4">
                                <div class="avatar mb-3">${inicial}</div>
                                <h4 class="logo-name mb-1">${nombre}</h4>
                                <div class="d-flex justify-content-center gap-2 flex-wrap">
                                    <span class="badge rounded-pill px-3 py-2" style="background:rgba(13,31,60,.08); color:#0d1f3c;">
                                        <i class="bi bi-person-check me-1"></i>Paciente
                                    </span>
                                    <span class="badge rounded-pill px-3 py-2" style="background:rgba(196,136,10,.12); color:#c4880a;">
                                        <i class="bi bi-card-text me-1"></i>DNI ${dni}
                                    </span>
                                </div>
                            </div>

                            <%-- PESTAÑAS --%>
                            <ul class="nav nav-tabs mb-4" id="tabsPerfil" role="tablist">
                                <li class="nav-item" role="presentation">
                                    <button class="nav-link active" data-bs-toggle="tab" data-bs-target="#tabCuenta" type="button">
                                        <i class="bi bi-person-lines-fill me-1"></i>Mi Cuenta
                                    </button>
                                </li>
                                <li class="nav-item" role="presentation">
                                    <button class="nav-link" data-bs-toggle="tab" data-bs-target="#tabSeguridad" type="button">
                                        <i class="bi bi-shield-lock me-1"></i>Seguridad
                                    </button>
                                </li>
                                <li class="nav-item" role="presentation">
                                    <button class="nav-link" data-bs-toggle="tab" data-bs-target="#tabTerminos" type="button">
                                        <i class="bi bi-file-earmark-text me-1"></i>Términos
                                    </button>
                                </li>
                                <li class="nav-item" role="presentation">
                                    <button class="nav-link text-danger" data-bs-toggle="tab" data-bs-target="#tabCuentaDanger" type="button">
                                        <i class="bi bi-exclamation-octagon me-1"></i>Borrar cuenta
                                    </button>
                                </li>
                            </ul>

                            <div class="tab-content">

                                <%-- MI CUENTA --%>
                                <div class="tab-pane fade show active" id="tabCuenta">
                                    <div class="info-row d-flex justify-content-between align-items-center">
                                        <span class="info-label"><i class="bi bi-hash me-1"></i>ID Paciente</span>
                                        <span class="info-value">#${idPaciente}</span>
                                    </div>
                                    <div class="info-row d-flex justify-content-between align-items-center">
                                        <span class="info-label"><i class="bi bi-envelope me-1"></i>Correo electrónico</span>
                                        <span class="info-value">${email}</span>
                                    </div>
                                    <div class="info-row d-flex justify-content-between align-items-center">
                                        <span class="info-label"><i class="bi bi-card-text me-1"></i>DNI</span>
                                        <span class="info-value">${dni}</span>
                                    </div>
                                    <div class="info-row d-flex justify-content-between align-items-center">
                                        <span class="info-label"><i class="bi bi-telephone me-1"></i>Teléfono</span>
                                        <span class="info-value">${telefono != null && !telefono.isEmpty() ? telefono : '—'}</span>
                                    </div>
                                    <div class="info-row d-flex justify-content-between align-items-center">
                                        <span class="info-label"><i class="bi bi-geo-alt me-1"></i>Dirección</span>
                                        <span class="info-value">${direccion != null && !direccion.isEmpty() ? direccion : '—'}</span>
                                    </div>
                                    <div class="info-row d-flex justify-content-between align-items-center">
                                        <span class="info-label"><i class="bi bi-cake2 me-1"></i>Fecha de nacimiento</span>
                                        <span class="info-value">${fechaNacimiento != null ? fechaNacimiento : '—'}</span>
                                    </div>
                                    <div class="info-row d-flex justify-content-between align-items-center">
                                        <span class="info-label"><i class="bi bi-gender-ambiguous me-1"></i>Sexo</span>
                                        <span class="info-value">${sexo != null && !sexo.isEmpty() ? sexo : '—'}</span>
                                    </div>
                                    <div class="info-row d-flex justify-content-between align-items-center">
                                        <span class="info-label"><i class="bi bi-speedometer2 me-1"></i>Peso</span>
                                        <span class="info-value"><%= request.getAttribute("peso") != null ? request.getAttribute("peso") + " kg" : "—" %></span>
                                    </div>
                                    <div class="info-row d-flex justify-content-between align-items-center">
                                        <span class="info-label"><i class="bi bi-arrows-vertical me-1"></i>Talla</span>
                                        <span class="info-value"><%= request.getAttribute("talla") != null ? request.getAttribute("talla") + " cm" : "—" %></span>
                                    </div>
                                    <div class="info-row d-flex justify-content-between align-items-center">
                                        <span class="info-label"><i class="bi bi-droplet me-1"></i>Tipo de sangre</span>
                                        <span class="info-value">${tipoSangre != null && !tipoSangre.isEmpty() ? tipoSangre : '—'}</span>
                                    </div>
                                    <div class="info-row d-flex justify-content-between align-items-center">
                                        <span class="info-label"><i class="bi bi-exclamation-circle me-1"></i>Alergias</span>
                                        <span class="info-value">${alergias != null && !alergias.isEmpty() ? alergias : '—'}</span>
                                    </div>
                                    <div class="text-center mt-4">
                                        <a href="<%=request.getContextPath()%>/paciente/perfil?action=editar" class="btn btn-gold px-4">
                                            <i class="bi bi-pencil me-1"></i>Editar datos
                                        </a>
                                    </div>
                                </div>

                                <%-- SEGURIDAD --%>
                                <div class="tab-pane fade" id="tabSeguridad">
                                    <p class="text-muted small">Cambia tu contraseña periódicamente para mantener tu cuenta segura. No la compartas con nadie.</p>
                                    <div class="text-center mt-3">
                                        <a href="<%=request.getContextPath()%>/CambiarPasswordServlet" class="btn btn-outline-secondary rounded-pill px-4">
                                            <i class="bi bi-key me-1"></i>Cambiar contraseña
                                        </a>
                                    </div>
                                </div>

                                <%-- TÉRMINOS Y CONDICIONES --%>
                                <div class="tab-pane fade" id="tabTerminos">
                                    <div class="small text-muted" style="max-height:260px; overflow-y:auto; padding-right:.5rem;">
                                        <p><strong>1. Uso del sistema.</strong> Esta plataforma es de uso exclusivo para la comunidad de la Universidad Privada del Norte (estudiantes, docentes, personal administrativo) y público en general que solicite atención en la Clínica UPN.</p>
                                        <p><strong>2. Datos personales.</strong> Tus datos (nombre, DNI, contacto, historial clínico) se usan únicamente para gestionar tu atención médica y no se comparten con terceros sin tu consentimiento.</p>
                                        <p><strong>3. Veracidad de la información.</strong> Eres responsable de mantener actualizados tus datos de contacto y salud.</p>
                                        <p><strong>4. Citas.</strong> Las citas quedan sujetas a confirmación según la disponibilidad real del médico o practicante asignado.</p>
                                        <p class="mb-0"><strong>5. Eliminación de cuenta.</strong> Puedes solicitar la eliminación de tu cuenta en cualquier momento desde la pestaña "Borrar cuenta".</p>
                                    </div>
                                </div>

                                <%-- BORRAR CUENTA --%>
                                <div class="tab-pane fade" id="tabCuentaDanger">
                                    <div class="p-3 rounded-3" style="background:rgba(220,53,69,.06); border:1px solid rgba(220,53,69,.2);">
                                        <p class="fw-semibold text-danger mb-1"><i class="bi bi-exclamation-triangle-fill me-1"></i>Zona de peligro</p>
                                        <p class="small text-muted mb-3">Al borrar tu cuenta perderás el acceso a tu historial de citas, resultados y pagos desde este sistema. Esta acción no se puede deshacer por ti mismo.</p>
                                        <button type="button" class="btn btn-outline-danger" data-bs-toggle="modal" data-bs-target="#modalBorrarCuenta">
                                            <i class="bi bi-trash me-1"></i>Borrar mi cuenta
                                        </button>
                                    </div>
                                </div>

                            </div>
                        </div>

                        <%-- HISTORIAL DE ATENCIONES --%>
                        <%
                            java.util.List<java.util.Map<String, String>> ultimasAtenciones =
                                (java.util.List<java.util.Map<String, String>>) request.getAttribute("ultimasAtenciones");
                        %>
                        <div class="card p-4 mb-4">
                            <h5 class="logo-name mb-3">
                                <i class="bi bi-clipboard2-pulse me-2" style="color:var(--gold, #c4880a);"></i>&#218;ltimas Atenciones
                            </h5>
                            <% if (ultimasAtenciones != null && !ultimasAtenciones.isEmpty()) { %>
                            <div class="table-responsive">
                                <table class="table table-sm table-hover align-middle mb-0">
                                    <thead>
                                        <tr class="small text-muted">
                                            <th>Fecha</th>
                                            <th>M&#233;dico</th>
                                            <th>Diagn&#243;stico</th>
                                            <th>Tratamiento</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (java.util.Map<String, String> at : ultimasAtenciones) { %>
                                        <tr>
                                            <td class="small"><%= at.get("fecha") != null ? at.get("fecha") : "&#8212;" %></td>
                                            <td class="small"><%= at.get("nombreMedico") != null ? at.get("nombreMedico") : "&#8212;" %></td>
                                            <td class="small"><%= at.get("diagnostico") != null ? at.get("diagnostico") : "&#8212;" %></td>
                                            <td class="small"><%= at.get("tratamiento") != null ? at.get("tratamiento") : "&#8212;" %></td>
                                        </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                            <% } else { %>
                            <p class="text-muted small mb-0"><i class="bi bi-info-circle me-1"></i>No hay atenciones registradas a&#250;n.</p>
                            <% } %>
                        </div>

                        <%-- ACCESOS RÁPIDOS --%>
                        <div class="row g-3">
                            <div class="col-6">
                                <a href="<%=request.getContextPath()%>/CitaPacienteServlet" class="text-decoration-none">
                                    <div class="card p-3 text-center h-100" style="transition:.2s;" onmouseover="this.style.boxShadow = '0 12px 30px rgba(13,31,60,.1)'" onmouseout="this.style.boxShadow = ''">
                                        <i class="bi bi-calendar-plus" style="font-size:1.8rem;color:#c4880a;"></i>
                                        <p class="mb-0 mt-2 small fw-semibold" style="color:#0d1f3c;">Agendar Cita</p>
                                    </div>
                                </a>
                            </div>
                            <div class="col-6">
                                <a href="<%=request.getContextPath()%>/paciente/misCitas" class="text-decoration-none">
                                    <div class="card p-3 text-center h-100" style="transition:.2s;" onmouseover="this.style.boxShadow = '0 12px 30px rgba(13,31,60,.1)'" onmouseout="this.style.boxShadow = ''">
                                        <i class="bi bi-calendar3" style="font-size:1.8rem;color:#0d1f3c;"></i>
                                        <p class="mb-0 mt-2 small fw-semibold" style="color:#0d1f3c;">Mis Citas</p>
                                    </div>
                                </a>
                            </div>
                            <div class="col-6">
                                <a href="<%=request.getContextPath()%>/paciente/teleconsulta" class="text-decoration-none">
                                    <div class="card p-3 text-center h-100" style="transition:.2s;" onmouseover="this.style.boxShadow = '0 12px 30px rgba(13,31,60,.1)'" onmouseout="this.style.boxShadow = ''">
                                        <i class="bi bi-camera-video" style="font-size:1.8rem;color:#198754;"></i>
                                        <p class="mb-0 mt-2 small fw-semibold" style="color:#0d1f3c;">Teleconsulta</p>
                                    </div>
                                </a>
                            </div>
                            <div class="col-6">
                                <a href="<%=request.getContextPath()%>/LogoutServlet" class="text-decoration-none">
                                    <div class="card p-3 text-center h-100" style="transition:.2s;" onmouseover="this.style.boxShadow = '0 12px 30px rgba(13,31,60,.1)'" onmouseout="this.style.boxShadow = ''">
                                        <i class="bi bi-box-arrow-right" style="font-size:1.8rem;color:#dc3545;"></i>
                                        <p class="mb-0 mt-2 small fw-semibold" style="color:#0d1f3c;">Cerrar Sesión</p>
                                    </div>
                                </a>
                            </div>
                        </div>

                    </div>
                </div>
            </div>
            <footer class="py-4 text-center mt-4" style="background:#080e1c; color:rgba(255,255,255,.45);">
                <small>© 2026 Clínica Privada del Norte</small>
            </footer>
        </div>

        <%-- MODAL CONFIRMACIÓN BORRAR CUENTA --%>
        <div class="modal fade" id="modalBorrarCuenta" tabindex="-1" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content">
                    <div class="modal-header border-0">
                        <h5 class="modal-title text-danger"><i class="bi bi-exclamation-octagon-fill me-2"></i>¿Borrar tu cuenta?</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                    </div>
                    <div class="modal-body">
                        <p>Esta acción es <strong>permanente</strong>. Perderás el acceso a:</p>
                        <ul class="text-muted small">
                            <li>Tu historial de citas y resultados médicos</li>
                            <li>Tus pagos registrados</li>
                            <li>Tu cuenta y datos de contacto</li>
                        </ul>
                        <p class="small text-muted mb-0">Si necesitas recuperar tu cuenta más adelante, deberás contactar a la clínica directamente.</p>
                    </div>
                    <div class="modal-footer border-0">
                        <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancelar</button>
                        <form action="<%=request.getContextPath()%>/paciente/perfil" method="post" class="d-inline">
                            <input type="hidden" name="action" value="eliminarCuenta">
                            <button type="submit" class="btn btn-danger">
                                <i class="bi bi-trash me-1"></i>Sí, borrar mi cuenta
                            </button>
                        </form>
                    </div>
                </div>
            </div>
        </div>

        <script>
            (function() {
                var nombre = "${nombre}";
                if (!nombre) return;
                var hash = 0;
                for (var i = 0; i < nombre.length; i++) {
                    hash = nombre.charCodeAt(i) + ((hash << 5) - hash);
                }
                var hue = Math.abs(hash) % 360;
                var el = document.querySelector('.avatar');
                if (el) {
                    el.style.setProperty('--avatar-color', 'hsl(' + hue + ', 45%, 30%)');
                    el.style.setProperty('--avatar-color-alt', 'hsl(' + ((hue + 30) % 360) + ', 50%, 42%)');
                }
            })();
        </script>
    </body>
</html>
