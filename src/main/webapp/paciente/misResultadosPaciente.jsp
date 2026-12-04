<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List, java.util.Map"%>
<%@ include file="/paciente/security.jsp" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <%@ include file="/bootstrap.jsp" %>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="https://cdn.datatables.net/2.3.8/css/dataTables.dataTables.min.css">
    <title>Mis Resultados — Clínica UPN</title>
</head>
<body>
    <%@ include file="barraPaciente.jsp" %>
    <div class="main-content">

        <section class="hero-admin text-center mb-4">
            <div class="container">
                <h1 class="mb-1">Mis Resultados Clínicos</h1>
                <p class="mb-0 opacity-75">Reportes y notas de tus atenciones médicas</p>
            </div>
        </section>

        <div class="container pb-5">
            <%
                List<Map<String,Object>> lista = (List<Map<String,Object>>) request.getAttribute("listaResultados");
                int total = lista != null ? lista.size() : 0;
            %>

            <div class="card p-4">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h5 class="logo-name mb-0">
                        <i class="bi bi-file-medical me-2" style="color:var(--gold);"></i>Reportes Clínicos
                    </h5>
                    <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;">
                        <%= total %> registros
                    </span>
                </div>

                <div class="table-responsive">
                    <table id="tablaResultados" class="table table-hover align-middle">
                        <thead>
                            <tr>
                                <th>Médico</th>
                                <th>Descripción / Reporte</th>
                                <th>Fecha</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (lista != null && !lista.isEmpty()) {
                                for (Map<String,Object> r : lista) { %>
                            <tr>
                                <td>
                                    <div class="d-flex align-items-center gap-2">
                                        <div style="width:36px;height:36px;border-radius:50%;background:rgba(13,31,60,.1);
                                                    display:flex;align-items:center;justify-content:center;">
                                            <i class="bi bi-person-badge" style="color:var(--navy);"></i>
                                        </div>
                                        <span class="fw-semibold small"><%= r.get("nombreMedico") != null ? r.get("nombreMedico") : "-" %></span>
                                    </div>
                                </td>
                                <td style="max-width:400px;">
                                    <p class="mb-0 small"><%= r.get("descripcion") != null ? r.get("descripcion") : "-" %></p>
                                </td>
                                <td>
                                    <span class="badge rounded-pill px-3 py-2" style="background:rgba(13,31,60,.08);color:var(--navy);">
                                        <i class="bi bi-calendar3 me-1"></i><%= r.get("fecha") != null ? r.get("fecha") : "-" %>
                                    </span>
                                </td>
                            </tr>
                            <% } } else { %>
                            <tr>
                                <td colspan="3" class="text-center py-5 text-muted">
                                    <i class="bi bi-file-earmark-medical fs-2 d-block mb-2"></i>
                                    No tienes reportes clínicos registrados aún.
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="p-3 rounded-3 mt-4" style="background:rgba(196,136,10,.08); border:1px solid rgba(196,136,10,.2);">
                <div class="d-flex gap-3 align-items-start">
                    <i class="bi bi-info-circle-fill" style="color:var(--gold); font-size:1.2rem; flex-shrink:0;"></i>
                    <p class="mb-0 small text-muted">
                        Estos reportes son generados por tu médico tratante luego de cada atención.
                        Para más detalles, consulta con tu médico en tu próxima cita.
                    </p>
                </div>
            </div>
        </div>

        <footer class="py-4 text-center border-top mt-3">
            <small class="text-muted">© 2026 Clínica UPN</small>
        </footer>
    </div>

    <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
    <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', function () {
            new DataTable('#tablaResultados', {
                language: {url: 'https://cdn.datatables.net/plug-ins/2.0.8/i18n/es-ES.json'},
                order: [[2, 'desc']]
            });
        });
    </script>
</body>
</html>
