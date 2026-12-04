<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ include file="/bootstrap.jsp"%>
<%
    String rol = (session != null) ? (String) session.getAttribute("rol") : null;
    String nombreUsuario = (session != null) ? (String) session.getAttribute("nombreUsuario") : "Usuario";
    if (rol == null) {
        response.sendRedirect(request.getContextPath() + "/loginServlet");
        return;
    }
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <title>Cambiar Contraseña — Clínica UPN</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/cambiarPassword.css">
    </head>
    <body>

        <%-- Incluir barra según rol --%>
        <% if ("ADMIN".equals(rol)) { %>
        <%@ include file="/admin/sidebar.jsp" %>
        <div class="main-content">
            <% } else if ("MEDICO".equals(rol)) {%>
            <%@ include file="/personalMedico/barraMedico.jsp" %>
            <% } else { %>
            <%@ include file="/paciente/barraPaciente.jsp" %>
            <% }%>

            <div class="container d-flex justify-content-center align-items-center" style="min-height:90vh; margin-top:70px;">
                <div style="width:100%; max-width:460px;">

                    <div class="text-center mb-4">
                        <div style="width:64px;height:64px;border-radius:20px;background:rgba(196,136,10,.12);display:inline-flex;align-items:center;justify-content:center;margin-bottom:1rem;">
                            <i class="bi bi-key-fill" style="font-size:1.8rem;color:#c4880a;"></i>
                        </div>
                        <h3 class="logo-name mb-1">Cambiar Contraseña</h3>
                        <p class="text-muted small">Hola, <%= nombreUsuario%>. Actualiza tu contraseña de acceso.</p>
                    </div>

                    <%-- MENSAJES --%>
                    <%
                        String msg = request.getParameter("msg");
                        String errorMsg = (String) request.getAttribute("error");
                    %>
                    <% if ("ok".equals(msg)) { %>
                    <div class="alert alert-success rounded-3 mb-3">
                        <i class="bi bi-check-circle me-2"></i>Contraseña actualizada exitosamente.
                    </div>
                    <% } else if ("error_actual".equals(msg)) { %>
                    <div class="alert alert-danger rounded-3 mb-3">
                        <i class="bi bi-exclamation-triangle me-2"></i>La contraseña actual es incorrecta.
                    </div>
                    <% } else if ("no_coinciden".equals(msg)) { %>
                    <div class="alert alert-danger rounded-3 mb-3">
                        <i class="bi bi-exclamation-triangle me-2"></i>Las contraseñas nuevas no coinciden.
                    </div>
                    <% } else if ("corta".equals(msg)) { %>
                    <div class="alert alert-warning rounded-3 mb-3">
                        <i class="bi bi-exclamation-circle me-2"></i>La contraseña debe tener al menos 6 caracteres.
                    </div>
                    <% }%>

                    <div class="card p-4">
                        <form action="<%=request.getContextPath()%>/CambiarPasswordServlet" method="post" id="formPassword" novalidate>

                            <div class="mb-3">
                                <label class="form-label fw-semibold small">Contraseña Actual</label>
                                <div class="input-group">
                                    <input type="password" name="passwordActual" id="pwActual" class="form-control" required placeholder="Tu contraseña actual">
                                    <button class="btn btn-outline-secondary" type="button" onclick="togglePw('pwActual', this)">
                                        <i class="bi bi-eye"></i>
                                    </button>
                                </div>
                            </div>

                            <div class="mb-3">
                                <label class="form-label fw-semibold small">Nueva Contraseña</label>
                                <div class="input-group">
                                    <input type="password" name="passwordNueva" id="pwNueva" class="form-control" required
                                           placeholder="Mínimo 6 caracteres" oninput="checkStrength(this.value)">
                                    <button class="btn btn-outline-secondary" type="button" onclick="togglePw('pwNueva', this)">
                                        <i class="bi bi-eye"></i>
                                    </button>
                                </div>
                                <div class="strength-bar bg-secondary" id="strengthBar" style="width:0%;"></div>
                                <small id="strengthLabel" class="text-muted"></small>
                            </div>

                            <div class="mb-4">
                                <label class="form-label fw-semibold small">Confirmar Nueva Contraseña</label>
                                <div class="input-group">
                                    <input type="password" name="passwordConfirmar" id="pwConfirm" class="form-control" required
                                           placeholder="Repite la nueva contraseña">
                                    <button class="btn btn-outline-secondary" type="button" onclick="togglePw('pwConfirm', this)">
                                        <i class="bi bi-eye"></i>
                                    </button>
                                </div>
                                <small id="matchMsg" class="text-muted"></small>
                            </div>

                            <button type="submit" class="btn btn-gold w-100 py-2">
                                <i class="bi bi-shield-check me-1"></i>Actualizar Contraseña
                            </button>

                        </form>
                    </div>

                    <p class="text-center text-muted small mt-3">
                        <a href="javascript:history.back()" style="color:#c4880a; text-decoration:none;">
                            <i class="bi bi-arrow-left me-1"></i>Volver
                        </a>
                    </p>

                </div>
            </div>

            <% if ("ADMIN".equals(rol)) { %>
        </div> <%-- cierra .main-content abierto arriba solo para ADMIN --%>
        <% }%>

        <script>
            function togglePw(id, btn) {
                const inp = document.getElementById(id);
                inp.type = inp.type === 'password' ? 'text' : 'password';
                btn.querySelector('i').className = inp.type === 'password' ? 'bi bi-eye' : 'bi bi-eye-slash';
            }

            function checkStrength(val) {
                const bar = document.getElementById('strengthBar');
                const lbl = document.getElementById('strengthLabel');
                let score = 0;
                if (val.length >= 6)
                    score++;
                if (val.length >= 10)
                    score++;
                if (/[A-Z]/.test(val))
                    score++;
                if (/[0-9]/.test(val))
                    score++;
                if (/[^A-Za-z0-9]/.test(val))
                    score++;

                const levels = [
                    {label: '', color: 'bg-secondary', width: '0%'},
                    {label: 'Muy débil', color: 'bg-danger', width: '20%'},
                    {label: 'Débil', color: 'bg-warning', width: '40%'},
                    {label: 'Regular', color: 'bg-info', width: '60%'},
                    {label: 'Fuerte', color: 'bg-success', width: '80%'},
                    {label: 'Muy fuerte', color: 'bg-success', width: '100%'},
                ];
                const l = levels[Math.min(score, 5)];
                bar.className = 'strength-bar ' + l.color;
                bar.style.width = l.width;
                lbl.textContent = l.label;
                lbl.className = score >= 3 ? 'text-success small' : score >= 2 ? 'text-warning small' : 'text-danger small';
            }

            document.getElementById('pwConfirm').addEventListener('input', function () {
                const nv = document.getElementById('pwNueva').value;
                const msg = document.getElementById('matchMsg');
                if (!this.value) {
                    msg.textContent = '';
                    return;
                }
                if (this.value === nv) {
                    msg.textContent = '✓ Las contraseñas coinciden';
                    msg.className = 'text-success small';
                } else {
                    msg.textContent = '✗ No coinciden';
                    msg.className = 'text-danger small';
                }
            });
        </script>

    </body>
</html>
