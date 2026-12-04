<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="pe.edu.clases.PersonalMedico"%>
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
        <title>Supervisión de Practicantes</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/supervisarPracticante.css">
    </head>
    <body>

        <%@ include file="barraMedico.jsp" %>
        <div class="main-content">
            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Supervisión de Practicantes</h1>
                    <p class="mb-0 opacity-75">Registra evaluaciones del personal en formación bajo tu cargo</p>
                </div>
            </section>

            <div class="container pb-5">

                <%-- MENSAJES --%>
                <% String msg = request.getParameter("msg"); %>
                <% if ("ok".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show">
                    <i class="bi bi-check-circle me-2"></i>Evaluación registrada exitosamente.
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
                <% } else if ("error".equals(msg)) { %>
                <div class="alert alert-danger alert-dismissible fade show">
                    <i class="bi bi-exclamation-triangle me-2"></i>Error al registrar la evaluación.
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
                <% } %>

                <% String formError = (String) request.getAttribute("formError");
                   boolean conservarFormulario = formError != null;
                   String idPracticanteEnviado = request.getParameter("idPracticante");
                   String calificacionEnviada = request.getParameter("calificacion");
                   String observacionesEnviadas = request.getParameter("observaciones");
                   if (formError != null) { %>
                <div class="alert alert-warning" role="alert"><i class="bi bi-exclamation-circle me-2"></i><%= Html.escape(formError) %></div>
                <% } %>

                <div class="row g-4">

                    <%-- FORMULARIO --%>
                    <div class="col-md-4">
                        <div class="card p-4">
                            <h5 class="logo-name mb-4">Nueva Evaluación</h5>
                            <%
                                @SuppressWarnings(
                                    
                            
                                "unchecked")
                                List<PersonalMedico> practicantes
                                        = (List<PersonalMedico>) request.getAttribute("practicantes");
                            %>
                            <% if (practicantes == null || practicantes.isEmpty()) { %>
                            <div class="text-center py-4 text-muted">
                                <i class="bi bi-person-x fs-2 d-block mb-2"></i>
                                No tienes practicantes asignados a tu supervisión.
                            </div>
                            <% } else {%>
                            <form action="<%=request.getContextPath()%>/personalMedico/supervisarPracticante" method="post" data-edit-form>
                                <div class="mb-3">
                                    <label class="form-label fw-semibold small">Practicante</label>
                                    <select name="idPracticante" class="form-select" required>
                                        <option value="">-- Seleccionar --</option>
                                        <% for (PersonalMedico p : practicantes) {%>
                                        <option value="<%= p.getIdPersonalMedico()%>" <%= conservarFormulario && String.valueOf(p.getIdPersonalMedico()).equals(idPracticanteEnviado) ? "selected" : "" %>>
                                            <%= Html.escape(p.getNombre() != null ? p.getNombre() : "-")%> (<%= Html.escape(p.getEspecialidad() != null ? p.getEspecialidad() : "General")%>)
                                        </option>
                                        <% } %>
                                    </select>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label fw-semibold small">Calificación (1–20)</label>
                                    <input type="number" name="calificacion" class="form-control"
                                           min="1" max="20" placeholder="Ej: 17" required value="<%= conservarFormulario ? Html.escape(calificacionEnviada) : "" %>">
                                    <div class="form-text text-muted">Escala vigesimal</div>
                                </div>
                                <div class="mb-4">
                                    <label class="form-label fw-semibold small">Observaciones</label>
                                    <textarea name="observaciones" class="form-control" rows="5"
                                              placeholder="Describe el desempeño del practicante..." required><%= conservarFormulario ? Html.escape(observacionesEnviadas) : "" %></textarea>
                                </div>
                                <button type="submit" class="btn btn-gold w-100">
                                    <i class="bi bi-check2-circle me-1"></i>Registrar
                                </button>
                            </form>
                            <% } %>
                        </div>
                    </div>

                    <%-- HISTORIAL MIS EVALUACIONES --%>
                    <div class="col-md-8">
                        <div class="card p-4">
                            <h5 class="logo-name mb-4">Mis Evaluaciones Registradas</h5>
                            <%
                                @SuppressWarnings(
                                    
                            
                                "unchecked")
                                List<Map<String, Object>> misSeguimientos
                                        = (List<Map<String, Object>>) request.getAttribute("misSeguimientos");
                            %>
                            <% if (misSeguimientos != null && !misSeguimientos.isEmpty()) { %>
                            <div class="table-responsive">
                                <table id="tablaSupervisiones" class="table table-hover align-middle">
                                    <thead>
                                        <tr>
                                            <th>Practicante</th>
                                            <th>Especialidad</th>
                                            <th>Calificación</th>
                                            <th>Fecha</th>
                                            <th>Observaciones</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (Map<String, Object> s : misSeguimientos) {
                                                int cal = (int) s.get("calificacion");
                                                String color = cal >= 16 ? "#198754" : cal >= 11 ? "#c4880a" : "#dc3545";
                                        %>
                                        <tr>
                                            <td class="fw-semibold"><%= Html.escape(s.get("nombrePracticante") != null ? s.get("nombrePracticante").toString() : "")%></td>
                                            <td>
                                                <span class="badge bg-light text-dark px-3 rounded-pill">
                                                    <%= Html.escape(s.get("especialidadPracticante") != null ? s.get("especialidadPracticante").toString() : "")%>
                                                </span>
                                            </td>
                                            <td>
                                                <div class="calif-chip" style="background:rgba(0,0,0,.06); color:<%= color%>;">
                                                    <%= cal%>
                                                </div>
                                            </td>
                                            <td><small class="text-muted"><%= s.get("fecha")%></small></td>
                                            <td>
                                                <small class="text-muted" style="max-width:220px; display:block; overflow:hidden; text-overflow:ellipsis; white-space:nowrap;"
                                                       title="<%= Html.escape(s.get("observaciones") != null ? s.get("observaciones").toString() : "")%>">
                                                    <%= Html.escape(s.get("observaciones") != null ? s.get("observaciones").toString() : "")%>
                                                </small>
                                            </td>
                                        </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                            <% } else { %>
                            <div class="text-center py-5 text-muted">
                                <i class="bi bi-clipboard-x fs-2 d-block mb-2"></i>
                                No has registrado evaluaciones todavía.
                            </div>
                            <% }%>
                        </div>
                    </div>

                </div>

                <footer class="py-4 text-center mt-5 rounded-4" style="background:#080e1c; color:rgba(255,255,255,.5);">
                    <small>© 2026 Clínica Privada del Norte — Portal Médico</small>
                </footer>
            </div>
        </div>
        <button type="button" class="btn btn-outline-secondary rounded-pill px-3"
                style="position:fixed; bottom:24px; right:24px; z-index:1050;"
                onclick="llenarCalificacionPrueba()" title="Solo para pruebas">
            <i class="bi bi-magic me-1"></i>Datos de prueba
        </button>
        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
        <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
        <script src="<%=request.getContextPath()%>/js/edit-form-guard.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                if (document.getElementById('tablaSupervisiones')) {
                    new DataTable('#tablaSupervisiones', {
                        language: window.CLINICA_DT_ES,
                        order: [[3, 'desc']]
                    });
                }
            });
            function llenarCalificacionPrueba() {
                const select = document.querySelector('[name="idPracticante"]');
                const opciones = Array.from(select.options).filter(o => o.value);
                if (opciones.length)
                    select.value = opciones[Math.floor(Math.random() * opciones.length)].value;

                document.querySelector('[name="calificacion"]').value = 12 + Math.floor(Math.random() * 9);

                const comentarios = ['Buen manejo clínico, sigue protocolos correctamente.', 'Necesita reforzar el registro de historias clínicas.', 'Muy buena comunicación con los pacientes.', 'Cumple los tiempos de atención adecuadamente.'];
                document.querySelector('[name="observaciones"]').value = comentarios[Math.floor(Math.random() * comentarios.length)];
            }
        </script>
    </body>
</html>
