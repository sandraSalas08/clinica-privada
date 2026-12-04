<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="pe.edu.clases.Cita"%>
<%@page import="java.util.List"%>
<%@page import="pe.edu.util.Html"%>
<%@ include file="/personalMedico/security.jsp" %>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <link rel="stylesheet" href="https://cdn.datatables.net/2.3.8/css/dataTables.dataTables.min.css">
        <title>Mis Reportes — Clínica UPN</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/reportesMedico.css">
    </head>
    <body>
        <%@ include file="barraMedico.jsp" %>
        <div class="main-content">
            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Reportes de Historia Clínica</h1>
                    <p class="mb-0 opacity-75">Resumen de todas las atenciones registradas por ti</p>
                </div>
            </section>

            <div class="container pb-5">

                <div class="d-flex flex-wrap justify-content-end gap-2 mb-3">
                    <a href="<%=request.getContextPath()%>/ReporteExcelServlet" target="_blank" class="btn btn-outline-navy px-4">
                        <i class="bi bi-file-earmark-spreadsheet me-1"></i>Exportar Excel
                    </a>
                    <a href="<%=request.getContextPath()%>/ReporteCsvServlet" target="_blank" class="btn btn-outline-navy px-4">
                        <i class="bi bi-filetype-csv me-1"></i>Exportar CSV
                    </a>
                    <a href="<%=request.getContextPath()%>/ReporteHistoriaServlet" target="_blank" class="btn btn-gold px-4">
                        <i class="bi bi-file-earmark-pdf me-1"></i>Descargar PDF
                    </a>
                </div>

                <%
                    List<Cita> lista = (List<Cita>) request.getAttribute("listaReporte");
                    int total = lista != null ? lista.size() : 0;
                    int conDiag = 0;
                    if (lista != null) {
                        for (Cita c : lista) {
                            if (c.getDiagnostico() != null && !c.getDiagnostico().isEmpty()) {
                                conDiag++;
                            }
                        }
                    }
                %>

                <%-- STATS --%>
                <div class="row g-3 mb-4">
                    <div class="col-md-4">
                        <div class="card stat-chip" style="border-left:4px solid #0d1f3c;">
                            <div style="font-size:2rem;font-weight:700;font-family:'DM Serif Display',serif;color:#0d1f3c;"><%= total%></div>
                            <small class="text-muted">Atenciones registradas</small>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="card stat-chip" style="border-left:4px solid #c4880a;">
                            <div style="font-size:2rem;font-weight:700;font-family:'DM Serif Display',serif;color:#c4880a;"><%= conDiag%></div>
                            <small class="text-muted">Con diagnóstico completo</small>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="card stat-chip" style="border-left:4px solid #198754;">
                            <div style="font-size:2rem;font-weight:700;font-family:'DM Serif Display',serif;color:#198754;"><%= total - conDiag%></div>
                            <small class="text-muted">Pendientes de completar</small>
                        </div>
                    </div>
                </div>

                <%-- TABLA --%>
                <div class="card p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="logo-name mb-0">Historial Detallado</h5>
                        <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;"><%= total%> registros</span>
                    </div>

                    <% if (lista != null && !lista.isEmpty()) { %>
                    <div class="table-responsive">
                        <table id="tablaReportes" class="table table-hover align-middle">
                            <thead>
                                <tr>
                                    <th>Paciente</th>
                                    <th>Fecha</th>
                                    <th>Hora</th>
                                    <th>Diagnóstico</th>
                                    <th>Tratamiento</th>
                                    <th>Observaciones</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Cita c : lista) {%>
                                <tr>
                                    <td>
                                        <div class="fw-semibold" style="color:#0d1f3c;">
                                            <%= c.getNombrePaciente() != null ? Html.escape(c.getNombrePaciente()) : "—"%>
                                        </div>
                                    </td>
                                    <td><small><%= c.getFecha() != null ? c.getFecha() : "—"%></small></td>
                                    <td><small><%= c.getHora() != null ? c.getHora() : "—"%></small></td>
                                    <td>
                                        <% if (c.getDiagnostico() != null && !c.getDiagnostico().isEmpty()) {%>
                                        <span class="diag-cell d-block" title="<%= Html.escape(c.getDiagnostico())%>"><%= Html.escape(c.getDiagnostico())%></span>
                                        <% } else { %>
                                        <span class="text-muted small">Sin diagnóstico</span>
                                        <% } %>
                                    </td>
                                    <td>
                                        <small>
                                            <% if (c.getTratamiento() != null && !c.getTratamiento().isEmpty()) {%>
                                            <%= Html.escape(c.getTratamiento())%>
                                            <% } else { %>
                                            <span class="text-muted">—</span>
                                            <% } %>
                                        </small>
                                    </td>
                                    <td>
                                        <small class="text-muted">
                                            <% if (c.getObservaciones() != null && !c.getObservaciones().isEmpty()) {%>
                                            <%= Html.escape(c.getObservaciones())%>
                                            <% } else { %>
                                            —
                                            <% } %>
                                        </small>
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                    <% } else { %>
                    <div class="text-center py-5 text-muted">
                        <i class="bi bi-file-earmark-x fs-2 d-block mb-2"></i>
                        No hay atenciones registradas aún.
                    </div>
                    <% }%>
                </div>

                <footer class="py-4 text-center mt-5 rounded-4" style="background:#080e1c; color:rgba(255,255,255,.5);">
                    <small>© 2026 Clínica Privada del Norte — Portal Médico</small>
                </footer>
            </div>
        </div>
        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
        <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                if (document.getElementById('tablaReportes')) {
                    new DataTable('#tablaReportes', {
                        language: window.CLINICA_DT_ES,
                        order: [[1, 'desc'], [2, 'desc']]
                    });
                }
            });
        </script>
    </body>
</html>
