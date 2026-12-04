<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="pe.edu.clases.Medicamento"%>

<%@ include file="/farmaceutico/security.jsp" %>

<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <title>Venta Directa — Farmacia</title>
        <style>
            .metodo-pago-card {
                position: relative;
                border: 2px solid rgba(13,31,60,.1);
                border-radius: 16px;
                padding: 20px 8px 16px;
                text-align: center;
                cursor: pointer;
                color: var(--navy, #0d1f3c);
                background: #fff;
                transition: border-color .15s, background-color .15s, transform .1s, box-shadow .15s;
            }
            .metodo-pago-card:hover {
                border-color: rgba(196,136,10,.4);
                transform: translateY(-2px);
                box-shadow: 0 6px 16px rgba(13,31,60,.08);
            }
            .metodo-pago-card .metodo-icono {
                width: 48px; height: 48px;
                border-radius: 50%;
                display: flex; align-items: center; justify-content: center;
                margin: 0 auto 10px;
                font-size: 1.35rem;
                background: rgba(13,31,60,.06);
                color: var(--navy, #0d1f3c);
                transition: background-color .15s, color .15s;
            }
            .metodo-pago-card .metodo-nombre { font-size: .85rem; font-weight: 600; }
            .metodo-pago-card .metodo-check {
                position: absolute; top: 8px; right: 10px;
                color: var(--gold, #c4880a);
                font-size: 1.1rem;
                opacity: 0;
                transition: opacity .15s;
            }
            .metodo-pago-card.selected {
                border-color: var(--gold, #c4880a);
                background: rgba(196,136,10,.06);
                box-shadow: 0 6px 16px rgba(196,136,10,.15);
            }
            .metodo-pago-card.selected .metodo-icono {
                background: var(--gold, #c4880a);
                color: #fff;
            }
            .metodo-pago-card.selected .metodo-check { opacity: 1; }

            .btn-agregar-med {
                width: 100%;
                border: 2px dashed rgba(13,31,60,.2);
                border-radius: 14px;
                background: rgba(13,31,60,.02);
                color: var(--navy, #0d1f3c);
                padding: 12px;
                font-weight: 600;
                font-size: .9rem;
                transition: border-color .15s, background-color .15s, color .15s;
            }
            .btn-agregar-med:hover {
                border-color: var(--gold, #c4880a);
                background: rgba(196,136,10,.06);
                color: var(--gold, #c4880a);
            }

            @keyframes vdFadeInUp {
                from { opacity: 0; transform: translateY(8px); }
                to   { opacity: 1; transform: translateY(0); }
            }
            .vd-anim { animation: vdFadeInUp .25s ease; }

            #vdTotal { transition: transform .2s ease, color .2s ease; display: inline-block; }
            #vdTotal.vd-pulso { transform: scale(1.12); color: #198754; }

            .vd-med-row {
                animation: vdFadeInUp .2s ease;
            }
            .vd-med-row.vd-saliendo {
                animation: vdFadeInUp .15s ease reverse;
                opacity: 0;
            }

            .gw-panel { animation: vdFadeInUp .2s ease; }

            #resultadoDni .vd-tarjeta-paciente {
                display: flex; align-items: center; gap: 10px;
                background: rgba(25,135,84,.08);
                border: 1px solid rgba(25,135,84,.2);
                border-radius: 12px;
                padding: 8px 12px;
            }
            #resultadoDni .vd-avatar-paciente {
                width: 34px; height: 34px; border-radius: 50%;
                background: #198754; color: #fff;
                display: flex; align-items: center; justify-content: center;
                font-weight: 700; font-size: .85rem; flex-shrink: 0;
            }

            .metodo-pago-card { user-select: none; }
            .metodo-pago-card:active { transform: scale(.97); }

            #dniPaciente:focus { border-color: var(--gold, #c4880a); box-shadow: 0 0 0 .2rem rgba(196,136,10,.15); }
        </style>
    </head>
    <body>

        <%@ include file="barraFarmaceutico.jsp" %>

        <div class="main-content">

            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Venta Directa</h1>
                    <p class="mb-0 opacity-75">Medicamentos de venta libre, sin receta médica</p>
                </div>
            </section>

            <%
                String msg = request.getParameter("msg");
                String idVentaOk = request.getParameter("idVenta");
                @SuppressWarnings("unchecked")
                List<Medicamento> listaMedicamentos = (List<Medicamento>) request.getAttribute("listaMedicamentos");
            %>

            <div class="container pb-5" style="max-width:800px;">

                <%-- MENSAJES --%>
                <% if ("ok".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show d-flex align-items-center">
                    <div class="me-auto"><i class="bi bi-check-circle me-2"></i>Venta registrada correctamente.</div>
                    <% if (idVentaOk != null) { %>
                    <button type="button" class="btn btn-gold btn-sm rounded-pill ms-3 flex-shrink-0" onclick="abrirModalComprobante('<%= idVentaOk %>')">
                        <i class="bi bi-file-earmark-pdf me-1"></i>Generar Comprobante
                    </button>
                    <% } %>
                    <button type="button" class="btn-close ms-2" data-bs-dismiss="alert"></button>
                </div>
                <% } else if ("error".equals(msg)) { %>
                <div class="alert alert-danger alert-dismissible fade show"><i class="bi bi-exclamation-triangle me-2"></i>Ocurri&#243; un error. Verifica el stock disponible e intenta de nuevo.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } %>

                <div class="card p-4">
                    <h5 class="logo-name mb-3"><i class="bi bi-cart-plus me-2"></i>Buscar Paciente</h5>
                    <p class="text-muted small mb-3">Busca al paciente por DNI y despacha directo — para medicamentos de venta libre que no necesitan receta médica.</p>

                    <div class="row g-2 mb-3">
                        <div class="col-md-6">
                            <label class="form-label fw-semibold small">DNI del paciente</label>
                            <input type="text" id="dniPaciente" class="form-control rounded-3" maxlength="8"
                                   placeholder="Ej: 80123456" autocomplete="off" autofocus>
                            <div id="resultadoDni" class="small mt-2"></div>
                        </div>
                    </div>

                    <form id="formVentaDirecta" action="<%=request.getContextPath()%>/farmaceutico/ventaDirecta" method="post" style="display:none;"
                          onsubmit="if (!document.getElementById('vdMetodoPago').value) { avisoPersonalizado('Elige un método de pago.'); return false; }">
                        <input type="hidden" name="idPaciente" id="vdIdPaciente">

                        <hr>

                        <div class="p-3 rounded-3 mb-3" style="background:rgba(13,31,60,.04);">
                            <div class="fw-semibold small mb-0"><i class="bi bi-person-check me-1"></i>Paciente: <span id="vdNombrePaciente" style="color:var(--gold);"></span></div>
                        </div>

                        <h6 class="fw-semibold mb-2" style="color:var(--navy);">Medicamentos</h6>
                        <div class="table-responsive mb-3">
                            <table class="table align-middle" id="tablaVentaDirecta">
                                <thead>
                                    <tr>
                                        <th>Medicamento</th>
                                        <th style="width:120px;">Cantidad</th>
                                        <th style="width:60px;"></th>
                                    </tr>
                                </thead>
                                <tbody id="tbodyVentaDirecta">
                                    <tr id="vdFila_0">
                                        <td>
                                            <select name="idMedicamento" class="form-select rounded-3 vd-select-med" required onchange="vdRecalcularTotal()">
                                                <option value="">-- Seleccionar --</option>
                                                <% if (listaMedicamentos != null) {
                                                        for (Medicamento m : listaMedicamentos) { %>
                                                <option value="<%= m.getIdMedicamento() %>" data-stock="<%= m.getStock() %>" data-precio="<%= m.getPrecio() %>">
                                                    <%= m.getNombre() %> — S/ <%= String.format("%.2f", m.getPrecio()) %> (stock: <%= m.getStock() %>)
                                                </option>
                                                <%      }
                                                    } %>
                                            </select>
                                        </td>
                                        <td><input type="number" name="cantidad" class="form-control rounded-3 vd-input-cant" min="1" value="1" required oninput="vdRecalcularTotal()"></td>
                                        <td>
                                            <button type="button" class="btn btn-sm btn-outline-danger rounded-pill" onclick="vdEliminarFila(0)" title="Quitar">
                                                <i class="bi bi-trash"></i>
                                            </button>
                                        </td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                        <button type="button" class="btn-agregar-med mb-4" onclick="vdAgregarFila()">
                            <i class="bi bi-plus-circle me-1"></i>Agregar otro medicamento
                        </button>

                        <%-- TOTAL EN VIVO --%>
                        <div class="d-flex justify-content-between align-items-center p-3 rounded-3 mb-4"
                             style="background:rgba(13,31,60,.04);">
                            <span class="fw-semibold" style="color:var(--navy);">Total a cobrar</span>
                            <span class="fs-4 fw-bold" id="vdTotal" style="color:var(--gold);">S/ 0.00</span>
                        </div>

                        <%-- PASARELA DE PAGO --%>
                        <h6 class="fw-semibold mb-3" style="color:var(--navy);"><i class="bi bi-credit-card-2-front me-2" style="color:var(--gold);"></i>Método de pago</h6>
                        <input type="hidden" name="metodoPago" id="vdMetodoPago">
                        <div class="row g-3 mb-3">
                            <div class="col-4">
                                <div class="metodo-pago-card" data-valor="EFECTIVO" onclick="vdElegirMetodo(this)">
                                    <i class="bi bi-check-circle-fill metodo-check"></i>
                                    <div class="metodo-icono"><i class="bi bi-cash-coin"></i></div>
                                    <div class="metodo-nombre">Efectivo</div>
                                </div>
                            </div>
                            <div class="col-4">
                                <div class="metodo-pago-card" data-valor="TARJETA" onclick="vdElegirMetodo(this)">
                                    <i class="bi bi-check-circle-fill metodo-check"></i>
                                    <div class="metodo-icono"><i class="bi bi-credit-card"></i></div>
                                    <div class="metodo-nombre">Tarjeta</div>
                                </div>
                            </div>
                            <div class="col-4">
                                <div class="metodo-pago-card" data-valor="YAPE" onclick="vdElegirMetodo(this)">
                                    <i class="bi bi-check-circle-fill metodo-check"></i>
                                    <div class="metodo-icono"><i class="bi bi-phone"></i></div>
                                    <div class="metodo-nombre">Yape / Plin</div>
                                </div>
                            </div>
                        </div>

                        <%-- MINI-PASARELA SEGÚN EL MÉTODO ELEGIDO --%>
                        <div id="vd-gw-efectivo" class="gw-panel mb-4" style="display:none;">
                            <div class="p-3 rounded-3 text-center" style="background:rgba(25,135,84,.08); border:1px solid rgba(25,135,84,.2);">
                                <i class="bi bi-cash-stack text-success fs-3 d-block mb-2"></i>
                                <p class="mb-0 small">Cobra <strong id="vd-efectivo-monto">S/ 0.00</strong> en efectivo al paciente antes de entregar los medicamentos.</p>
                            </div>
                        </div>

                        <div id="vd-gw-tarjeta" class="gw-panel mb-4" style="display:none;">
                            <div class="p-3 rounded-3" style="background:#fff; border:1px solid rgba(13,31,60,.1);">
                                <div class="mb-2">
                                    <input type="text" class="form-control rounded-3" placeholder="Número de tarjeta" maxlength="19" oninput="vdFormatCard(this)">
                                </div>
                                <div class="row g-2 mb-2">
                                    <div class="col-6"><input type="text" class="form-control rounded-3" placeholder="MM/AA" maxlength="5"></div>
                                    <div class="col-6"><input type="text" class="form-control rounded-3" placeholder="CVV" maxlength="3"></div>
                                </div>
                                <input type="text" class="form-control rounded-3" placeholder="Nombre en la tarjeta">
                                <div class="text-muted small mt-2"><i class="bi bi-lock-fill me-1"></i>Cobro con POS — S/ <span id="vd-tarjeta-monto">0.00</span></div>
                            </div>
                        </div>

                        <div id="vd-gw-yape" class="gw-panel mb-4" style="display:none;">
                            <div class="rounded-3 p-3 text-center" style="background:#f0ecf8; border:2px dashed #6f42c1;">
                                <div style="font-size:2.5rem;">📱</div>
                                <div class="fw-semibold" style="color:#4b2c8f;">Clínica UPN — Farmacia</div>
                                <div class="small text-muted">Yape/Plin: <strong>987 654 321</strong></div>
                                <div class="fw-bold fs-5 mt-1">S/ <span id="vd-yape-monto">0.00</span></div>
                            </div>
                        </div>

                        <button type="submit" class="btn btn-gold w-100 py-2">
                            <i class="bi bi-cart-check me-1"></i>Registrar Venta
                        </button>
                    </form>
                </div>

                <div class="text-center mt-4">
                    <a href="<%=request.getContextPath()%>/farmaceutico/ventas" class="text-muted small">
                        <i class="bi bi-arrow-left me-1"></i>Ir a Recetas Pendientes / Historial de Ventas
                    </a>
                </div>

            </div>

            <footer class="py-4 text-center border-top mt-3">
                <small class="text-muted">&copy; 2026 Cl&#237;nica UPN — Panel de Farmacia</small>
            </footer>
        </div>

        <%-- MODAL COMPROBANTE --%>
        <div class="modal fade" id="modalComprobante" tabindex="-1" aria-labelledby="modalComprobanteLabel" aria-hidden="true">
            <div class="modal-dialog">
                <div class="modal-content">
                    <form action="<%=request.getContextPath()%>/farmaceutico/ventaDirecta" method="post">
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
                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cerrar</button>
                            <button type="submit" class="btn btn-gold">
                                <i class="bi bi-file-earmark-pdf me-1"></i>Generar Comprobante
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>

        <script>
            var vdOpcionesMedicamentos = document.querySelector('#vdFila_0 select').innerHTML;
            var vdContador = 1;
            function vdAgregarFila() {
                var idx = vdContador++;
                var tr = document.createElement('tr');
                tr.id = 'vdFila_' + idx;
                tr.className = 'vd-med-row';
                tr.innerHTML = '<td><select name="idMedicamento" class="form-select rounded-3 vd-select-med" required onchange="vdRecalcularTotal()">' + vdOpcionesMedicamentos + '</select></td>'
                        + '<td><input type="number" name="cantidad" class="form-control rounded-3 vd-input-cant" min="1" value="1" required oninput="vdRecalcularTotal()"></td>'
                        + '<td><button type="button" class="btn btn-sm btn-outline-danger rounded-pill" onclick="vdEliminarFila(' + idx + ')" title="Quitar"><i class="bi bi-trash"></i></button></td>';
                document.getElementById('tbodyVentaDirecta').appendChild(tr);
            }
            function vdEliminarFila(idx) {
                var filas = document.getElementById('tbodyVentaDirecta').getElementsByTagName('tr');
                if (filas.length <= 1) { avisoPersonalizado('Debe haber al menos un medicamento.'); return; }
                var fila = document.getElementById('vdFila_' + idx);
                if (!fila) return;
                fila.classList.add('vd-saliendo');
                setTimeout(function () {
                    fila.remove();
                    vdRecalcularTotal();
                }, 140);
            }

            function vdRecalcularTotal() {
                var total = 0;
                document.querySelectorAll('#tbodyVentaDirecta tr').forEach(function (fila) {
                    var sel = fila.querySelector('.vd-select-med');
                    var cant = fila.querySelector('.vd-input-cant');
                    if (!sel || !cant || !sel.value) return;
                    var precio = parseFloat(sel.options[sel.selectedIndex].dataset.precio || 0);
                    var c = parseInt(cant.value || 0, 10);
                    total += precio * c;
                });
                var totalStr = total.toFixed(2);
                var elTotal = document.getElementById('vdTotal');
                elTotal.textContent = 'S/ ' + totalStr;
                elTotal.classList.remove('vd-pulso');
                void elTotal.offsetWidth; // reinicia la animacion aunque se repita el mismo valor
                elTotal.classList.add('vd-pulso');
                document.getElementById('vd-efectivo-monto').textContent = 'S/ ' + totalStr;
                document.getElementById('vd-tarjeta-monto').textContent = totalStr;
                document.getElementById('vd-yape-monto').textContent = totalStr;
            }

            function vdElegirMetodo(el) {
                document.querySelectorAll('#formVentaDirecta .metodo-pago-card').forEach(c => c.classList.remove('selected'));
                el.classList.add('selected');
                document.getElementById('vdMetodoPago').value = el.dataset.valor;

                // Muestra la mini-pasarela correspondiente al metodo elegido,
                // en vez de solo marcar la tarjeta como seleccionada.
                document.querySelectorAll('.gw-panel').forEach(p => p.style.display = 'none');
                var panelId = el.dataset.valor === 'EFECTIVO' ? 'vd-gw-efectivo'
                        : el.dataset.valor === 'TARJETA' ? 'vd-gw-tarjeta' : 'vd-gw-yape';
                var panel = document.getElementById(panelId);
                panel.style.display = 'block';
                panel.classList.remove('gw-panel');
                void panel.offsetWidth;
                panel.classList.add('gw-panel');
            }

            function vdFormatCard(input) {
                var v = input.value.replace(/\D/g, '').substring(0, 16);
                input.value = v.replace(/(.{4})/g, '$1 ').trim();
            }

            function abrirModalComprobante(idVenta) {
                document.getElementById('compIdVenta').value = idVenta;
                document.getElementById('compVentaInfo').textContent = 'seleccionada';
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
            // o el DNI (RENIEC) segun el tipo de comprobante elegido — antes
            // ese campo era texto libre, sin forma de saber si el documento
            // existia o si el nombre puesto era el real.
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

            <% if (idVentaOk != null) { %>
            // Abre el modal de comprobante automaticamente apenas se
            // completa la venta, para no depender de que el farmaceutico
            // se acuerde de hacerlo despues desde otra pantalla.
            document.addEventListener('DOMContentLoaded', function () {
                abrirModalComprobante('<%= idVentaOk %>');
            });
            <% } %>

            var timerDni = null;
            document.getElementById('dniPaciente').addEventListener('input', function () {
                var dni = this.value.trim();
                var caja = document.getElementById('resultadoDni');
                clearTimeout(timerDni);
                document.getElementById('formVentaDirecta').style.display = 'none';
                if (dni.length < 6) { caja.innerHTML = ''; return; }
                timerDni = setTimeout(async function () {
                    caja.innerHTML = '<span class="text-muted"><span class="spinner-border spinner-border-sm me-1" style="width:.8rem;height:.8rem;"></span>Buscando...</span>';
                    const r = await fetch('<%=request.getContextPath()%>/farmaceutico/ventaDirecta?action=buscarDni&dni=' + encodeURIComponent(dni));
                    const d = await r.json();
                    if (!d.encontrado) {
                        caja.innerHTML = '<span class="text-danger vd-anim"><i class="bi bi-x-circle me-1"></i>No se encontró un paciente con ese DNI.</span>';
                        document.getElementById('formVentaDirecta').style.display = 'none';
                        return;
                    }
                    var nombrePaciente = String(d.nombre ?? '');
                    var iniciales = nombrePaciente.trim().split(/\s+/).slice(0, 2).map(function (p) { return p[0]; }).join('').toUpperCase();
                    caja.replaceChildren();
                    var tarjeta = document.createElement('div');
                    tarjeta.className = 'vd-tarjeta-paciente vd-anim';
                    var avatar = document.createElement('div');
                    avatar.className = 'vd-avatar-paciente';
                    avatar.textContent = iniciales;
                    var datosPaciente = document.createElement('div');
                    var icono = document.createElement('i');
                    icono.className = 'bi bi-check-circle-fill text-success me-1';
                    var nombre = document.createElement('strong');
                    nombre.textContent = nombrePaciente;
                    datosPaciente.append(icono, nombre);
                    tarjeta.append(avatar, datosPaciente);
                    caja.appendChild(tarjeta);
                    document.getElementById('vdIdPaciente').value = d.idPaciente;
                    document.getElementById('vdNombrePaciente').textContent = nombrePaciente;
                    var form = document.getElementById('formVentaDirecta');
                    form.style.display = 'block';
                    form.classList.remove('vd-anim');
                    void form.offsetWidth;
                    form.classList.add('vd-anim');
                }, 400);
            });
        </script>
    </body>
</html>
