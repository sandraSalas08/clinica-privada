<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.Map"%>
<%@page import="java.util.List"%>
<%@page import="pe.edu.clases.Cita"%>
<%@page import="pe.edu.util.Html"%>
<%@ include file="/admin/security.jsp" %>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
        <title>Dashboard — Admin</title><link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-layout.css?v=1">
    </head>
    <body>

        <%@ include file="sidebar.jsp" %>

        <div class="main-content admin-dashboard">

            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Dashboard Principal</h1>
                    <p class="mb-0 opacity-75">Lo que está pasando hoy en la clínica, y cómo va en general</p>
                </div>
            </section>
            <div class="text-end text-muted small mb-2">
                <i class="bi bi-arrow-repeat me-1"></i><span id="ultimaActualizacion">Actualizado hace 0s</span>
            </div>
            <div class="container pb-5">

                <section class="card border-0 shadow-sm p-3 p-lg-4 mb-4" id="panelAnalitico" data-api="<%=request.getContextPath()%>/admin/dashboardAnalytics">
                    <div class="d-flex flex-wrap justify-content-between align-items-start gap-3 mb-3">
                        <div><h2 class="h4 mb-1">Panel de control</h2><p class="text-muted mb-0">Indicadores y tendencias calculados desde las citas registradas.</p></div>
                        <div class="dashboard-filters">
                            <select class="form-select form-select-sm" id="analiticaPeriodo" aria-label="Periodo"><option value="1">Hoy</option><option value="7">Últimos 7 días</option><option value="30" selected>Últimos 30 días</option><option value="mes">Este mes</option><option value="proximos">Próximos 30 días</option><option value="personalizado">Rango personalizado</option></select>
                            <input type="date" class="form-control form-control-sm" id="analiticaDesde" aria-label="Desde">
                            <input type="date" class="form-control form-control-sm" id="analiticaHasta" aria-label="Hasta">
                            <select class="form-select form-select-sm" id="analiticaEspecialidad" aria-label="Especialidad"><option value="">Todas las especialidades</option></select>
                            <button class="btn btn-sm btn-outline-primary" id="analiticaActualizar" type="button"><i class="bi bi-arrow-clockwise"></i> Actualizar</button>
                            <button class="btn btn-sm btn-outline-secondary" id="analiticaExportar" type="button" disabled><i class="bi bi-download"></i> CSV</button>
                        </div>
                    </div>
                    <div id="analiticaEstado" class="small text-muted mb-2" role="status" aria-live="polite">Cargando métricas…</div>
                    <button id="analiticaVerDatos" type="button" class="btn btn-sm btn-outline-secondary mb-3" hidden>Ver periodo con citas registradas</button><div class="row g-3 mb-4">
                        <div class="col-6 col-md-4 col-xl-3"><div class="card h-100 p-3"><small class="text-muted"><i class="bi bi-people me-1"></i>Pacientes (total global)</small><strong class="fs-3" id="akPacientes">—</strong></div></div>
                        <div class="col-6 col-md-4 col-xl-3"><div class="card h-100 p-3"><small class="text-muted"><i class="bi bi-person-badge me-1"></i>Médicos y practicantes (total global)</small><strong class="fs-3" id="akMedicos">—</strong></div></div>
                        <div class="col-6 col-md-4 col-xl-3"><div class="card h-100 p-3"><small class="text-muted"><i class="bi bi-calendar3 me-1"></i>Citas del periodo</small><strong class="fs-3" id="akCitas">—</strong></div></div>
                        <div class="col-6 col-md-4 col-xl-3"><div class="card h-100 p-3"><small class="text-muted"><i class="bi bi-calendar-check me-1"></i>Citas de hoy (global)</small><strong class="fs-3" id="akHoy">—</strong></div></div>
                        <div class="col-6 col-md-4 col-xl-3"><div class="card h-100 p-3"><small class="text-muted"><i class="bi bi-hourglass-split me-1"></i>Pendientes</small><strong class="fs-3" id="akPendientes">—</strong></div></div>
                        <div class="col-6 col-md-4 col-xl-3"><div class="card h-100 p-3"><small class="text-muted"><i class="bi bi-check2-circle me-1"></i>Completadas</small><strong class="fs-3" id="akCompletadas">—</strong></div></div>
                        <div class="col-6 col-md-4 col-xl-3"><div class="card h-100 p-3"><small class="text-muted"><i class="bi bi-calendar-x me-1"></i>Canceladas</small><strong class="fs-3" id="akCanceladas">—</strong></div></div>
                        <div class="col-6 col-md-4 col-xl-3"><div class="card h-100 p-3"><small class="text-muted"><i class="bi bi-calendar2-plus me-1"></i>Programadas a futuro</small><strong class="fs-3" id="akProgramadas">—</strong></div></div>
                        <div class="col-6 col-md-4 col-xl-3"><div class="card h-100 p-3"><small class="text-muted"><i class="bi bi-pie-chart me-1"></i>Cancelación del periodo</small><strong class="fs-3" id="akTasaCancelacion">—</strong><small class="text-muted">Canceladas / total</small></div></div>
                        <div class="col-6 col-md-4 col-xl-3"><div class="card h-100 p-3"><small class="text-muted"><i class="bi bi-clipboard2-check me-1"></i>Cumplimiento vencido</small><strong class="fs-3" id="akTasaCumplimiento">—</strong><small class="text-muted">Completadas vencidas / no canceladas vencidas</small></div></div>
                        <div class="col-6 col-md-4 col-xl-3"><div class="card h-100 p-3"><small class="text-muted">Especialidad más solicitada</small><strong class="fs-5 mt-2" id="akTopEspecialidad">—</strong><small class="text-muted" id="akTopEspecialidadTotal">Sin citas</small></div></div>
                    </div>
                    <h3 class="h6 text-muted mb-3">Personal administrativo e ingresos del mes</h3>
                    <div class="row g-3 mb-4">
                        <div class="col-6 col-md"><div class="card h-100 p-3"><small class="text-muted">Administradores</small><strong class="fs-4"><%= request.getAttribute("totalAdministradores") %></strong></div></div>
                        <div class="col-6 col-md"><div class="card h-100 p-3"><small class="text-muted">Farmacéuticos</small><strong class="fs-4"><%= request.getAttribute("totalFarmaceuticos") %></strong></div></div>
                        <div class="col-6 col-md"><div class="card h-100 p-3"><small class="text-muted">Recepcionistas</small><strong class="fs-4"><%= request.getAttribute("totalRecepcionistas") %></strong></div></div>
                        <div class="col-6 col-md"><div class="card h-100 p-3"><small class="text-muted">Enfermería</small><strong class="fs-4"><%= request.getAttribute("totalEnfermeros") %></strong></div></div>
                        <div class="col-12 col-md"><div class="card h-100 p-3"><small class="text-muted">Ingresos del mes (S/)</small><strong class="fs-4"><%= String.format(java.util.Locale.US, "%.2f", request.getAttribute("ingresosMes")) %></strong></div></div>
                    </div>
                    <div class="row g-3">
                        <div class="col-12 col-xl-8"><div class="card p-3 h-100"><h3 class="h6">Evolución de citas</h3><div style="height:280px"><canvas id="analiticaEvolucion"></canvas></div></div></div>
                        <div class="col-12 col-xl-4"><div class="card p-3 h-100"><h3 class="h6">Estados de citas</h3><div style="height:280px"><canvas id="analiticaEstados"></canvas></div></div></div>
                        <div class="col-12 col-lg-6"><div class="card p-3 h-100"><h3 class="h6">Citas por especialidad</h3><div style="height:300px"><canvas id="analiticaEspecialidades"></canvas></div></div></div>
                        <div class="col-12 col-lg-6"><div class="card p-3 h-100"><h3 class="h6">Atenciones por profesional</h3><div style="height:300px"><canvas id="analiticaMedicos"></canvas></div></div></div>
                        <div class="col-12"><div class="card p-3"><h3 class="h6">Demanda por hora reservada</h3><div style="height:260px"><canvas id="analiticaHoras"></canvas></div></div></div>
                    </div>
                    <p class="small text-muted mt-3 mb-0">Pacientes, personal y citas de hoy son totales globales. Los demás indicadores de este bloque corresponden al periodo y la especialidad seleccionados.</p>
                </section>

                <h2 class="h5 text-muted mt-4 mb-3">Operación y farmacia · resumen global</h2>
                <%-- ── KPIs DE FARMACIA / HISTÓRICO (antes solo en Estadísticas) ── --%>
                <div class="row g-3 mt-1">
                    <div class="col-md-3 col-6"><div class="card stat-card p-3 h-100">
                            <h6 class="text-muted small mb-1">Medicamentos</h6>
                            <div class="stat-num" style="color:var(--navy); font-size:1.5rem;"><%= request.getAttribute("totalMedicamentos")%></div>
                            <p class="text-muted small mb-0">En inventario</p>
                        </div></div>
                    <div class="col-md-3 col-6"><div class="card stat-card gold p-3 h-100">
                            <h6 class="text-muted small mb-1">Ventas</h6>
                            <div class="stat-num" style="color:var(--gold); font-size:1.5rem;"><%= request.getAttribute("totalVentas")%></div>
                            <p class="text-muted small mb-0">Realizadas</p>
                        </div></div>
                    <div class="col-md-3 col-6"><div class="card stat-card green p-3 h-100">
                            <h6 class="text-muted small mb-1">Reportes Clínicos</h6>
                            <div class="stat-num" style="color:var(--green); font-size:1.5rem;"><%= request.getAttribute("totalReportes")%></div>
                            <p class="text-muted small mb-0">Generados</p>
                        </div></div>
                    <div class="col-md-3 col-6"><div class="card stat-card red p-3 h-100">
                            <h6 class="text-muted small mb-1">Recetas</h6>
                            <div class="stat-num text-danger" style="font-size:1.5rem;"><%= request.getAttribute("recetasPendientes")%></div>
                            <p class="text-muted small mb-0">Pend. despacho</p>
                        </div></div>
                </div>

                <%-- ALERTA DE CALIDAD DE DATOS --%>
                <%
                    int sinDiagnostico = (Integer) request.getAttribute("citasSinDiagnostico");
                %>
                <% if (sinDiagnostico > 0) {%>
                <div class="alert alert-warning d-flex align-items-center mt-3 mb-0">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i>
                    <%= sinDiagnostico%> cita<%= sinDiagnostico == 1 ? "" : "s"%> atendida<%= sinDiagnostico == 1 ? "" : "s"%> sin diagnóstico registrado.
                </div>
                <% } %>

                <%-- ══════════ SECCIÓN: HOY ══════════ --%>
                <h5 class="text-muted mt-4 mb-3">Hoy</h5>
                <div class="row">
                    <div class="col-md-6 mb-4">
                        <div class="card p-3 h-100 text-center">
                            <h6 class="logo-name mb-2">Citas de Hoy por Estado</h6>
                            <%
                                Map<String, Integer> chpe = (Map<String, Integer>) request.getAttribute("citasHoyPorEstado");
                            %>
                            <% if (chpe != null && !chpe.isEmpty()) { %>
                            <canvas id="chartCitasHoy" style="max-height:200px;"></canvas>
                                <% } else { %>
                            <p class="text-muted small py-4 mb-0">
                                <i class="bi bi-calendar-x fs-3 d-block mb-2"></i>No hay citas hoy.
                            </p>
                            <% } %>
                        </div>
                    </div>
                    <div class="col-md-6 mb-4">
                        <div class="card p-3 h-100 text-center">
                            <h6 class="logo-name mb-2">Teleconsultas por Plataforma</h6>
                            <canvas id="chartPlataforma" style="max-height:200px;"></canvas>
                        </div>
                    </div>
                </div>

                <div class="row">
                    <div class="col-lg-7 mb-4">
                        <div class="card p-4 h-100">
                            <h5 class="logo-name mb-3">Agenda de Hoy</h5>
                            <%
                                List<Cita> citasDeHoy = (List<Cita>) request.getAttribute("citasDeHoy");
                            %>
                            
                            <div class="table-responsive">
                                <table class="table table-hover align-middle">
                                    <thead><tr><th>Hora</th><th>Paciente</th><th>Médico</th><th>Estado</th></tr></thead>
                                    <tbody id="agendaHoyBody">
                                        <% if (citasDeHoy != null) for (Cita c : citasDeHoy) {
                                                String est = c.getEstado();
                                                String bc = "badge-pendiente";
                                                if ("Atendida".equalsIgnoreCase(est) || "Finalizada".equalsIgnoreCase(est))
                                                    bc = "badge-atendida";
                                                else if ("Cancelada".equalsIgnoreCase(est))
                                                    bc = "badge-cancelada";
                                        %>
                                        <tr>
                                            <td><%= c.getHora() != null ? c.getHora() : "-"%></td>
                                            <td><%= c.getNombrePaciente() != null ? Html.escape(c.getNombrePaciente()) : "-"%></td>
                                            <td><%= c.getNombreMedico() != null ? Html.escape(c.getNombreMedico()) : "-"%></td>
                                            <td><span class="badge rounded-pill px-3 py-2 <%= bc%>"><%= est%></span></td>
                                        </tr>
                                        <% } %>
                                    <% if (citasDeHoy == null || citasDeHoy.isEmpty()) { %><tr><td colspan="4" class="text-center text-muted py-3">No hay citas programadas para hoy.</td></tr><% } %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>

                    <div class="col-lg-5 mb-4">
                        <div class="card p-4 h-100">
                            <h5 class="logo-name mb-3">Teleconsultas Activas Ahora</h5>
                            <%
                                List<Map<String, Object>> teleAct = (List<Map<String, Object>>) request.getAttribute("teleconsultasActivas");
                            %>
                            <% if (teleAct != null && !teleAct.isEmpty()) {
                                    for (Map<String, Object> t : teleAct) {
                                        boolean esMeet = "MEET".equalsIgnoreCase((String) t.get("plataforma"));
                            %>
                            <div class="d-flex justify-content-between align-items-center py-2 border-bottom">
                                <div>
                                    <div class="fw-semibold small"><%= Html.escape((String) t.get("paciente") != null ? (String) t.get("paciente") : "-")%></div>
                                    <div class="text-muted small">con <%= Html.escape((String) t.get("medico") != null ? (String) t.get("medico") : "-")%></div>
                                </div>
                                <span class="badge rounded-pill px-3 py-1"
                                      style="background:rgba(0,0,0,.06); color:<%= esMeet ? "#4285f4" : "#198754"%>;">
                                    <i class="bi <%= esMeet ? "bi-camera-video-fill" : "bi-camera-reels-fill"%> me-1"></i><%= t.get("plataforma") != null ? t.get("plataforma") : "-"%>
                                </span>
                            </div>
                            <% }
                            } else { %>
                            <p class="text-muted text-center py-4 mb-0">
                                <i class="bi bi-camera-video-off fs-2 d-block mb-2"></i>No hay teleconsultas activas en este momento.
                            </p>
                            <% } %>
                        </div>
                    </div>
                </div>

                <div class="row mt-4">
                    <div class="col-lg-6 mb-4">
                        <div class="card p-4 h-100">
                            <h5 class="logo-name mb-3">Top Practicantes por Calificación</h5>
                            <%
                                Map<String, Double> topPracticantes = (Map<String, Double>) request.getAttribute("topPracticantes");
                            %>
                            <% if (topPracticantes != null && !topPracticantes.isEmpty()) {
                                    for (Map.Entry<String, Double> e : topPracticantes.entrySet()) {
                                        int pct = (int) Math.round((e.getValue() / 20.0) * 100);
                            %>
                            <div class="mb-3">
                                <div class="d-flex justify-content-between small mb-1">
                                    <span class="fw-semibold"><%= Html.escape(e.getKey())%></span>
                                    <span class="text-muted"><%= e.getValue()%> / 20</span>
                                </div>
                                <div class="progress" style="height:8px; border-radius:50px;">
                                    <div class="progress-bar" style="width:<%= pct%>%; background:#198754;"></div>
                                </div>
                            </div>
                            <% }
                            } else { %>
                            <p class="text-muted text-center py-4 mb-0">
                                <i class="bi bi-mortarboard fs-2 d-block mb-2"></i>Aún no hay evaluaciones registradas.
                            </p>
                            <% } %>
                        </div>
                    </div>
                </div>

                <%-- ACTIVIDAD RECIENTE --%>
                <div class="card p-4">
                    <h5 class="logo-name mb-3">Actividad Reciente</h5>
                    <%
                        List<Map<String, Object>> reciente = (List<Map<String, Object>>) request.getAttribute("actividadReciente");
                    %>
                    <% if (reciente != null && !reciente.isEmpty()) {
                            for (Map<String, Object> r : reciente) {
                                String est = (String) r.get("estado");
                                String bc = "badge-pendiente";
                                if ("Atendida".equalsIgnoreCase(est) || "Finalizada".equalsIgnoreCase(est))
                                    bc = "badge-atendida";
                                else if ("Cancelada".equalsIgnoreCase(est))
                                    bc = "badge-cancelada";
                    %>
                    <div class="d-flex justify-content-between align-items-center py-2 border-bottom">
                        <div class="small">
                            <i class="bi bi-calendar-event me-1 text-muted"></i>
                            <%= Html.escape(r.get("paciente") != null ? (String) r.get("paciente") : "-")%> agendó con <%= Html.escape(r.get("medico") != null ? (String) r.get("medico") : "-")%>
                            <span class="text-muted">— <%= r.get("fecha") != null ? r.get("fecha") : "-"%> <%= r.get("hora") != null ? r.get("hora") : ""%></span>
                        </div>
                        <span class="badge rounded-pill px-3 py-1 <%= bc%>"><%= est != null ? est : "-"%></span>
                    </div>
                    <% }
                    } else { %>
                    <p class="text-muted text-center py-4 mb-0">Todavía no hay citas registradas.</p>
                    <% } %>
                </div>

            </div>
        </div>

        <%
            Map<String, Integer> citasHoyPorEstado = (Map<String, Integer>) request.getAttribute("citasHoyPorEstado");
            Map<String, Integer> telePlat = (Map<String, Integer>) request.getAttribute("teleconsultasPorPlataforma");
            Map<String, Integer> medicosChart = (Map<String, Integer>) request.getAttribute("topMedicos");
            int canceladas = (Integer) request.getAttribute("citasCanceladas");
            int noCanceladas = (Integer) request.getAttribute("citasNoCanceladas");

            Map<String, Integer> citasPorEsp = (Map<String, Integer>) request.getAttribute("citasPorEspecialidad");
            Map<String, Integer> citasPorMes = (Map<String, Integer>) request.getAttribute("citasPorMes");

            StringBuilder lblEstado = new StringBuilder(), datEstado = new StringBuilder();
            if (citasHoyPorEstado != null) {
                for (Map.Entry<String, Integer> e : citasHoyPorEstado.entrySet()) {
                    lblEstado.append("'").append(e.getKey()).append("',");
                    datEstado.append(e.getValue()).append(",");
                }
            }
            StringBuilder lblPlat = new StringBuilder(), datPlat = new StringBuilder();
            if (telePlat != null) {
                for (Map.Entry<String, Integer> e : telePlat.entrySet()) {
                    lblPlat.append("'").append(e.getKey()).append("',");
                    datPlat.append(e.getValue()).append(",");
                }
            }
            StringBuilder lblMed = new StringBuilder(), datMed = new StringBuilder();
            if (medicosChart != null) {
                for (Map.Entry<String, Integer> e : medicosChart.entrySet()) {
                    lblMed.append("'").append(e.getKey()).append("',");
                    datMed.append(e.getValue()).append(",");
                }
            }
            StringBuilder labelsEsp = new StringBuilder("["), dataEsp = new StringBuilder("[");
            if (citasPorEsp != null) {
                for (Map.Entry<String, Integer> e : citasPorEsp.entrySet()) {
                    labelsEsp.append("'").append(e.getKey()).append("',");
                    dataEsp.append(e.getValue()).append(",");
                }
            }
            labelsEsp.append("]");
            dataEsp.append("]");

            StringBuilder labelsMes = new StringBuilder("["), dataMes = new StringBuilder("[");
            if (citasPorMes != null) {
                for (Map.Entry<String, Integer> e : citasPorMes.entrySet()) {
                    labelsMes.append("'").append(e.getKey()).append("',");
                    dataMes.append(e.getValue()).append(",");
                }
            }
            labelsMes.append("]");
            dataMes.append("]");
        %>

        <script>
            const NAVY = '#0d1f3c';
            const GOLD = '#c4880a';

            if (typeof Chart !== 'undefined') {
            <% if (citasHoyPorEstado != null && !citasHoyPorEstado.isEmpty()) {%>
            new Chart(document.getElementById('chartCitasHoy'), {
                type: 'doughnut',
                data: {
                    labels: [<%= lblEstado.toString()%>],
                    datasets: [{
                            data: [<%= datEstado.toString()%>],
                            backgroundColor: ['#ffc107', '#4285f4', '#6f42c1', '#0dcaf0', '#198754', '#dc3545']
                        }]
                },
                options: {plugins: {legend: {position: 'bottom', labels: {boxWidth: 12, font: {size: 10}}}}}
            });
            <% }%>

            new Chart(document.getElementById('chartPlataforma'), {
                type: 'doughnut',
                data: {
                    labels: [<%= lblPlat.toString()%>],
                    datasets: [{
                            data: [<%= datPlat.toString()%>],
                            backgroundColor: ['#4285f4', '#198754']
                        }]
                },
                options: {plugins: {legend: {position: 'bottom', labels: {boxWidth: 12, font: {size: 10}}}}}
            });

            }
            let segundosDesdeActualizacion = 0, agendaActualizando = false, agendaError = false;
            async function actualizarDashboard() {
                if (agendaActualizando || document.hidden) return;
                agendaActualizando = true;
                try {
                    const r = await fetch('<%=request.getContextPath()%>/admin/dashboardDatos');
                    if (!r.ok || r.redirected) throw new Error('No se pudo actualizar la agenda.');
                    const d = await r.json();
                    document.getElementById('akPacientes').textContent = d.totalPacientes;
                    document.getElementById('akMedicos').textContent = d.totalMedicos;
                    document.getElementById('akHoy').textContent = d.citasHoy;



                    const tbody = document.getElementById('agendaHoyBody');
                    if (!tbody) return;
                    tbody.replaceChildren();
                    if (!Array.isArray(d.agendaHoy) || d.agendaHoy.length === 0) {
                        const row = document.createElement('tr');
                        const cell = document.createElement('td');
                        cell.colSpan = 4;
                        cell.className = 'text-center text-muted py-3';
                        cell.textContent = 'No hay citas programadas para hoy.';
                        row.appendChild(cell);
                        tbody.appendChild(row);
                    } else {
                        d.agendaHoy.forEach(c => {
                            const row = document.createElement('tr');
                            [c.hora, c.paciente, c.medico].forEach(value => {
                                const cell = document.createElement('td');
                                cell.textContent = value == null ? '' : String(value);
                                row.appendChild(cell);
                            });
                            const statusCell = document.createElement('td');
                            const badge = document.createElement('span');
                            badge.className = 'badge rounded-pill px-3 py-2 ' +
                                    (c.estado === 'Atendida' || c.estado === 'Finalizada' ? 'badge-atendida' :
                                    c.estado === 'Cancelada' ? 'badge-cancelada' : 'badge-pendiente');
                            badge.textContent = c.estado == null ? '' : String(c.estado);
                            statusCell.appendChild(badge);
                            row.appendChild(statusCell);
                            tbody.appendChild(row);
                        });
                    }
                    segundosDesdeActualizacion = 0; agendaError = false;
                } catch (e) {
                    agendaError = true;
                    document.getElementById('ultimaActualizacion').textContent = 'No se pudo actualizar la agenda; vuelve a intentarlo.';
                } finally { agendaActualizando = false; }
            }
            setInterval(actualizarDashboard, 15000);
            setInterval(() => {
                if (agendaError) return;
                segundosDesdeActualizacion++;
                document.getElementById('ultimaActualizacion').textContent = 'Actualizado hace ' + segundosDesdeActualizacion + 's';
            }, 1000);
        </script>
        <script src="<%=request.getContextPath()%>/js/admin-dashboard-analytics.js?v=2" defer></script>
    </body>
</html>
