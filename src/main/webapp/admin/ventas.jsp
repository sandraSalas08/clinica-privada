<%@page contentType="text/html" pageEncoding="UTF-8"%>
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
        <title>Ventas de Farmacia — Admin</title>
    </head>
    <body>

        <%@ include file="sidebar.jsp" %>

        <div class="main-content">

            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Ventas de Farmacia</h1>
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
                <div class="alert alert-success alert-dismissible fade show"><i class="bi bi-check-circle me-2"></i>Venta registrada correctamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } else if ("comprobante_ok".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show"><i class="bi bi-check-circle me-2"></i>Comprobante generado correctamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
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
                                    <th class="text-end">Acciones</th>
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
                                    <td class="text-end">
                                        <button type="button" class="btn btn-sm btn-outline-primary rounded-pill px-2"
                                                onclick="abrirModalComprobante('<%= v.get("idVenta") %>')"
                                                title="Generar Comprobante">
                                            <i class="bi bi-file-earmark-pdf me-1"></i>Comprobante
                                        </button>
                                    </td>
                                </tr>
                                <%
                                    }
                                } else {
                                %>
                                <tr>
                                    <td colspan="6" class="text-center py-5 text-muted">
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
                <small class="text-muted">&copy; 2026 Cl&#237;nica UPN — Panel Administrativo</small>
            </footer>
        </div>

        <%-- MODAL VENTA --%>
        <div class="modal fade" id="modalVenta" tabindex="-1" aria-labelledby="modalVentaLabel" aria-hidden="true">
            <div class="modal-dialog">
                <div class="modal-content">
                    <form action="<%=request.getContextPath()%>/admin/ventas" method="post">
                        <input type="hidden" name="action" value="vender">
                        <input type="hidden" name="idReceta" id="ventaIdReceta">
                        <input type="hidden" name="idPaciente" id="ventaIdPaciente">
                        <div class="modal-header">
                            <h5 class="modal-title logo-name" id="modalVentaLabel">Registrar Venta</h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                        </div>
                        <div class="modal-body">
                            <p class="text-muted mb-3">Seleccione el m&#233;todo de pago para la receta <strong id="ventaRecetaInfo"></strong></p>
                            <div class="mb-3">
                                <label class="form-label fw-semibold small">M&#233;todo de Pago</label>
                                <select name="metodoPago" class="form-select rounded-3" required>
                                    <option value="">-- Seleccionar --</option>
                                    <option value="EFECTIVO">Efectivo</option>
                                    <option value="TARJETA">Tarjeta</option>
                                    <option value="YAPE">Yape</option>
                                    <option value="PLIN">Plin</option>
                                </select>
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

        <%-- MODAL COMPROBANTE --%>
        <div class="modal fade" id="modalComprobante" tabindex="-1" aria-labelledby="modalComprobanteLabel" aria-hidden="true">
            <div class="modal-dialog">
                <div class="modal-content">
                    <form action="<%=request.getContextPath()%>/admin/ventas" method="post">
                        <input type="hidden" name="action" value="comprobante">
                        <input type="hidden" name="idVenta" id="compIdVenta">
                        <div class="modal-header">
                            <h5 class="modal-title logo-name" id="modalComprobanteLabel">Generar Comprobante</h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                        </div>
                        <div class="modal-body">
                            <p class="text-muted mb-3">Complete los datos para generar el comprobante de la venta <strong id="compVentaInfo"></strong></p>
                            <div class="mb-3">
                                <label class="form-label fw-semibold small">Tipo de Comprobante</label>
                                <select name="tipo" id="compTipo" class="form-select rounded-3" required onchange="toggleRazonSocial()">
                                    <option value="">-- Seleccionar --</option>
                                    <option value="BOLETA">Boleta</option>
                                    <option value="FACTURA">Factura</option>
                                </select>
                            </div>
                            <div class="mb-3">
                                <label class="form-label fw-semibold small">RUC / DNI</label>
                                <div class="input-group">
                                    <input type="text" name="rucDni" id="compRucDni" class="form-control rounded-start-3" required
                                           maxlength="20" placeholder="Ej: 12345678 o 20123456789">
                                    <button type="button" class="btn btn-outline-secondary" id="compBtnBuscarRuc"
                                            style="display:none;" onclick="buscarClienteGenerico('compRucDni','compRazonSocial','compBtnBuscarRuc','compDireccion','compTipo')">
                                        <i class="bi bi-search"></i>
                                    </button>
                                </div>
                            </div>
                            <div class="mb-3" id="divRazonSocial" style="display:none;">
                                <label class="form-label fw-semibold small" id="compLabelNombre">Raz&#243;n Social</label>
                                <input type="text" name="razonSocial" id="compRazonSocial" class="form-control rounded-3"
                                       maxlength="200" placeholder="Nombre de la empresa">
                            </div>
                            <input type="hidden" name="direccionCliente" id="compDireccion">
                        </div>
                        <div class="modal-footer">
                            <button type="button" class="btn btn-outline-secondary me-auto" onclick="llenarDatosPruebaComprobante()" title="Solo para pruebas">
                                <i class="bi bi-magic me-1"></i>Datos de prueba
                            </button>
                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                            <button type="submit" class="btn btn-gold">
                                <i class="bi bi-file-earmark-pdf me-1"></i>Generar Comprobante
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
                new bootstrap.Modal(document.getElementById('modalVenta')).show();
            }

            function abrirModalComprobante(idVenta) {
                document.getElementById('compIdVenta').value = idVenta;
                document.getElementById('compVentaInfo').textContent = '#' + idVenta;
                new bootstrap.Modal(document.getElementById('modalComprobante')).show();
            }

            function toggleRazonSocial() {
                var tipo = document.getElementById('compTipo').value;
                var mostrar = (tipo === 'FACTURA' || tipo === 'BOLETA');
                document.getElementById('divRazonSocial').style.display = mostrar ? 'block' : 'none';
                document.getElementById('compBtnBuscarRuc').style.display = mostrar ? 'block' : 'none';
                document.getElementById('compLabelNombre').textContent = (tipo === 'FACTURA') ? 'Razón Social' : 'Nombre del Cliente';
                document.getElementById('compRazonSocial').placeholder = (tipo === 'FACTURA') ? 'Nombre de la empresa' : 'Nombre completo del cliente';

                var campoDoc = document.getElementById('compRucDni');
                var maxLen = (tipo === 'FACTURA') ? 11 : (tipo === 'BOLETA' ? 8 : 20);
                campoDoc.maxLength = maxLen;
                if (campoDoc.value.length > maxLen) campoDoc.value = campoDoc.value.slice(0, maxLen);
            }

            // Autocompleta el nombre/razon social consultando el RUC (SUNAT)
            // o el DNI (RENIEC) segun el tipo de comprobante elegido, via
            // decolecta.com — antes ese campo era texto libre.
            function buscarClienteGenerico(idInputDoc, idInputNombre, idBoton, idInputDireccion, idTipo) {
                var doc = document.getElementById(idInputDoc).value.trim();
                var esFactura = document.getElementById(idTipo).value === 'FACTURA';
                var patron = esFactura ? /^\d{11}$/ : /^\d{8}$/;
                if (!patron.test(doc)) {
                    avisoPersonalizado(esFactura ? 'Ingresa un RUC válido de 11 dígitos.' : 'Ingresa un DNI válido de 8 dígitos.');
                    return;
                }
                var boton = document.getElementById(idBoton);
                var iconoOriginal = boton.innerHTML;
                boton.disabled = true;
                boton.innerHTML = '<span class="spinner-border spinner-border-sm"></span>';
                var url = esFactura
                    ? '<%=request.getContextPath()%>/consultaRuc?ruc=' + doc
                    : '<%=request.getContextPath()%>/consultaDni?dni=' + doc;
                fetch(url)
                    .then(function (r) { return r.json(); })
                    .then(function (datos) {
                        if (datos.ok) {
                            document.getElementById(idInputNombre).value = datos.razonSocial;
                            if (idInputDireccion && datos.direccion) {
                                var campoDireccion = document.getElementById(idInputDireccion);
                                if (campoDireccion) campoDireccion.value = datos.direccion;
                            }
                            avisoPersonalizado((esFactura ? 'RUC' : 'DNI') + ' encontrado: ' + datos.razonSocial);
                        } else {
                            avisoPersonalizado(datos.mensaje || 'No se pudo realizar la consulta.');
                        }
                    })
                    .catch(function () { avisoPersonalizado('No se pudo conectar con el servicio de consulta.'); })
                    .finally(function () {
                        boton.disabled = false;
                        boton.innerHTML = iconoOriginal;
                    });
            }

            function llenarDatosPruebaComprobante() {
                const esFactura = Math.random() < 0.5;
                document.getElementById('compTipo').value = esFactura ? 'FACTURA' : 'BOLETA';
                toggleRazonSocial();
                if (esFactura) {
                    document.getElementById('compRucDni').value = '20' + String(Math.floor(100000000 + Math.random() * 900000000));
                    document.getElementById('compRazonSocial').value = 'Empresa de Prueba SAC';
                } else {
                    document.getElementById('compRucDni').value = String(10000000 + Math.floor(Math.random() * 89999999));
                }
            }
        </script>
    </body>
</html>
