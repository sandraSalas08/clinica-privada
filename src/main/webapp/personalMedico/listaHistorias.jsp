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
        <link rel="stylesheet" href="https://cdn.datatables.net/2.3.8/css/dataTables.dataTables.min.css">
        <title>Historias Clínicas — Clínica UPN</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/listaHistorias.css">
    </head>
    <body>

        <%@ include file="barraMedico.jsp" %>
        <div class="main-content">
            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Historias Clínicas</h1>
                    <p class="mb-0 opacity-75">Busca el historial completo de atenciones de un paciente</p>
                </div>
            </section>

            <div class="container pb-5">

                <%-- BUSCADOR --%>
                <div class="card p-4 mb-4">
                    <form action="<%=request.getContextPath()%>/personalMedico/detalleHistoria" method="post">
                        <div class="row g-2 align-items-end">
                            <div class="col-md-5">
                                <label class="form-label fw-semibold small">
                                    <i class="bi bi-person-search me-1 text-muted"></i>Nombre del paciente
                                </label>
                                <input type="text" name="nombre" class="form-control search-input"
                                       placeholder="Ej: María López"
                                       value="<%= request.getParameter("nombre") != null
                                           ? request.getParameter("nombre") : ""%>">
                            </div>
                            <div class="col-md-4">
                                <label class="form-label fw-semibold small">
                                    <i class="bi bi-card-text me-1 text-muted"></i>DNI
                                </label>
                                <input type="text" name="dni" class="form-control search-input"
                                       placeholder="Ej: 12345678"
                                       value="<%= request.getParameter("dni") != null
                                           ? request.getParameter("dni") : ""%>">
                            </div>
                            <div class="col-md-3">
                                <button type="submit" class="btn btn-gold w-100">
                                    <i class="bi bi-search me-1"></i>Buscar
                                </button>
                            </div>
                        </div>
                    </form>
                </div>

                <%-- RESULTADOS --%>
                <%
                    String mensaje = (String) request.getAttribute("mensaje");
                    List<Cita> lista = (List<Cita>) request.getAttribute("historia");
                %>

                <% if (mensaje != null) {%>
                <div class="alert alert-info rounded-3">
                    <i class="bi bi-info-circle me-2"></i><%= mensaje%>
                </div>
                <% } %>

                <% if (lista != null && !lista.isEmpty()) {%>

                <div class="card p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="logo-name mb-0">
                            <i class="bi bi-folder2-open me-2" style="color:var(--gold);"></i>
                            Historial encontrado
                        </h5>
                        <span class="badge rounded-pill px-3 py-2"
                              style="background:rgba(13,31,60,.08); color:var(--navy);">
                            <%= lista.size()%> registro<%= lista.size() != 1 ? "s" : ""%>
                        </span>
                    </div>

                    <div class="table-responsive">
                        <table id="tablaHistorias" class="table table-hover align-middle">
                            <thead>
                                <tr>
                                    <th>Paciente</th>
                                    <th>Médico</th>
                                    <th>Fecha</th>
                                    <th>Hora</th>
                                    <th>Diagnóstico</th>
                                    <th>Tratamiento</th>
                                    <th>Estado</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    for (Cita c : lista) {
                                        String est = c.getEstado();
                                        String badgeCss = "badge-pendiente";
                                        if ("Atendida".equalsIgnoreCase(est) || "Finalizada".equalsIgnoreCase(est)) badgeCss = "badge-atendida";
                                        if ("Cancelada".equalsIgnoreCase(est)) badgeCss = "badge-cancelada";
                                %>
                                <tr>
                                    <td><div class="fw-semibold"><%= c.getNombrePaciente() != null ? Html.escape(c.getNombrePaciente()) : "—"%></div></td>
                                    <td><small><%= c.getNombreMedico() != null ? Html.escape(c.getNombreMedico()) : "—"%></small></td>
                                    <td><small><%= c.getFecha() != null ? c.getFecha() : "—"%></small></td>
                                    <td><small><%= c.getHora() != null ? c.getHora() : "—"%></small></td>
                                    <td><small class="diag-cell d-block" title="<%= c.getDiagnostico() != null ? Html.escape(c.getDiagnostico()) : ""%>"><%= c.getDiagnostico() != null && !c.getDiagnostico().isEmpty() ? Html.escape(c.getDiagnostico()) : "<span class='text-muted'>—</span>"%></small></td>
                                    <td><small><%= c.getTratamiento() != null && !c.getTratamiento().isEmpty() ? Html.escape(c.getTratamiento()) : "<span class='text-muted'>—</span>"%></small></td>
                                    <td><span class="badge rounded-pill px-3 py-1 <%= badgeCss%>"><%= est%></span></td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>

                <% } else if (lista != null) { %>
                <div class="text-center py-5"
                     style="background:#fff; border-radius:16px;
                     border:1px dashed rgba(13,31,60,.15);">
                    <i class="bi bi-folder-x" style="font-size:3rem; color:rgba(13,31,60,.15);"></i>
                    <h5 class="mt-3" style="color:var(--navy);">Sin resultados</h5>
                    <p class="text-muted small">
                        No se encontraron historias clínicas con ese nombre o DNI.
                    </p>
                </div>
                <% } else { %>
                <%-- Estado inicial: ninguna búsqueda realizada --%>
                <div class="text-center py-5"
                     style="background:#fff; border-radius:16px;
                     border:1px solid rgba(13,31,60,.07);">
                    <i class="bi bi-search" style="font-size:3rem; color:rgba(13,31,60,.15);"></i>
                    <h5 class="mt-3" style="color:var(--navy);">Busca un paciente</h5>
                    <p class="text-muted small">
                        Ingresa el nombre o DNI del paciente para ver su historial de atenciones.
                    </p>
                </div>
                <% }%>

                <footer class="py-4 text-center mt-5 footer-dark rounded-4">
                    <small>© 2026 Clínica Privada del Norte — Portal Médico</small>
                </footer>
            </div>
        </div>
        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
        <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                if (document.getElementById('tablaHistorias')) {
                    new DataTable('#tablaHistorias', {
                        language: {url: 'https://cdn.datatables.net/plug-ins/2.0.8/i18n/es-ES.json'},
                        order: [[2, 'desc'], [3, 'desc']]
                    });
                }
            });
        </script>
    </body>
</html>
