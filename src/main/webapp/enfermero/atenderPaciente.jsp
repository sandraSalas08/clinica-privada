<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="pe.edu.clases.AplicacionEnfermeria"%>
<%@page import="pe.edu.clases.Triaje"%>
<%@ include file="/enfermero/security.jsp" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <%@ include file="/bootstrap.jsp" %>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <title>Atención de Enfermería — Clínica UPN</title>
</head>
<body>
    <%@ include file="barraEnfermero.jsp" %>
    <div class="main-content">
            <% if (request.getAttribute("editError") != null) { %><div class="alert alert-danger" role="alert"><%= pe.edu.util.Html.escape((String) request.getAttribute("editError")) %></div><% } %>
        <div class="container py-5" style="margin-top:80px;">

            <div class="row justify-content-center">
                <div class="col-lg-8">

                    <a href="<%=request.getContextPath()%>/enfermero/triaje" class="btn btn-outline-secondary rounded-pill btn-sm mb-3">
                        <i class="bi bi-arrow-left me-1"></i>Volver a la agenda
                    </a>

                    <%
                        int idCita = (Integer) request.getAttribute("idCita");
                        int idPaciente = (Integer) request.getAttribute("idPaciente");
                        String nombrePaciente = (String) request.getAttribute("nombrePaciente");
                        String dniPaciente = (String) request.getAttribute("dniPaciente");
                        String fechaCita = (String) request.getAttribute("fecha");
                        String horaCita = (String) request.getAttribute("hora");
                        String tipoCita = (String) request.getAttribute("tipoCita");
                        Triaje t = (Triaje) request.getAttribute("triajeExistente");
                        String msg = request.getParameter("msg");
                        boolean pagoPendiente = Boolean.TRUE.equals(request.getAttribute("pagoPendiente"));
                    %>

                    <div class="info-cita-card mb-4">
                        <div class="row g-3 align-items-center">
                            <div class="col-auto">
                                <div style="width:48px;height:48px;border-radius:14px;background:rgba(13,31,60,.08);display:flex;align-items:center;justify-content:center;">
                                    <i class="bi bi-person-fill" style="font-size:1.4rem;color:var(--navy);"></i>
                                </div>
                            </div>
                            <div class="col">
                                <div class="fw-semibold" style="color:var(--navy);"><%= nombrePaciente %></div>
                                <div class="text-muted small">
                                    <i class="bi bi-card-text me-1"></i>DNI <%= dniPaciente %>
                                    <i class="bi bi-calendar3 ms-2 me-1"></i><%= fechaCita %>
                                    <i class="bi bi-clock ms-2 me-1"></i><%= horaCita %>
                                </div>
                            </div>
                            <div class="col-auto">
                                <span class="badge rounded-pill px-3 py-2" style="background:rgba(13,31,60,.08); color:#0d1f3c;"><%= tipoCita %></span>
                            </div>
                        </div>
                    </div>

                    <% if ("ok".equals(msg)) { %>
                    <div class="alert alert-success alert-dismissible fade show"><i class="bi bi-check-circle me-2"></i>Registro guardado correctamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                    <% } else if ("pagoPendiente".equals(msg)) { %>
                    <div class="alert alert-danger alert-dismissible fade show"><i class="bi bi-cash-coin me-2"></i>No se pudo guardar: el pago de esta cita todavía está pendiente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                    <% } else if ("error".equals(msg)) { %>
                    <div class="alert alert-danger alert-dismissible fade show"><i class="bi bi-exclamation-triangle me-2"></i>Ocurrió un error, intenta nuevamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                    <% } %>

                    <% if (pagoPendiente) { %>
                    <div class="alert alert-danger d-flex align-items-center gap-2 mb-4">
                        <i class="bi bi-cash-coin fs-5"></i>
                        <div><strong>Pago pendiente.</strong> Este paciente eligió pagar en efectivo y Recepción todavía no confirmó el cobro. No puedes registrar triaje ni aplicaciones hasta que se confirme el pago.</div>
                    </div>
                    <% } %>

                    <%-- FORMULARIO DE TRIAJE --%>
                    <div class="card p-4 mb-4">
                        <h5 class="logo-name mb-4">
                            <i class="bi bi-heart-pulse me-2" style="color:var(--gold);"></i>Triaje — Signos Vitales
                            <% if (t != null) { %>
                            <span class="badge rounded-pill px-3 py-2 bg-success float-end"><i class="bi bi-check-circle me-1"></i>Ya registrado</span>
                            <% } %>
                        </h5>

                        <form action="<%=request.getContextPath()%>/enfermero/atender" method="post">
                            <input type="hidden" name="idCita" value="<%= idCita %>">

                            <div class="row g-3 mb-3">
                                <div class="col-md-4">
                                    <label class="form-label fw-semibold small">Peso (kg)</label>
                                    <input type="number" name="peso" id="peso" class="form-control" step="0.1" min="1" max="300"
                                           value="<%= pe.edu.util.EditForm.value(request, "peso", t != null ? t.getPeso() : null) %>" placeholder="Ej: 70.5">
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label fw-semibold small">Talla (cm)</label>
                                    <input type="number" name="talla" id="talla" class="form-control" step="0.1" min="0" max="250"
                                           value="<%= pe.edu.util.EditForm.value(request, "talla", t != null ? t.getTalla() : null) %>" placeholder="Ej: 170">
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label fw-semibold small">IMC</label>
                                    <input type="text" id="imcCalculado" class="form-control" readonly
                                           value="<%= t != null && t.getImc() != null ? t.getImc() : "" %>" placeholder="Se calcula solo">
                                </div>
                            </div>

                            <div class="row g-3 mb-3">
                                <div class="col-md-4">
                                    <label class="form-label fw-semibold small">Presión arterial</label>
                                    <input type="text" name="presionArterial" class="form-control"
                                           value="<%= pe.edu.util.EditForm.value(request, "presionArterial", t != null ? t.getPresionArterial() : null) %>" placeholder="Ej: 120/80 mmHg">
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label fw-semibold small">Temperatura (°C)</label>
                                    <input type="number" name="temperatura" class="form-control" step="0.1" min="30" max="45"
                                           value="<%= pe.edu.util.EditForm.value(request, "temperatura", t != null ? t.getTemperatura() : null) %>" placeholder="Ej: 36.5">
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label fw-semibold small">Sat. O2 (%)</label>
                                    <input type="number" name="saturacionOxigeno" class="form-control" min="0" max="100"
                                           value="<%= pe.edu.util.EditForm.value(request, "saturacionOxigeno", t != null ? t.getSaturacionOxigeno() : null) %>" placeholder="Ej: 98">
                                </div>
                            </div>

                            <div class="row g-3 mb-3">
                                <div class="col-md-6">
                                    <label class="form-label fw-semibold small">Frecuencia cardiaca (lpm)</label>
                                    <input type="number" name="frecuenciaCardiaca" class="form-control" min="0" max="300"
                                           value="<%= pe.edu.util.EditForm.value(request, "frecuenciaCardiaca", t != null ? t.getFrecuenciaCardiaca() : null) %>" placeholder="Ej: 72">
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label fw-semibold small">Frecuencia respiratoria (rpm)</label>
                                    <input type="number" name="frecuenciaRespiratoria" class="form-control" min="0" max="100"
                                           value="<%= pe.edu.util.EditForm.value(request, "frecuenciaRespiratoria", t != null ? t.getFrecuenciaRespiratoria() : null) %>" placeholder="Ej: 16">
                                </div>
                            </div>

                            <div class="mb-4">
                                <label class="form-label fw-semibold small">Observaciones</label>
                                <textarea name="observaciones" class="form-control" rows="2" placeholder="Estado general, alertas..."><%= pe.edu.util.EditForm.value(request, "observaciones", t != null ? t.getObservaciones() : null) %></textarea>
                            </div>

                            <% if (t != null) { %>
                            <p class="text-muted small mb-3"><i class="bi bi-info-circle me-1"></i>Registrado por <%= t.getNombreEnfermero() %> — <%= t.getFechaHora() %></p>
                            <% } %>

                            <button type="submit" class="btn btn-gold px-5" <%= pagoPendiente ? "disabled title=\"Pago pendiente de confirmar por Recepción\"" : "" %>>
                                <i class="bi bi-check2-circle me-1"></i><%= t != null ? "Actualizar Triaje" : "Guardar Triaje" %>
                            </button>
                        </form>
                    </div>

                    <%-- APLICACIÓN DE PROCEDIMIENTOS --%>
                    <div class="card p-4 mb-4">
                        <h5 class="logo-name mb-4">
                            <i class="bi bi-syringe me-2" style="color:var(--gold);"></i>Procedimientos / Medicamentos Administrados
                        </h5>

                        <%
                            List<AplicacionEnfermeria> aplicaciones = (List<AplicacionEnfermeria>) request.getAttribute("aplicaciones");
                        %>
                        <% if (aplicaciones != null && !aplicaciones.isEmpty()) { %>
                        <ul class="list-group mb-4">
                            <% for (AplicacionEnfermeria a : aplicaciones) { %>
                            <li class="list-group-item">
                                <div class="d-flex justify-content-between">
                                    <div>
                                        <div class="fw-semibold"><%= a.getDescripcion() %></div>
                                        <% if (a.getObservaciones() != null && !a.getObservaciones().isBlank()) { %>
                                        <div class="text-muted small"><%= a.getObservaciones() %></div>
                                        <% } %>
                                    </div>
                                    <div class="text-muted small text-end">
                                        <%= a.getFechaHora() %><br><%= a.getNombreEnfermero() %>
                                    </div>
                                </div>
                            </li>
                            <% } %>
                        </ul>
                        <% } else { %>
                        <p class="text-muted small">Aún no se ha registrado ningún procedimiento para esta cita.</p>
                        <% } %>

                        <form action="<%=request.getContextPath()%>/enfermero/atender" method="post">
                            <input type="hidden" name="idCita" value="<%= idCita %>">
                            <input type="hidden" name="accion" value="aplicacion">
                            <div class="row g-3">
                                <div class="col-md-6">
                                    <label class="form-label fw-semibold small">Descripción</label>
                                    <input type="text" name="descripcion" class="form-control" placeholder="Ej: Inyección IM Ketorolaco 1 ampolla" required>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label fw-semibold small">Observaciones</label>
                                    <input type="text" name="observacionesAplicacion" class="form-control" placeholder="Opcional">
                                </div>
                            </div>
                            <button type="submit" class="btn btn-outline-navy mt-3" <%= pagoPendiente ? "disabled title=\"Pago pendiente de confirmar por Recepción\"" : "" %>>
                                <i class="bi bi-plus-lg me-1"></i>Agregar Registro
                            </button>
                        </form>
                    </div>

                </div>
            </div>
        </div>
    </div>
    <script>
        function calcularIMC() {
            const peso = parseFloat(document.getElementById('peso').value);
            const talla = parseFloat(document.getElementById('talla').value);
            const campoImc = document.getElementById('imcCalculado');
            if (peso > 0 && talla > 0) {
                const tallaMetros = talla / 100;
                campoImc.value = (peso / (tallaMetros * tallaMetros)).toFixed(2);
            } else {
                campoImc.value = '';
            }
        }
        document.getElementById('peso').addEventListener('input', calcularIMC);
        document.getElementById('talla').addEventListener('input', calcularIMC);
    </script>
</body>
</html>
