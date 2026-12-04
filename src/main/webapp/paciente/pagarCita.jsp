<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ include file="/paciente/security.jsp" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <%@ include file="/bootstrap.jsp" %>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <title>Pagar Cita — Clínica UPN</title>
</head>
<body style="background:linear-gradient(135deg,#f8f9fa 0%,#e8edf5 100%); min-height:100vh;">
    <%@ include file="barraPaciente.jsp" %>
    <div class="main-content d-flex align-items-center justify-content-center py-5">
        <%
            // Estos datos vienen de CitaPacienteServlet — la cita todavia NO
            // existe en la BD en este punto. Recien se crea cuando el
            // paciente elige y confirma un metodo de pago (ver
            // PagarCitaServlet), asi que hay que reenviar todo lo necesario
            // en los 3 formularios de abajo.
            String idPersonalMedicoStr = request.getParameter("idPersonalMedico");
            String fechaStr  = request.getParameter("fecha");
            String horaStr   = request.getParameter("hora");
            String direccionStr = request.getParameter("direccion");
            String montoStr  = request.getParameter("monto");
            String tipoCita  = request.getParameter("tipoCita");
            if (tipoCita == null) tipoCita = "Presencial";
            double monto = 50.00;
            try { monto = Double.parseDouble(montoStr); } catch(Exception e){}
        %>

        <div class="container" style="max-width:520px;">

            <% if ("datosTarjeta".equals(request.getParameter("msg"))) { %>
            <div class="alert alert-danger rounded-3 mb-3">
                <i class="bi bi-exclamation-triangle me-2"></i>Completa correctamente los datos de la tarjeta antes de pagar.
            </div>
            <% } %>

            <%-- RESUMEN CITA --%>
            <div class="card p-4 mb-4 text-center" style="border-top:4px solid var(--gold);">
                <div style="width:64px;height:64px;border-radius:50%;background:linear-gradient(135deg,#0d1f3c,#1a3a6b);display:flex;align-items:center;justify-content:center;margin:0 auto 16px;font-size:1.8rem;">
                    🏥
                </div>
                <h4 class="logo-name mb-1">Pago de Cita Médica</h4>
                <p class="text-muted small mb-3">Clínica UPN — Portal de Pacientes</p>
                <div class="d-flex justify-content-between align-items-center px-3 py-2 rounded-3 mb-2" style="background:rgba(13,31,60,.05);">
                    <span class="small text-muted">Tipo de cita</span>
                    <span class="badge rounded-pill px-3" style="background:rgba(196,136,10,.15);color:var(--gold);">
                        <i class="bi <%= "Domicilio".equals(tipoCita) ? "bi-house-door" : "Ambulancia".equals(tipoCita) ? "bi-truck" : "bi-hospital" %> me-1"></i><%= tipoCita %>
                    </span>
                </div>
                <div class="d-flex justify-content-between align-items-center px-3 py-2 rounded-3" style="background:rgba(13,31,60,.05);">
                    <span class="small text-muted">Monto a pagar</span>
                    <span class="fw-bold fs-4" style="color:var(--navy);">S/ <%= String.format("%.2f", monto) %></span>
                </div>
            </div>

            <%-- MÉTODOS DE PAGO --%>
            <div class="card p-4">
                <h5 class="fw-semibold mb-4" style="color:var(--navy);">
                    <i class="bi bi-credit-card-2-front me-2" style="color:var(--gold);"></i>Elige tu método de pago
                </h5>
                <div class="alert alert-info small" role="note">Demostraci&oacute;n: no se realiza ning&uacute;n cargo bancario. Tarjeta y Yape/Plin registran un resultado simulado.</div>

                <div class="alert alert-info small" role="note">Modo demostración: no se realiza ningún cargo bancario. Tarjeta y Yape/Plin registran un resultado simulado.</div>
                <%-- TARJETA --%>
                <div class="border rounded-3 p-3 mb-3" style="cursor:pointer;" onclick="mostrar('tarjeta')" id="btn-tarjeta">
                    <div class="d-flex align-items-center gap-3">
                        <div style="width:44px;height:44px;border-radius:12px;background:rgba(13,110,253,.1);display:flex;align-items:center;justify-content:center;">
                            <i class="bi bi-credit-card" style="font-size:1.3rem;color:#084298;"></i>
                        </div>
                        <div>
                            <div class="fw-semibold">Tarjeta de crédito / débito</div>
                            <div class="small text-muted">Visa, Mastercard, American Express</div>
                        </div>
                        <i class="bi bi-chevron-right ms-auto text-muted"></i>
                    </div>
                    <div id="form-tarjeta" style="display:none;" class="mt-3">
                        <form action="<%=request.getContextPath()%>/paciente/pagarCita" method="post">
                            <input type="hidden" name="idPersonalMedico" value="<%= idPersonalMedicoStr %>">
                            <input type="hidden" name="fecha" value="<%= fechaStr %>">
                            <input type="hidden" name="hora" value="<%= horaStr %>">
                            <input type="hidden" name="tipoCita" value="<%= tipoCita %>">
                            <input type="hidden" name="direccion" value="<%= direccionStr != null ? direccionStr : "" %>">
                            <input type="hidden" name="monto" value="<%= monto %>">
                            <input type="hidden" name="metodoPago" value="Tarjeta">
                            <div class="mb-2">
                                <input type="text" name="numeroTarjeta" class="form-control" placeholder="Número de tarjeta"
                                       maxlength="19" minlength="19" oninput="formatCard(this)"
                                       pattern="[0-9]{4} [0-9]{4} [0-9]{4} [0-9]{4}"
                                       title="Ingresa los 16 dígitos de la tarjeta" required>
                            </div>
                            <div class="row g-2 mb-2">
                                <div class="col-6"><input type="text" name="vencimientoTarjeta" class="form-control" placeholder="MM/AA"
                                       maxlength="5" pattern="(0[1-9]|1[0-2])/[0-9]{2}" title="Formato MM/AA" oninput="formatVencimiento(this)" required></div>
                                <div class="col-6"><input type="text" name="cvvTarjeta" class="form-control" placeholder="CVV"
                                       maxlength="3" minlength="3" pattern="[0-9]{3}" inputmode="numeric" title="3 dígitos" required></div>
                            </div>
                            <div class="mb-3"><input type="text" name="nombreTarjeta" class="form-control" placeholder="Nombre en la tarjeta" required></div>
                            <button type="submit" class="btn btn-gold w-100">
                                <i class="bi bi-lock-fill me-1"></i>Pagar S/ <%= String.format("%.2f", monto) %> de forma segura
                            </button>
                        </form>
                    </div>
                </div>

                <%-- YAPE / PLIN --%>
                <div class="border rounded-3 p-3 mb-3" style="cursor:pointer;" onclick="mostrar('yape')" id="btn-yape">
                    <div class="d-flex align-items-center gap-3">
                        <div style="width:44px;height:44px;border-radius:12px;background:rgba(111,66,193,.1);display:flex;align-items:center;justify-content:center;">
                            <i class="bi bi-phone" style="font-size:1.3rem;color:#4b2c8f;"></i>
                        </div>
                        <div>
                            <div class="fw-semibold">Yape / Plin</div>
                            <div class="small text-muted">Pago desde tu celular al instante</div>
                        </div>
                        <i class="bi bi-chevron-right ms-auto text-muted"></i>
                    </div>
                    <div id="form-yape" style="display:none;" class="mt-3 text-center">
                        <div class="rounded-3 p-3 mb-3" style="background:#f0ecf8;border:2px dashed #4b2c8f;">
                            <div style="font-size:3rem;">📱</div>
                            <div class="fw-semibold mt-1" style="color:#4b2c8f;">Clínica UPN</div>
                            <div class="small text-muted">Yape/Plin: <strong>987 654 321</strong></div>
                            <div class="fw-bold fs-5 mt-1">S/ <%= String.format("%.2f", monto) %></div>
                            <div class="small text-muted mt-1">Monto exacto</div>
                        </div>
                        <form action="<%=request.getContextPath()%>/paciente/pagarCita" method="post">
                            <input type="hidden" name="idPersonalMedico" value="<%= idPersonalMedicoStr %>">
                            <input type="hidden" name="fecha" value="<%= fechaStr %>">
                            <input type="hidden" name="hora" value="<%= horaStr %>">
                            <input type="hidden" name="tipoCita" value="<%= tipoCita %>">
                            <input type="hidden" name="direccion" value="<%= direccionStr != null ? direccionStr : "" %>">
                            <input type="hidden" name="monto" value="<%= monto %>">
                            <input type="hidden" name="metodoPago" value="Yape/Plin">
                            <button type="submit" class="btn w-100 fw-semibold" style="background:#6f42c1;color:#fff;">
                                <i class="bi bi-check-circle me-1"></i>Ya realicé el pago
                            </button>
                        </form>
                    </div>
                </div>

                <%-- EFECTIVO --%>
                <div class="border rounded-3 p-3" style="cursor:pointer;" onclick="mostrar('efectivo')" id="btn-efectivo">
                    <div class="d-flex align-items-center gap-3">
                        <div style="width:44px;height:44px;border-radius:12px;background:rgba(25,135,84,.1);display:flex;align-items:center;justify-content:center;">
                            <i class="bi bi-cash-coin" style="font-size:1.3rem;color:#0a5c36;"></i>
                        </div>
                        <div>
                            <div class="fw-semibold">Efectivo en caja</div>
                            <div class="small text-muted">Paga al llegar a la clínica en recepción</div>
                        </div>
                        <i class="bi bi-chevron-right ms-auto text-muted"></i>
                    </div>
                    <div id="form-efectivo" style="display:none;" class="mt-3">
                        <div class="p-3 rounded-3 mb-3 text-center" style="background:rgba(25,135,84,.08);border:1px solid rgba(25,135,84,.2);">
                            <i class="bi bi-info-circle text-success fs-4 d-block mb-2"></i>
                            <p class="mb-1 small"><strong>Tu cita quedará reservada.</strong></p>
                            <p class="mb-0 small text-muted">Paga <strong>S/ <%= String.format("%.2f", monto) %></strong> al llegar a recepción antes de tu consulta.</p>
                        </div>
                        <form action="<%=request.getContextPath()%>/paciente/pagarCita" method="post">
                            <input type="hidden" name="idPersonalMedico" value="<%= idPersonalMedicoStr %>">
                            <input type="hidden" name="fecha" value="<%= fechaStr %>">
                            <input type="hidden" name="hora" value="<%= horaStr %>">
                            <input type="hidden" name="tipoCita" value="<%= tipoCita %>">
                            <input type="hidden" name="direccion" value="<%= direccionStr != null ? direccionStr : "" %>">
                            <input type="hidden" name="monto" value="<%= monto %>">
                            <input type="hidden" name="metodoPago" value="Efectivo">
                            <button type="submit" class="btn btn-success w-100">
                                <i class="bi bi-calendar-check me-1"></i>Reservar y pagar en caja
                            </button>
                        </form>
                    </div>
                </div>
            </div>

            <div class="text-center mt-3">
                <small class="text-muted"><i class="bi bi-shield-lock me-1"></i>Pago 100% seguro — Clínica UPN</small>
            </div>
        </div>
    </div>

    <script>
        function mostrar(tipo) {
            ['tarjeta','yape','efectivo'].forEach(function(t) {
                document.getElementById('form-'+t).style.display = (t===tipo) ? 'block' : 'none';
            });
        }
        function formatCard(input) {
            let v = input.value.replace(/\D/g,'').substring(0,16);
            input.value = v.replace(/(.{4})/g,'$1 ').trim();
        }
        function formatVencimiento(input) {
            let v = input.value.replace(/\D/g,'').substring(0,4);
            if (v.length >= 3) v = v.substring(0,2) + '/' + v.substring(2);
            input.value = v;
        }
    </script>
</body>
</html>
