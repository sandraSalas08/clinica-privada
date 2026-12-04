<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="pe.edu.clases.PersonalMedico"%>
<%@page import="java.util.List"%>
<%@page import="pe.edu.util.Html"%>

<%@ include file="/admin/security.jsp" %>

<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <link rel="stylesheet" href="https://cdn.datatables.net/2.3.8/css/dataTables.dataTables.min.css">
        <title>Seguimiento de Practicantes — Admin</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/seguimientoAdmin.css">
    </head>
    <body>

        <%@ include file="sidebar.jsp" %>
        <div class="main-content">

            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Seguimiento de Practicantes</h1>
                    <p class="mb-0 opacity-75">Evaluaciones y desempeño del personal en formación</p>
                </div>
            </section>

            <%        String msg = request.getParameter("msg");
                List<pe.edu.clases.PersonalMedico> practicantes = (List<pe.edu.clases.PersonalMedico>) request.getAttribute("practicantes");
                List<pe.edu.clases.PersonalMedico> doctores = (List<pe.edu.clases.PersonalMedico>) request.getAttribute("doctores");

                @SuppressWarnings(
                        "unchecked")
                java.util.List<java.util.Map<String, Object>> seguimientos
                        = (java.util.List<java.util.Map<String, Object>>) request.getAttribute("seguimientos");
            %>

            <div class="container pb-5">

                <% String formError = (String) request.getAttribute("formError");
                   boolean conservarFormulario = formError != null;
                   String idPracticanteEnviado = request.getParameter("idPracticante");
                   String calificacionEnviada = request.getParameter("calificacion");
                   String observacionesEnviadas = request.getParameter("observaciones");
                   if (formError != null) { %>
                <div class="alert alert-warning" role="alert"><i class="bi bi-exclamation-circle me-2"></i><%= Html.escape(formError) %></div>
                <% } %>

                <% if ("ok".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show"><i class="bi bi-check-circle me-2"></i>Evaluación registrada exitosamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                    <% } else if ("sin_asignacion".equals(msg)) { %>
                <div class="alert alert-warning alert-dismissible fade show"><i class="bi bi-exclamation-triangle me-2"></i>Ese practicante no tiene un supervisor asignado — regístralo primero en Asignaciones.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                    <% } else if ("error".equals(msg)) { %>
                <div class="alert alert-danger alert-dismissible fade show"><i class="bi bi-exclamation-triangle me-2"></i>Error al registrar la evaluación.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                    <% }%>

                <div class="row g-4">

                    <%-- FORMULARIO NUEVA EVALUACIÓN --%>
                    <div class="col-md-4">
                        <div class="card p-4 h-100">
                            <h5 class="logo-name mb-4">Nueva Evaluación</h5>
                            <form action="<%=request.getContextPath()%>/admin/seguimiento" method="post" data-edit-form>
                                <input type="hidden" name="action" value="registrar">

                                <%
                                    java.util.Map<Integer, String> supervisorPorPracticante =
                                            (java.util.Map<Integer, String>) request.getAttribute("supervisorPorPracticante");
                                %>
                                <div class="mb-3">
                                    <label class="form-label fw-semibold small">Practicante</label>
                                    <select name="idPracticante" id="selectPracticante" class="form-select rounded-3" required
                                            onchange="mostrarSupervisor(this)">
                                        <option value="">-- Seleccionar --</option>
                                        <% if (practicantes != null) {
                                                for (PersonalMedico p : practicantes) {
                                                    String sup = supervisorPorPracticante != null
                                                            ? supervisorPorPracticante.get(p.getIdPersonalMedico()) : null;
                                        %>
                                        <option value="<%= p.getIdPersonalMedico()%>" data-supervisor="<%= Html.escape(sup)%>" <%= conservarFormulario && String.valueOf(p.getIdPersonalMedico()).equals(idPracticanteEnviado) ? "selected" : "" %>>
                                            <%= Html.escape(p.getNombre() != null ? p.getNombre() : "-")%> (<%= Html.escape(p.getEspecialidad() != null ? p.getEspecialidad() : "General")%>)
                                        </option>
                                        <% }
                                            } %>
                                    </select>
                                    <div class="form-text" id="infoSupervisor"></div>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label fw-semibold small">Calificación (1–20)</label>
                                    <input type="number" name="calificacion" id="inputCalificacion" class="form-control rounded-3"
                                           min="1" max="20" placeholder="Ej: 16" required value="<%= conservarFormulario ? Html.escape(calificacionEnviada) : "" %>">
                                    <div class="form-text">Escala vigesimal peruana</div>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label fw-semibold small">Observaciones</label>
                                    <textarea name="observaciones" id="inputObservaciones" class="form-control rounded-3" rows="4"
                                              placeholder="Comentarios sobre el desempeño del practicante..." required><%= conservarFormulario ? Html.escape(observacionesEnviadas) : "" %></textarea>
                                </div>

                                <button type="submit" class="btn btn-gold w-100">
                                    <i class="bi bi-check2-circle me-1"></i>Registrar Evaluación
                                </button>
                                <button type="button" class="btn btn-outline-secondary w-100 mt-2" onclick="llenarDatosPrueba()" title="Solo para pruebas">
                                    <i class="bi bi-magic me-1"></i>Datos de prueba
                                </button>
                            </form>
                        </div>
                    </div>

                    <%-- TABLA HISTORIAL --%>
                    <div class="col-md-8">
                        <div class="card p-4">
                            <h5 class="logo-name mb-4">Historial de Evaluaciones</h5>
                            <div class="table-responsive">
                                <table id="tablaSeguimiento" class="table table-hover align-middle">
                                    <thead>
                                        <tr>
                                            <th>Practicante</th>
                                            <th>Supervisor</th>
                                            <th>Calificación</th>
                                            <th>Fecha</th>
                                            <th>Observaciones</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <%
                                            if (seguimientos != null && !seguimientos.isEmpty()) {
                                                for (java.util.Map<String, Object> s : seguimientos) {
                                                    int calif = s.get("calificacion") != null ? (int) s.get("calificacion") : 0;
                                                    String colorCalif = calif >= 16 ? "#198754" : calif >= 11 ? "#c4880a" : "#dc3545";
                                        %>
                                        <tr>
                                            <td>
                                                <div class="fw-semibold"><%= Html.escape(s.get("nombrePracticante") != null ? s.get("nombrePracticante").toString() : "")%></div>
                                                <small class="text-muted badge bg-light text-dark"><%= Html.escape(s.get("especialidadPracticante") != null ? s.get("especialidadPracticante").toString() : "-")%></small>
                                            </td>
                                            <td><%= Html.escape(s.get("nombreSupervisor") != null ? s.get("nombreSupervisor").toString() : "")%></td>
                                            <td>
                                                <div class="calif-badge" style="background:rgba(0,0,0,.06); color:<%= colorCalif%>;">
                                                    <%= calif%>
                                                </div>
                                            </td>
                                            <td><small><%= s.get("fecha")%></small></td>
                                            <td>
                                                <small class="text-muted" style="max-width:200px; display:block; overflow:hidden; text-overflow:ellipsis; white-space:nowrap;"
                                                       title="<%= Html.escape(s.get("observaciones") != null ? s.get("observaciones").toString() : "")%>">
                                                    <%= Html.escape(s.get("observaciones") != null ? s.get("observaciones").toString() : "")%>
                                                </small>
                                            </td>
                                        </tr>
                                        <%
                                            }
                                        } else {
                                        %>
                                        
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        </div>

                        <%-- PRACTICANTES ACTIVOS --%>
                        <div class="card p-4 mt-4">
                            <h5 class="logo-name mb-3">Practicantes Activos</h5>
                            <div class="row g-3">
                                <% if (practicantes != null && !practicantes.isEmpty()) {
                                        for (PersonalMedico p : practicantes) {%>
                                <div class="col-md-6">
                                    <div class="p-3" style="background:#fff; border-radius:12px; border:1px solid rgba(13,31,60,.08);">
                                        <div class="d-flex align-items-center gap-3">
                                            <div style="width:40px;height:40px;border-radius:50%;background:rgba(196,136,10,.12);display:flex;align-items:center;justify-content:center;">
                                                <i class="bi bi-person-badge" style="color:#c4880a;"></i>
                                            </div>
                                            <div>
                                                <div class="fw-semibold small" style="color:#0d1f3c;"><%= Html.escape(p.getNombre() != null ? p.getNombre() : "-")%></div>
                                                <small class="text-muted"><%= Html.escape(p.getEspecialidad() != null ? p.getEspecialidad() : "-")%> · <%= Html.escape(p.getCodigoUniversitario() != null ? p.getCodigoUniversitario() : "-")%></small>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <% }
                                } else { %>
                                <p class="text-muted small">No hay practicantes registrados.</p>
                                <% }%>
                            </div>
                        </div>
                    </div>

                </div>
            </div>

            <footer class="py-4 text-center border-top">
                <small class="text-muted">© 2026 Clínica UPN — Panel Administrativo</small>
            </footer>
        </div>
        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>

        <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
        <script src="<%=request.getContextPath()%>/js/edit-form-guard.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                let table = new DataTable('#tablaSeguimiento', {
                    language: window.CLINICA_DT_ES
                });
            });
            const OBSERVACIONES_PRUEBA = [
                'Buen manejo del interrogatorio clínico, sigue protocolos correctamente.',
                'Mostró avance notable en la exploración física del paciente.',
                'Desempeño sobresaliente durante la consulta, actúa con autonomía.',
                'Cumple con lo básico pero necesita reforzar el registro de datos.',
                'Excelente trato al paciente y manejo de casos complejos.'
            ];
            function llenarDatosPrueba() {
                const sel = document.getElementById('selectPracticante');
                const opciones = Array.from(sel.options).filter(o => o.value);
                if (opciones.length) {
                    sel.value = opciones[Math.floor(Math.random() * opciones.length)].value;
                    mostrarSupervisor(sel);
                }
                document.getElementById('inputCalificacion').value = 11 + Math.floor(Math.random() * 10);
                document.getElementById('inputObservaciones').value =
                        OBSERVACIONES_PRUEBA[Math.floor(Math.random() * OBSERVACIONES_PRUEBA.length)];
            }
            function mostrarSupervisor(sel) {
                const opt = sel.options[sel.selectedIndex];
                const info = document.getElementById('infoSupervisor');
                const sup = opt.dataset.supervisor;
                info.textContent = sup ? ('Supervisor asignado: ' + sup) : (opt.value ? 'Sin supervisor asignado — regístralo en Asignaciones antes de evaluar.' : '');
            }
        </script>
    </body>
</html>
