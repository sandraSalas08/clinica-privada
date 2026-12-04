<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>

<%@ include file="/farmaceutico/security.jsp" %>

<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <link rel="stylesheet" href="https://cdn.datatables.net/2.3.8/css/dataTables.dataTables.min.css">
        <title>Comprobantes — Farmacia</title>
    </head>
    <body>

        <%@ include file="barraFarmaceutico.jsp" %>

        <div class="main-content">

            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Comprobantes</h1>
                    <p class="mb-0 opacity-75">Boletas y facturas emitidas</p>
                </div>
            </section>

            <%
                @SuppressWarnings("unchecked")
                List<Map<String, Object>> listaComprobantes = (List<Map<String, Object>>) request.getAttribute("listaComprobantes");
            %>

            <div class="container pb-5">

                <%-- FILTRO POR FECHA --%>
                <div class="card p-4 mb-4">
                    <h5 class="logo-name mb-3"><i class="bi bi-funnel me-2"></i>Filtrar por Fecha</h5>
                    <form action="<%=request.getContextPath()%>/farmaceutico/comprobantes" method="get" class="row g-3 align-items-end">
                        <div class="col-md-4">
                            <label class="form-label fw-semibold small">Fecha Inicio</label>
                            <input type="date" name="fechaInicio" class="form-control rounded-3"
                                   value="<%= request.getParameter("fechaInicio") != null ? request.getParameter("fechaInicio") : "" %>">
                        </div>
                        <div class="col-md-4">
                            <label class="form-label fw-semibold small">Fecha Fin</label>
                            <input type="date" name="fechaFin" class="form-control rounded-3"
                                   value="<%= request.getParameter("fechaFin") != null ? request.getParameter("fechaFin") : "" %>">
                        </div>
                        <div class="col-md-4">
                            <button type="submit" class="btn btn-gold">
                                <i class="bi bi-search me-1"></i>Buscar
                            </button>
                            <a href="<%=request.getContextPath()%>/farmaceutico/comprobantes" class="btn btn-outline-secondary ms-2">
                                <i class="bi bi-arrow-counterclockwise me-1"></i>Limpiar
                            </a>
                        </div>
                    </form>
                </div>

                <%-- TABLA --%>
                <div class="card p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="logo-name mb-0">Listado de Comprobantes</h5>
                        <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;">
                            <%= listaComprobantes != null ? listaComprobantes.size() : 0 %> resultados
                        </span>
                    </div>

                    <div class="table-responsive">
                        <table id="tablaComprobantes" class="table table-hover align-middle">
                            <thead>
                                <tr>
                                    <th>Serie-N&#250;mero</th>
                                    <th>Tipo</th>
                                    <th>Paciente</th>
                                    <th>RUC/DNI</th>
                                    <th>Raz&#243;n Social</th>
                                    <th>Subtotal (S/)</th>
                                    <th>IGV 18% (S/)</th>
                                    <th>Total (S/)</th>
                                    <th>Fecha</th>
                                    <th>Estado</th>
                                    <th>PDF</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    if (listaComprobantes != null && !listaComprobantes.isEmpty()) {
                                        for (Map<String, Object> c : listaComprobantes) {
                                            String tipo = c.get("tipoComprobante") != null ? c.get("tipoComprobante").toString() : "";
                                            String tipoBadge = "BOLETA".equalsIgnoreCase(tipo)
                                                    ? "background:rgba(13,110,253,.12); color:#0d6efd;"
                                                    : "background:rgba(25,135,84,.12); color:#198754;";
                                            double subtotal = c.get("subtotal") != null ? Double.parseDouble(c.get("subtotal").toString()) : 0;
                                            double igv = c.get("igv") != null ? Double.parseDouble(c.get("igv").toString()) : 0;
                                            double total = c.get("total") != null ? Double.parseDouble(c.get("total").toString()) : 0;
                                            String estado = c.get("estado") != null ? c.get("estado").toString() : "-";
                                %>
                                <tr>
                                    <td><span class="fw-semibold"><%= c.get("numeroComprobante") != null ? c.get("numeroComprobante") : "-" %></span></td>
                                    <td><span class="badge rounded-pill px-3 py-2" style="<%= tipoBadge %>"><%= tipo %></span></td>
                                    <td><%= c.get("nombrePaciente") != null ? c.get("nombrePaciente") : "-" %></td>
                                    <td><%= c.get("rucDni") != null ? c.get("rucDni") : "-" %></td>
                                    <td><%= c.get("razonSocial") != null ? c.get("razonSocial") : "-" %></td>
                                    <td>S/ <%= String.format("%.2f", subtotal) %></td>
                                    <td>S/ <%= String.format("%.2f", igv) %></td>
                                    <td><span class="fw-semibold">S/ <%= String.format("%.2f", total) %></span></td>
                                    <td><small><%= c.get("fecha") != null ? c.get("fecha") : "-" %></small></td>
                                    <td><span class="badge bg-success rounded-pill px-3"><%= estado %></span></td>
                                    <td>
                                        <a class="btn btn-sm btn-outline-secondary" title="Descargar PDF"
                                           href="<%=request.getContextPath()%>/ComprobantePdfServlet?id=<%= c.get("idComprobante") %>">
                                            <i class="bi bi-file-earmark-pdf"></i>
                                        </a>
                                        <% if (c.get("sunatDocumentId") != null) { %>
                                        <a class="btn btn-sm btn-outline-success" title="PDF oficial SUNAT (APISUNAT)" target="_blank"
                                           href="<%=request.getContextPath()%>/sunatPdf?id=<%= c.get("idComprobante") %>">
                                            <i class="bi bi-patch-check"></i>
                                        </a>
                                        <% } %>
                                    </td>
                                </tr>
                                <%
                                    }
                                } else {
                                %>
                                <tr>
                                    <td colspan="11" class="text-center py-5 text-muted">
                                        <i class="bi bi-receipt-cutoff fs-2 d-block mb-2"></i>
                                        No hay comprobantes emitidos.
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>

            </div>

            <footer class="py-4 text-center border-top mt-3">
                <small class="text-muted">&copy; 2026 Cl&#237;nica UPN — Panel de Farmacia</small>
            </footer>
        </div>

        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
        <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                new DataTable('#tablaComprobantes', {
                    language: {url: 'https://cdn.datatables.net/plug-ins/2.0.8/i18n/es-ES.json'},
                    order: [[8, 'desc']]
                });
            });
        </script>
    </body>
</html>
