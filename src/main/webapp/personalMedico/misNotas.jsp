<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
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
        <title>Mis Notas — Cl&#237;nica UPN</title>
    </head>
    <body>

        <%@ include file="barraMedico.jsp" %>

        <div class="main-content">
            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Mis Notas</h1>
                    <p class="mb-0 opacity-75">Evaluaciones registradas por tu médico supervisor</p>
                </div>
            </section>

            <div class="container pb-5">
                <%
                    @SuppressWarnings("unchecked")
                    List<Map<String, Object>> misNotas = (List<Map<String, Object>>) request.getAttribute("misNotas");

                    double promedio = 0;
                    if (misNotas != null && !misNotas.isEmpty()) {
                        int suma = 0;
                        for (Map<String, Object> n : misNotas) suma += (int) n.get("calificacion");
                        promedio = suma / (double) misNotas.size();
                    }
                %>

                <div class="row g-4 mb-2">
                    <div class="col-md-4">
                        <div class="card p-4 text-center h-100">
                            <div class="text-muted small mb-1">Promedio General</div>
                            <div class="fs-2 fw-bold" style="color:var(--gold, #c4880a);">
                                <%= misNotas != null && !misNotas.isEmpty() ? String.format("%.1f", promedio) : "—" %>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="card p-4 text-center h-100">
                            <div class="text-muted small mb-1">Evaluaciones Recibidas</div>
                            <div class="fs-2 fw-bold" style="color:var(--navy, #0d1f3c);">
                                <%= misNotas != null ? misNotas.size() : 0 %>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="card p-4">
                    <h5 class="logo-name mb-4"><i class="bi bi-journal-check me-2"></i>Historial de Evaluaciones</h5>
                    <% if (misNotas != null && !misNotas.isEmpty()) { %>
                    <div class="table-responsive">
                        <table id="tablaMisNotas" class="table table-hover align-middle">
                            <thead>
                                <tr>
                                    <th>Fecha</th>
                                    <th>Supervisor</th>
                                    <th>Calificación</th>
                                    <th>Observaciones</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Map<String, Object> n : misNotas) {
                                        int cal = (int) n.get("calificacion");
                                        String color = cal >= 16 ? "#198754" : cal >= 11 ? "#c4880a" : "#dc3545";
                                %>
                                <tr>
                                    <td><small class="text-muted"><%= n.get("fecha") %></small></td>
                                    <td class="fw-semibold"><%= Html.escape(n.get("nombreSupervisor") != null ? n.get("nombreSupervisor").toString() : "") %></td>
                                    <td>
                                        <div class="calif-chip" style="background:rgba(0,0,0,.06); color:<%= color %>; display:inline-block; padding:2px 12px; border-radius:999px; font-weight:600;">
                                            <%= cal %>
                                        </div>
                                    </td>
                                    <td><small><%= Html.escape(n.get("observaciones") != null ? n.get("observaciones").toString() : "") %></small></td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                    <% } else { %>
                    <div class="text-center py-5 text-muted">
                        <i class="bi bi-journal-x fs-2 d-block mb-2"></i>
                        Todav&#237;a no tienes evaluaciones registradas.
                    </div>
                    <% } %>
                </div>

            </div>

            <footer class="py-4 text-center mt-5 rounded-4" style="background:#080e1c; color:rgba(255,255,255,.5);">
                <small>&copy; 2026 Cl&#237;nica Privada del Norte — Portal M&#233;dico</small>
            </footer>
        </div>

        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
        <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                if (document.getElementById('tablaMisNotas')) {
                    new DataTable('#tablaMisNotas', {
                        language: window.CLINICA_DT_ES,
                        order: [[0, 'desc']]
                    });
                }
            });
        </script>
    </body>
</html>
