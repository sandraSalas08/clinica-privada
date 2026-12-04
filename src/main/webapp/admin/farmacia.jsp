<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="pe.edu.clases.Medicamento"%>

<%@ include file="/admin/security.jsp" %>

<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <link rel="stylesheet" href="https://cdn.datatables.net/2.3.8/css/dataTables.dataTables.min.css">
        <title>Farmacia — Admin</title>
    </head>
    <body>

        <%@ include file="sidebar.jsp" %>

        <div class="main-content">

            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Farmacia</h1>
                    <p class="mb-0 opacity-75">Gesti&#243;n de Medicamentos</p>
                </div>
            </section>

            <div class="container pb-5">

                <%-- MENSAJES --%>
                <%
                    String msg = request.getParameter("msg");
                    if ("ok".equals(msg)) {
                %>
                <div class="alert alert-success alert-dismissible fade show"><i class="bi bi-check-circle me-2"></i>Medicamento registrado correctamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } else if ("actualizado".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show"><i class="bi bi-check-circle me-2"></i>Medicamento actualizado correctamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } else if ("eliminado".equals(msg)) { %>
                <div class="alert alert-warning alert-dismissible fade show"><i class="bi bi-exclamation-circle me-2"></i>Medicamento eliminado.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } else if ("lote_ok".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show"><i class="bi bi-check-circle me-2"></i>Lote agregado. El stock se actualizó automáticamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } else if ("duplicado".equals(msg)) { %>
                <div class="alert alert-warning alert-dismissible fade show"><i class="bi bi-exclamation-triangle me-2"></i>Ya existe un medicamento con ese nombre. Usa el botón "Lotes" sobre esa fila para agregarle stock nuevo.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } else if ("error".equals(msg)) { %>
                <div class="alert alert-danger alert-dismissible fade show"><i class="bi bi-exclamation-triangle me-2"></i>Ocurri&#243; un error. Intenta nuevamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } %>

                <div class="d-flex justify-content-end mb-3">
                    <button type="button" class="btn btn-gold" data-bs-toggle="modal" data-bs-target="#modalMedicamento">
                        <i class="bi bi-plus-lg me-1"></i>Nuevo Medicamento
                    </button>
                </div>

                <%-- TABLA --%>
                <%
                    @SuppressWarnings("unchecked")
                    List<Medicamento> listaMedicamentos = (List<Medicamento>) request.getAttribute("listaMedicamentos");
                %>
                <div class="card p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="logo-name mb-0">Listado de Medicamentos</h5>
                        <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;">
                            <%= listaMedicamentos != null ? listaMedicamentos.size() : 0 %> resultados
                        </span>
                    </div>

                    <div class="table-responsive">
                        <table id="tablaMedicamentos" class="table table-hover align-middle">
                            <thead>
                                <tr>
                                    <th>Nombre</th>
                                    <th>Descripci&#243;n</th>
                                    <th>Precio (S/)</th>
                                    <th>Stock</th>
                                    <th>Vencimiento</th>
                                    <th class="text-end">Acciones</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    if (listaMedicamentos != null && !listaMedicamentos.isEmpty()) {
                                        for (Medicamento m : listaMedicamentos) {
                                %>
                                <tr>
                                    <td><div class="fw-semibold"><%= m.getNombre() != null ? m.getNombre() : "-" %></div></td>
                                    <td><small class="text-muted"><%= m.getDescripcion() != null ? m.getDescripcion() : "-" %></small></td>
                                    <td>S/ <%= String.format("%.2f", m.getPrecio()) %></td>
                                    <td>
                                        <% if (m.getStock() < 10) { %>
                                        <span class="badge bg-danger rounded-pill px-3"><%= m.getStock() %></span>
                                        <% } else { %>
                                        <span class="badge bg-success rounded-pill px-3"><%= m.getStock() %></span>
                                        <% } %>
                                    </td>
                                    <td><%= m.getFechaVencimiento() != null ? m.getFechaVencimiento() : "-" %></td>
                                    <td class="text-end">
                                        <div class="d-flex gap-1 justify-content-end">
                                            <button type="button" class="btn btn-sm btn-outline-dark rounded-pill px-2 btn-ver-lotes"
                                                    data-id="<%= m.getIdMedicamento() %>"
                                                    data-nombre="<%= m.getNombre() != null ? m.getNombre().replace("\"", "&quot;") : "" %>"
                                                    title="Ver lotes">
                                                <i class="bi bi-boxes"></i> Lotes
                                            </button>
                                            <button type="button" class="btn btn-sm btn-outline-primary rounded-pill px-2 btn-editar-med"
                                                    data-id="<%= m.getIdMedicamento() %>"
                                                    data-nombre="<%= m.getNombre() != null ? m.getNombre().replace("\"", "&quot;") : "" %>"
                                                    data-desc="<%= m.getDescripcion() != null ? m.getDescripcion().replace("\"", "&quot;") : "" %>"
                                                    data-precio="<%= m.getPrecio() %>"
                                                    data-stock="<%= m.getStock() %>"
                                                    data-vencimiento="<%= m.getFechaVencimiento() != null ? m.getFechaVencimiento() : "" %>"
                                                    title="Editar">
                                                <i class="bi bi-pencil"></i> Editar
                                            </button>
                                            <form action="<%=request.getContextPath()%>/admin/farmacia" method="post" class="d-inline"
                                                  onsubmit="return confirmarAccion(this, '¿Eliminar este medicamento?');">
                                                <input type="hidden" name="action" value="eliminar">
                                                <input type="hidden" name="id" value="<%= m.getIdMedicamento() %>">
                                                <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-2" title="Eliminar">
                                                    <i class="bi bi-trash"></i>
                                                </button>
                                            </form>
                                        </div>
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

            </div>

            <footer class="py-4 text-center border-top mt-3">
                <small class="text-muted">&copy; 2026 Cl&#237;nica UPN — Panel Administrativo</small>
            </footer>
        </div>

        <%-- MODAL NUEVO / EDITAR MEDICAMENTO --%>
        <div class="modal fade" id="modalMedicamento" tabindex="-1" aria-labelledby="modalMedicamentoLabel" aria-hidden="true">
            <div class="modal-dialog">
                <div class="modal-content">
                    <form action="<%=request.getContextPath()%>/admin/farmacia" method="post">
                        <input type="hidden" name="action" id="formAction" value="insertar">
                        <input type="hidden" name="idMedicamento" id="formIdMedicamento">
                        <div class="modal-header">
                            <h5 class="modal-title logo-name" id="modalMedicamentoLabel">Nuevo Medicamento</h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                        </div>
                        <div class="modal-body">
                            <div class="mb-3">
                                <label class="form-label fw-semibold small">Nombre</label>
                                <input type="text" name="nombre" id="formNombre" class="form-control rounded-3" required autocomplete="off">
                                <div id="sugerenciasNombre" class="small mt-1"></div>
                            </div>
                            <div class="mb-3">
                                <label class="form-label fw-semibold small">Descripci&#243;n</label>
                                <textarea name="descripcion" id="formDescripcion" class="form-control rounded-3" rows="3"></textarea>
                            </div>
                            <div class="mb-3">
                                <label class="form-label fw-semibold small">Precio (S/)</label>
                                <input type="number" name="precio" id="formPrecio" class="form-control rounded-3" step="0.01" min="0" required>
                            </div>
                            <div id="bloqueLoteInicial">
                                <hr>
                                <p class="small text-muted mb-2"><i class="bi bi-boxes me-1"></i>Lote inicial (primer ingreso de stock)</p>
                                <div class="row g-3">
                                    <div class="col-md-6">
                                        <label class="form-label fw-semibold small">Stock</label>
                                        <input type="number" name="stock" id="formStock" class="form-control rounded-3" min="0">
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label fw-semibold small">Fecha de Vencimiento</label>
                                        <input type="date" name="fechaVencimiento" id="formFechaVencimiento" class="form-control rounded-3">
                                    </div>
                                </div>
                            </div>
                            <div id="avisoEditarLote" class="alert alert-light border small mb-0" style="display:none;">
                                El stock y el vencimiento ahora se gestionan por lote — usa el botón <i class="bi bi-boxes"></i> "Lotes" para agregar nuevo stock.
                            </div>
                        </div>
                        <div class="modal-footer">
                            <button type="button" class="btn btn-outline-secondary me-auto" onclick="llenarDatosPrueba()" title="Solo para pruebas">
                                <i class="bi bi-magic me-1"></i>Datos de prueba
                            </button>
                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                            <button type="submit" class="btn btn-gold">
                                <i class="bi bi-check2-circle me-1"></i>Guardar
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>

        <%-- MODAL VER / AGREGAR LOTES --%>
        <div class="modal fade" id="modalLotes" tabindex="-1" aria-hidden="true">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title logo-name">Lotes de <span id="loteMedNombre"></span></h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                    </div>
                    <div class="modal-body">
                        <div class="table-responsive mb-4">
                            <table class="table table-sm align-middle">
                                <thead>
                                    <tr><th>Lote</th><th>Cantidad</th><th>Vencimiento</th><th>Ingreso</th></tr>
                                </thead>
                                <tbody id="tablaLotesBody">
                                    <tr><td colspan="4" class="text-center text-muted small">Cargando...</td></tr>
                                </tbody>
                            </table>
                        </div>
                        <hr>
                        <p class="small text-muted mb-2"><i class="bi bi-box-seam me-1"></i>Registrar nuevo ingreso de stock</p>
                        <form action="<%=request.getContextPath()%>/admin/farmacia" method="post">
                            <input type="hidden" name="action" value="agregarLote">
                            <input type="hidden" name="idMedicamento" id="loteIdMedicamento">
                            <div class="row g-3">
                                <div class="col-md-6">
                                    <label class="form-label fw-semibold small">Cantidad</label>
                                    <input type="number" name="cantidad" id="loteCantidad" class="form-control rounded-3" min="1" required>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label fw-semibold small">Vencimiento</label>
                                    <input type="date" name="fechaVencimiento" id="loteFechaVencimiento" class="form-control rounded-3" required>
                                </div>
                            </div>
                            <div class="d-flex justify-content-between mt-3">
                                <button type="button" class="btn btn-outline-secondary btn-sm" onclick="llenarDatosPruebaLote()" title="Solo para pruebas">
                                    <i class="bi bi-magic me-1"></i>Datos de prueba
                                </button>
                                <button type="submit" class="btn btn-gold">
                                    <i class="bi bi-plus-lg me-1"></i>Agregar lote
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>

        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
        <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                new DataTable('#tablaMedicamentos', {
                    language: window.CLINICA_DT_ES
                });
            });

            let temporizadorBusqueda = null;
            document.getElementById('formNombre').addEventListener('input', function () {
                const texto = this.value.trim();
                const caja = document.getElementById('sugerenciasNombre');
                clearTimeout(temporizadorBusqueda);
                if (texto.length < 2) {
                    caja.innerHTML = '';
                    return;
                }
                temporizadorBusqueda = setTimeout(async function () {
                    const r = await fetch('<%=request.getContextPath()%>/admin/farmacia?action=buscar&q=' + encodeURIComponent(texto));
                    const coincidencias = await r.json();
                    if (!Array.isArray(coincidencias) || !coincidencias.length) {
                        caja.replaceChildren();
                        return;
                    }
                    caja.replaceChildren();
                    const bloque = document.createElement('div');
                    bloque.className = 'p-2';
                    bloque.style.cssText = 'background:rgba(196,136,10,.08); border-radius:8px;';
                    const etiqueta = document.createElement('span');
                    etiqueta.className = 'text-muted';
                    etiqueta.textContent = 'Ya existen: ';
                    bloque.appendChild(etiqueta);
                    coincidencias.forEach(function (m) {
                        const badge = document.createElement('span');
                        badge.className = 'badge rounded-pill me-1';
                        badge.style.cssText = 'background:rgba(13,31,60,.08); color:#0d1f3c;';
                        badge.textContent = String(m.nombre ?? '') + ' (stock ' + String(m.stock ?? '') + ')';
                        bloque.appendChild(badge);
                    });
                    caja.appendChild(bloque);
                }, 300);
            });

            function mostrarCamposLote(esNuevo) {
                document.getElementById('bloqueLoteInicial').style.display = esNuevo ? '' : 'none';
                document.getElementById('avisoEditarLote').style.display = esNuevo ? 'none' : '';
                document.getElementById('formStock').required = esNuevo;
                document.getElementById('formFechaVencimiento').required = esNuevo;
            }

            document.addEventListener('DOMContentLoaded', function () {
                document.querySelectorAll('.btn-ver-lotes').forEach(function (btn) {
                    btn.addEventListener('click', async function () {
                        var ds = this.dataset;
                        document.getElementById('loteMedNombre').textContent = ds.nombre;
                        document.getElementById('loteIdMedicamento').value = ds.id;
                        var tbody = document.getElementById('tablaLotesBody');
                        tbody.innerHTML = '<tr><td colspan="4" class="text-center text-muted small">Cargando...</td></tr>';
                        new bootstrap.Modal(document.getElementById('modalLotes')).show();

                        const r = await fetch('<%=request.getContextPath()%>/admin/farmacia?action=lotes&idMedicamento=' + ds.id);
                        const lotes = await r.json();
                        if (!Array.isArray(lotes) || !lotes.length) {
                            tbody.replaceChildren();
                            const row = document.createElement('tr');
                            const cell = document.createElement('td');
                            cell.colSpan = 4;
                            cell.className = 'text-center text-muted small';
                            cell.textContent = 'Sin lotes registrados.';
                            row.appendChild(cell);
                            tbody.appendChild(row);
                            return;
                        }
                        tbody.replaceChildren();
                        lotes.forEach(function (l) {
                            const row = document.createElement('tr');
                            [l.numeroLote, l.cantidad, l.fechaVencimiento, l.fechaIngreso].forEach(function (value, index) {
                                const cell = document.createElement('td');
                                const content = index === 0 || index > 1 ? document.createElement('small') : cell;
                                content.textContent = value == null ? '' : String(value);
                                if (content !== cell) cell.appendChild(content);
                                row.appendChild(cell);
                            });
                            tbody.appendChild(row);
                        });
                    });
                });
            });

            document.getElementById('modalMedicamento').addEventListener('hidden.bs.modal', function () {
                document.getElementById('modalMedicamentoLabel').textContent = 'Nuevo Medicamento';
                document.getElementById('formAction').value = 'insertar';
                document.getElementById('formIdMedicamento').value = '';
                document.getElementById('formNombre').value = '';
                document.getElementById('formDescripcion').value = '';
                document.getElementById('formPrecio').value = '';
                document.getElementById('formStock').value = '';
                document.getElementById('formFechaVencimiento').value = '';
                document.getElementById('sugerenciasNombre').innerHTML = '';
                mostrarCamposLote(true);
            });

            async function llenarDatosPrueba() {
                const r = await fetch('<%=request.getContextPath()%>/generarDatosPrueba?tipo=medicamento');
                const d = await r.json();
                document.getElementById('formNombre').value = d.nombre;
                document.getElementById('formDescripcion').value = d.descripcion;
                document.getElementById('formPrecio').value = d.precio;
                if (!document.getElementById('bloqueLoteInicial').style.display.includes('none')) {
                    document.getElementById('formStock').value = d.stock;
                    document.getElementById('formFechaVencimiento').value = d.fechaVencimiento;
                }
            }

            function llenarDatosPruebaLote() {
                document.getElementById('loteCantidad').value = 20 + Math.floor(Math.random() * 180);
                const meses = 6 + Math.floor(Math.random() * 18);
                const fecha = new Date();
                fecha.setMonth(fecha.getMonth() + meses);
                document.getElementById('loteFechaVencimiento').value = fecha.toISOString().split('T')[0];
            }
        </script>
    <script src="<%=request.getContextPath()%>/js/medicamento-edicion.js?v=1"></script></body>
</html>
