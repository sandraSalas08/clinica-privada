<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="pe.edu.clases.Cita"%>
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
        <title>Historia Clínica — Admin</title>
    </head>
    <body>

        <%@ include file="sidebar.jsp" %>

        <div class="main-content">

            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Historia Clínica</h1>
                    <p class="mb-0 opacity-75">Busca cualquier paciente y consulta su historial completo</p>
                </div>
            </section>

            <div class="container pb-5">

                <%-- BUSCADOR --%>
                <div class="card p-4 mb-4">
                    <form action="<%=request.getContextPath()%>/admin/historiaClinica" method="post">
                        <div class="row g-2 align-items-end">
                            <div class="col-md-5">
                                <label class="form-label fw-semibold small">
                                    <i class="bi bi-person-search me-1 text-muted"></i>Nombre del paciente
                                </label>
                                <input type="text" name="nombre" id="inputNombreHistoria" class="form-control rounded-3"
                                       placeholder="Ej: María López"
                                       value="<%= request.getAttribute("nombreBuscado") != null ? request.getAttribute("nombreBuscado") : "" %>">
                            </div>
                            <div class="col-md-4">
                                <label class="form-label fw-semibold small">
                                    <i class="bi bi-card-text me-1 text-muted"></i>DNI
                                </label>
                                <input type="text" name="dni" id="inputDniHistoria" class="form-control rounded-3"
                                       placeholder="Ej: 12345678"
                                       value="<%= request.getAttribute("dniBuscado") != null ? request.getAttribute("dniBuscado") : "" %>">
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

                <% if (mensaje != null) { %>
                <div class="alert alert-info rounded-3">
                    <i class="bi bi-info-circle me-2"></i><%= mensaje %>
                </div>
                <% } %>

                <% if (lista != null && !lista.isEmpty()) { %>

                <div class="card p-4">
                    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                        <h5 class="logo-name mb-0">
                            <i class="bi bi-folder2-open me-2" style="color:var(--gold);"></i>
                            Historial encontrado
                        </h5>
                        <div class="d-flex flex-wrap align-items-center gap-2">
                            <span class="badge rounded-pill px-3 py-2" style="background:rgba(13,31,60,.08); color:var(--navy);">
                                <%= lista.size() %> registro<%= lista.size() != 1 ? "s" : "" %>
                            </span>
                            <button type="button" class="btn btn-outline-secondary btn-sm rounded-pill px-3" onclick="descargarPdf()">
                                <i class="bi bi-file-earmark-pdf me-1"></i>PDF
                            </button>
                            <button type="button" class="btn btn-outline-success btn-sm rounded-pill px-3" onclick="descargarExcel()">
                                <i class="bi bi-file-earmark-excel me-1"></i>Excel
                            </button>
                            <button type="button" class="btn btn-outline-primary btn-sm rounded-pill px-3" onclick="descargarCsv()">
                                <i class="bi bi-filetype-csv me-1"></i>CSV
                            </button>
                        </div>
                    </div>

                    <div class="table-responsive">
                        <table id="tablaHistoriaAdmin" class="table table-hover align-middle">
                            <thead>
                                <tr>
                                    <th>Paciente</th>
                                    <th>DNI</th>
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
                                        String badgeCss = "background:rgba(255,193,7,.15); color:#856404;";
                                        if ("Atendida".equalsIgnoreCase(est) || "Finalizada".equalsIgnoreCase(est)) badgeCss = "background:rgba(25,135,84,.12); color:#0a5c36;";
                                        if ("Cancelada".equalsIgnoreCase(est)) badgeCss = "background:rgba(220,53,69,.1); color:#842029;";
                                %>
                                <tr>
                                    <td><div class="fw-semibold"><%= c.getNombrePaciente() != null ? Html.escape(c.getNombrePaciente()) : "—" %></div></td>
                                    <td><small><%= c.getDniPaciente() != null ? Html.escape(c.getDniPaciente()) : "—" %></small></td>
                                    <td><small><%= c.getNombreMedico() != null ? Html.escape(c.getNombreMedico()) : "—" %></small></td>
                                    <td><small><%= c.getFecha() != null ? c.getFecha() : "—" %></small></td>
                                    <td><small><%= c.getHora() != null ? c.getHora() : "—" %></small></td>
                                    <td><small class="d-block" style="max-width:180px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap;" title="<%= c.getDiagnostico() != null ? Html.escape(c.getDiagnostico()) : "" %>"><%= c.getDiagnostico() != null && !c.getDiagnostico().isEmpty() ? Html.escape(c.getDiagnostico()) : "—" %></small></td>
                                    <td><small class="d-block" style="max-width:180px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap;" title="<%= c.getTratamiento() != null ? Html.escape(c.getTratamiento()) : "" %>"><%= c.getTratamiento() != null && !c.getTratamiento().isEmpty() ? Html.escape(c.getTratamiento()) : "—" %></small></td>
                                    <td><span class="badge rounded-pill px-3 py-1" style="<%= badgeCss %>"><%= est %></span></td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>

                <% } else if (lista != null) { %>
                <div class="text-center py-5" style="background:#fff; border-radius:16px; border:1px dashed rgba(13,31,60,.15);">
                    <i class="bi bi-folder-x" style="font-size:3rem; color:rgba(13,31,60,.15);"></i>
                    <h5 class="mt-3" style="color:var(--navy);">Sin resultados</h5>
                    <p class="text-muted small">No se encontraron historias clínicas con ese nombre o DNI.</p>
                </div>
                <% } else { %>
                <div class="text-center py-5" style="background:#fff; border-radius:16px; border:1px solid rgba(13,31,60,.07);">
                    <i class="bi bi-search" style="font-size:3rem; color:rgba(13,31,60,.15);"></i>
                    <h5 class="mt-3" style="color:var(--navy);">Busca un paciente</h5>
                    <p class="text-muted small">Ingresa el nombre o DNI del paciente para ver su historial completo.</p>
                </div>
                <% } %>

            </div>

            <footer class="py-4 text-center border-top mt-3">
                <small class="text-muted">© 2026 Clínica UPN — Panel Administrativo</small>
            </footer>
        </div>

        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
        <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                if (document.getElementById('tablaHistoriaAdmin')) {
                    new DataTable('#tablaHistoriaAdmin', {
                        language: {url: 'https://cdn.datatables.net/plug-ins/2.0.8/i18n/es-ES.json'},
                        // Antes ordenaba por fecha/hora de la cita (columnas 3 y 4);
                        // ahora se respeta el orden del SP (fechaCreacion DESC).
                        order: []
                    });
                }
            });
            function descargarPdf() {
                const nombre = encodeURIComponent(document.getElementById('inputNombreHistoria').value || '');
                const dni = encodeURIComponent(document.getElementById('inputDniHistoria').value || '');
                window.location = '<%=request.getContextPath()%>/admin/historiaClinica?pdf=1&nombre=' + nombre + '&dni=' + dni;
            }
            function descargarExcel() {
                const nombre = encodeURIComponent(document.getElementById('inputNombreHistoria').value || '');
                const dni = encodeURIComponent(document.getElementById('inputDniHistoria').value || '');
                window.location = '<%=request.getContextPath()%>/admin/historiaClinica?excel=1&nombre=' + nombre + '&dni=' + dni;
            }
            function descargarCsv() {
                const nombre = encodeURIComponent(document.getElementById('inputNombreHistoria').value || '');
                const dni = encodeURIComponent(document.getElementById('inputDniHistoria').value || '');
                window.location = '<%=request.getContextPath()%>/admin/historiaClinica?csv=1&nombre=' + nombre + '&dni=' + dni;
            }
        </script>
    </body>
</html>
