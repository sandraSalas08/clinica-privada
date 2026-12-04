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
        <title>Recetas / Ventas — Farmacia</title>
        <style>
            .metodo-pago-card {
                border: 2px solid rgba(13,31,60,.12);
                border-radius: 14px;
                padding: 14px 8px;
                text-align: center;
                cursor: pointer;
                color: var(--navy, #0d1f3c);
                transition: border-color .15s, background-color .15s;
            }
            .metodo-pago-card:hover { background: rgba(196,136,10,.06); }
            .metodo-pago-card.selected {
                border-color: var(--gold, #c4880a);
                background: rgba(196,136,10,.1);
                font-weight: 600;
            }
        </style>
    </head>
    <body>

        <%@ include file="barraFarmaceutico.jsp" %>

        <div class="main-content">

            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Recetas / Ventas</h1>
                    <p class="mb-0 opacity-75">Recetas pendientes e historial de ventas</p>
                </div>
            </section>

            <%
                String msg = request.getParameter("msg");
                @SuppressWarnings("unchecked")
                List<Map<String, Object>> recetasPendientes = (List<Map<String, Object>>) request.getAttribute("recetasPendientes");
                @SuppressWarnings("unchecked")
                List<Map<String, Object>> listaVentas = (List<Map<String, Object>>) request.getAttribute("listaVentas");
            %>

            <div class="container pb-5">

                <%-- MENSAJES --%>
                <% if ("ok".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show"><i class="bi bi-check-circle me-2"></i>Venta registrada y comprobante generado correctamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } else if ("error".equals(msg)) { %>
                <div class="alert alert-danger alert-dismissible fade show"><i class="bi bi-exclamation-triangle me-2"></i>Ocurri&#243; un error. Intenta nuevamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } %>

                <%-- RECETAS PENDIENTES --%>
                <div class="card p-4 mb-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="logo-name mb-0"><i class="bi bi-clipboard2-pulse me-2"></i>Recetas Pendientes</h5>
                        <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;">
                            <%= recetasPendientes != null ? recetasPendientes.size() : 0 %> pendientes
                        </span>
                    </div>
                    <div class="table-responsive">
                        <table id="tablaRecetas" class="table table-hover align-middle">
                            <thead>
                                <tr>
                                    <th>ID Receta</th>
                                    <th>Paciente</th>
                                    <th>Detalle</th>
                                    <th>Fecha</th>
                                    <th>Estado</th>
                                    <th class="text-end">Acciones</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    if (recetasPendientes != null && !recetasPendientes.isEmpty()) {
                                        for (Map<String, Object> r : recetasPendientes) {
                                %>
                                <tr>
                                    <td><span class="fw-semibold">#<%= r.get("idReceta") %></span></td>
                                    <td><%= r.get("nombrePaciente") != null ? r.get("nombrePaciente") : "-" %></td>
                                    <td><small class="text-muted"><%= r.get("detalle") != null ? r.get("detalle") : "-" %></small></td>
                                    <td><small><%= r.get("fecha") != null ? r.get("fecha") : "-" %></small></td>
                                    <td><span class="badge bg-warning text-dark rounded-pill px-3"><%= r.get("estado") != null ? r.get("estado") : "-" %></span></td>
                                    <td class="text-end">
                                        <button type="button" class="btn btn-sm btn-gold rounded-pill px-3"
                                                onclick="abrirModalVenta('<%= r.get("idReceta") %>', '<%= r.get("idPaciente") %>')"
                                                title="Despachar">
                                            <i class="bi bi-cart-check me-1"></i>Despachar
                                        </button>
                                    </td>
                                </tr>
                                <%
                                    }
                                } else {
                                %>
                                <tr>
                                    <td colspan="6" class="text-center py-5 text-muted">
                                        <i class="bi bi-clipboard-check fs-2 d-block mb-2"></i>
                                        No hay recetas pendientes.
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>

                <%-- HISTORIAL DE VENTAS --%>
                <div class="card p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="logo-name mb-0"><i class="bi bi-receipt me-2"></i>Historial de Ventas</h5>
                        <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;">
                            <%= listaVentas != null ? listaVentas.size() : 0 %> registros
                        </span>
                    </div>
                    <div class="table-responsive">
                        <table id="tablaVentas" class="table table-hover align-middle">
                            <thead>
                                <tr>
                                    <th>ID Venta</th>
                                    <th>Paciente</th>
                                    <th>Total (S/)</th>
                                    <th>M&#233;todo de Pago</th>
                                    <th>Fecha</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    if (listaVentas != null && !listaVentas.isEmpty()) {
                                        for (Map<String, Object> v : listaVentas) {
                                %>
                                <tr>
                                    <td><span class="fw-semibold">#<%= v.get("idVenta") %></span></td>
                                    <td><%= v.get("nombrePaciente") != null ? v.get("nombrePaciente") : "-" %></td>
                                    <td>S/ <%= v.get("total") != null ? String.format("%.2f", Double.parseDouble(v.get("total").toString())) : "0.00" %></td>
                                    <td>
                                        <span class="badge bg-light text-dark rounded-pill px-3"><%= v.get("metodoPago") != null ? v.get("metodoPago") : "-" %></span>
                                    </td>
                                    <td><small><%= v.get("fecha") != null ? v.get("fecha") : "-" %></small></td>
                                </tr>
                                <%
                                    }
                                } else {
                                %>
                                <tr>
                                    <td colspan="5" class="text-center py-5 text-muted">
                                        <i class="bi bi-cart-x fs-2 d-block mb-2"></i>
                                        No hay ventas registradas.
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

        <%-- MODAL VENTA --%>
        <div class="modal fade" id="modalVenta" tabindex="-1" aria-labelledby="modalVentaLabel" aria-hidden="true">
            <div class="modal-dialog">
                <div class="modal-content">
                    <form action="<%=request.getContextPath()%>/farmaceutico/ventas" method="post"
                          onsubmit="if (!document.getElementById('ventaMetodoPago').value) { avisoPersonalizado('Elige un método de pago.'); return false; }">
                        <input type="hidden" name="action" value="vender">
                        <input type="hidden" name="idReceta" id="ventaIdReceta">
                        <input type="hidden" name="idPaciente" id="ventaIdPaciente">
                        <div class="modal-header">
                            <h5 class="modal-title logo-name" id="modalVentaLabel">Registrar Venta</h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                        </div>
                        <div class="modal-body">
                            <p class="text-muted mb-3">Seleccione el m&#233;todo de pago para la receta <strong id="ventaRecetaInfo"></strong></p>
                            <input type="hidden" name="metodoPago" id="ventaMetodoPago" required>
                            <div class="row g-2">
                                <div class="col-4">
                                    <div class="metodo-pago-card" data-valor="EFECTIVO" onclick="ventaElegirMetodo(this)">
                                        <i class="bi bi-cash-coin fs-4"></i>
                                        <div class="small mt-1">Efectivo</div>
                                    </div>
                                </div>
                                <div class="col-4">
                                    <div class="metodo-pago-card" data-valor="TARJETA" onclick="ventaElegirMetodo(this)">
                                        <i class="bi bi-credit-card fs-4"></i>
                                        <div class="small mt-1">Tarjeta</div>
                                    </div>
                                </div>
                                <div class="col-4">
                                    <div class="metodo-pago-card" data-valor="YAPE" onclick="ventaElegirMetodo(this)">
                                        <i class="bi bi-phone fs-4"></i>
                                        <div class="small mt-1">Yape / Plin</div>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="modal-footer">
                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                            <button type="submit" class="btn btn-gold">
                                <i class="bi bi-cart-check me-1"></i>Confirmar Venta
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>

        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
        <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                new DataTable('#tablaRecetas', {
                    language: {url: 'https://cdn.datatables.net/plug-ins/2.0.8/i18n/es-ES.json'}
                });
                new DataTable('#tablaVentas', {
                    language: {url: 'https://cdn.datatables.net/plug-ins/2.0.8/i18n/es-ES.json'}
                });
            });

            function abrirModalVenta(idReceta, idPaciente) {
                document.getElementById('ventaIdReceta').value = idReceta;
                document.getElementById('ventaIdPaciente').value = idPaciente;
                document.getElementById('ventaRecetaInfo').textContent = '#' + idReceta;
                document.getElementById('ventaMetodoPago').value = '';
                document.querySelectorAll('#modalVenta .metodo-pago-card').forEach(c => c.classList.remove('selected'));
                new bootstrap.Modal(document.getElementById('modalVenta')).show();
            }

            function ventaElegirMetodo(el) {
                document.querySelectorAll('#modalVenta .metodo-pago-card').forEach(c => c.classList.remove('selected'));
                el.classList.add('selected');
                document.getElementById('ventaMetodoPago').value = el.dataset.valor;
            }

        </script>
    </body>
</html>
