<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="pe.edu.clases.Cita"%>
<%@ include file="/enfermero/security.jsp" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <%@ include file="/bootstrap.jsp" %>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="https://cdn.datatables.net/2.3.8/css/dataTables.dataTables.min.css">
    <title>Agenda / Triaje — Clínica UPN</title>
</head>
<body>
    <%@ include file="barraEnfermero.jsp" %>
    <div class="main-content">

        <section class="hero-admin text-center mb-4">
            <div class="container">
                <h1 class="mb-1">Agenda del Día</h1>
                <p class="mb-0 opacity-75">Citas presenciales y a domicilio — registra el triaje antes de que pasen con el médico</p>
            </div>
        </section>

        <div class="container pb-5" style="padding-top:90px;">

            <% String msg = request.getParameter("msg"); %>
            <% if ("ok".equals(msg)) { %>
            <div class="alert alert-success alert-dismissible fade show"><i class="bi bi-check-circle me-2"></i>Registro guardado correctamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
            <% } %>

            <div class="card p-4">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h5 class="logo-name mb-0">Pacientes de hoy</h5>
                    <%
                        List<Cita> agenda = (List<Cita>) request.getAttribute("agenda");
                        int total = agenda != null ? agenda.size() : 0;
                    %>
                    <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;"><%= total %> citas</span>
                </div>

                <% if (agenda != null && !agenda.isEmpty()) { %>
                <div class="table-responsive">
                    <table id="tablaAgenda" class="table table-hover align-middle">
                        <thead>
                            <tr>
                                <th>Hora</th>
                                <th>Paciente</th>
                                <th>DNI</th>
                                <th>Tipo</th>
                                <th>Estado Cita</th>
                                <th>Triaje</th>
                                <th class="text-end">Acción</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Cita c : agenda) { %>
                            <tr>
                                <td><%= c.getHora() %></td>
                                <td><div class="fw-semibold"><%= c.getNombrePaciente() %></div></td>
                                <td><%= c.getDniPaciente() %></td>
                                <td>
                                    <span class="badge rounded-pill px-3 py-2" style="background:rgba(13,31,60,.08); color:#0d1f3c;">
                                        <i class="bi <%= "Domicilio".equals(c.getTipoCita()) ? "bi-house-door" : "bi-hospital" %> me-1"></i><%= c.getTipoCita() %>
                                    </span>
                                </td>
                                <td><span class="text-muted small"><%= c.getEstado() %></span></td>
                                <td>
                                    <% if (c.isTieneTriaje()) { %>
                                    <span class="badge rounded-pill px-3 py-2 bg-success"><i class="bi bi-check-circle me-1"></i>Registrado</span>
                                    <% } else { %>
                                    <span class="badge rounded-pill px-3 py-2 bg-warning text-dark"><i class="bi bi-hourglass-split me-1"></i>Pendiente</span>
                                    <% } %>
                                </td>
                                <td class="text-end">
                                    <a href="<%=request.getContextPath()%>/enfermero/atender?idCita=<%= c.getIdCita() %>"
                                       class="btn btn-sm <%= c.isTieneTriaje() ? "btn-outline-navy" : "btn-gold" %>">
                                        <i class="bi bi-heart-pulse me-1"></i><%= c.isTieneTriaje() ? "Ver / Editar" : "Atender" %>
                                    </a>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
                <% } else { %>
                <div class="text-center py-5 text-muted">
                    <i class="bi bi-calendar-check fs-2 d-block mb-2"></i>
                    No hay citas presenciales/domicilio programadas para hoy.
                </div>
                <% } %>
            </div>

            <footer class="py-4 text-center mt-5 rounded-4" style="background:#080e1c; color:rgba(255,255,255,.5);">
                <small>© 2026 Clínica Privada del Norte — Portal Enfermería</small>
            </footer>
        </div>
    </div>
    <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
    <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', function () {
            if (document.getElementById('tablaAgenda')) {
                new DataTable('#tablaAgenda', {
                    language: {url: 'https://cdn.datatables.net/plug-ins/2.0.8/i18n/es-ES.json'},
                    order: []
                });
            }
        });
    </script>
</body>
</html>
