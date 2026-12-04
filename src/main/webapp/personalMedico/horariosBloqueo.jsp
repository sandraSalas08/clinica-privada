<%@page import="java.util.Map"%>
<%@page import="java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%@ include file="/personalMedico/security.jsp" %>

<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <link rel="stylesheet" href="https://cdn.datatables.net/2.3.8/css/dataTables.dataTables.min.css">
        <title>Horarios Bloqueados — Clínica UPN</title>
    </head>
    <body>

        <%@ include file="barraMedico.jsp" %>

        <div class="main-content">
            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Horarios Bloqueados</h1>
                    <p class="mb-0 opacity-75">Marca los momentos en que no podrás atender — el resto de tu horario sigue disponible para citas</p>
                </div>
            </section>

            <div class="container pb-5">

                <%-- MENSAJES --%>
                <%
                    String msg = request.getParameter("msg");
                    if ("ok".equals(msg)) {
                %><div class="alert alert-success alert-dismissible fade show rounded-3">
                    <i class="bi bi-check-circle me-2"></i>Horario bloqueado correctamente.
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div><%
                    } else if ("eliminado".equals(msg)) {
                %><div class="alert alert-success alert-dismissible fade show rounded-3">
                    <i class="bi bi-check-circle me-2"></i>Bloqueo eliminado correctamente.
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div><%
                    } else if ("error".equals(msg)) {
                %><div class="alert alert-danger alert-dismissible fade show rounded-3">
                    <i class="bi bi-x-circle me-2"></i>Ocurrió un error. Intenta de nuevo.
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div><%
                    }
                %>

                <div class="row g-4">

                    <%-- FORMULARIO --%>
                    <div class="col-lg-4">
                        <div class="card p-4 h-100">
                            <h5 class="logo-name mb-1">
                                <i class="bi bi-calendar-x me-2" style="color:var(--gold);"></i>Nuevo Bloqueo
                            </h5>
                            <p class="text-muted small mb-4">Ese rango de horas no aparecerá disponible para que un paciente agende.</p>

                            <form method="post" action="<%= request.getContextPath() %>/personalMedico/horarios" id="formBloqueo">
                                <input type="hidden" name="action" value="bloquear">

                                <div class="mb-3">
                                    <label class="form-label fw-semibold small"><i class="bi bi-calendar3 me-1 text-muted"></i>Fecha</label>
                                    <select name="fecha" id="inputFechaBloqueo" class="form-select rounded-3" required>
                                        <option value="">-- Selecciona una fecha --</option>
                                    </select>
                                    <div class="form-text">Solo se muestran los días en que atiendes.</div>
                                </div>
                                <div class="row g-3 mb-3">
                                    <div class="col-6">
                                        <label class="form-label fw-semibold small">Desde</label>
                                        <select name="horaInicio" id="inputHoraInicioBloqueo" class="form-select rounded-3" required>
                                            <option value="">-- Fecha primero --</option>
                                        </select>
                                    </div>
                                    <div class="col-6">
                                        <label class="form-label fw-semibold small">Hasta</label>
                                        <select name="horaFin" id="inputHoraFinBloqueo" class="form-select rounded-3" required>
                                            <option value="">-- Hora inicio primero --</option>
                                        </select>
                                    </div>
                                </div>
                                <div class="mb-4">
                                    <label class="form-label fw-semibold small"><i class="bi bi-chat-text me-1 text-muted"></i>Motivo (opcional)</label>
                                    <input type="text" name="motivo" id="inputMotivoBloqueo" class="form-control rounded-3" maxlength="100" placeholder="Ej: Reunión, almuerzo, cita personal...">
                                </div>

                                <button type="submit" class="btn btn-gold w-100">
                                    <i class="bi bi-lock-fill me-1"></i>Bloquear Horario
                                </button>
                                <button type="button" class="btn btn-outline-secondary w-100 mt-2" onclick="llenarDatosPrueba()" title="Solo para pruebas">
                                    <i class="bi bi-magic me-1"></i>Datos de prueba
                                </button>
                            </form>
                        </div>
                    </div>

                    <%-- TABLA --%>
                    <div class="col-lg-8">
                        <div class="card p-4">
                            <%
                                List<Map<String, Object>> bloqueos = (List<Map<String, Object>>) request.getAttribute("bloqueos");
                            %>
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <h5 class="logo-name mb-0">
                                    <i class="bi bi-list-ul me-2" style="color:var(--gold);"></i>Bloqueos Registrados
                                </h5>
                                <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;">
                                    <%= bloqueos != null ? bloqueos.size() : 0 %> registros
                                </span>
                            </div>

                            <div class="table-responsive">
                                <table id="tblBloqueos" class="table table-hover align-middle">
                                    <thead>
                                        <tr>
                                            <th>Fecha</th>
                                            <th>Horario</th>
                                            <th>Motivo</th>
                                            <th class="text-end">Acción</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <%
                                            if (bloqueos != null && !bloqueos.isEmpty()) {
                                                for (Map<String, Object> b : bloqueos) {
                                        %>
                                        <tr>
                                            <td>
                                                <div class="fw-semibold"><i class="bi bi-calendar3 me-1 text-muted"></i><%= b.get("fecha") != null ? b.get("fecha") : "-" %></div>
                                            </td>
                                            <td>
                                                <span class="badge rounded-pill px-3 py-2" style="background:rgba(220,53,69,.08); color:#dc3545;">
                                                    <i class="bi bi-clock me-1"></i><%= b.get("horaInicio") != null ? b.get("horaInicio") : "-" %> — <%= b.get("horaFin") != null ? b.get("horaFin") : "-" %>
                                                </span>
                                            </td>
                                            <td>
                                                <small class="text-muted"><%= b.get("motivo") != null ? b.get("motivo") : "—" %></small>
                                            </td>
                                            <td class="text-end">
                                                <form method="post" action="<%= request.getContextPath() %>/personalMedico/horarios" class="d-inline"
                                                      onsubmit="return confirmarAccion(this, '¿Eliminar este bloqueo?');">
                                                    <input type="hidden" name="action" value="eliminar">
                                                    <input type="hidden" name="idBloqueo" value="<%= b.get("idBloqueo") %>">
                                                    <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-3">
                                                        <i class="bi bi-trash me-1"></i>Eliminar
                                                    </button>
                                                </form>
                                            </td>
                                        </tr>
                                        <%
                                                }
                                            } else {
                                        %>
                                        <tr>
                                            <td colspan="4" class="text-center py-5 text-muted">
                                                <i class="bi bi-calendar-check fs-2 d-block mb-2"></i>
                                                No tienes horarios bloqueados — toda tu disponibilidad está abierta para citas.
                                            </td>
                                        </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>

                </div>
            </div>

            <footer class="py-4 text-center border-top mt-3">
                <small class="text-muted">© 2026 Clínica UPN — Portal Médico</small>
            </footer>
        </div>

        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
        <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                new DataTable('#tblBloqueos', {
                    language: {url: 'https://cdn.datatables.net/plug-ins/2.0.8/i18n/es-ES.json'},
                    order: [[0, 'desc']]
                });
            });

            const DIAS_MEDICO = "${diasMedico}".split(',').filter(Boolean);
            const HORARIOS_MEDICO = "${horariosMedico}";
            const NOMBRES_DIA_CORTO = {1:'Lun', 2:'Mar', 3:'Mié', 4:'Jue', 5:'Vie', 6:'Sáb', 7:'Dom'};
            const MESES_CORTO_B = ['ene','feb','mar','abr','may','jun','jul','ago','sep','oct','nov','dic'];

            function bloqueosDelDia(diaBD) {
                return HORARIOS_MEDICO.split(',').filter(Boolean)
                        .map(b => { const [dia, rango] = b.split('|'); const [hi, hf] = rango.split('-'); return {dia: Number(dia), hi, hf}; })
                        .filter(b => b.dia === diaBD);
            }

            function llenarFechasBloqueo() {
                const select = document.getElementById('inputFechaBloqueo');
                select.innerHTML = '';
                const hoy = new Date();
                let agregadas = 0;
                for (let i = 0; agregadas < 15 && i <= 60; i++) {
                    const fecha = new Date(hoy);
                    fecha.setDate(hoy.getDate() + i);
                    const jsDay = fecha.getDay();
                    const diaBD = jsDay === 0 ? 7 : jsDay;
                    if (DIAS_MEDICO.length && !DIAS_MEDICO.includes(String(diaBD))) continue;
                    const iso = fecha.toISOString().split('T')[0];
                    const etiqueta = (i === 0 ? 'Hoy — ' : '') + NOMBRES_DIA_CORTO[diaBD] + ' ' + fecha.getDate() + ' ' + MESES_CORTO_B[fecha.getMonth()];
                    const opt = document.createElement('option');
                    opt.value = iso;
                    opt.textContent = etiqueta;
                    select.appendChild(opt);
                    agregadas++;
                }
                if (!agregadas) {
                    select.innerHTML = '<option value="">Sin días de atención registrados</option>';
                }
                llenarHorasInicioBloqueo();
            }

            function llenarHorasInicioBloqueo() {
                const selectFecha = document.getElementById('inputFechaBloqueo');
                const selectInicio = document.getElementById('inputHoraInicioBloqueo');
                const selectFin = document.getElementById('inputHoraFinBloqueo');
                selectInicio.innerHTML = '';
                selectFin.innerHTML = '<option value="">-- Hora inicio primero --</option>';
                if (!selectFecha.value) {
                    selectInicio.innerHTML = '<option value="">-- Fecha primero --</option>';
                    return;
                }
                const jsDay = new Date(selectFecha.value + 'T00:00:00').getDay();
                const diaBD = jsDay === 0 ? 7 : jsDay;
                const bloques = bloquesConDefault(diaBD);
                const horas = generarHoras(bloques);
                selectInicio.innerHTML = '';
                horas.forEach(function (h) {
                    const opt = document.createElement('option');
                    opt.value = h;
                    opt.textContent = h;
                    selectInicio.appendChild(opt);
                });
                llenarHorasFinBloqueo();
            }

            function bloquesConDefault(diaBD) {
                const bloques = bloqueosDelDia(diaBD);
                return bloques.length ? bloques : [{hi: '07:00', hf: '20:00'}];
            }

            function generarHoras(bloques, desde) {
                const horas = [];
                bloques.forEach(function (r) {
                    let [h, m] = r.hi.split(':').map(Number);
                    const [hFin, mFin] = r.hf.split(':').map(Number);
                    while (h < hFin || (h === hFin && m < mFin)) {
                        const etiqueta = String(h).padStart(2, '0') + ':' + String(m).padStart(2, '0');
                        if (!desde || etiqueta > desde) horas.push(etiqueta);
                        m += 30;
                        if (m >= 60) { m -= 60; h++; }
                    }
                });
                return horas;
            }

            function llenarHorasFinBloqueo() {
                const selectFecha = document.getElementById('inputFechaBloqueo');
                const selectInicio = document.getElementById('inputHoraInicioBloqueo');
                const selectFin = document.getElementById('inputHoraFinBloqueo');
                selectFin.innerHTML = '';
                if (!selectInicio.value) {
                    selectFin.innerHTML = '<option value="">-- Hora inicio primero --</option>';
                    return;
                }
                const jsDay = new Date(selectFecha.value + 'T00:00:00').getDay();
                const diaBD = jsDay === 0 ? 7 : jsDay;
                const bloques = bloquesConDefault(diaBD);
                const horas = generarHoras(bloques, selectInicio.value);
                // La ultima hora del bloque tambien sirve como limite superior (hora fin exacta)
                const ultimaHf = bloques[bloques.length - 1].hf;
                if (!horas.includes(ultimaHf)) horas.push(ultimaHf);
                horas.forEach(function (h) {
                    const opt = document.createElement('option');
                    opt.value = h;
                    opt.textContent = h;
                    selectFin.appendChild(opt);
                });
            }

            document.getElementById('inputFechaBloqueo').addEventListener('change', llenarHorasInicioBloqueo);
            document.getElementById('inputHoraInicioBloqueo').addEventListener('change', llenarHorasFinBloqueo);
            document.addEventListener('DOMContentLoaded', llenarFechasBloqueo);

            function llenarDatosPrueba() {
                const selectFecha = document.getElementById('inputFechaBloqueo');
                const fechas = Array.from(selectFecha.options).filter(o => o.value);
                if (fechas.length) {
                    selectFecha.value = fechas[Math.floor(Math.random() * fechas.length)].value;
                    llenarHorasInicioBloqueo();
                }

                const selectInicio = document.getElementById('inputHoraInicioBloqueo');
                const inicios = Array.from(selectInicio.options).filter(o => o.value);
                if (inicios.length) {
                    selectInicio.value = inicios[Math.floor(Math.random() * inicios.length)].value;
                    llenarHorasFinBloqueo();
                }

                const selectFin = document.getElementById('inputHoraFinBloqueo');
                const fines = Array.from(selectFin.options).filter(o => o.value);
                if (fines.length) selectFin.value = fines[0].value;

                const motivos = ['Reunión de coordinación', 'Almuerzo', 'Cita personal', 'Capacitación', 'Trámite administrativo'];
                document.getElementById('inputMotivoBloqueo').value = motivos[Math.floor(Math.random() * motivos.length)];
            }
        </script>
    </body>
</html>
