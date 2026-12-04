<%--
    Document   : confirmacionCitaPublico
    Página pública de confirmación para una cita agendada como invitado
    (sin cuenta previa), generada por pe.edu.servlet.PublicoServlet.
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <%@include file="bootstrap.jsp"%>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <title>Cita confirmada — Clínica UPN</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/index.css">
    </head>
    <body style="background:var(--cream-dark);">
        <div class="container py-5" style="max-width:640px;">
            <div class="text-center mb-4">
                <i class="bi bi-check-circle-fill" style="font-size:3.5rem;color:#198754;"></i>
                <h2 class="mt-3" style="color:var(--navy);">¡Tu cita fue agendada!</h2>
                <p class="text-muted">Guarda estos datos, los necesitarás para tu visita.</p>
            </div>

            <div class="card border-0 shadow-sm mb-4">
                <div class="card-body p-4">
                    <dl class="row mb-0">
                        <dt class="col-5 text-muted">N° de cita</dt>
                        <dd class="col-7">#${idCita}</dd>

                        <dt class="col-5 text-muted">Paciente</dt>
                        <dd class="col-7">${nombrePaciente} (DNI ${dniPaciente})</dd>

                        <dt class="col-5 text-muted">Médico</dt>
                        <dd class="col-7">${nombreMedico}</dd>

                        <dt class="col-5 text-muted">Fecha</dt>
                        <dd class="col-7">${fechaCita}</dd>

                        <dt class="col-5 text-muted">Hora</dt>
                        <dd class="col-7">${horaCita}</dd>

                        <% if (request.getAttribute("motivoCita") != null && !((String) request.getAttribute("motivoCita")).isEmpty()) { %>
                        <dt class="col-5 text-muted">Motivo</dt>
                        <dd class="col-7">${motivoCita}</dd>
                        <% } %>

                        <dt class="col-5 text-muted">Monto</dt>
                        <dd class="col-7">S/ <%= String.format("%.2f", (Double) request.getAttribute("monto")) %></dd>

                        <dt class="col-5 text-muted">Pago</dt>
                        <dd class="col-7">
                            <%
                                String metodoPagoMostrar = (String) request.getAttribute("metodoPago");
                            %>
                            <%= metodoPagoMostrar %>
                            <% if ("Efectivo".equals(metodoPagoMostrar)) { %>
                            <span class="text-muted">— paga al llegar a recepción antes de tu consulta</span>
                            <% } else { %>
                            <span class="text-success">— confirmado</span>
                            <% } %>
                        </dd>
                    </dl>
                </div>
            </div>

            <% if (Boolean.TRUE.equals(request.getAttribute("esNuevoPaciente"))) { %>
            <div class="alert alert-warning">
                <i class="bi bi-info-circle-fill me-1"></i>
                Se creó una cuenta de paciente para ti, para que puedas ver, reprogramar o cancelar esta cita más adelante.
                <div class="mt-2 p-2 rounded-3" style="background:rgba(255,255,255,.6);">
                    <strong>Esta es tu cuenta para ingresar a la plataforma:</strong><br>
                    <strong>DNI:</strong> ${dniPaciente}<br>
                    <strong>Contraseña:</strong> ${passwordGenerada}
                </div>
                Te recomendamos cambiarla apenas ingreses.
            </div>
            <% } else { %>
            <div class="alert alert-info">
                <i class="bi bi-info-circle-fill me-1"></i>
                Ya tenías una cuenta registrada con este DNI: ingresa con tu contraseña habitual para gestionar esta cita.
            </div>
            <% } %>

            <div class="d-flex flex-wrap gap-3 justify-content-center mt-4">
                <a href="${pageContext.request.contextPath}/index.jsp" class="btn btn-outline-navy">
                    <i class="bi bi-house me-1"></i> Volver al inicio
                </a>
                <a href="${pageContext.request.contextPath}/loginServlet" class="btn btn-gold">
                    <i class="bi bi-box-arrow-in-right me-1"></i> Ingresar ahora
                </a>
            </div>
        </div>
    </body>
</html>
