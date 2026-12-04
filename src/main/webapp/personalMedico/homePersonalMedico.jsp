<%@page import="pe.edu.clases.Cita"%>
<%@page import="java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ include file="/personalMedico/security.jsp" %>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.datatables.net/2.3.8/css/dataTables.dataTables.min.css">
        <title>Panel Médico — Clínica UPN</title>
    </head>
    <body>

        <%@ include file="barraMedico.jsp" %>
        <div class="main-content">
            <%
                String tipoMed = (String) session.getAttribute("tipoMedico");
                boolean esDoc = "DOCTOR".equalsIgnoreCase(tipoMed);
            %>

            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Bienvenido/a, <%= (nombreDoc != null) ? nombreDoc : "Especialista"%></h1>
                    <p class="mb-0 opacity-75"><%= esDoc ? "Doctor" : "Practicante"%> — panel de control</p>
                </div>
            </section>

            <div class="container pb-5">
<% if (Boolean.TRUE.equals(request.getAttribute("panelError"))) { %><div class="alert alert-danger" role="alert">No se pudieron cargar los datos del panel. Actualiza la página para volver a intentarlo.</div><% } %>

                <%-- ACCESOS RÁPIDOS --%>
                <div class="row g-3 mb-5">
                    <div class="col-6 col-md-3">
                        <a href="<%=request.getContextPath()%>/personalMedico/agenda" class="text-decoration-none">
                            <div class="card p-3 text-center h-100"
                                 style="transition:.2s; cursor:pointer;"
                                 onmouseover="this.style.transform = 'translateY(-3px)'"
                                 onmouseout="this.style.transform = ''">
                                <i class="bi bi-calendar3" style="font-size:1.8rem; color:var(--navy);"></i>
                                <p class="mb-0 mt-2 small fw-semibold" style="color:var(--navy);">Agenda</p>
                            </div>
                        </a>
                    </div>
                    <div class="col-6 col-md-3">
                        <a href="<%=request.getContextPath()%>/personalMedico/teleconsulta" class="text-decoration-none">
                            <div class="card p-3 text-center h-100"
                                 style="transition:.2s; cursor:pointer;"
                                 onmouseover="this.style.transform = 'translateY(-3px)'"
                                 onmouseout="this.style.transform = ''">
                                <i class="bi bi-camera-video" style="font-size:1.8rem; color:#198754;"></i>
                                <p class="mb-0 mt-2 small fw-semibold" style="color:var(--navy);">Telemedicina</p>
                            </div>
                        </a>
                    </div>
                    <div class="col-6 col-md-3">
                        <a href="<%=request.getContextPath()%>/personalMedico/detalleHistoria" class="text-decoration-none">
                            <div class="card p-3 text-center h-100"
                                 style="transition:.2s; cursor:pointer;"
                                 onmouseover="this.style.transform = 'translateY(-3px)'"
                                 onmouseout="this.style.transform = ''">
                                <i class="bi bi-folder2-open" style="font-size:1.8rem; color:var(--gold);"></i>
                                <p class="mb-0 mt-2 small fw-semibold" style="color:var(--navy);">Historias</p>
                            </div>
                        </a>
                    </div>
                    <%-- Solo doctores ven supervisión --%>
                    <% if (esDoc) {%>
                    <div class="col-6 col-md-3">
                        <a href="<%=request.getContextPath()%>/personalMedico/supervisarPracticante" class="text-decoration-none">
                            <div class="card p-3 text-center h-100"
                                 style="transition:.2s; cursor:pointer;"
                                 onmouseover="this.style.transform = 'translateY(-3px)'"
                                 onmouseout="this.style.transform = ''">
                                <i class="bi bi-graph-up" style="font-size:1.8rem; color:#6f42c1;"></i>
                                <p class="mb-0 mt-2 small fw-semibold" style="color:var(--navy);">Supervisión</p>
                            </div>
                        </a>
                    </div>
                    <% } else {%>
                    <div class="col-6 col-md-3">
                        <a href="<%=request.getContextPath()%>/personalMedico/reportes" class="text-decoration-none">
                            <div class="card p-3 text-center h-100"
                                 style="transition:.2s; cursor:pointer;"
                                 onmouseover="this.style.transform = 'translateY(-3px)'"
                                 onmouseout="this.style.transform = ''">
                                <i class="bi bi-file-earmark-bar-graph" style="font-size:1.8rem; color:#0dcaf0;"></i>
                                <p class="mb-0 mt-2 small fw-semibold" style="color:var(--navy);">Reportes</p>
                            </div>
                        </a>
                    </div>
                    <% }%>
                </div>

                <%-- RESUMEN PRACTICANTE --%>
                <% if (!esDoc) {
                    Double totalHorasAcum = (Double) request.getAttribute("totalHorasAcumuladas");
                    Integer totalRegs = (Integer) request.getAttribute("totalRegistros");
                    String nombreSupervisor = (String) request.getAttribute("nombreDoctorSupervisor");
                %>
                <div class="card p-4 mb-4" style="border-left: 4px solid var(--gold, #c4880a);">
                    <h5 class="logo-name mb-3">
                        <i class="bi bi-clock-history me-2" style="color:var(--gold);"></i>
                        Resumen de Horas
                    </h5>
                    <div class="row g-3">
                        <div class="col-md-4">
                            <div class="text-center p-3 rounded-3" style="background:rgba(13,31,60,.04);">
                                <div class="fs-3 fw-bold" style="color:var(--navy);"><%= totalHorasAcum != null ? String.format("%.1f", totalHorasAcum) : "0.0" %></div>
                                <small class="text-muted">Horas Acumuladas</small>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="text-center p-3 rounded-3" style="background:rgba(13,31,60,.04);">
                                <div class="fs-3 fw-bold" style="color:var(--navy);"><%= totalRegs != null ? totalRegs : 0 %></div>
                                <small class="text-muted">Registros</small>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="text-center p-3 rounded-3" style="background:rgba(13,31,60,.04);">
                                <div class="fw-semibold" style="color:var(--navy);"><i class="bi bi-person-badge me-1"></i><%= nombreSupervisor != null ? nombreSupervisor : "No asignado" %></div>
                                <small class="text-muted">Doctor Supervisor</small>
                            </div>
                        </div>
                    </div>
                </div>
                <% } %>

                <%-- AGENDA DEL DÍA --%>
                <div class="card p-4 mb-4">
                    <div class="d-flex justify-content-between align-items-center mb-4 flex-wrap gap-2">
                        <h5 class="logo-name mb-0">
                            <i class="bi bi-calendar-check me-2" style="color:var(--gold);"></i>
                            Agenda de Consultas para Hoy
                        </h5>
                        <a href="<%=request.getContextPath()%>/personalMedico/agenda"
                           class="btn btn-outline-secondary rounded-pill btn-sm px-3">
                            Ver agenda completa <i class="bi bi-arrow-right ms-1"></i>
                        </a>
                    </div>

                    <% if (listaCitas != null && !listaCitas.isEmpty()) { %>
                    <div class="table-responsive">
                        <table id="tablaConsultasHoy" class="table table-hover align-middle">
                            <thead>
                                <tr>
                                    <th>Hora</th>
                                    <th>Paciente</th>
                                    <th>Estado</th>
                                    <th class="text-end">Acción</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Cita c : listaCitas) {%>
                                <tr>
                                    <td class="fw-bold" style="color:var(--navy);">
                                        <%= c.getHora() != null ? c.getHora() : "-"%>
                                    </td>
                                    <td>
                                        <div class="fw-semibold"><%= c.getNombrePaciente() != null ? c.getNombrePaciente() : "-"%></div>
                                    </td>
                                    <td>
                                        <span class="badge rounded-pill px-3 py-2 badge-pendiente">
                                            Pendiente
                                        </span>
                                    </td>
                                    <td class="text-end">
                                        <a href="<%=request.getContextPath()%>/personalMedico/atenderCita?idCita=<%= c.getIdCita()%>&idPaciente=<%= c.getIdPaciente()%>&nombrePaciente=<%= c.getNombrePaciente() != null ? c.getNombrePaciente() : ""%>&fecha=<%= c.getFecha() != null ? c.getFecha() : ""%>&hora=<%= c.getHora() != null ? c.getHora() : ""%>"
                                           class="btn btn-gold btn-sm rounded-pill px-3">
                                            <i class="bi bi-clipboard2-pulse me-1"></i>Atender
                                        </a>
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                    <% } else {%>
                    <div class="text-center py-5 text-muted">
                        <i class="bi bi-calendar-check fs-2 d-block mb-2" style="color:rgba(13,31,60,.15);"></i>
                        No tienes citas pendientes para hoy.
                        <div class="mt-2">
                            <a href="<%=request.getContextPath()%>/personalMedico/agenda"
                               class="btn btn-outline-secondary rounded-pill btn-sm">
                                Ver agenda completa
                            </a>
                        </div>
                    </div>
                    <% }%>
                </div>

                <footer class="py-4 text-center mt-2 footer-dark rounded-4">
                    <small>© 2026 Clínica Privada del Norte — Portal Médico</small>
                </footer>
            </div>
        </div>
        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
        <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                // Verificamos si la tabla existe en el HTML antes de llamar a DataTables
                if (document.getElementById('tablaConsultasHoy')) {
                    let table = new DataTable('#tablaConsultasHoy', {
                        language: window.CLINICA_DT_ES
                    });
                }
            });
        </script>
    </body>
</html>
