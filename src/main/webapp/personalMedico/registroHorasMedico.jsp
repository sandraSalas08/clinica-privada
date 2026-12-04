<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="pe.edu.clases.PersonalMedico"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>

<%@ include file="/personalMedico/security.jsp" %>

<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <link rel="stylesheet" href="https://cdn.datatables.net/2.3.8/css/dataTables.dataTables.min.css">
        <title>Registro de Horas — Cl&#237;nica UPN</title>
    </head>
    <body>

        <%@ include file="barraMedico.jsp" %>

        <div class="main-content">

            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Registro de Horas</h1>
                    <p class="mb-0 opacity-75">Control de asistencia de practicantes asignados</p>
                </div>
            </section>

            <%
                String msg = request.getParameter("msg");
                @SuppressWarnings("unchecked")
                List<PersonalMedico> practicantesAsignados = (List<PersonalMedico>) request.getAttribute("practicantesAsignados");
                @SuppressWarnings("unchecked")
                List<Map<String, Object>> registroHoras = (List<Map<String, Object>>) request.getAttribute("registroHoras");
            %>

            <div class="container pb-5">

                <%-- MENSAJES --%>
                <% if ("entrada".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show"><i class="bi bi-check-circle me-2"></i>Entrada registrada correctamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } else if ("salida".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show"><i class="bi bi-check-circle me-2"></i>Salida registrada correctamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } else if ("error".equals(msg)) {
                    String detalle = request.getParameter("detalle");
                %>
                <div class="alert alert-danger alert-dismissible fade show">
                    <i class="bi bi-exclamation-triangle me-2"></i><%= detalle != null ? detalle.replace("ERROR: ", "") : "Error al registrar. Intente nuevamente." %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
                <% } %>

                <div class="row g-4">

                    <%-- FORMULARIO --%>
                    <div class="col-md-4">
                        <div class="card p-4 h-100">
                            <h5 class="logo-name mb-4">Registrar Asistencia</h5>
                            <p class="text-muted small mb-3">Marca la entrada aquí; la salida se registra desde la fila del practicante en la tabla.</p>
                            <% if (practicantesAsignados == null || practicantesAsignados.isEmpty()) { %>
                            <div class="text-center py-4 text-muted">
                                <i class="bi bi-person-x fs-2 d-block mb-2"></i>
                                No tienes practicantes asignados.
                            </div>
                            <% } else { %>
                            <form action="<%=request.getContextPath()%>/personalMedico/registroHoras" method="post">
                                <input type="hidden" name="action" value="entrada">

                                <div class="mb-3">
                                    <label class="form-label fw-semibold small">Practicante</label>
                                    <select name="idPracticante" class="form-select rounded-3" required>
                                        <option value="">-- Seleccionar --</option>
                                        <% for (PersonalMedico p : practicantesAsignados) { %>
                                        <option value="<%= p.getIdPersonalMedico() %>">
                                            <%= p.getNombre() != null ? p.getNombre() : "-" %> (<%= p.getEspecialidad() != null ? p.getEspecialidad() : "General" %>)
                                        </option>
                                        <% } %>
                                    </select>
                                </div>

                                <div class="mb-4">
                                    <label class="form-label fw-semibold small">Actividad (opcional)</label>
                                    <input type="text" name="actividad" class="form-control rounded-3"
                                           placeholder="Ej: Consultas, Procedimientos...">
                                </div>

                                <button type="submit" class="btn btn-gold w-100">
                                    <i class="bi bi-box-arrow-in-right me-1"></i>Registrar Entrada
                                </button>
                            </form>
                            <% } %>
                        </div>
                    </div>

                    <%-- TABLA --%>
                    <div class="col-md-8">
                        <div class="card p-4">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <h5 class="logo-name mb-0">Registro de Horas</h5>
                                <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;">
                                    <%= registroHoras != null ? registroHoras.size() : 0 %> registros
                                </span>
                            </div>
                            <div class="table-responsive">
                                <table id="tablaRegistroHoras" class="table table-hover align-middle">
                                    <thead>
                                        <tr>
                                            <th>Practicante</th>
                                            <th>Fecha</th>
                                            <th>Entrada</th>
                                            <th>Salida</th>
                                            <th>Total Horas</th>
                                            <th>Actividad</th>
                                            <th class="text-end">Acción</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <%
                                            if (registroHoras != null && !registroHoras.isEmpty()) {
                                                for (Map<String, Object> r : registroHoras) {
                                                    boolean abierto = r.get("horaSalida") == null;
                                        %>
                                        <tr>
                                            <td><div class="fw-semibold"><%= r.get("nombrePracticante") != null ? r.get("nombrePracticante") : "-" %></div></td>
                                            <td><small><%= r.get("fecha") != null ? r.get("fecha") : "-" %></small></td>
                                            <td>
                                                <span class="badge bg-success rounded-pill px-2"><%= r.get("horaEntrada") != null ? r.get("horaEntrada") : "-" %></span>
                                            </td>
                                            <td>
                                                <% if (abierto) { %>
                                                <span class="badge rounded-pill px-2" style="background:rgba(255,193,7,.2); color:#856404;">En curso</span>
                                                <% } else { %>
                                                <span class="badge bg-secondary rounded-pill px-2"><%= r.get("horaSalida") %></span>
                                                <% } %>
                                            </td>
                                            <td>
                                                <% if (r.get("totalHoras") != null) { %>
                                                <span class="fw-semibold"><%= String.format("%.1f", Double.parseDouble(r.get("totalHoras").toString())) %> hrs</span>
                                                <% } else { %>
                                                <span class="text-muted">-</span>
                                                <% } %>
                                            </td>
                                            <td><small class="text-muted"><%= r.get("actividad") != null ? r.get("actividad") : "-" %></small></td>
                                            <td class="text-end">
                                                <% if (abierto) { %>
                                                <form action="<%=request.getContextPath()%>/personalMedico/registroHoras" method="post" class="d-inline">
                                                    <input type="hidden" name="action" value="salida">
                                                    <input type="hidden" name="idRegistro" value="<%= r.get("idRegistro") %>">
                                                    <button type="submit" class="btn btn-sm btn-outline-primary rounded-pill px-3">
                                                        <i class="bi bi-box-arrow-right me-1"></i>Registrar Salida
                                                    </button>
                                                </form>
                                                <% } else { %>
                                                <span class="text-muted small">—</span>
                                                <% } %>
                                            </td>
                                        </tr>
                                        <%
                                            }
                                        } else {
                                        %>
                                        <tr>
                                            <td colspan="7" class="text-center py-5 text-muted">
                                                <i class="bi bi-clock fs-2 d-block mb-2"></i>
                                                No hay registros de horas a&#250;n.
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

            <footer class="py-4 text-center border-top mt-3 rounded-4" style="background:#080e1c; color:rgba(255,255,255,.5);">
                <small>&copy; 2026 Cl&#237;nica Privada del Norte — Portal M&#233;dico</small>
            </footer>
        </div>

        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
        <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                if (document.getElementById('tablaRegistroHoras')) {
                    new DataTable('#tablaRegistroHoras', {
                        language: {url: 'https://cdn.datatables.net/plug-ins/2.0.8/i18n/es-ES.json'},
                        order: [[1, 'desc']]
                    });
                }
            });
        </script>
    </body>
</html>
