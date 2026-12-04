<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
<%@page import="pe.edu.clases.Paciente"%>
<%@page import="pe.edu.clases.PersonalMedico"%>
<%@ include file="/recepcionista/security.jsp" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <%@ include file="/bootstrap.jsp" %>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="https://cdn.datatables.net/2.3.8/css/dataTables.dataTables.min.css">
    <title>Gestión de Citas — Recepción — Clínica UPN</title>
    <style>
        .nc-paso { display: flex; gap: 14px; align-items: flex-start; }
        .nc-paso-num {
            flex-shrink: 0;
            width: 32px; height: 32px;
            border-radius: 50%;
            background: rgba(13,31,60,.06);
            color: var(--navy, #0d1f3c);
            display: flex; align-items: center; justify-content: center;
            font-weight: 700; font-size: .9rem;
            margin-top: 26px;
            transition: background-color .15s, color .15s;
        }
        .nc-paso:focus-within .nc-paso-num,
        .nc-paso.nc-completo .nc-paso-num {
            background: var(--gold, #c4880a);
            color: #fff;
        }
        .nc-chip {
            display: inline-flex; align-items: center; gap: 6px;
            background: rgba(25,135,84,.1);
            color: #0a5c36;
            border-radius: 50px;
            padding: 4px 12px;
            font-size: .82rem;
            font-weight: 600;
        }
        .metodo-pago-card {
            border: 2px solid rgba(13,31,60,.12);
            border-radius: 14px;
            padding: 14px 8px;
            text-align: center;
            cursor: pointer;
            color: var(--navy, #0d1f3c);
            transition: border-color .15s, background-color .15s;
        }
        .metodo-pago-card:hover { background: rgba(196,136,10,.06); }
        .metodo-pago-card.selected {
            border-color: var(--gold, #c4880a);
            background: rgba(196,136,10,.1);
            font-weight: 600;
        }
    </style>
</head>
<body>
    <%@ include file="barraRecepcionista.jsp" %>
    <div class="main-content">

        <section class="hero-admin text-center mb-4">
            <div class="container">
                <h1 class="mb-1"><i class="bi bi-calendar3 me-2"></i>Gestión de Citas</h1>
                <p class="mb-0 opacity-75">Agenda citas presenciales para pacientes que llegan a la clínica</p>
            </div>
        </section>

        <div class="container pb-5" style="padding-top:90px;">

            <%
                String msg = request.getParameter("msg");
                String alertClass = null, alertText = null;
                if ("ok".equals(msg)) { alertClass = "alert-success"; alertText = "Cita agendada y pago confirmado correctamente."; }
                else if ("cancelada".equals(msg)) { alertClass = "alert-success"; alertText = "Cita cancelada."; }
                else if ("ocupado".equals(msg)) { alertClass = "alert-warning"; alertText = "Ese médico ya tiene una cita en ese horario. Elige otra hora."; }
                else if ("bloqueado".equals(msg)) { alertClass = "alert-warning"; alertText = "El médico bloqueó ese horario (no disponible). Elige otro horario."; }
                else if ("fueraHorario".equals(msg)) { alertClass = "alert-warning"; alertText = "Ese horario está fuera del horario de atención del médico. Elige otro día u hora."; }
                else if ("nopaciente".equals(msg)) { alertClass = "alert-warning"; alertText = "No se encontró un paciente con ese DNI. Regístralo primero en \"Registrar Paciente\"."; }
                else if ("sinMetodoPago".equals(msg)) { alertClass = "alert-warning"; alertText = "Elige cómo va a pagar el paciente antes de agendar."; }
                else if ("error".equals(msg)) { alertClass = "alert-danger"; alertText = "No se pudo agendar la cita. Verifica los datos e intenta de nuevo."; }
            %>
            <% if (alertClass != null) { %>
            <div class="alert <%= alertClass %> alert-dismissible fade show">
                <i class="bi bi-info-circle me-2"></i><%= alertText %>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <% } %>

            <%-- FORMULARIO NUEVA CITA --%>
            <div class="card p-4 mb-4">
                <h5 class="logo-name mb-4"><i class="bi bi-calendar-plus me-2" style="color:var(--gold);"></i>Nueva Cita Presencial</h5>

                <form method="post" action="<%=request.getContextPath()%>/recepcionista/citas" id="formNuevaCita">
                    <input type="hidden" name="action" value="agendar">
                    <input type="hidden" name="idPaciente" id="idPacienteHidden" value="">

                    <%-- PASO 1: PACIENTE --%>
                    <div class="nc-paso mb-4">
                        <div class="nc-paso-num">1</div>
                        <div class="flex-grow-1">
                            <label class="form-label fw-semibold small mb-1">Paciente</label>
                            <input class="form-control" id="pacienteBuscar" name="dniBusqueda"
                                   list="listaPacientesDatalist" placeholder="Escribe DNI o nombre..."
                                   autocomplete="off" required>
                            <datalist id="listaPacientesDatalist">
                                <%
                                    List<Paciente> listaPacientes = (List<Paciente>) request.getAttribute("listaPacientes");
                                    if (listaPacientes != null) for (Paciente pac : listaPacientes) {
                                %>
                                <option data-id="<%= pac.getIdPaciente() %>" value="<%= pac.getDni() %> - <%= pac.getNombre() %>">
                                <% } %>
                            </datalist>
                            <div id="pacienteChip" class="nc-chip mt-2" style="display:none;">
                                <i class="bi bi-person-check-fill"></i> <span id="pacienteChipTexto"></span>
                            </div>
                            <div class="form-text">
                                ¿No aparece? <a href="<%=request.getContextPath()%>/recepcionista/pacientes" target="_blank">Regístralo aquí</a> primero.
                            </div>
                        </div>
                    </div>

                    <%-- PASO 2: MEDICO --%>
                    <div class="nc-paso mb-4">
                        <div class="nc-paso-num">2</div>
                        <div class="flex-grow-1">
                            <label class="form-label fw-semibold small mb-1">Médico / Especialidad</label>
                            <select class="form-select" name="idPersonalMedico" id="selectMedico" required onchange="ncMedicoElegido()">
                                <option value="">-- Seleccionar --</option>
                                <%
                                    List<PersonalMedico> listaMedicos = (List<PersonalMedico>) request.getAttribute("listaMedicos");
                                    java.util.Map<Integer, String> diasAtencion = (java.util.Map<Integer, String>) request.getAttribute("diasAtencion");
                                    java.util.Map<Integer, String> horariosMedico = (java.util.Map<Integer, String>) request.getAttribute("horariosMedico");
                                    if (listaMedicos != null) for (PersonalMedico m : listaMedicos) {
                                        String dias = diasAtencion != null ? diasAtencion.get(m.getIdPersonalMedico()) : null;
                                        String horarios = horariosMedico != null ? horariosMedico.get(m.getIdPersonalMedico()) : null;
                                %>
                                <option value="<%= m.getIdPersonalMedico() %>"
                                        data-dias="<%= dias != null ? dias : "" %>"
                                        data-horarios="<%= horarios != null ? horarios : "" %>">
                                    <%= "DOCTOR".equals(m.getTipo()) ? "Dr(a)." : "Pract." %> <%= m.getNombre() %>
                                    <%= m.getEspecialidad() != null ? " — " + m.getEspecialidad() : "" %>
                                </option>
                                <% } %>
                            </select>
                        </div>
                    </div>

                    <%-- PASO 3: FECHA Y HORA --%>
                    <div class="nc-paso mb-4">
                        <div class="nc-paso-num">3</div>
                        <div class="flex-grow-1">
                            <label class="form-label fw-semibold small mb-1">Fecha y hora</label>
                            <div class="row g-2">
                                <div class="col-6">
                                    <select class="form-select" name="fecha" id="inputFecha" required disabled onchange="ncLlenarHoras()">
                                        <option value="">-- Primero elige médico --</option>
                                    </select>
                                </div>
                                <div class="col-6">
                                    <select class="form-select" name="hora" id="inputHora" required disabled>
                                        <option value="">-- Primero elige fecha --</option>
                                    </select>
                                </div>
                            </div>
                        </div>
                    </div>

                    <%-- PASO 4: PAGO --%>
                    <div class="nc-paso mb-4">
                        <div class="nc-paso-num">4</div>
                        <div class="flex-grow-1">
                            <label class="form-label fw-semibold small mb-1">
                                ¿Cómo paga el paciente en este momento?
                            </label>
                            <input type="hidden" name="metodoPago" id="ncMetodoPago" required>
                            <div class="row g-2">
                                <div class="col-4">
                                    <div class="metodo-pago-card" data-valor="Efectivo" onclick="ncElegirMetodo(this)">
                                        <i class="bi bi-cash-coin fs-4"></i>
                                        <div class="small mt-1">Efectivo</div>
                                    </div>
                                </div>
                                <div class="col-4">
                                    <div class="metodo-pago-card" data-valor="Tarjeta" onclick="ncElegirMetodo(this)">
                                        <i class="bi bi-credit-card fs-4"></i>
                                        <div class="small mt-1">Tarjeta</div>
                                    </div>
                                </div>
                                <div class="col-4">
                                    <div class="metodo-pago-card" data-valor="Yape/Plin" onclick="ncElegirMetodo(this)">
                                        <i class="bi bi-phone fs-4"></i>
                                        <div class="small mt-1">Yape / Plin</div>
                                    </div>
                                </div>
                            </div>
                            <div class="form-text">El cobro se registra al instante, junto con la cita.</div>
                        </div>
                    </div>

                    <button type="submit" class="btn btn-gold w-100 py-2"
                            onclick="if (!document.getElementById('ncMetodoPago').value) { avisoPersonalizado('Elige cómo va a pagar el paciente.'); return false; }">
                        <i class="bi bi-check2-circle me-1"></i>Agendar y Cobrar
                    </button>
                </form>
            </div>

            <%-- FILTRO + TABLA DE CITAS --%>
            <div class="card p-4">
                <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
                    <h5 class="logo-name mb-0"><i class="bi bi-list-check me-2" style="color:var(--gold);"></i>Citas Programadas</h5>
                    <form method="get" action="<%=request.getContextPath()%>/recepcionista/citas" class="d-flex gap-2 align-items-end flex-wrap">
                        <div>
                            <label class="form-label small mb-0">Desde</label>
                            <input type="date" class="form-control form-control-sm" name="fechaDesde" value="<%= request.getAttribute("fechaDesde") %>">
                        </div>
                        <div>
                            <label class="form-label small mb-0">Hasta</label>
                            <input type="date" class="form-control form-control-sm" name="fechaHasta" value="<%= request.getAttribute("fechaHasta") %>">
                        </div>
                        <button type="submit" class="btn btn-outline-secondary btn-sm"><i class="bi bi-funnel me-1"></i>Filtrar</button>
                    </form>
                </div>

                <div class="table-responsive">
                    <table id="tablaCitas" class="table table-hover align-middle">
                        <thead>
                            <tr>
                                <th>Fecha</th>
                                <th>Hora</th>
                                <th>Paciente</th>
                                <th>Médico</th>
                                <th>Estado</th>
                                <th>Pago</th>
                                <th class="text-end">Acción</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                                List<Map<String,Object>> listaCitas = (List<Map<String,Object>>) request.getAttribute("listaCitas");
                                if (listaCitas != null) for (Map<String,Object> c : listaCitas) {
                                    String estadoCita = (String) c.get("estado");
                                    boolean cancelable = !"Cancelada".equalsIgnoreCase(estadoCita)
                                                      && !"Atendida".equalsIgnoreCase(estadoCita);
                                    String pagoEstado = (String) c.get("pagoEstado");
                                    boolean pagado    = "Pagado".equals(pagoEstado);
                                    boolean efectPend = "Efectivo-Pendiente".equals(c.get("metodoPago"));
                            %>
                            <tr>
                                <td><%= c.get("fecha") %></td>
                                <td><%= c.get("hora") %></td>
                                <td><%= c.get("nombrePaciente") %></td>
                                <td class="small"><%= c.get("nombreMedico") %></td>
                                <td>
                                    <span class="badge rounded-pill px-3 py-2" style="background:rgba(13,31,60,.08);color:var(--navy);">
                                        <%= estadoCita %>
                                    </span>
                                </td>
                                <td>
                                    <% if (pagado) { %>
                                    <span class="badge rounded-pill px-3 py-2" style="background:rgba(25,135,84,.12);color:#0a5c36;">
                                        <i class="bi bi-check-circle me-1"></i>Pagado
                                    </span>
                                    <% } else if (efectPend) { %>
                                    <span class="badge rounded-pill px-3 py-2" style="background:rgba(255,193,7,.2);color:#856404;">
                                        <i class="bi bi-cash-coin me-1"></i>Efectivo pendiente
                                    </span>
                                    <% } else { %>
                                    <span class="badge rounded-pill px-3 py-2" style="background:rgba(13,31,60,.06);color:var(--navy);">
                                        <%= pagoEstado != null ? pagoEstado : "-" %>
                                    </span>
                                    <% } %>
                                </td>
                                <td class="text-end">
                                    <div class="d-flex gap-1 justify-content-end">
                                        <% if (efectPend) { %>
                                        <button type="button" class="btn btn-sm btn-success rounded-pill px-3"
                                                onclick="abrirModalCobro('<%= c.get("idCita") %>', '<%= c.get("nombrePaciente") %>')">
                                            <i class="bi bi-cash-coin me-1"></i>Cobrar
                                        </button>
                                        <% } %>
                                        <% if (cancelable) { %>
                                        <form method="post" action="<%=request.getContextPath()%>/recepcionista/citas" class="d-inline">
                                            <input type="hidden" name="action" value="cancelar">
                                            <input type="hidden" name="idCita" value="<%= c.get("idCita") %>">
                                            <input type="hidden" name="idPaciente" value="<%= c.get("idPaciente") %>">
                                            <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-3"
                                                    onclick="return confirmarAccion(this, '¿Cancelar esta cita?')">
                                                <i class="bi bi-x-circle me-1"></i>Cancelar
                                            </button>
                                        </form>
                                        <% } %>
                                        <% if (!efectPend && !cancelable) { %>
                                        <span class="text-muted small">—</span>
                                        <% } %>
                                    </div>
                                </td>
                            </tr>
                            <% } %>
                            <% if (listaCitas == null || listaCitas.isEmpty()) { %>
                            <tr>
                                <td colspan="7" class="text-center py-5 text-muted">
                                    <i class="bi bi-calendar-x fs-2 d-block mb-2"></i>
                                    No hay citas en este rango de fechas.
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <footer class="py-4 text-center border-top mt-4">
            <small class="text-muted">© 2026 Clínica UPN — Recepción</small>
        </footer>
    </div>

    <%-- MODAL COBRO EN EFECTIVO + COMPROBANTE --%>
    <div class="modal fade" id="modalCobro" tabindex="-1" aria-labelledby="modalCobroLabel" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content">
                <form action="<%=request.getContextPath()%>/recepcionista/confirmarPago" method="post">
                    <input type="hidden" name="idCita" id="cobroIdCita">
                    <input type="hidden" name="redirect" value="/recepcionista/citas">
                    <div class="modal-header">
                        <h5 class="modal-title logo-name" id="modalCobroLabel">Cobrar en Efectivo</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                    </div>
                    <div class="modal-body">
                        <p class="text-muted mb-3">Paciente: <strong id="cobroPacienteInfo"></strong></p>
                        <div class="mb-3">
                            <label class="form-label fw-semibold small">Tipo de Comprobante</label>
                            <select name="tipo" id="cobroTipo" class="form-select rounded-3" required onchange="toggleRazonSocialCobro()">
                                <option value="">-- Seleccionar --</option>
                                <option value="BOLETA">Boleta</option>
                                <option value="FACTURA">Factura</option>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-semibold small">RUC / DNI</label>
                            <div class="input-group">
                                <input type="text" name="rucDni" id="cobroRucDni" class="form-control rounded-start-3" required
                                       maxlength="20" placeholder="Ej: 12345678 o 20123456789">
                                <button type="button" class="btn btn-outline-secondary" id="cobroBtnBuscarRuc"
                                        style="display:none;" onclick="buscarClienteGenerico('cobroRucDni','cobroRazonSocial','cobroBtnBuscarRuc','cobroDireccion','cobroTipo')">
                                    <i class="bi bi-search"></i>
                                </button>
                            </div>
                        </div>
                        <div class="mb-3" id="cobroDivRazonSocial" style="display:none;">
                            <label class="form-label fw-semibold small" id="cobroLabelNombre">Raz&#243;n Social</label>
                            <input type="text" name="razonSocial" id="cobroRazonSocial" class="form-control rounded-3"
                                   maxlength="200" placeholder="Nombre de la empresa">
                        </div>
                        <input type="hidden" name="direccionCliente" id="cobroDireccion">
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                        <button type="submit" class="btn btn-gold">
                            <i class="bi bi-cash-coin me-1"></i>Confirmar Cobro
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <button type="button" class="btn btn-outline-secondary rounded-pill px-3"
            style="position:fixed; bottom:24px; right:24px; z-index:1050;"
            onclick="llenarDatosPrueba()" title="Solo para pruebas">
        <i class="bi bi-magic me-1"></i>Datos de prueba
    </button>

    <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
    <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', function () {
            new DataTable('#tablaCitas', {
                language: {url: 'https://cdn.datatables.net/plug-ins/2.0.8/i18n/es-ES.json'},
                order: [[0, 'desc'], [1, 'desc']]
            });
        });

        // ── Fecha/hora restringidas al horario real del medico elegido ──
        const NC_NOMBRES_DIA = {1:'Lun', 2:'Mar', 3:'Mié', 4:'Jue', 5:'Vie', 6:'Sáb', 7:'Dom'};
        const NC_MESES = ['ene','feb','mar','abr','may','jun','jul','ago','sep','oct','nov','dic'];

        function ncMedicoElegido() {
            var sel = document.getElementById('selectMedico');
            var opt = sel.options[sel.selectedIndex];
            var dias = (opt.dataset.dias || '').split(',').filter(Boolean);
            sel.closest('.nc-paso').classList.toggle('nc-completo', !!sel.value);

            var selFecha = document.getElementById('inputFecha');
            selFecha.innerHTML = '';
            selFecha.disabled = !sel.value;
            var agregadas = 0;
            for (var i = 0; agregadas < 10 && i <= 60; i++) {
                var fecha = new Date();
                fecha.setDate(fecha.getDate() + i); // incluye hoy (i=0)
                var jsDay = fecha.getDay();
                var diaBD = jsDay === 0 ? 7 : jsDay;
                if (dias.length && !dias.includes(String(diaBD))) continue;
                var iso = fecha.getFullYear() + '-' + String(fecha.getMonth() + 1).padStart(2, '0')
                        + '-' + String(fecha.getDate()).padStart(2, '0');
                var etiqueta = NC_NOMBRES_DIA[diaBD] + ' ' + fecha.getDate() + ' ' + NC_MESES[fecha.getMonth()];
                var o = document.createElement('option');
                o.value = iso; o.textContent = etiqueta;
                selFecha.appendChild(o);
                agregadas++;
            }
            if (!agregadas) {
                selFecha.innerHTML = '<option value="">Sin fechas disponibles</option>';
            }
            ncLlenarHoras();
        }

        function ncLlenarHoras() {
            var sel = document.getElementById('selectMedico');
            var opt = sel.options[sel.selectedIndex];
            var horarios = opt.dataset.horarios || '';
            var fechaVal = document.getElementById('inputFecha').value;
            var selHora = document.getElementById('inputHora');
            selHora.innerHTML = '';
            selHora.disabled = !fechaVal;

            if (!fechaVal) {
                selHora.innerHTML = '<option value="">-- Primero elige fecha --</option>';
                return;
            }

            var jsDay = new Date(fechaVal + 'T00:00:00').getDay();
            var diaBD = jsDay === 0 ? 7 : jsDay;
            var bloques = horarios.split(',').filter(Boolean).map(function (b) {
                var partes = b.split('|'); var rango = partes[1].split('-');
                return {dia: Number(partes[0]), hi: rango[0], hf: rango[1]};
            }).filter(function (b) { return b.dia === diaBD; });

            var rangos = bloques.length ? bloques : [{hi: '07:00', hf: '20:00'}];
            rangos.forEach(function (r) {
                var pHi = r.hi.split(':').map(Number), h = pHi[0], m = pHi[1];
                var pHf = r.hf.split(':').map(Number), hFin = pHf[0], mFin = pHf[1];
                while (h < hFin || (h === hFin && m < mFin)) {
                    var etiqueta = String(h).padStart(2, '0') + ':' + String(m).padStart(2, '0');
                    var o = document.createElement('option');
                    o.value = etiqueta; o.textContent = etiqueta;
                    selHora.appendChild(o);
                    m += 30;
                    if (m >= 60) { m -= 60; h++; }
                }
            });
            if (!selHora.options.length) {
                selHora.innerHTML = '<option value="">Sin horas disponibles ese día</option>';
                return;
            }

            // Marca en rojo las horas ya ocupadas o bloqueadas, igual que en
            // el panel del paciente.
            fetch('<%=request.getContextPath()%>/horasOcupadas?idPersonalMedico=' + sel.value + '&fecha=' + fechaVal)
                .then(function (r) { return r.json(); })
                .then(function (datos) {
                    function aMin(hhmm) { var p = hhmm.split(':').map(Number); return p[0] * 60 + p[1]; }
                    Array.from(selHora.options).forEach(function (o) {
                        if (!o.value) return;
                        var minOpt = aMin(o.value);
                        var ocupada = (datos.ocupadas || []).some(function (h) { return Math.abs(aMin(h) - minOpt) < 60; });
                        var bloqueada = (datos.bloqueadas || []).some(function (b) { return minOpt >= aMin(b.hi) && minOpt < aMin(b.hf); });
                        if (ocupada || bloqueada) {
                            o.disabled = true;
                            o.style.color = '#dc3545';
                            o.textContent = o.value + (bloqueada ? ' — Bloqueado' : ' — Ocupado');
                        }
                    });
                })
                .catch(function () {});
        }

        function ncElegirMetodo(el) {
            document.querySelectorAll('#formNuevaCita .metodo-pago-card').forEach(function (c) { c.classList.remove('selected'); });
            el.classList.add('selected');
            document.getElementById('ncMetodoPago').value = el.dataset.valor;
            el.closest('.nc-paso').classList.add('nc-completo');
        }

        function abrirModalCobro(idCita, nombrePaciente) {
            document.getElementById('cobroIdCita').value = idCita;
            document.getElementById('cobroPacienteInfo').textContent = nombrePaciente;
            new bootstrap.Modal(document.getElementById('modalCobro')).show();
        }
        function toggleRazonSocialCobro() {
            var tipo = document.getElementById('cobroTipo').value;
            var mostrar = (tipo === 'FACTURA' || tipo === 'BOLETA');
            document.getElementById('cobroDivRazonSocial').style.display = mostrar ? 'block' : 'none';
            document.getElementById('cobroBtnBuscarRuc').style.display = mostrar ? 'block' : 'none';
            document.getElementById('cobroLabelNombre').textContent = (tipo === 'FACTURA') ? 'Razón Social' : 'Nombre del Cliente';
            document.getElementById('cobroRazonSocial').placeholder = (tipo === 'FACTURA') ? 'Nombre de la empresa' : 'Nombre completo del cliente';

            var campoDoc = document.getElementById('cobroRucDni');
            var maxLen = (tipo === 'FACTURA') ? 11 : (tipo === 'BOLETA' ? 8 : 20);
            campoDoc.maxLength = maxLen;
            if (campoDoc.value.length > maxLen) campoDoc.value = campoDoc.value.slice(0, maxLen);
        }

        // Autocompleta el nombre/razon social consultando el RUC (SUNAT) o
        // el DNI (RENIEC) segun el tipo de comprobante elegido — antes ese
        // campo era texto libre, sin forma de saber si el documento existia
        // o si el nombre puesto era el real.
        function buscarClienteGenerico(idInputDoc, idInputNombre, idBoton, idInputDireccion, idTipo) {
            var doc = document.getElementById(idInputDoc).value.trim();
            var esFactura = document.getElementById(idTipo).value === 'FACTURA';
            var patron = esFactura ? /^\d{11}$/ : /^\d{8}$/;
            if (!patron.test(doc)) {
                avisoPersonalizado(esFactura ? 'Ingresa un RUC válido de 11 dígitos.' : 'Ingresa un DNI válido de 8 dígitos.');
                return;
            }
            var boton = document.getElementById(idBoton);
            var iconoOriginal = boton.innerHTML;
            boton.disabled = true;
            boton.innerHTML = '<span class="spinner-border spinner-border-sm"></span>';
            var url = esFactura
                ? '<%=request.getContextPath()%>/consultaRuc?ruc=' + doc
                : '<%=request.getContextPath()%>/consultaDni?dni=' + doc;
            fetch(url)
                .then(function (r) { return r.json(); })
                .then(function (datos) {
                    if (datos.ok) {
                        document.getElementById(idInputNombre).value = datos.razonSocial;
                        if (idInputDireccion && datos.direccion) {
                            var campoDireccion = document.getElementById(idInputDireccion);
                            if (campoDireccion) campoDireccion.value = datos.direccion;
                        }
                        avisoPersonalizado((esFactura ? 'RUC' : 'DNI') + ' encontrado: ' + datos.razonSocial);
                    } else {
                        avisoPersonalizado(datos.mensaje || 'No se pudo realizar la consulta.');
                    }
                })
                .catch(function () { avisoPersonalizado('No se pudo conectar con el servicio de consulta.'); })
                .finally(function () {
                    boton.disabled = false;
                    boton.innerHTML = iconoOriginal;
                });
        }

        // Al elegir un paciente del datalist ("DNI - Nombre"), resuelve el
        // idPaciente real para mandarlo oculto en el form y muestra un chip
        // de confirmacion visual.
        document.getElementById('pacienteBuscar').addEventListener('input', function () {
            var opciones = document.getElementById('listaPacientesDatalist').querySelectorAll('option');
            var idHidden = document.getElementById('idPacienteHidden');
            var chip = document.getElementById('pacienteChip');
            idHidden.value = '';
            chip.style.display = 'none';
            for (var i = 0; i < opciones.length; i++) {
                if (opciones[i].value === this.value) {
                    idHidden.value = opciones[i].getAttribute('data-id');
                    document.getElementById('pacienteChipTexto').textContent = this.value;
                    chip.style.display = 'inline-flex';
                    this.closest('.nc-paso').classList.add('nc-completo');
                    break;
                }
            }
            if (!idHidden.value) this.closest('.nc-paso').classList.remove('nc-completo');
        });

        function llenarDatosPrueba() {
            var opciones = document.getElementById('listaPacientesDatalist').querySelectorAll('option');
            if (opciones.length === 0) {
                avisoPersonalizado('No hay pacientes registrados todavía. Registra uno primero.');
                return;
            }
            var elegido = opciones[Math.floor(Math.random() * opciones.length)];
            var pacienteInput = document.getElementById('pacienteBuscar');
            pacienteInput.value = elegido.value;
            pacienteInput.dispatchEvent(new Event('input'));

            var selectMedico = document.getElementById('selectMedico');
            var opcionesMedico = selectMedico.querySelectorAll('option[value]:not([value=""])');
            if (opcionesMedico.length > 0) {
                selectMedico.value = opcionesMedico[Math.floor(Math.random() * opcionesMedico.length)].value;
                ncMedicoElegido();
            }

            setTimeout(function () {
                var selFecha = document.getElementById('inputFecha');
                var fechasValidas = Array.from(selFecha.options).filter(function (o) { return o.value; });
                if (fechasValidas.length) {
                    selFecha.value = fechasValidas[Math.floor(Math.random() * fechasValidas.length)].value;
                    ncLlenarHoras();
                }
                setTimeout(function () {
                    var selHora = document.getElementById('inputHora');
                    var horasValidas = Array.from(selHora.options).filter(function (o) { return o.value && !o.disabled; });
                    if (horasValidas.length) {
                        selHora.value = horasValidas[Math.floor(Math.random() * horasValidas.length)].value;
                    }
                }, 350);
            }, 50);

            var tarjetas = document.querySelectorAll('#formNuevaCita .metodo-pago-card');
            if (tarjetas.length) {
                ncElegirMetodo(tarjetas[Math.floor(Math.random() * tarjetas.length)]);
            }
        }
    </script>
</body>
</html>
