<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>

<%@ include file="/admin/security.jsp" %>

<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <link rel="stylesheet" href="https://cdn.datatables.net/2.3.8/css/dataTables.dataTables.min.css">
        <title>Control de Horas — Admin</title>
    </head>
    <body>

        <%@ include file="sidebar.jsp" %>

        <div class="main-content">

            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Control de Horas</h1>
                    <p class="mb-0 opacity-75">Resumen de horas de practicantes</p>
                </div>
            </section>

            <%
                @SuppressWarnings("unchecked")
                List<Map<String, Object>> resumenHoras = (List<Map<String, Object>>) request.getAttribute("resumenHoras");
                int totalPracticantes = resumenHoras != null ? resumenHoras.size() : 0;
                double totalHoras = 0;
                if (resumenHoras != null) {
                    for (Map<String, Object> r : resumenHoras) {
                        totalHoras += r.get("totalHoras") != null ? Double.parseDouble(r.get("totalHoras").toString()) : 0;
                    }
                }
            %>

            <div class="container pb-5">

                <%-- STATS CARDS --%>
                <div class="row g-4 mb-4">
                    <div class="col-md-6">
                        <div class="card p-4 text-center">
                            <div style="width:48px;height:48px;border-radius:50%;background:rgba(196,136,10,.12);display:flex;align-items:center;justify-content:center;margin:0 auto 12px;">
                                <i class="bi bi-people" style="font-size:1.3rem; color:#c4880a;"></i>
                            </div>
                            <h3 class="logo-name mb-1"><%= totalPracticantes %></h3>
                            <small class="text-muted">Total Practicantes</small>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="card p-4 text-center">
                            <div style="width:48px;height:48px;border-radius:50%;background:rgba(25,135,84,.12);display:flex;align-items:center;justify-content:center;margin:0 auto 12px;">
                                <i class="bi bi-clock-history" style="font-size:1.3rem; color:#198754;"></i>
                            </div>
                            <h3 class="logo-name mb-1"><%= String.format("%.1f", totalHoras) %></h3>
                            <small class="text-muted">Total Horas Registradas</small>
                        </div>
                    </div>
                </div>

                <%-- TABLA --%>
                <div class="card p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="logo-name mb-0">Resumen por Practicante</h5>
                        <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;">
                            <%= totalPracticantes %> resultados
                        </span>
                    </div>
                    <div class="table-responsive">
                        <table id="tablaHoras" class="table table-hover align-middle">
                            <thead>
                                <tr>
                                    <th>Practicante</th>
                                    <th>Total Horas</th>
                                    <th>N&#176; Registros</th>
                                    <th>Periodo</th>
                                    <th class="text-end">Supervisión</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    if (resumenHoras != null && !resumenHoras.isEmpty()) {
                                        for (Map<String, Object> r : resumenHoras) {
                                            double horas = r.get("totalHoras") != null ? Double.parseDouble(r.get("totalHoras").toString()) : 0;
                                            int registros = r.get("totalRegistros") != null ? Integer.parseInt(r.get("totalRegistros").toString()) : 0;
                                            String desde = r.get("primeraFecha") != null ? r.get("primeraFecha").toString() : "-";
                                            String hasta = r.get("ultimaFecha") != null ? r.get("ultimaFecha").toString() : "-";
                                %>
                                <tr>
                                    <td>
                                        <div class="fw-semibold"><%= r.get("nombrePracticante") != null ? r.get("nombrePracticante") : "-" %></div>
                                    </td>
                                    <td>
                                        <span class="fw-semibold"><%= String.format("%.1f", horas) %> hrs</span>
                                    </td>
                                    <td>
                                        <span class="badge rounded-pill px-3 py-2" style="background:rgba(196,136,10,.12); color:#c4880a;">
                                            <%= registros %>
                                        </span>
                                    </td>
                                    <td>
                                        <small><%= desde %> a <%= hasta %></small>
                                    </td>
                                    <td class="text-end">
                                        <a href="<%=request.getContextPath()%>/admin/asignaciones"
                                           class="btn btn-sm btn-outline-secondary rounded-pill px-2" title="Ver asignación">
                                            <i class="bi bi-link-45deg me-1"></i>Ver asignación
                                        </a>
                                    </td>
                                </tr>
                                <%
                                    }
                                } else {
                                %>
                                <tr>
                                    <td colspan="5" class="text-center py-5 text-muted">
                                        <i class="bi bi-clock fs-2 d-block mb-2"></i>
                                        No hay registros de horas.
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>

            </div>

            <footer class="py-4 text-center border-top mt-3">
                <small class="text-muted">&copy; 2026 Cl&#237;nica UPN — Panel Administrativo</small>
            </footer>
        </div>

        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
        <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                new DataTable('#tablaHoras', {
                    language: {url: 'https://cdn.datatables.net/plug-ins/2.0.8/i18n/es-ES.json'}
                });
            });
        </script>
    </body>
</html>
