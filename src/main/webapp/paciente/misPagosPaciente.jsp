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
    <title>Mis Pagos — Clínica UPN</title>
</head>
<body>
    <%@ include file="barraPaciente.jsp" %>
    <div class="main-content">

        <section class="hero-admin text-center mb-4">
            <div class="container">
                <h1 class="mb-1">Mis Pagos y Comprobantes</h1>
                <p class="mb-0 opacity-75">Historial de boletas y facturas emitidas</p>
            </div>
        </section>

        <div class="container pb-5">
            <%
                List<Map<String,Object>> lista = (List<Map<String,Object>>) request.getAttribute("listaPagos");
                int total = lista != null ? lista.size() : 0;
                double totalPagado = 0;
                if (lista != null) for (Map<String,Object> p : lista) {
                    Object t = p.get("total");
                    if (t instanceof Double) totalPagado += (Double) t;
                }
            %>

            <%-- STATS --%>
            <div class="row g-3 mb-4">
                <div class="col-6 col-md-4">
                    <div class="card p-3 text-center">
                        <div class="stat-num" style="color:var(--navy);"><%= total %></div>
                        <small class="text-muted">Comprobantes</small>
                    </div>
                </div>
                <div class="col-6 col-md-4">
                    <div class="card p-3 text-center">
                        <div class="stat-num" style="color:var(--gold);">S/ <%= String.format("%.2f", totalPagado) %></div>
                        <small class="text-muted">Total pagado</small>
                    </div>
                </div>
            </div>

            <div class="card p-4">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h5 class="logo-name mb-0">
                        <i class="bi bi-receipt me-2" style="color:var(--gold);"></i>Historial de Comprobantes
                    </h5>
                    <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;">
                        <%= total %> registros
                    </span>
                </div>

                <div class="table-responsive">
                    <table id="tablaPagos" class="table table-hover align-middle">
                        <thead>
                            <tr>
                                <th>Tipo</th>
                                <th>N° Comprobante</th>
                                <th>Tipo de Atención</th>
                                <th>Medicamento</th>
                                <th>Subtotal</th>
                                <th>IGV (18%)</th>
                                <th>Total</th>
                                <th>Método Pago</th>
                                <th>Fecha</th>
                                <th>Estado</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (lista != null && !lista.isEmpty()) {
                                for (Map<String,Object> p : lista) {
                                    String tipo = p.get("tipoComprobante") != null ? (String)p.get("tipoComprobante") : "-";
                                    boolean esConsulta = "Cita".equals(tipo);
                                    String tipoAtencion = p.get("tipoAtencion") != null ? (String) p.get("tipoAtencion") : "-";
                                    String tipoBadgeStyle = "FACTURA".equals(tipo)
                                        ? "background:rgba(25,135,84,.12);color:#0a5c36;"
                                        : esConsulta
                                        ? "background:rgba(196,136,10,.15);color:#8a6205;"
                                        : "background:rgba(13,110,253,.12);color:#084298;";

                                    // El estado real puede no estar pagado todavia (ej. eligio
                                    // pagar en efectivo en recepcion) — antes siempre se mostraba
                                    // como pagado con un check verde sin importar el estado real.
                                    String estadoPago = p.get("estado") != null ? (String) p.get("estado") : "-";
                                    boolean estaPagado = "Pagado".equalsIgnoreCase(estadoPago) || "PAGADO".equalsIgnoreCase(estadoPago);
                                    String estadoBadgeStyle = estaPagado
                                        ? "background:rgba(25,135,84,.12);color:#0a5c36;"
                                        : "background:rgba(255,193,7,.2);color:#856404;";
                                    String estadoIcon = estaPagado ? "bi-check-circle" : "bi-clock-history";
                            %>
                            <tr>
                                <td>
                                    <span class="badge rounded-pill px-3 py-2" style="<%= tipoBadgeStyle %>">
                                        <i class="bi <%= "FACTURA".equals(tipo) ? "bi-building" : esConsulta ? "bi-hospital" : "bi-receipt" %> me-1"></i><%= tipo %>
                                    </span>
                                </td>
                                <td><code class="small"><%= p.get("numeroComprobante") != null ? p.get("numeroComprobante") : "-" %></code></td>
                                <td><%= tipoAtencion %></td>
                                <td><small><%= p.get("medicamento") != null ? p.get("medicamento") : "-" %></small></td>
                                <td>S/ <%= p.get("subtotal") != null ? String.format("%.2f", p.get("subtotal")) : "-" %></td>
                                <td>S/ <%= p.get("igv") != null ? String.format("%.2f", p.get("igv")) : "-" %></td>
                                <td><strong>S/ <%= p.get("total") != null ? String.format("%.2f", p.get("total")) : "-" %></strong></td>
                                <td>
                                    <span class="badge rounded-pill px-2" style="background:rgba(13,31,60,.08);color:var(--navy);">
                                        <%= p.get("metodoPago") != null ? p.get("metodoPago") : "-" %>
                                    </span>
                                </td>
                                <td><%= p.get("fecha") != null ? p.get("fecha") : "-" %></td>
                                <td>
                                    <span class="badge rounded-pill px-3 py-2" style="<%= estadoBadgeStyle %>">
                                        <i class="bi <%= estadoIcon %> me-1"></i><%= estadoPago %>
                                    </span>
                                </td>
                            </tr>
                            <% } } else { %>
                            <tr>
                                <td colspan="10" class="text-center py-5 text-muted">
                                    <i class="bi bi-receipt fs-2 d-block mb-2"></i>
                                    No tienes comprobantes de pago registrados.
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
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
            new DataTable('#tablaPagos', {
                language: {url: 'https://cdn.datatables.net/plug-ins/2.0.8/i18n/es-ES.json'},
                order: [[8, 'desc']]
            });
        });
    </script>
</body>
</html>
