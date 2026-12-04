<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.Map"%>
<%@page import="pe.edu.clases.PersonalMedico"%>
<%@ include file="/admin/security.jsp" %>
<%
    PersonalMedico practicante = (PersonalMedico) request.getAttribute("medico");
    boolean editando = (practicante != null);

    @SuppressWarnings("unchecked")
    java.util.List<Map<String, Object>> dispActual =
            (java.util.List<Map<String, Object>>) request.getAttribute("disponibilidadActual");
    java.util.Map<Integer, Map<String, Object>> dispPorDia = new java.util.HashMap<>();
    if (dispActual != null) {
        for (Map<String, Object> d : dispActual) {
            dispPorDia.put((Integer) d.get("dia"), d);
        }
    }
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <title><%= editando ? "Editar Practicante" : "Registrar Practicante"%> — Admin</title>
    </head>
    <body>

        <%@ include file="sidebar.jsp" %>
        <div class="main-content">

            <div class="container py-5" style="margin-top:80px;">
                <div class="row justify-content-center">
                    <div class="col-lg-7">

                        <div class="mb-4">
                            <a href="<%=request.getContextPath()%>/admin/usuarios?tipo=practicante"
                               class="btn btn-outline-secondary rounded-pill btn-sm mb-3">
                                <i class="bi bi-arrow-left me-1"></i>Volver al listado
                            </a>
                            <div class="d-flex align-items-center gap-3">
                                <div class="d-flex align-items-center justify-content-center rounded-circle"
                                     style="width:52px;height:52px;background:rgba(196,136,10,.12);">
                                    <i class="bi bi-mortarboard" style="font-size:1.5rem;color:#9e6e08;"></i>
                                </div>
                                <div>
                                    <h3 class="logo-name mb-0"><%= editando ? "Editar Practicante" : "Nuevo Practicante"%></h3>
                                    <p class="text-muted small mb-0">En formación, supervisado por un doctor de su especialidad</p>
                                </div>
                            </div>
                        </div>

                        <%-- MENSAJES --%>
                        <%
                            String msg = request.getParameter("msg");

                            @SuppressWarnings("unchecked")
                            Map<Integer, String> listaEspecialidades
                                    = (Map<Integer, String>) request.getAttribute("listaEspecialidades");
                        %>

                        <% if ("ok".equals(msg)) { %>
                        <div class="alert alert-success alert-dismissible fade show rounded-3">
                            <i class="bi bi-check-circle me-2"></i>Practicante registrado correctamente.
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                        <% } else if ("actualizado".equals(msg)) { %>
                        <div class="alert alert-success alert-dismissible fade show rounded-3">
                            <i class="bi bi-check-circle me-2"></i>Practicante actualizado correctamente.
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                        <% } else if ("error".equals(msg)) { %>
                        <div class="alert alert-danger alert-dismissible fade show rounded-3">
                            <i class="bi bi-x-circle me-2"></i>
                            Error al registrar. El email o DNI pueden estar en uso. Verifique e intente de nuevo.
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                        <% } else if ("sin_especialidad".equals(msg)) { %>
                        <div class="alert alert-warning alert-dismissible fade show rounded-3">
                            <i class="bi bi-exclamation-triangle me-2"></i>
                            Debes seleccionar una especialidad de la lista.
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                        <% } else if ("dni_duplicado".equals(msg)) { %>
                        <div class="alert alert-warning alert-dismissible fade show rounded-3">
                            <i class="bi bi-exclamation-triangle me-2"></i>
                            Ese DNI ya está registrado a nombre de: <strong><%= pe.edu.util.Html.escape(request.getParameter("dniOwner")) %></strong>
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                        <% }%>

                        <% if (request.getAttribute("editError") != null) { %><div class="alert alert-danger" role="alert"><%= pe.edu.util.Html.escape((String) request.getAttribute("editError")) %></div><% } %><div class="card p-4">
                            <form data-edit-form action="<%=request.getContextPath()%>/admin/gestionMedicos"
                                  method="post" novalidate onsubmit="return validarHorarios(this);">
                                <input type="hidden" name="horarioIncluido" value="1"><input type="hidden" name="action" value="<%= editando ? "actualizar" : "insertar"%>">
                                <input type="hidden" name="tipo" value="PRACTICANTE">
                                <% if (editando) {%>
                                <input type="hidden" name="idPersonalMedico" value="<%= practicante.getIdPersonalMedico()%>">
                                <input type="hidden" name="idUsuario" value="<%= practicante.getIdUsuario()%>">
                                <% }%>

                                <%-- DATOS PERSONALES --%>
                                <h6 class="text-muted mb-3 small text-uppercase fw-semibold"
                                    style="letter-spacing:.08em;">
                                    <i class="bi bi-person me-1"></i>Datos personales
                                </h6>

                                <div class="row g-3 mb-4">
                                    <div class="col-md-6">
                                        <label class="form-label fw-semibold small">Nombre completo *</label>
                                        <input type="text" name="nombre" class="form-control" required
                                               placeholder="Juan Pérez"
                                               value="<%= pe.edu.util.EditForm.value(request, "nombre", practicante != null ? practicante.getNombre() : "")%>">
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label fw-semibold small">DNI *</label>
                                        <input type="text" name="dni" class="form-control" required
                                               maxlength="8" pattern="[0-9]{8}"
                                               title="El DNI debe tener 8 d&#237;gitos"
                                               placeholder="12345678"
                                               oninput="this.value=this.value.replace(/[^0-9]/g,'')"
                                               value="<%= pe.edu.util.EditForm.value(request, "dni", practicante != null ? practicante.getDni() : "")%>">
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label fw-semibold small">Email *</label>
                                        <input type="email" name="email" class="form-control" required
                                               placeholder="practicante@clinicaupn.pe"
                                               value="<%= pe.edu.util.EditForm.value(request, "email", practicante != null ? practicante.getEmail() : "")%>">
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label fw-semibold small">
                                            Contraseña <%= editando ? "" : "*"%>
                                            <% if (editando) { %><span class="text-muted fw-normal small">(déjalo vacío para no cambiarla)</span><% }%>
                                        </label>
                                        <div class="input-group">
                                            <input type="password" name="password" id="passwordInput" class="form-control"
                                                   <%= editando ? "" : "required"%> minlength="6" placeholder="Mínimo 6 caracteres">
                                            <button type="button" class="btn btn-outline-secondary" onclick="togglePassword('passwordInput', this)">
                                                <i class="bi bi-eye"></i>
                                            </button>
                                        </div>
                                    </div>
                                </div>

                                <%-- DATOS DE FORMACIÓN --%>
                                <h6 class="text-muted mb-3 small text-uppercase fw-semibold"
                                    style="letter-spacing:.08em;">
                                    <i class="bi bi-mortarboard me-1"></i>Datos de formación
                                </h6>

                                <div class="row g-3">
                                    <div class="col-md-12">
                                        <label class="form-label fw-semibold small">Especialidad *</label>
                                        <select name="idEspecialidad" class="form-select" required>
                                            <option value="">-- Seleccionar especialidad --</option>
                                            <%
                                                if (listaEspecialidades != null && !listaEspecialidades.isEmpty()) {
                                                    for (Map.Entry<Integer, String> e : listaEspecialidades.entrySet()) {
                                                        boolean sel = practicante != null
                                                                && practicante.getIdEspecialidad() == e.getKey();
                                                        if (request.getAttribute("editError") != null && request.getParameter("idEspecialidad") != null) sel = String.valueOf(e.getKey()).equals(request.getParameter("idEspecialidad"));
                                            %>
                                            <option value="<%= e.getKey()%>" <%= sel ? "selected" : ""%>>
                                                <%= e.getValue()%>
                                            </option>
                                            <%      }
                                            } else {
                                            %>
                                            <option disabled>— Sin especialidades en BD —</option>
                                            <%  }%>
                                        </select>
                                    </div>

                                    <div class="col-md-12">
                                        <label class="form-label fw-semibold small">
                                            Código Universitario * <span class="text-muted fw-normal small">(también será su usuario de acceso)</span>
                                        </label>
                                        <input type="text" name="codigoUniversitario" class="form-control" required
                                               placeholder="n00000007"
                                               value="<%= pe.edu.util.EditForm.value(request, "codigoUniversitario", practicante != null ? practicante.getCodigoUniversitario() : "")%>">
                                    </div>
                                </div>

                                <%-- HORARIO, DIA POR DIA — visible tanto al crear como al editar,
                                     el practicante no administra su propio horario (lo fija el admin). --%>
                                <hr class="my-4">
                                <h6 class="text-muted mb-3 small text-uppercase fw-semibold" style="letter-spacing:.08em;">
                                    <i class="bi bi-clock me-1"></i>Horario acordado con el practicante
                                </h6>

                                <div id="alertaHorario" class="alert alert-warning d-none rounded-3" style="border-left:4px solid #c4880a;">
                                    <i class="bi bi-exclamation-triangle me-2"></i><span id="alertaHorarioTexto"></span>
                                </div>

                                <%
                                    String[] diasNombre = {"Lunes","Martes","Miércoles","Jueves","Viernes","Sábado"};
                                    String[] diasCodigo = {"lun","mar","mie","jue","vie","sab"};
                                %>
                                <% for (int i = 0; i < diasNombre.length; i++) {
                                        Map<String, Object> dActual = dispPorDia.get(i + 1);
                                        boolean diaActivo = editando ? (dActual != null) : (i < 5);
                                        String hInicio = dActual != null ? String.valueOf(dActual.get("horaInicio")) : "08:00";
                                        String hFin    = dActual != null ? String.valueOf(dActual.get("horaFin"))    : "16:00";
                                        if (request.getAttribute("editError") != null && "1".equals(request.getParameter("horarioIncluido"))) {
                                            diaActivo = request.getParameter("activo_" + diasCodigo[i]) != null;
                                            hInicio = pe.edu.util.EditForm.parameter(request, "horaInicio_" + diasCodigo[i], hInicio);
                                            hFin = pe.edu.util.EditForm.parameter(request, "horaFin_" + diasCodigo[i], hFin);
                                        }
                                        if (hInicio.length() > 5) hInicio = hInicio.substring(0,5);
                                        if (hFin.length() > 5) hFin = hFin.substring(0,5);
                                %>
                                <div class="row g-3 align-items-center mb-2 p-2 rounded-3 horario-dia" style="background:rgba(13,31,60,.03);">
                                    <div class="col-md-3">
                                        <div class="form-check">
                                            <input class="form-check-input" type="checkbox" name="activo_<%= diasCodigo[i] %>"
                                                   id="check_<%= diasCodigo[i] %>" <%= diaActivo ? "checked" : "" %>>
                                            <label class="form-check-label fw-semibold" for="check_<%= diasCodigo[i] %>">
                                                <%= diasNombre[i] %>
                                            </label>
                                        </div>
                                    </div>
                                    <div class="col-md-4">
                                        <label class="form-label small text-muted mb-0">Hora inicio</label>
                                        <select name="horaInicio_<%= diasCodigo[i] %>" class="form-select select-hora-inicio"
                                                data-dia="<%= diasCodigo[i] %>" data-valor="<%= pe.edu.util.Html.escape(hInicio) %>"></select>
                                    </div>
                                    <div class="col-md-4">
                                        <label class="form-label small text-muted mb-0">Hora fin</label>
                                        <select name="horaFin_<%= diasCodigo[i] %>" class="form-select select-hora-fin"
                                                data-dia="<%= diasCodigo[i] %>" data-valor="<%= pe.edu.util.Html.escape(hFin) %>"></select>
                                    </div>
                                </div>
                                <% } %>
                                <div class="row g-3">
                                    <div class="col-12">
                                        <small class="text-muted"><i class="bi bi-info-circle me-1"></i>Horario dentro del rango de atención de la clínica (07:00–20:00). Luego se le asigna un doctor supervisor desde Asignaciones.</small>
                                    </div>
                                </div>

                                <div class="d-flex gap-3 mt-4">
                                    <button type="submit" class="btn btn-gold px-4">
                                        <i class="bi bi-check2-circle me-1"></i><%= editando ? "Guardar Cambios" : "Registrar Practicante"%>
                                    </button>
                                    <a href="<%=request.getContextPath()%>/admin/usuarios?tipo=practicante"
                                       class="btn btn-outline-secondary rounded-pill px-4">Cancelar</a>
                                </div>

                            </form>
                        </div>

                        <footer class="py-4 text-center mt-4 footer-dark rounded-4">
                            <small>© 2026 Clínica UPN — Panel Administrativo</small>
                        </footer>
                    </div>
                </div>
            </div>

            <script>
                function mostrarAlertaHorario(mensaje, diaCodigo) {
                    const caja = document.getElementById('alertaHorario');
                    document.getElementById('alertaHorarioTexto').textContent = mensaje;
                    caja.classList.remove('d-none');
                    caja.scrollIntoView({behavior: 'smooth', block: 'center'});
                    if (diaCodigo) {
                        const fila = document.getElementById('check_' + diaCodigo).closest('.horario-dia');
                        if (fila) {
                            fila.style.outline = '2px solid #c4880a';
                            fila.style.outlineOffset = '2px';
                        }
                    }
                }

                function validarHorarios(form) {
                    document.getElementById('alertaHorario').classList.add('d-none');
                    document.querySelectorAll('.horario-dia').forEach(function (fila) { fila.style.outline = ''; });

                    const dias = {lun: 'Lunes', mar: 'Martes', mie: 'Miércoles', jue: 'Jueves', vie: 'Viernes', sab: 'Sábado'};
                    for (const dia in dias) {
                        const check = form.querySelector('[name="activo_' + dia + '"]');
                        if (!check || !check.checked) continue;
                        const hi = form.querySelector('[name="horaInicio_' + dia + '"]').value;
                        const hf = form.querySelector('[name="horaFin_' + dia + '"]').value;
                        if (!hi || !hf || hf <= hi) {
                            mostrarAlertaHorario('Revisa el horario de ' + dias[dia] + ': la hora de fin debe ser mayor a la hora de inicio.', dia);
                            return false;
                        }
                        const duracionHoras = parseInt(hf.split(':')[0]) - parseInt(hi.split(':')[0]);
                        if (duracionHoras > 8) {
                            mostrarAlertaHorario('El turno del ' + dias[dia] + ' dura ' + duracionHoras + ' horas (de ' + hi + ' a ' + hf + '). El máximo permitido por día es 8 horas — ajusta el horario antes de guardar.', dia);
                            return false;
                        }
                    }
                    return true;
                }

                (function inicializarSelectsHora() {
                    // Rango tomado de Configuracion (horario general de la
                    // clinica) — antes 07:00-20:00 quedaba fijo en el codigo.
                    const HORA_MIN = <%= Integer.parseInt(String.valueOf(request.getAttribute("horarioClinicaInicio")).split(":")[0]) %>;
                    const HORA_MAX = <%= Integer.parseInt(String.valueOf(request.getAttribute("horarioClinicaFin")).split(":")[0]) %>;
                    const HORAS = [];
                    for (let h = HORA_MIN; h <= HORA_MAX; h++) HORAS.push((h < 10 ? '0' + h : h) + ':00');

                    function poblarInicio(sel, valor) {
                        sel.innerHTML = '';
                        HORAS.slice(0, -1).forEach(function (h) {
                            const opt = document.createElement('option');
                            opt.value = h; opt.textContent = h;
                            if (h === valor) opt.selected = true;
                            sel.appendChild(opt);
                        });
                    }
                    function poblarFin(sel, inicio, valor) {
                        sel.innerHTML = '';
                        HORAS.filter(function (h) { return h > inicio; }).forEach(function (h) {
                            const opt = document.createElement('option');
                            opt.value = h; opt.textContent = h;
                            if (h === valor) opt.selected = true;
                            sel.appendChild(opt);
                        });
                    }

                    document.querySelectorAll('.select-hora-inicio').forEach(function (selInicio) {
                        const dia = selInicio.dataset.dia;
                        const selFin = document.querySelector('.select-hora-fin[data-dia="' + dia + '"]');
                        poblarInicio(selInicio, selInicio.dataset.valor || '08:00');
                        poblarFin(selFin, selInicio.value, selFin.dataset.valor || '17:00');
                        selInicio.addEventListener('change', function () {
                            poblarFin(selFin, selInicio.value, null);
                        });
                    });
                })();
            </script>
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
                const r = await fetch('<%=request.getContextPath()%>/generarDatosPrueba?tipo=medico');
                const d = await r.json();
                document.querySelector('[name="nombre"]').value = d.nombre;
                document.querySelector('[name="email"]').value = d.email;
                document.querySelector('[name="dni"]').value = d.dni;
                document.querySelector('[name="password"]').value = d.password;
                document.querySelector('[name="idEspecialidad"]').value = d.idEspecialidad;
                // Formato n + 8 digitos, igual que el login autogenerado antes.
                const codigo = 'n' + String(Math.floor(Math.random() * 100000000)).padStart(8, '0');
                document.querySelector('[name="codigoUniversitario"]').value = codigo;
                llenarHorarioPrueba();
            }

            // Genera, para cada dia ya marcado, un turno aleatorio de 4 a 8
            // horas dentro del rango de atencion (07:00-20:00) — asi los
            // datos de prueba nunca chocan con el maximo de 8 horas por dia.
            function llenarHorarioPrueba() {
                ['lun', 'mar', 'mie', 'jue', 'vie', 'sab'].forEach(function (dia) {
                    const check = document.getElementById('check_' + dia);
                    if (!check || !check.checked) return;
                    const selInicio = document.querySelector('.select-hora-inicio[data-dia="' + dia + '"]');
                    const selFin = document.querySelector('.select-hora-fin[data-dia="' + dia + '"]');
                    if (!selInicio || !selFin) return;

                    const duracion = 4 + Math.floor(Math.random() * 5); // 4 a 8 horas
                    const inicioMax = 20 - duracion;
                    const inicioNum = 7 + Math.floor(Math.random() * Math.max(1, inicioMax - 7 + 1));
                    const finNum = inicioNum + duracion;

                    selInicio.value = (inicioNum < 10 ? '0' + inicioNum : inicioNum) + ':00';
                    selInicio.dispatchEvent(new Event('change'));
                    selFin.value = (finNum < 10 ? '0' + finNum : finNum) + ':00';
                });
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
