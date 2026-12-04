<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ include file="/admin/security.jsp" %>
<%@page import="java.util.Map"%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <title>Configuración — Admin</title>
    </head>
    <body>

        <%@ include file="sidebar.jsp" %>

        <div class="main-content">

            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Configuración del Sistema</h1>
                    <p class="mb-0 opacity-75">Parámetros generales de la clínica</p>
                </div>
            </section>

            <div class="container pb-5">

                <%
                    String msg = request.getParameter("msg");
                    if ("ok".equals(msg)) {
                %>
                <div class="alert alert-success alert-dismissible fade show"><i class="bi bi-check-circle me-2"></i>Configuración guardada correctamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } else if ("error".equals(msg)) { %>
                <div class="alert alert-danger alert-dismissible fade show"><i class="bi bi-exclamation-triangle me-2"></i>Ocurrió un error al guardar. Intenta nuevamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } %>

                <%
                    Map<String, String> configuracionMapa = (Map<String, String>) request.getAttribute("config");
                    java.util.function.Function<String, String> val = clave -> pe.edu.util.EditForm.value(request, clave,
                        configuracionMapa != null ? configuracionMapa.get(clave) : null);
                %>
                <% if (request.getAttribute("editError") != null) { %><div class="alert alert-danger" role="alert"><%= pe.edu.util.Html.escape((String) request.getAttribute("editError")) %></div><% } %>

                <form data-edit-form action="<%=request.getContextPath()%>/admin/configuracion" method="post">

                    <div class="card p-4 mb-4">
                        <h5 class="logo-name mb-4"><i class="bi bi-hospital me-2" style="color:var(--gold);"></i>Datos de la Clínica</h5>
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label fw-semibold small">Nombre de la clínica</label>
                                <input type="text" name="nombreClinica" class="form-control" value="<%= val.apply("nombreClinica") %>" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold small">RUC</label>
                                <input type="text" name="rucClinica" class="form-control" maxlength="11" pattern="[0-9]{11}"
                                       title="El RUC debe tener 11 dígitos" value="<%= val.apply("rucClinica") %>" required>
                            </div>
                            <div class="col-md-8">
                                <label class="form-label fw-semibold small">Dirección</label>
                                <input type="text" name="direccionClinica" class="form-control" value="<%= val.apply("direccionClinica") %>">
                            </div>
                            <div class="col-md-4">
                                <label class="form-label fw-semibold small">Teléfono</label>
                                <input type="text" name="telefonoClinica" class="form-control" value="<%= val.apply("telefonoClinica") %>">
                            </div>
                        </div>
                    </div>

                    <div class="card p-4 mb-4">
                        <h5 class="logo-name mb-4"><i class="bi bi-cash-coin me-2" style="color:var(--gold);"></i>Montos e Impuestos</h5>
                        <div class="row g-3">
                            <div class="col-md-3">
                                <label class="form-label fw-semibold small">IGV (%)</label>
                                <input type="number" name="igvPorcentaje" class="form-control" step="0.1" min="0" max="100" value="<%= val.apply("igvPorcentaje") %>">
                            </div>
                            <div class="col-md-3">
                                <label class="form-label fw-semibold small">Monto consulta presencial (S/)</label>
                                <input type="number" name="montoConsultaPresencial" class="form-control" step="0.01" min="0" value="<%= val.apply("montoConsultaPresencial") %>">
                            </div>
                            <div class="col-md-3">
                                <label class="form-label fw-semibold small">Monto consulta a domicilio (S/)</label>
                                <input type="number" name="montoConsultaDomicilio" class="form-control" step="0.01" min="0" value="<%= val.apply("montoConsultaDomicilio") %>">
                            </div>
                            <div class="col-md-3">
                                <label class="form-label fw-semibold small">Monto teleconsulta (S/)</label>
                                <input type="number" name="montoConsultaTeleconsulta" class="form-control" step="0.01" min="0" value="<%= val.apply("montoConsultaTeleconsulta") %>">
                            </div>
                        </div>
                    </div>

                    <div class="card p-4 mb-4">
                        <h5 class="logo-name mb-4"><i class="bi bi-clock me-2" style="color:var(--gold);"></i>Horario General de Atención</h5>
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label fw-semibold small">Hora de inicio</label>
                                <input type="time" name="horarioAtencionInicio" class="form-control" value="<%= val.apply("horarioAtencionInicio") %>">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold small">Hora de fin</label>
                                <input type="time" name="horarioAtencionFin" class="form-control" value="<%= val.apply("horarioAtencionFin") %>">
                            </div>
                        </div>
                    </div>

                    <div class="card p-4 mb-4">
                        <h5 class="logo-name mb-2"><i class="bi bi-search me-2" style="color:var(--gold);"></i>Consulta de RUC y DNI</h5>
                        <p class="text-muted small mb-3">
                            Token de <a href="https://decolecta.com/profile" target="_blank" rel="noopener">decolecta.com</a> (registro gratuito) para autocompletar
                            la razón social (Factura, vía SUNAT) o el nombre del cliente (Boleta, vía RENIEC) al emitir un comprobante.
                        </p>
                        <div class="row g-3">
                            <div class="col-md-8">
                                <label class="form-label fw-semibold small">Token Bearer de decolecta.com</label>
                                <input type="text" name="apiRucToken" class="form-control font-monospace" style="font-size:.85rem;"
                                       placeholder="Pega aquí tu token de decolecta.com" value="<%= val.apply("apiRucToken") %>">
                            </div>
                        </div>
                    </div>

                    <div class="card p-4 mb-4">
                        <h5 class="logo-name mb-2"><i class="bi bi-cloud-check me-2" style="color:var(--gold);"></i>Emisión de Comprobantes (APISUNAT)</h5>
                        <p class="text-muted small mb-3">
                            Credenciales de <a href="https://apisunat.com/" target="_blank" rel="noopener">APISUNAT</a> para emitir boletas/facturas
                            electrónicas ante SUNAT. Mientras el token empiece con <code>DEV_</code> (ambiente de Desarrollo), los comprobantes
                            se emiten solo de prueba y sin validez tributaria.
                        </p>
                        <div class="row g-3">
                            <div class="col-md-4">
                                <label class="form-label fw-semibold small">Persona ID</label>
                                <input type="text" name="apiSunatPersonaId" class="form-control font-monospace" style="font-size:.85rem;"
                                       placeholder="Tu personaId de apisunat.com" value="<%= val.apply("apiSunatPersonaId") %>">
                            </div>
                            <div class="col-md-8">
                                <label class="form-label fw-semibold small">Token Bearer de APISUNAT</label>
                                <input type="text" name="apiSunatToken" class="form-control font-monospace" style="font-size:.85rem;"
                                       placeholder="Pega aquí tu token de apisunat.com" value="<%= val.apply("apiSunatToken") %>">
                            </div>
                        </div>
                    </div>

                    <div class="d-flex justify-content-end">
                        <button type="submit" class="btn btn-gold px-5">
                            <i class="bi bi-check2-circle me-1"></i>Guardar Configuración
                        </button>
                    </div>

                </form>

            </div>

            <footer class="py-4 text-center border-top mt-3">
                <small class="text-muted">© 2026 Clínica UPN — Panel Administrativo</small>
            </footer>
        </div>
        <script src="<%=request.getContextPath()%>/js/edit-form-guard.js?v=1"></script>
    </body>
</html>
