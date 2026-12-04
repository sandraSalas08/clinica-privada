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
        <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
        <title>Dashboard — Admin</title>
    </head>
    <body>

        <%@ include file="sidebar.jsp" %>

        <div class="main-content">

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

                <%-- ── KPIs OPERATIVOS (hoy) ── --%>
                <div class="row g-3">
                    <div class="col-6 col-md-4 col-lg"><div class="card stat-card p-3 h-100">
                            <h6 class="text-muted small mb-1">Pacientes</h6>
                            <div class="stat-num" id="kpiPacientes" style="color:#0d1f3c; font-size:1.8rem;"><%= request.getAttribute("totalPacientes")%></div>
                        </div></div>
                    <div class="col-6 col-md-4 col-lg"><div class="card stat-card gold p-3 h-100">
                            <h6 class="text-muted small mb-1">Personal Médico</h6>
                            <div class="stat-num" id="kpiMedicos" style="color:#c4880a; font-size:1.8rem;"><%= request.getAttribute("totalMedicos")%></div>
                        </div></div>
                    <div class="col-6 col-md-4 col-lg"><div class="card stat-card green p-3 h-100">
                            <h6 class="text-muted small mb-1">Citas Hoy</h6>
                            <div class="stat-num text-success" id="kpiCitasHoy" style="font-size:1.8rem;"><%= request.getAttribute("citasHoy")%></div>
                        </div></div>
                    <div class="col-6 col-md-4 col-lg"><div class="card stat-card p-3 h-100" style="border-left-color:#0dcaf0;">
                            <h6 class="text-muted small mb-1">Citas Atendidas</h6>
                            <div class="stat-num" id="kpiCitasAtendidas" style="color:#0dcaf0; font-size:1.8rem;"><%= request.getAttribute("citasAtendidas")%></div>
                        </div></div>
                    <div class="col-6 col-md-4 col-lg"><div class="card stat-card red p-3 h-100">
                            <h6 class="text-muted small mb-1">Pendientes</h6>
                            <div class="stat-num text-danger" style="font-size:1.8rem;"><%= request.getAttribute("citasPendientes")%></div>
                        </div></div>
                    <div class="col-6 col-md-4 col-lg"><div class="card stat-card p-3 h-100" style="border-left-color:#6f42c1;">
                            <h6 class="text-muted small mb-1">Tasa de Cancelación</h6>
                            <div class="stat-num" id="kpiTasaCancelacion" style="color:#6f42c1; font-size:1.8rem;"><%= request.getAttribute("tasaCancelacionPct")%>%</div>
                        </div></div>
                </div>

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
                            <% if (citasDeHoy != null && !citasDeHoy.isEmpty()) { %>
                            <div class="table-responsive">
                                <table class="table table-hover align-middle">
                                    <thead><tr><th>Hora</th><th>Paciente</th><th>Médico</th><th>Estado</th></tr></thead>
                                    <tbody id="agendaHoyBody">
                                        <% for (Cita c : citasDeHoy) {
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
                                    </tbody>
                                </table>
                            </div>
                            <% } else { %>
                            <p class="text-muted text-center py-4 mb-0">
                                <i class="bi bi-calendar-x fs-2 d-block mb-2"></i>No hay citas programadas para hoy.
                            </p>
                            <% } %>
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

                <%-- ══════════ SECCIÓN: HISTÓRICO / GENERAL (antes solo en Estadísticas) ══════════ --%>
                <h5 class="text-muted mt-4 mb-3">Histórico / General</h5>
                <div class="row g-4">
                    <div class="col-md-8">
                        <div class="card p-4 h-100">
                            <h5 class="logo-name mb-4">Citas por Especialidad</h5>
                            <div class="chart-container" style="height:240px;">
                                <canvas id="chartEspecialidad"></canvas>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="card p-4 h-100">
                            <h5 class="logo-name mb-4">Canceladas vs No Canceladas</h5>
                            <div class="chart-container d-flex align-items-center justify-content-center" style="height:240px;">
                                <canvas id="chartCancelacion"></canvas>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="card p-4 mt-4">
                    <h5 class="logo-name mb-4">Evolución Mensual de Citas</h5>
                    <div class="chart-container" style="height:220px;">
                        <canvas id="chartMensual"></canvas>
                    </div>
                </div>

                <div class="row mt-4">
                    <div class="col-lg-6 mb-4">
                        <div class="card p-4 h-100">
                            <h5 class="logo-name mb-3">Médicos con Más Atenciones</h5>
                            <%
                                Map<String, Integer> topMedicos = (Map<String, Integer>) request.getAttribute("topMedicos");
                            %>
                            <% if (topMedicos != null && !topMedicos.isEmpty()) { %>
                            <canvas id="chartMedicos"></canvas>
                                <% } else { %>
                            <p class="text-muted text-center py-4 mb-0">
                                <i class="bi bi-bar-chart fs-2 d-block mb-2"></i>Aún no hay atenciones registradas.
                            </p>
                            <% } %>
                        </div>
                    </div>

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

                <%-- Resumen general: solo lo que no se muestra ya en ningun KPI de arriba --%>
                <div class="card p-4 mb-4">
                    <h5 class="logo-name mb-3">Resumen General</h5>
                    <div class="row g-3 text-center">
                        <div class="col-6">
                            <div class="p-3" style="background:rgba(25,135,84,.07); border-radius:12px;">
                                <div style="font-size:1.8rem; font-weight:700; color:#198754;"><%= request.getAttribute("totalCitas")%></div>
                                <small class="text-muted">Total de citas (histórico)</small>
                            </div>
                        </div>
                        <div class="col-6">
                            <%
                                int totalCitasResumen = (Integer) request.getAttribute("totalCitas");
                                int citasAtendidasResumen = (Integer) request.getAttribute("citasAtendidas");
                            %>
                            <div class="p-3" style="background:rgba(13,31,60,.05); border-radius:12px;">
                                <div style="font-size:1.8rem; font-weight:700; color:#0d1f3c;">
                                    <%= totalCitasResumen > 0 ? Math.round((citasAtendidasResumen * 100.0) / totalCitasResumen) : 0%>%
                                </div>
                                <small class="text-muted">Tasa de atención</small>
                            </div>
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

            // ── Barras especialidad (antes solo en Estadisticas) ──
            new Chart(document.getElementById('chartEspecialidad'), {
                type: 'bar',
                data: {
                    labels: <%= labelsEsp%>,
                    datasets: [{
                            label: 'Citas',
                            data: <%= dataEsp%>,
                            backgroundColor: NAVY,
                            borderRadius: 8,
                            borderSkipped: false
                        }]
                },
                options: {
                    plugins: {legend: {display: false}},
                    scales: {
                        y: {grid: {color: 'rgba(0,0,0,.05)'}, beginAtZero: true, ticks: {stepSize: 1}},
                        x: {grid: {display: false}}
                    },
                    responsive: true, maintainAspectRatio: false
                }
            });

            new Chart(document.getElementById('chartCancelacion'), {
                type: 'doughnut',
                data: {
                    labels: ['Canceladas', 'No canceladas'],
                    datasets: [{
                            data: [<%= canceladas%>, <%= noCanceladas%>],
                            backgroundColor: ['#dc3545', '#0d1f3c'],
                            borderWidth: 0,
                            hoverOffset: 8
                        }]
                },
                options: {
                    plugins: {legend: {position: 'bottom', labels: {boxWidth: 12, font: {size: 10}}}},
                    cutout: '68%',
                    responsive: true, maintainAspectRatio: false
                }
            });

            // ── Línea mensual (antes solo en Estadisticas) ──
            new Chart(document.getElementById('chartMensual'), {
                type: 'line',
                data: {
                    labels: <%= labelsMes%>,
                    datasets: [{
                            label: 'Citas',
                            data: <%= dataMes%>,
                            borderColor: GOLD,
                            backgroundColor: 'rgba(196,136,10,.1)',
                            tension: 0.4, fill: true,
                            pointBackgroundColor: GOLD,
                            pointRadius: 4
                        }]
                },
                options: {
                    plugins: {legend: {display: false}},
                    scales: {
                        y: {grid: {color: 'rgba(0,0,0,.05)'}, beginAtZero: true, ticks: {stepSize: 1}},
                        x: {grid: {display: false}}
                    },
                    responsive: true, maintainAspectRatio: false
                }
            });

            new Chart(document.getElementById('chartMedicos'), {
                type: 'bar',
                data: {
                    labels: [<%= lblMed.toString()%>],
                    datasets: [{
                            label: 'Citas atendidas',
                            data: [<%= datMed.toString()%>],
                            backgroundColor: '#0d1f3c',
                            borderRadius: 6
                        }]
                },
                options: {
                    plugins: {legend: {display: false}},
                    scales: {y: {beginAtZero: true, ticks: {stepSize: 1}}}
                }
            });
            let segundosDesdeActualizacion = 0;
            async function actualizarDashboard() {
                try {
                    const r = await fetch('<%=request.getContextPath()%>/admin/dashboardDatos');
                    const d = await r.json();
                    document.getElementById('kpiPacientes').textContent = d.totalPacientes;
                    document.getElementById('kpiMedicos').textContent = d.totalMedicos;
                    document.getElementById('kpiCitasHoy').textContent = d.citasHoy;
                    document.getElementById('kpiCitasAtendidas').textContent = d.citasAtendidas;
                    document.getElementById('kpiTasaCancelacion').textContent = d.tasaCancelacionPct + '%';

                    const tbody = document.getElementById('agendaHoyBody');
                    if (d.agendaHoy.length === 0) {
                        tbody.innerHTML = '<tr><td colspan="4" class="text-center text-muted py-3">No hay citas programadas para hoy.</td></tr>';
                    } else {
                        tbody.innerHTML = d.agendaHoy.map(c => {
                            let bc = 'badge-pendiente';
                            if (c.estado === 'Atendida' || c.estado === 'Finalizada')
                                bc = 'badge-atendida';
                            else if (c.estado === 'Cancelada')
                                bc = 'badge-cancelada';
                            return '<tr><td>' + c.hora + '</td><td>' + c.paciente + '</td><td>' + c.medico + '</td>' +
                                    '<td><span class="badge rounded-pill px-3 py-2 ' + bc + '">' + c.estado + '</span></td></tr>';
                        }).join('');
                    }
                    segundosDesdeActualizacion = 0;
                } catch (e) {
                    console.error(e);
                }
            }
            setInterval(actualizarDashboard, 15000);
            setInterval(() => {
                segundosDesdeActualizacion++;
                document.getElementById('ultimaActualizacion').textContent = 'Actualizado hace ' + segundosDesdeActualizacion + 's';
            }, 1000);
        </script>
    </body>
</html>
