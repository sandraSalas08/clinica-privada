<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="pe.edu.clases.Triaje"%>
<%@ include file="/personalMedico/security.jsp" %>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <title>Atender Cita — Clínica UPN</title>
    </head>
    <body>

        <%@ include file="barraMedico.jsp" %>
        <div class="main-content">
            <div class="container py-5" style="margin-top:80px;">

                <div class="row justify-content-center">
                    <div class="col-lg-7">

                        <%-- ENCABEZADO --%>
                        <div class="mb-4">
                            <a href="<%=request.getContextPath()%>/personalMedico/agenda"
                               class="btn btn-outline-secondary rounded-pill btn-sm mb-3">
                                <i class="bi bi-arrow-left me-1"></i>Volver a agenda
                            </a>
                            <h3 class="mb-1">Atención Médica</h3>
                            <p class="text-muted">Registra el diagnóstico y tratamiento del paciente</p>
                        </div>

                        <%
                            // Recuperar parámetros de la cita
                            String idCitaStr = request.getParameter("idCita") != null ? request.getParameter("idCita") : String.valueOf(request.getAttribute("idCita"));
                            String idPacienteStr = request.getParameter("idPaciente") != null ? request.getParameter("idPaciente") : String.valueOf(request.getAttribute("idPaciente"));
                            String nomPaciente = request.getParameter("nombrePaciente") != null ? request.getParameter("nombrePaciente") : (String) request.getAttribute("nombrePaciente");
                            String fechaCita = request.getParameter("fecha") != null ? request.getParameter("fecha") : (String) request.getAttribute("fecha");
                            String horaCita = request.getParameter("hora") != null ? request.getParameter("hora") : (String) request.getAttribute("hora");
                        %>

                        <%-- TARJETA INFO DE LA CITA --%>
                        <% if (nomPaciente != null || fechaCita != null) {%>
                        <div class="info-cita-card mb-4">
                            <div class="row g-3 align-items-center">
                                <div class="col-auto">
                                    <div style="width:48px;height:48px;border-radius:14px;background:rgba(13,31,60,.08);
                                         display:flex;align-items:center;justify-content:center;">
                                        <i class="bi bi-person-fill" style="font-size:1.4rem;color:var(--navy);"></i>
                                    </div>
                                </div>
                                <div class="col">
                                    <div class="fw-semibold" style="color:var(--navy);">
                                        <%= nomPaciente != null ? nomPaciente : "Paciente"%>
                                    </div>
                                    <div class="text-muted small">
                                        <% if (fechaCita != null) {%>
                                        <i class="bi bi-calendar3 me-1"></i><%= fechaCita%>
                                        <% } %>
                                        <% if (horaCita != null) {%>
                                        <i class="bi bi-clock me-1"></i><%= horaCita%>
                                        <% }%>
                                        <small>Cita #<%= idCitaStr%></small>
                                    </div>
                                </div>
                                <div class="col-auto">
                                    <span class="badge rounded-pill px-3 py-2 badge-pendiente">En consulta</span>
                                </div>
                            </div>
                        </div>
                        <% } %>

                        <%-- ALERGIAS CONOCIDAS (aviso destacado) --%>
                        <%
                            String alergiasPaciente = (String) request.getAttribute("alergiasPaciente");
                            if (alergiasPaciente != null && !alergiasPaciente.isBlank()) {
                        %>
                        <div class="alert alert-danger d-flex align-items-center gap-2 mb-4">
                            <i class="bi bi-exclamation-triangle-fill fs-5"></i>
                            <div><strong>Alergias conocidas:</strong> <%= alergiasPaciente %></div>
                        </div>
                        <% } %>

                        <%-- MENSAJES --%>
                        <%
                            String msg = request.getParameter("msg");
                            String errorAttr = (String) request.getAttribute("error");
                            if ("ya_atendida".equals(msg)) {
                        %>
                        <div class="alert alert-warning rounded-3 mb-4">
                            <i class="bi bi-exclamation-triangle me-2"></i>Esta cita ya fue atendida anteriormente.
                        </div>
                        <%  } else if (errorAttr != null) { %>
                        <div class="alert alert-danger rounded-3 mb-4">
                            <i class="bi bi-x-circle me-2"></i><%= errorAttr %>
                        </div>
                        <%  } else if ("error".equals(msg)) { %>
                        <div class="alert alert-danger rounded-3 mb-4">
                            <i class="bi bi-x-circle me-2"></i>Error al registrar la atención. Intenta de nuevo.
                        </div>
                        <% }%>

                        <%-- PAGO PENDIENTE (bloqueo duro) --%>
                        <%
                            boolean pagoPendiente = Boolean.TRUE.equals(request.getAttribute("pagoPendiente"));
                            if (pagoPendiente) {
                        %>
                        <div class="alert alert-danger d-flex align-items-center gap-2 mb-4">
                            <i class="bi bi-cash-coin fs-5"></i>
                            <div><strong>Pago pendiente.</strong> Este paciente eligió pagar en efectivo y Recepción todavía no confirmó el cobro. No puedes registrar la atención hasta que se confirme el pago.</div>
                        </div>
                        <% } %>

                        <%-- FORMULARIO --%>
                        <div class="card p-4">
                            <h5 class="logo-name mb-4">
                                <i class="bi bi-clipboard2-pulse me-2" style="color:var(--gold);"></i>
                                Formulario de Atención
                            </h5>

                            <%-- BUG CORREGIDO: action correcta + button type=submit --%>
                            <form action="<%=request.getContextPath()%>/personalMedico/atenderCita" method="post">

                                <input type="hidden" name="idCita"     value="<%= idCitaStr%>">
                                <input type="hidden" name="idPaciente" value="<%= idPacienteStr%>">

                                <%-- TRIAJE --%>
                                <%
                                    Triaje triajeEnf = (Triaje) request.getAttribute("triajeEnfermeria");
                                %>
                                <% if (triajeEnf != null) { %>
                                <div class="p-3 rounded-3 mb-4" style="background:rgba(25,135,84,.06); border:1px solid rgba(25,135,84,.2);">
                                    <h6 class="fw-semibold mb-3" style="color:var(--navy);">
                                        <i class="bi bi-heart-pulse me-2" style="color:#198754;"></i>Triaje — Registrado por Enfermería
                                        <span class="badge rounded-pill px-3 py-1 bg-success float-end"><i class="bi bi-check-circle me-1"></i>Completo</span>
                                    </h6>
                                    <div class="row g-2 small">
                                        <div class="col-md-3"><strong>Peso:</strong> <%= triajeEnf.getPeso() != null ? triajeEnf.getPeso() + " kg" : "—" %></div>
                                        <div class="col-md-3"><strong>Talla:</strong> <%= triajeEnf.getTalla() != null ? triajeEnf.getTalla() + " cm" : "—" %></div>
                                        <div class="col-md-3"><strong>IMC:</strong> <%= triajeEnf.getImc() != null ? triajeEnf.getImc() : "—" %></div>
                                        <div class="col-md-3"><strong>P. Arterial:</strong> <%= triajeEnf.getPresionArterial() != null ? triajeEnf.getPresionArterial() : "—" %></div>
                                        <div class="col-md-3"><strong>Temp.:</strong> <%= triajeEnf.getTemperatura() != null ? triajeEnf.getTemperatura() + "°C" : "—" %></div>
                                        <div class="col-md-3"><strong>FC:</strong> <%= triajeEnf.getFrecuenciaCardiaca() != null ? triajeEnf.getFrecuenciaCardiaca() + " lpm" : "—" %></div>
                                        <div class="col-md-3"><strong>FR:</strong> <%= triajeEnf.getFrecuenciaRespiratoria() != null ? triajeEnf.getFrecuenciaRespiratoria() + " rpm" : "—" %></div>
                                        <div class="col-md-3"><strong>SatO2:</strong> <%= triajeEnf.getSaturacionOxigeno() != null ? triajeEnf.getSaturacionOxigeno() + "%" : "—" %></div>
                                    </div>
                                    <% if (triajeEnf.getObservaciones() != null && !triajeEnf.getObservaciones().isBlank()) { %>
                                    <div class="small mt-2"><strong>Obs.:</strong> <%= triajeEnf.getObservaciones() %></div>
                                    <% } %>
                                    <div class="text-muted small mt-2"><i class="bi bi-info-circle me-1"></i>Por <%= triajeEnf.getNombreEnfermero() %> — <%= triajeEnf.getFechaHora() %></div>
                                    <input type="hidden" name="peso" value="<%= triajeEnf.getPeso() != null ? triajeEnf.getPeso() : "" %>">
                                    <input type="hidden" name="presion" value="<%= triajeEnf.getPresionArterial() != null ? triajeEnf.getPresionArterial() : "" %>">
                                    <input type="hidden" name="temperatura" value="<%= triajeEnf.getTemperatura() != null ? triajeEnf.getTemperatura() : "" %>">
                                </div>
                                <% } else { %>
                                <div class="alert alert-warning d-flex align-items-center gap-2 mb-3">
                                    <i class="bi bi-exclamation-triangle-fill fs-5"></i>
                                    <div><strong>Enfermería aún no registró el triaje</strong> de este paciente. Complétalo tú mismo abajo, o pide que lo hagan antes de continuar.</div>
                                </div>
                                <div class="p-3 rounded-3 mb-4" style="background:rgba(13,31,60,.04); border:1px solid rgba(13,31,60,.1);">
                                    <h6 class="fw-semibold mb-3" style="color:var(--navy);">
                                        <i class="bi bi-heart-pulse me-2" style="color:var(--gold);"></i>Triaje — Signos Vitales
                                    </h6>
                                    <div class="row g-3">
                                        <div class="col-md-4">
                                            <label class="form-label fw-semibold small">Peso (kg)</label>
                                            <input type="number" name="peso" class="form-control" step="0.1" min="1" max="300"
                                                   value="<%= request.getAttribute("pesoPaciente") != null ? request.getAttribute("pesoPaciente") : "" %>"
                                                   placeholder="Ej: 70.5">
                                        </div>
                                        <div class="col-md-4">
                                            <label class="form-label fw-semibold small">Presión arterial</label>
                                            <input type="text" name="presion" class="form-control" placeholder="Ej: 120/80 mmHg">
                                        </div>
                                        <div class="col-md-4">
                                            <label class="form-label fw-semibold small">Temperatura (°C)</label>
                                            <input type="number" name="temperatura" class="form-control" step="0.1" min="30" max="45" placeholder="Ej: 36.5">
                                        </div>
                                    </div>
                                </div>
                                <% } %>

                                <%-- DATOS MÉDICOS DEL PACIENTE (persisten entre visitas) --%>
                                <div class="p-3 rounded-3 mb-4" style="background:rgba(196,136,10,.05); border:1px solid rgba(196,136,10,.15);">
                                    <h6 class="fw-semibold mb-3" style="color:var(--navy);">
                                        <i class="bi bi-person-vcard me-2" style="color:var(--gold);"></i>Datos médicos del paciente
                                    </h6>
                                    <div class="row g-3">
                                        <div class="col-md-4">
                                            <label class="form-label fw-semibold small">Talla (cm)</label>
                                            <input type="number" name="talla" class="form-control" step="0.1" min="0" max="250"
                                                   value="<%= request.getAttribute("tallaPaciente") != null ? request.getAttribute("tallaPaciente") : "" %>"
                                                   placeholder="Ej: 170">
                                        </div>
                                        <div class="col-md-3">
                                            <label class="form-label fw-semibold small">Tipo de sangre</label>
                                            <%
                                                String tipoSangrePaciente = (String) request.getAttribute("tipoSangrePaciente");
                                            %>
                                            <select name="tipoSangre" class="form-select">
                                                <option value="">-- Sin dato --</option>
                                                <%
                                                    for (String tipoOpt : new String[]{"O+","O-","A+","A-","B+","B-","AB+","AB-"}) {
                                                        String sel = tipoOpt.equals(tipoSangrePaciente) ? "selected" : "";
                                                %>
                                                <option value="<%= tipoOpt %>" <%= sel %>><%= tipoOpt %></option>
                                                <% } %>
                                            </select>
                                        </div>
                                        <div class="col-md-5">
                                            <label class="form-label fw-semibold small">Alergias conocidas</label>
                                            <input type="text" name="alergias" class="form-control"
                                                   value="<%= alergiasPaciente != null ? alergiasPaciente : "" %>"
                                                   placeholder="Ej: Penicilina, ninguna...">
                                        </div>
                                    </div>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label fw-semibold">
                                        <i class="bi bi-search-heart me-1 text-muted"></i>Diagnóstico
                                    </label>
                                    <input type="text" name="diagnostico" class="form-control"
                                           placeholder="Ej: Hipertensión arterial leve" required autofocus>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label fw-semibold">
                                        <i class="bi bi-capsule me-1 text-muted"></i>Tratamiento
                                    </label>
                                    <input type="text" name="tratamiento" class="form-control"
                                           placeholder="Ej: Paracetamol 500mg cada 8 horas por 5 días" required>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label fw-semibold">
                                        <i class="bi bi-chat-text me-1 text-muted"></i>Observaciones
                                    </label>
                                    <textarea name="observaciones" class="form-control" rows="4"
                                              placeholder="Indicaciones adicionales, alergias, próxima cita..." required></textarea>
                                </div>

                                <div class="mb-4">
                                    <label class="form-label fw-semibold">
                                        <i class="bi bi-file-earmark-medical me-1 text-muted"></i>Resultado / Informe para el paciente
                                        <span class="text-muted fw-normal small">(opcional)</span>
                                    </label>
                                    <textarea name="resultado" class="form-control" rows="3"
                                              placeholder="Ej: Resultado de análisis, informe de examen... aparecerá en 'Mis Resultados' del paciente"></textarea>
                                </div>

                                <div class="d-flex flex-wrap justify-content-between gap-3">
                                    <a href="<%=request.getContextPath()%>/personalMedico/agenda"
                                       class="btn btn-outline-secondary rounded-pill px-4">
                                        <i class="bi bi-arrow-left me-1"></i>Cancelar
                                    </a>
                                    <%-- ✅ BUG CORREGIDO: era <a href> — ahora es <button type="submit"> --%>
                                    <button type="submit" class="btn btn-gold px-5" <%= pagoPendiente ? "disabled title=\"Pago pendiente de confirmar por Recepción\"" : "" %>>
                                        <i class="bi bi-check2-circle me-1"></i>Guardar Atención
                                    </button>
                                </div>

                            </form>
                        </div>

                        <footer class="py-4 text-center mt-4 footer-dark rounded-4">
                            <small>© 2026 Clínica Privada del Norte — Portal Médico</small>
                        </footer>

                    </div>
                </div>
            </div>
        </div>
        <button type="button" class="btn btn-outline-secondary rounded-pill px-3"
                style="position:fixed; bottom:24px; right:24px; z-index:1050;"
                onclick="llenarAtencionPrueba()" title="Solo para pruebas">
            <i class="bi bi-magic me-1"></i>Datos de prueba
        </button>
        <script>
            function llenarAtencionPrueba() {
                const diagnosticos = ['Cuadro gripal leve', 'Control de rutina sin hallazgos', 'Dolor de cabeza tensional', 'Faringitis leve', 'Lumbalgia mecánica'];
                const tratamientos = ['Reposo e hidratación por 3 días', 'Paracetamol 500mg cada 8 horas', 'Control en 2 semanas', 'Fisioterapia 3 sesiones', 'Antiinflamatorio por 5 días'];
                const observaciones = ['Paciente estable, sin signos de alarma.', 'Se recomienda seguimiento ambulatorio.', 'Buena evolución, alta sin restricciones.', 'Indicaciones explicadas y entendidas por el paciente.'];

                document.querySelector('[name="diagnostico"]').value = diagnosticos[Math.floor(Math.random() * diagnosticos.length)];
                document.querySelector('[name="tratamiento"]').value = tratamientos[Math.floor(Math.random() * tratamientos.length)];
                document.querySelector('[name="observaciones"]').value = observaciones[Math.floor(Math.random() * observaciones.length)];
                document.querySelector('[name="resultado"]').value = 'Resultado de examen dentro de parámetros normales.';
            }
        </script>
    </body>
</html>
