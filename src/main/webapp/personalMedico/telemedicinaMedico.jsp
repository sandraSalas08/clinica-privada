<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="pe.edu.clases.Cita"%>
<%@page import="java.util.List"%>
<%@page import="pe.edu.util.Html"%>
<%@ include file="/personalMedico/security.jsp" %>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.datatables.net/2.3.8/css/dataTables.dataTables.min.css">
        <title>Teleconsultas — Clínica UPN</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/telemedicinaMedico.css">
    </head>
    <body>

        <%@ include file="barraMedico.jsp" %>
        <div class="main-content">
            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Mis Teleconsultas</h1>
                    <p class="mb-0 opacity-75"><%= (nombreDoc != null) ? nombreDoc : "Especialista"%> — el paciente las agenda; aquí las atiendes</p>
                </div>
            </section>

            <div class="container pb-5">

                <%-- MENSAJES --%>
                <% String msg = request.getParameter("msg"); %>
                <% if ("ok".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show rounded-3">
                    <i class="bi bi-check-circle me-2"></i>Operación realizada correctamente.
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
                <% } else if ("activada".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show rounded-3">
                    <i class="bi bi-camera-video-fill me-2"></i>Teleconsulta activada — ya puedes unirte y el paciente también.
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
                <% } else if ("error".equals(msg)) { %>
                <div class="alert alert-danger alert-dismissible fade show rounded-3">
                    <i class="bi bi-x-circle me-2"></i>Error al procesar. Intenta de nuevo.
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
                <% }%>

                <div class="row g-4">

                    <%-- ── MIS TELECONSULTAS ── --%>
                    <div class="col-12">
                        <div class="card p-4">
                            <div class="d-flex justify-content-between align-items-center mb-4">
                                <h5 class="logo-name mb-0">
                                    <i class="bi bi-list-check me-2" style="color:var(--gold);"></i>
                                    Mis Teleconsultas
                                </h5>
                                <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;">
                                    <%= (request.getAttribute("lista") != null ? ((List<Cita>) request.getAttribute("lista")).size() : 0) %> registros
                                </span>
                            </div>

                            <%
                                List<Cita> lista = (List<Cita>) request.getAttribute("lista");
                                if (lista != null && !lista.isEmpty()) {
                            %>
                            <div class="table-responsive">
                                <table id="tablaTeleconsultas" class="table table-hover align-middle">
                                    <thead>
                                        <tr>
                                            <th>Paciente</th>
                                            <th>Fecha · Hora</th>
                                            <th>Estado</th>
                                            <th class="text-end">Acciones</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <%
                                            for (Cita c : lista) {
                                                String est = c.getEstado() != null
                                                        ? c.getEstado().toUpperCase() : "ACTIVA";

                                                String estCss = "tele-activa";
                                                String estIcon = "bi-circle-fill";
                                                if (est.contains("PROGRAMADA")) {
                                                    estCss = "tele-programada";
                                                    estIcon = "bi-hourglass-split";
                                                }
                                                if (est.contains("CURSO")) {
                                                    estCss = "tele-curso";
                                                    estIcon = "bi-play-circle-fill";
                                                }
                                                if (est.contains("FINAL")) {
                                                    estCss = "tele-finalizado";
                                                    estIcon = "bi-check-circle-fill";
                                                }

                                                // Misma sala en ambos lados (medico y paciente) para que se
                                                // encuentren en la misma videollamada.
                                                String sala = "clinicaupn-cita-" + c.getIdCita();
                                                String link = "https://meet.jit.si/" + sala;
                                                boolean finalizada = est.contains("FINAL");
                                                boolean programada = est.contains("PROGRAMADA");
                                                boolean activa = !finalizada && !programada;

                                                // Ya no bloquea el acceso — solo decide si, al activar,
                                                // hace falta pedir confirmacion porque falta mucho para la hora.
                                                boolean cercaDeHora = true;
                                                try {
                                                    java.time.LocalDateTime citaDT = java.time.LocalDateTime.of(
                                                            java.time.LocalDate.parse(c.getFecha()),
                                                            java.time.LocalTime.parse(c.getHora().length() > 5 ? c.getHora().substring(0,5) : c.getHora()));
                                                    java.time.LocalDateTime ahora = java.time.LocalDateTime.now();
                                                    cercaDeHora = !ahora.isBefore(citaDT.minusMinutes(10)) && !ahora.isAfter(citaDT.plusHours(2));
                                                } catch (Exception exFecha) {
                                                    cercaDeHora = true; // si no se puede parsear, no molestar con el aviso
                                                }
                                        %>
                                        <tr>
                                            <td>
                                                <div class="fw-semibold" style="color:var(--navy);">
                                                    <%= Html.escape(c.getNombrePaciente() != null ? c.getNombrePaciente() : "-")%>
                                                </div>
                                                    <small class="text-muted">
                                                </small>
                                            </td>
                                            <td>
                                                <small>
                                                    <i class="bi bi-calendar3 me-1 text-muted"></i><%= Html.escape(c.getFecha() != null ? c.getFecha() : "-")%>
                                                </small><br>
                                                <small class="fw-semibold">
                                                    <i class="bi bi-clock me-1 text-muted"></i><%= Html.escape(c.getHora() != null ? c.getHora() : "-")%>
                                                </small>
                                            </td>
                                            <td>
                                                <span class="badge rounded-pill px-3 py-2 <%= estCss%>">
                                                    <i class="bi <%= estIcon%> me-1"></i><%= Html.escape(est)%>
                                                </span>
                                            </td>
                                            <td class="text-end">
                                                <div class="tele-actions d-flex gap-1 justify-content-end flex-wrap">
                                                    <% if (programada) { %>
                                                    <button type="button" class="btn btn-outline-primary btn-sm px-3 rounded-pill"
                                                            onclick="activarTeleconsulta(<%= c.getIdConsulta() %>, <%= cercaDeHora %>)"
                                                            title="Activar teleconsulta" aria-label="Activar teleconsulta para la cita <%= c.getIdCita() %>">
                                                        <i class="bi bi-power me-1"></i>Activar
                                                    </button>
                                                    <% } %>
                                                    <% if (activa) {%>
                                                    <a href="<%= link%>" target="_blank" rel="noopener noreferrer"
                                                       class="btn btn-gold btn-sm px-3 rounded-pill" title="Abrir videollamada" aria-label="Abrir videollamada para la cita <%= c.getIdCita() %>">
                                                        <i class="bi bi-camera-video-fill me-1"></i>Entrar
                                                    </a>
                                                    <%-- Mismo formulario completo (triaje, diagnostico, tratamiento,
                                                         receta al toque) que usa la agenda para citas presenciales —
                                                         antes esto abria un modal aparte con solo 3 campos sueltos. --%>
                                                    <a href="<%=request.getContextPath()%>/personalMedico/atenderCita?idCita=<%= c.getIdCita() %>&idPaciente=<%= c.getIdPaciente() %>"
                                                       class="btn btn-outline-secondary btn-sm px-3 rounded-pill" title="Abrir formulario de atención" aria-label="Atender cita <%= c.getIdCita() %>">
                                                        <i class="bi bi-clipboard2-pulse me-1"></i>Atender
                                                    </a>
                                                    <% } %>
                                                    <% if (finalizada) { %>
                                                    <span class="text-muted small">
                                                        <i class="bi bi-check-circle me-1" style="color:#198754;"></i>
                                                        Finalizada
                                                    </span>
                                                    <% } %>
                                                </div>
                                            </td>
                                        </tr>
                                        <%  } %>
                                    </tbody>
                                </table>
                            </div>

                            <% } else { %>
                            <div class="text-center py-5 text-muted">
                                <i class="bi bi-camera-video-off"
                                   style="font-size:3rem; color:rgba(13,31,60,.15);"></i>
                                <h5 class="mt-3" style="color:var(--navy);">
                                    Sin teleconsultas registradas
                                </h5>
                                <p class="small">Aparecerán aquí automáticamente cuando un paciente agende una cita por Teleconsulta.</p>
                            </div>
                            <% }%>
                        </div>
                    </div>

                </div>

                <footer class="py-4 text-center mt-5 footer-dark rounded-4">
                    <small>© 2026 Clínica UPN — Gestión de Salud</small>
                </footer>
            </div>
        </div>

        <%-- MODAL: confirmar activacion fuera de horario --%>
        <div class="modal fade" id="modalConfirmarActivar" tabindex="-1" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content">
                    <div class="modal-header border-0 pb-0">
                        <h5 class="modal-title logo-name">
                            <i class="bi bi-exclamation-triangle-fill me-2" style="color:var(--gold);"></i>Aún no es la hora
                        </h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body pt-2">
                        <p class="text-muted mb-0">No está cerca de la hora agendada de esta teleconsulta. ¿Activarla de todas formas?</p>
                    </div>
                    <div class="modal-footer border-0">
                        <button type="button" class="btn btn-outline-secondary rounded-pill" data-bs-dismiss="modal">Cancelar</button>
                        <form id="formConfirmarActivar" method="post" action="<%=request.getContextPath()%>/personalMedico/teleconsulta">
                            <input type="hidden" name="action" value="activar">
                            <input type="hidden" name="idConsulta" id="inputIdConsultaActivar">
                    <button type="submit" class="btn btn-gold rounded-pill px-4" title="Confirmar activación de la sala">
                                <i class="bi bi-power me-1"></i>Activar de todas formas
                            </button>
                        </form>
                    </div>
                </div>
            </div>
        </div>

        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
        <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                if (document.getElementById('tablaTeleconsultas')) {
                    new DataTable('#tablaTeleconsultas', {
                        language: window.CLINICA_DT_ES,
                        order: [[1, 'desc'], [2, 'desc']]
                    });
                }
            });

            let activacionEnCurso = false;
            const formularioActivacion = document.getElementById('formConfirmarActivar');
            formularioActivacion.addEventListener('submit', function (event) {
                if (activacionEnCurso) {
                    event.preventDefault();
                    return;
                }
                activacionEnCurso = true;
                formularioActivacion.setAttribute('aria-busy', 'true');
                formularioActivacion.querySelector('[type="submit"]').disabled = true;
            });

            function activarTeleconsulta(idConsulta, cercaDeHora) {
                if (activacionEnCurso) return;
                document.getElementById('inputIdConsultaActivar').value = idConsulta;
                if (cercaDeHora) {
                    formularioActivacion.requestSubmit();
                } else {
                    new bootstrap.Modal(document.getElementById('modalConfirmarActivar')).show();
                }
            }
        </script>
    </body>
</html>
