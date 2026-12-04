<%@page pageEncoding="UTF-8"%>
<%-- Fragmento compartido de "Mi Perfil" para personal (Admin, Doctor/Practicante,
     Farmacéutico, Recepcionista). Se incluye (compile-time) desde un wrapper
     propio de cada rol, que ya trae su barra lateral correspondiente. --%>
<%@page import="java.util.Set"%>
<%
    String rolStaff = (String) request.getAttribute("rolStaff");
    boolean esMedicoStaff = "MEDICO".equals(rolStaff) || "PRACTICANTE".equals(rolStaff);
    String rolEtiqueta = rolStaff;
    if ("ADMIN".equals(rolStaff)) rolEtiqueta = "Administrador";
    else if ("MEDICO".equals(rolStaff)) rolEtiqueta = "Doctor";
    else if ("PRACTICANTE".equals(rolStaff)) rolEtiqueta = "Practicante";
    else if ("FARMACEUTICO".equals(rolStaff)) rolEtiqueta = "Farmac\u00e9utico";
    else if ("RECEPCIONISTA".equals(rolStaff)) rolEtiqueta = "Recepcionista";
%>
<div class="main-content">

    <section class="hero-admin text-center mb-4">
        <div class="container">
            <h1 class="mb-1">Mi Perfil</h1>
            <p class="mb-0 opacity-75">Tus datos de cuenta</p>
        </div>
    </section>

    <div class="container pb-5">
        <div class="row justify-content-center">
            <div class="col-lg-7">

                <div class="card p-4 mb-4">
                    <div class="text-center mb-4">
                        <div class="avatar mb-3">${inicial}</div>
                        <h4 class="logo-name mb-1">${nombre}</h4>
                        <div class="d-flex justify-content-center gap-2 flex-wrap">
                            <span class="badge rounded-pill px-3 py-2" style="background:rgba(13,31,60,.08); color:#0d1f3c;">
                                <i class="bi bi-person-badge me-1"></i><%= rolEtiqueta %>
                            </span>
                            <span class="badge rounded-pill px-3 py-2" style="background:rgba(196,136,10,.12); color:#c4880a;">
                                <i class="bi bi-key me-1"></i>${login}
                            </span>
                        </div>
                    </div>

                    <ul class="nav nav-tabs mb-4" role="tablist">
                        <li class="nav-item" role="presentation">
                            <button class="nav-link active" data-bs-toggle="tab" data-bs-target="#tabCuentaStaff" type="button">
                                <i class="bi bi-person-lines-fill me-1"></i>Mi Cuenta
                            </button>
                        </li>
                        <li class="nav-item" role="presentation">
                            <button class="nav-link" data-bs-toggle="tab" data-bs-target="#tabSeguridadStaff" type="button">
                                <i class="bi bi-shield-lock me-1"></i>Seguridad
                            </button>
                        </li>
                        <li class="nav-item" role="presentation">
                            <button class="nav-link" data-bs-toggle="tab" data-bs-target="#tabTerminosStaff" type="button">
                                <i class="bi bi-file-earmark-text me-1"></i>Términos
                            </button>
                        </li>
                        <li class="nav-item" role="presentation">
                            <button class="nav-link text-danger" data-bs-toggle="tab" data-bs-target="#tabDangerStaff" type="button">
                                <i class="bi bi-exclamation-octagon me-1"></i>Borrar cuenta
                            </button>
                        </li>
                    </ul>

                    <div class="tab-content">

                        <%-- MI CUENTA --%>
                        <div class="tab-pane fade show active" id="tabCuentaStaff">
                            <div class="info-row d-flex justify-content-between align-items-center">
                                <span class="info-label"><i class="bi bi-person me-1"></i>Nombre</span>
                                <span class="info-value">${nombre}</span>
                            </div>
                            <div class="info-row d-flex justify-content-between align-items-center">
                                <span class="info-label"><i class="bi bi-key me-1"></i>Usuario (login)</span>
                                <span class="info-value">${login}</span>
                            </div>
                            <div class="info-row d-flex justify-content-between align-items-center">
                                <span class="info-label"><i class="bi bi-envelope me-1"></i>Correo electrónico</span>
                                <span class="info-value">${email != null && !email.isEmpty() ? email : '—'}</span>
                            </div>
                            <div class="info-row d-flex justify-content-between align-items-center">
                                <span class="info-label"><i class="bi bi-card-text me-1"></i>DNI</span>
                                <span class="info-value">${dni != null && !dni.isEmpty() ? dni : '—'}</span>
                            </div>
                            <% if (esMedicoStaff) { %>
                            <div class="info-row d-flex justify-content-between align-items-center">
                                <span class="info-label"><i class="bi bi-clipboard2-pulse me-1"></i>Especialidad</span>
                                <span class="info-value">${especialidad != null ? especialidad : '—'}</span>
                            </div>
                            <div class="info-row d-flex justify-content-between align-items-center">
                                <span class="info-label"><i class="bi bi-mortarboard me-1"></i>Código</span>
                                <span class="info-value">${codigoPersonal != null ? codigoPersonal : '—'}</span>
                            </div>
                            <% } %>
                            <p class="text-muted small mt-4 mb-0">
                                <i class="bi bi-info-circle me-1"></i>Para corregir tus datos personales, contacta a un administrador.
                            </p>
                        </div>

                        <%-- SEGURIDAD --%>
                        <div class="tab-pane fade" id="tabSeguridadStaff">
                            <p class="text-muted small">Cambia tu contraseña periódicamente para mantener tu cuenta segura. No la compartas con nadie.</p>
                            <div class="text-center mt-3">
                                <a href="<%=request.getContextPath()%>/CambiarPasswordServlet" class="btn btn-outline-secondary rounded-pill px-4">
                                    <i class="bi bi-key me-1"></i>Cambiar contraseña
                                </a>
                            </div>
                        </div>

                        <%-- TÉRMINOS Y CONDICIONES --%>
                        <div class="tab-pane fade" id="tabTerminosStaff">
                            <div class="small text-muted" style="max-height:260px; overflow-y:auto; padding-right:.5rem;">
                                <p><strong>1. Uso del sistema.</strong> Esta plataforma es de uso exclusivo para el personal autorizado de la Clínica UPN (Universidad Privada del Norte).</p>
                                <p><strong>2. Datos personales.</strong> Tus credenciales y datos de cuenta se usan únicamente para el desempeño de tus funciones dentro del sistema.</p>
                                <p><strong>3. Confidencialidad.</strong> Toda información de pacientes a la que accedas es confidencial y no debe compartirse fuera de los canales autorizados.</p>
                                <p class="mb-0"><strong>4. Eliminación de cuenta.</strong> Puedes solicitar la eliminación de tu cuenta desde la pestaña "Borrar cuenta". Tu acceso al sistema quedará revocado de inmediato.</p>
                            </div>
                        </div>

                        <%-- BORRAR CUENTA --%>
                        <div class="tab-pane fade" id="tabDangerStaff">
                            <div class="p-3 rounded-3" style="background:rgba(220,53,69,.06); border:1px solid rgba(220,53,69,.2);">
                                <p class="fw-semibold text-danger mb-1"><i class="bi bi-exclamation-triangle-fill me-1"></i>Zona de peligro</p>
                                <p class="small text-muted mb-3">Al borrar tu cuenta perderás el acceso inmediato al sistema. Esta acción no se puede deshacer por ti mismo — deberás contactar a un administrador para recuperarla.</p>
                                <button type="button" class="btn btn-outline-danger" data-bs-toggle="modal" data-bs-target="#modalBorrarCuentaStaff">
                                    <i class="bi bi-trash me-1"></i>Borrar mi cuenta
                                </button>
                            </div>
                        </div>

                    </div>
                </div>

            </div>
        </div>
    </div>

    <footer class="py-4 text-center border-top mt-3">
        <small class="text-muted">© 2026 Clínica UPN</small>
    </footer>
</div>

<%-- MODAL CONFIRMACIÓN BORRAR CUENTA --%>
<div class="modal fade" id="modalBorrarCuentaStaff" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header border-0">
                <h5 class="modal-title text-danger"><i class="bi bi-exclamation-octagon-fill me-2"></i>¿Borrar tu cuenta?</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
            </div>
            <div class="modal-body">
                <p>Esta acción es <strong>permanente</strong>. Perderás acceso inmediato al sistema con esta cuenta.</p>
                <p class="small text-muted mb-0">Si necesitas recuperarla, deberás contactar a un administrador.</p>
            </div>
            <div class="modal-footer border-0">
                <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancelar</button>
                <form action="<%=request.getContextPath()%><%=request.getServletPath()%>" method="post" class="d-inline">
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
