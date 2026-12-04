<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="pe.edu.clases.PersonalMedico"%>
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
        <title>Asignaciones — Admin</title>
    </head>
    <body>

        <%@ include file="sidebar.jsp" %>

        <div class="main-content">

            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Asignaciones</h1>
                    <p class="mb-0 opacity-75">Asignaci&#243;n de practicantes a m&#233;dicos supervisores</p>
                </div>
            </section>

            <%
                String msg = request.getParameter("msg");
                List<PersonalMedico> practicantes = (List<PersonalMedico>) request.getAttribute("practicantes");
                List<PersonalMedico> doctores = (List<PersonalMedico>) request.getAttribute("doctores");
                @SuppressWarnings("unchecked")
                List<Map<String, Object>> asignaciones = (List<Map<String, Object>>) request.getAttribute("asignaciones");
            %>

            <div class="container pb-5">

                <%-- MENSAJES --%>
                <% if ("ok".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show"><i class="bi bi-check-circle me-2"></i>Asignaci&#243;n registrada correctamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } else if ("eliminado".equals(msg)) { %>
                <div class="alert alert-warning alert-dismissible fade show"><i class="bi bi-exclamation-circle me-2"></i>Practicante desasignado.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } else if ("error".equals(msg)) { %>
                <div class="alert alert-danger alert-dismissible fade show"><i class="bi bi-exclamation-triangle me-2"></i>Ocurri&#243; un error. Intenta nuevamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } %>

                <div class="row g-4">

                    <%-- FORMULARIO --%>
                    <div class="col-md-4">
                        <div class="card p-4 h-100">
                            <h5 class="logo-name mb-4">Nueva Asignaci&#243;n</h5>
                            <form action="<%=request.getContextPath()%>/admin/asignaciones" method="post" onsubmit="return confirmarReemplazo(this);">
                                <input type="hidden" name="action" value="asignar">

                                <%
                                    java.util.Map<Integer, String> supervisorPorPracticante =
                                            (java.util.Map<Integer, String>) request.getAttribute("supervisorPorPracticante");
                                %>
                                <div class="mb-3">
                                    <label class="form-label fw-semibold small">Practicante</label>
                                    <select name="idPracticante" id="selectPracticante" class="form-select rounded-3" required
                                            onchange="mostrarSupervisorActual(this)">
                                        <option value="">-- Seleccionar --</option>
                                        <% if (practicantes != null) {
                                                for (PersonalMedico p : practicantes) {
                                                    String sup = supervisorPorPracticante != null
                                                            ? supervisorPorPracticante.get(p.getIdPersonalMedico()) : null;
                                        %>
                                        <option value="<%= p.getIdPersonalMedico() %>" data-supervisor="<%= sup != null ? sup : ""%>">
                                            <%= p.getNombre() != null ? p.getNombre() : "-" %> (<%= p.getEspecialidad() != null ? p.getEspecialidad() : "General" %>)
                                        </option>
                                        <%      }
                                            } %>
                                    </select>
                                    <div class="form-text" id="infoSupervisorActual"></div>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label fw-semibold small">Doctor Supervisor</label>
                                    <select name="idDoctor" class="form-select rounded-3" required>
                                        <option value="">-- Seleccionar --</option>
                                        <% if (doctores != null) {
                                                for (PersonalMedico d : doctores) { %>
                                        <option value="<%= d.getIdPersonalMedico() %>">
                                            <%= d.getNombre() != null ? d.getNombre() : "-" %> (<%= d.getEspecialidad() != null ? d.getEspecialidad() : "General" %>)
                                        </option>
                                        <%      }
                                            } %>
                                    </select>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label fw-semibold small">Fecha de Inicio</label>
                                    <input type="date" name="fechaInicio" id="inputFechaInicio" class="form-control rounded-3" required>
                                </div>

                                <button type="submit" class="btn btn-gold w-100">
                                    <i class="bi bi-link-45deg me-1"></i>Registrar Asignaci&#243;n
                                </button>
                                <button type="button" class="btn btn-outline-secondary w-100 mt-2" onclick="llenarDatosPrueba()" title="Solo para pruebas">
                                    <i class="bi bi-magic me-1"></i>Datos de prueba
                                </button>
                            </form>
                        </div>
                    </div>

                    <%-- TABLA --%>
                    <div class="col-md-8">
                        <div class="card p-4">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <h5 class="logo-name mb-0">Asignaciones Vigentes</h5>
                                <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;">
                                    <%= asignaciones != null ? asignaciones.size() : 0 %> registros
                                </span>
                            </div>
                            <div class="table-responsive">
                                <table id="tablaAsignaciones" class="table table-hover align-middle">
                                    <thead>
                                        <tr>
                                            <th>Practicante</th>
                                            <th>Doctor Supervisor</th>
                                            <th>Fecha Inicio</th>
                                            <th class="text-end">Acciones</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <%
                                            if (asignaciones != null && !asignaciones.isEmpty()) {
                                                for (Map<String, Object> a : asignaciones) {
                                        %>
                                        <tr>
                                            <td>
                                                <div class="fw-semibold"><%= a.get("nombrePracticante") != null ? a.get("nombrePracticante") : "-" %></div>
                                            </td>
                                            <td>
                                                <div class="fw-semibold"><%= a.get("nombreDoctor") != null ? a.get("nombreDoctor") : "-" %></div>
                                            </td>
                                            <td><small><%= a.get("fechaInicio") != null ? a.get("fechaInicio") : "-" %></small></td>
                                            <td class="text-end">
                                                <form action="<%=request.getContextPath()%>/admin/asignaciones" method="post" class="d-inline"
                                                      onsubmit="return confirmarAccion(this, '¿Desasignar a este practicante?');">
                                                    <input type="hidden" name="action" value="eliminar">
                                                    <input type="hidden" name="idAsignacion" value="<%= a.get("idAsignacion") %>">
                                                    <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-2" title="Desasignar">
                                                        <i class="bi bi-person-x me-1"></i>Desasignar
                                                    </button>
                                                </form>
                                            </td>
                                        </tr>
                                        <%
                                            }
                                        } else {
                                        %>
                                        <tr>
                                            <td colspan="4" class="text-center py-5 text-muted">
                                                <i class="bi bi-link-45deg fs-2 d-block mb-2"></i>
                                                No hay asignaciones registradas.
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

            <footer class="py-4 text-center border-top mt-3">
                <small class="text-muted">&copy; 2026 Cl&#237;nica UPN — Panel Administrativo</small>
            </footer>
        </div>

        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
        <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                new DataTable('#tablaAsignaciones', {
                    language: {url: 'https://cdn.datatables.net/plug-ins/2.0.8/i18n/es-ES.json'},
                    // Sin esto, DataTables ordena por la 1ra columna (ascendente)
                    // y pisa el orden del SP (activas primero, mas reciente arriba).
                    order: []
                });
            });
            function mostrarSupervisorActual(sel) {
                const opt = sel.options[sel.selectedIndex];
                const info = document.getElementById('infoSupervisorActual');
                const sup = opt.dataset.supervisor;
                info.textContent = sup ? ('Ya asignado a: ' + sup + ' — si confirmas, se reemplaza.') : '';
            }
            function llenarDatosPrueba() {
                const selP = document.getElementById('selectPracticante');
                const selD = document.querySelector('[name="idDoctor"]');
                const opcionesP = Array.from(selP.options).filter(o => o.value);
                const opcionesD = Array.from(selD.options).filter(o => o.value);
                if (opcionesP.length) {
                    selP.value = opcionesP[Math.floor(Math.random() * opcionesP.length)].value;
                    mostrarSupervisorActual(selP);
                }
                if (opcionesD.length) {
                    selD.value = opcionesD[Math.floor(Math.random() * opcionesD.length)].value;
                }
                document.getElementById('inputFechaInicio').value = new Date().toISOString().split('T')[0];
            }
            function confirmarReemplazo(form) {
                const sel = document.getElementById('selectPracticante');
                const opt = sel.options[sel.selectedIndex];
                if (opt && opt.dataset.supervisor) {
                    return confirmarAccion(form, 'Este practicante ya tiene supervisor (' + opt.dataset.supervisor + '). ¿Reemplazarlo por el nuevo?');
                }
                return true;
            }
        </script>
    </body>
</html>
