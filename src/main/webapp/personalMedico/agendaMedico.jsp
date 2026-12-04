<%@page import="pe.edu.clases.Cita"%>
<%@page import="pe.edu.clases.PersonalMedico"%>
<%@page import="java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%@ include file="/personalMedico/security.jsp" %>

<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <link rel="stylesheet" href="https://cdn.datatables.net/2.3.8/css/dataTables.dataTables.min.css">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/fullcalendar@6/main.min.css">
        <script src="https://cdn.jsdelivr.net/npm/fullcalendar@6/index.global.min.js"></script>
        <script src="https://cdn.jsdelivr.net/npm/fullcalendar@6/locales-all.global.min.js"></script>
        <title>Agenda Médica — Clínica UPN</title>
    </head>
    <body>

        <%@ include file="barraMedico.jsp" %>


        <div class="main-content">
            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Agenda de Consultas</h1>
                    <p class="mb-0 opacity-75">Bienvenido, <%= (nombreDoc != null) ? nombreDoc : "Especialista"%></p>
                </div>
            </section>
            <div class="container pb-5">

                <%-- MENSAJES --%>
                <%
                    String msg = request.getParameter("msg");
                    String paramIdAtencion = request.getParameter("idAtencion");
                    String paramIdPaciente = request.getParameter("idPaciente");
                    if ("atendido".equals(msg)) {
                %><div class="alert alert-success alert-dismissible fade show rounded-3 d-flex align-items-center">
                    <div class="me-auto">
                        <i class="bi bi-check-circle me-2"></i>Paciente atendido correctamente.
                    </div>
                    <% if (paramIdAtencion != null && paramIdPaciente != null) { %>
                    <a href="<%=request.getContextPath()%>/personalMedico/receta?idAtencion=<%= paramIdAtencion %>&idPaciente=<%= paramIdPaciente %>"
                       class="btn btn-gold btn-sm rounded-pill ms-3 flex-shrink-0">
                        <i class="bi bi-prescription2 me-1"></i>Crear Receta
                    </a>
                    <% } %>
                    <button type="button" class="btn-close ms-2" data-bs-dismiss="alert"></button>
                </div><%
                } else if ("ya_atendida".equals(msg)) {
                %><div class="alert alert-warning alert-dismissible fade show rounded-3">
                    <i class="bi bi-exclamation-triangle me-2"></i>Esta cita ya fue atendida anteriormente.
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div><%
                } else if ("error".equals(msg)) {
                %><div class="alert alert-danger alert-dismissible fade show rounded-3">
                    <i class="bi bi-x-circle me-2"></i>Error al registrar la atención.
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div><%
                } else if ("delegado".equals(msg)) {
                %><div class="alert alert-success alert-dismissible fade show rounded-3">
                    <i class="bi bi-person-check me-2"></i>Cita delegada al practicante correctamente.
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div><%
                } else if ("errorDelegar".equals(msg)) {
                %><div class="alert alert-danger alert-dismissible fade show rounded-3">
                    <i class="bi bi-x-circle me-2"></i>No se pudo delegar la cita. Puede que ya haya cambiado de estado.
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div><%
                    } %>

                <%-- Un practicante solo recibe citas que su supervisor le delega. --%>
                <% String nombreSupervisor = (String) request.getAttribute("nombreSupervisor"); %>
                <% if (nombreSupervisor != null) { %>
                <div class="alert alert-info d-flex align-items-center rounded-3 mb-4">
                    <i class="bi bi-person-badge me-2"></i>
                    Estas citas te fueron delegadas por tu supervisor: <strong class="ms-1"><%= nombreSupervisor %></strong>
                </div>
                <% } %>
                <%
                    @SuppressWarnings("unchecked")
                    List<PersonalMedico> practicantesAsignados = (List<PersonalMedico>) request.getAttribute("practicantesAsignados");
                    boolean puedeDelegar = practicantesAsignados != null && !practicantesAsignados.isEmpty();
                %>
                <%
                    StringBuilder eventosJs = new StringBuilder();
                    if (listaCitas != null) {
                        for (Cita c : listaCitas) {
                            String est = c.getEstado() != null ? c.getEstado() : "";
                            String color = "#ffc107";
                            if (est.toLowerCase().contains("espera")) {
                                color = "#0dcaf0";
                            } else if (est.toLowerCase().contains("atenci")) {
                                color = "#0d6efd";
                            } else if (est.equalsIgnoreCase("Atendida") || est.equalsIgnoreCase("Finalizada")) {
                                color = "#198754";
                            } else if (est.equalsIgnoreCase("Cancelada")) {
                                color = "#dc3545";
                            }
                            String paciente = c.getNombrePaciente() != null ? c.getNombrePaciente().replace("'", "") : "Paciente";
                            eventosJs.append("{title:'").append(paciente).append("',start:'")
                                    .append(c.getFecha()).append("T").append(c.getHora()).append("',color:'")
                                    .append(color).append("'},");
                        }
                    }
                %>
                <div class="card p-4 mb-4">
                    <h5 class="logo-name mb-3">
                        <i class="bi bi-calendar-week me-2" style="color:var(--gold);"></i>
                        Vista de Calendario
                    </h5>
                    <div id="calendarioAgenda"></div>
                </div>
                <div class="card p-4">
                    <h5 class="logo-name mb-4">
                        <i class="bi bi-calendar3 me-2" style="color:var(--gold);"></i>
                        Pacientes Programados
                    </h5>

                    <div class="table-responsive">
                        <table id="tablaPacientesProgramados" class="table table-hover align-middle">
                            <thead>
                                <tr>
                                    <th>Hora</th>
                                    <th>Paciente</th>
                                    <th>Tipo</th>
                                    <th>Estado</th>
                                    <th class="text-end">Acción</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    if (listaCitas != null && !listaCitas.isEmpty()) {
                                        for (Cita c : listaCitas) {
                                            String estado = c.getEstado() != null ? c.getEstado() : "";
                                            boolean pendiente = "Pendiente".equalsIgnoreCase(estado) || "Solicitada".equalsIgnoreCase(estado) || "Confirmada".equalsIgnoreCase(estado);
                                            boolean enEspera = estado.toLowerCase().contains("espera");
                                            boolean enAtencion = estado.toLowerCase().contains("atenci");
                                            boolean atendida = "Atendida".equalsIgnoreCase(estado) || "Finalizada".equalsIgnoreCase(estado);
                                            String etiqueta = atendida ? "Atendida" : estado;
                                            // Badge de estado
                                            String badgeCss = pendiente ? "badge-pendiente"
                                                    : enEspera ? "bg-info text-white"
                                                            : enAtencion ? "bg-primary text-white"
                                                                    : atendida ? "badge-atendida"
                                                                            : "badge-cancelada";

                                            String tipoCita = c.getTipoCita() != null ? c.getTipoCita() : "Presencial";
                                            boolean esTeleconsulta = "Teleconsulta".equalsIgnoreCase(tipoCita);
                                            boolean esDomicilio = "Domicilio".equalsIgnoreCase(tipoCita);
                                            // Pago en efectivo elegido pero Recepcion aun no lo cobro —
                                            // ni "Llamar" ni "Ir a Teleconsulta" ni "Registrar" deberian
                                            // dejar avanzar (el guardado final ya esta bloqueado en el
                                            // servlet, pero aca se evita hasta ofrecer el boton).
                                            boolean pagoPendienteCita = "Pendiente".equalsIgnoreCase(c.getPagoEstado());
                                            String tipoIcon = esTeleconsulta ? "bi-camera-video"
                                                    : esDomicilio ? "bi-house-door" : "bi-hospital";
                                            String tipoColor = esTeleconsulta ? "#198754"
                                                    : esDomicilio ? "#6f42c1" : "var(--navy)";

                                            boolean puedeEntrarTele = false;
                                            if (esTeleconsulta) {
                                                try {
                                                    java.time.LocalDateTime citaDT = java.time.LocalDateTime.of(
                                                            java.time.LocalDate.parse(c.getFecha()),
                                                            java.time.LocalTime.parse(c.getHora().length() > 5 ? c.getHora().substring(0,5) : c.getHora()));
                                                    java.time.LocalDateTime ahora = java.time.LocalDateTime.now();
                                                    puedeEntrarTele = !ahora.isBefore(citaDT.minusMinutes(10)) && !ahora.isAfter(citaDT.plusHours(2));
                                                } catch (Exception exFecha) {
                                                    puedeEntrarTele = true;
                                                }
                                            }
                                %>
                                <tr>
                                    <td class="fw-bold" style="color:var(--navy);">
                                        <%= c.getHora() != null ? c.getHora() : "-"%>
                                    </td>
                                    <td>
                                        <div class="fw-semibold"><%= c.getNombrePaciente() != null ? c.getNombrePaciente() : "-"%></div>
                                        <small class="text-muted">Cita #<%= c.getIdCita()%></small>
                                    </td>
                                    <td>
                                        <span class="badge rounded-pill px-3 py-2" style="background:rgba(0,0,0,.06); color:<%= tipoColor %>;">
                                            <i class="bi <%= tipoIcon %> me-1"></i><%= tipoCita %>
                                        </span>
                                    </td>
                                    <td>
                                        <span class="badge rounded-pill px-3 py-2 <%= badgeCss%>">
                                            <%= etiqueta%>
                                        </span>
                                    </td>
                                    <td class="text-end">
                                        <% if (pagoPendienteCita && !atendida) { %>
                                        <span class="badge rounded-pill px-3 py-2 bg-danger">
                                            <i class="bi bi-cash-coin me-1"></i>Pago pendiente
                                        </span>
                                        <% } else { %>
                                        <% if (esTeleconsulta && puedeEntrarTele && !atendida) { %>
                                        <a href="https://meet.jit.si/clinicaupn-cita-<%= c.getIdCita() %>" target="_blank"
                                           class="btn btn-outline-success btn-sm rounded-pill px-3 me-1">
                                            <i class="bi bi-camera-video-fill me-1"></i>Entrar
                                        </a>
                                        <% } %>
                                        <% if (esTeleconsulta && (enEspera || pendiente)) {%>
                                        <%-- Antes tambien habia un atajo "Registrar Atencion" directo
                                             aca — se quita: para teleconsulta primero hay que activar
                                             la sala desde "Ir a Teleconsulta" (con su propio aviso de
                                             "no esta cerca de la hora"), recien ahi se puede atender. --%>
                                        <a href="<%=request.getContextPath()%>/personalMedico/teleconsulta"
                                           class="btn btn-outline-primary btn-sm rounded-pill px-3 me-1">
                                            <i class="bi bi-camera-video me-1"></i>Ir a Teleconsulta
                                        </a>
                                        <% } else if (esDomicilio && (enEspera || pendiente)) {%>
                                        <%-- A domicilio: el doctor ya esta en casa del paciente cuando
                                             abre la app, no tiene sentido "llamar a sala". Se registra
                                             directo. --%>
                                        <a href="<%=request.getContextPath()%>/personalMedico/atenderCita?idCita=<%= c.getIdCita()%>&idPaciente=<%= c.getIdPaciente()%>&nombrePaciente=<%= c.getNombrePaciente() != null ? c.getNombrePaciente() : ""%>&fecha=<%= c.getFecha() != null ? c.getFecha() : ""%>&hora=<%= c.getHora() != null ? c.getHora() : ""%>"
                                           class="btn btn-gold btn-sm rounded-pill px-3">
                                            <i class="bi bi-clipboard2-pulse me-1"></i>Registrar Atenci&#243;n
                                        </a>
                                        <% } else if (enEspera || pendiente) {%>
                                        <%-- Presencial: primero hay que "Llamar" (pasa a En Atencion) —
                                             antes tambien habia un atajo "Registrar" directo que se
                                             saltaba este paso, se quita para que el flujo sea siempre
                                             el mismo: activar primero, recien despues registrar. --%>
                                        <form action="<%=request.getContextPath()%>/EstadoCitaServlet" method="post" class="d-inline">
                                            <input type="hidden" name="accion" value="cambiarEstado">
                                            <input type="hidden" name="idCita" value="<%= c.getIdCita()%>">
                                            <input type="hidden" name="nuevoEstado" value="En Atencion">
                                            <button type="submit" class="btn btn-primary btn-sm rounded-pill px-3 me-1">
                                                <i class="bi bi-mic me-1"></i>Llamar
                                            </button>
                                        </form>
                                        <% } else if (enAtencion) {%>
                                        <%-- Botón Finalizar Tx --%>
                                        <a href="<%=request.getContextPath()%>/personalMedico/atenderCita?idCita=<%= c.getIdCita()%>&idPaciente=<%= c.getIdPaciente()%>&nombrePaciente=<%= c.getNombrePaciente() != null ? c.getNombrePaciente() : ""%>&fecha=<%= c.getFecha() != null ? c.getFecha() : ""%>&hora=<%= c.getHora() != null ? c.getHora() : ""%>"
                                           class="btn btn-gold btn-sm rounded-pill px-3">
                                            <i class="bi bi-clipboard2-pulse me-1"></i>Finalizar Atenci&#243;n
                                        </a>
                                        <% } else if (atendida) { %>
                                        <span class="text-muted small">
                                            <i class="bi bi-check-circle-fill me-1" style="color:#198754;"></i>
                                            Atendida
                                        </span>
                                        <% } else { %>
                                        <span class="text-muted small">—</span>
                                        <% } %>
                                        <% } %>
                                        <% if (pendiente && puedeDelegar) { %>
                                        <button type="button" class="btn btn-outline-secondary btn-sm rounded-pill px-3"
                                                onclick="abrirDelegar(<%= c.getIdCita() %>, '<%= c.getNombrePaciente() != null ? c.getNombrePaciente().replace("'", "") : "" %>')">
                                            <i class="bi bi-person-check me-1"></i>Delegar
                                        </button>
                                        <% } %>
                                    </td>
                                </tr>
                                <%
                                    }
                                } else {
                                %>
                                <tr>
                                    <td colspan="5" class="text-center py-5 text-muted">
                                        <i class="bi bi-calendar-x fs-2 d-block mb-2"
                                           style="color:rgba(13,31,60,.15);"></i>
                                        No hay citas programadas en tu agenda.
                                    </td>
                                </tr>
                                <% }%>
                            </tbody>
                        </table>
                    </div>
                </div>

                <% if (puedeDelegar) { %>
                <div class="modal fade" id="modalDelegar" tabindex="-1">
                    <div class="modal-dialog modal-dialog-centered">
                        <div class="modal-content rounded-4">
                            <form action="<%=request.getContextPath()%>/personalMedico/agenda" method="post">
                                <div class="modal-header">
                                    <h5 class="modal-title logo-name"><i class="bi bi-person-check me-2"></i>Delegar Cita</h5>
                                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                </div>
                                <div class="modal-body">
                                    <p class="text-muted small mb-3">Paciente: <strong id="delegarPaciente" class="text-dark"></strong></p>
                                    <input type="hidden" name="idCita" id="delegarIdCita">
                                    <label class="form-label fw-semibold small">Asignar a practicante</label>
                                    <select name="idPracticante" class="form-select" required>
                                        <option value="">-- Seleccionar --</option>
                                        <% for (PersonalMedico pr : practicantesAsignados) { %>
                                        <option value="<%= pr.getIdPersonalMedico() %>"><%= pr.getNombre() %></option>
                                        <% } %>
                                    </select>
                                </div>
                                <div class="modal-footer">
                                    <button type="button" class="btn btn-outline-secondary rounded-pill" data-bs-dismiss="modal">Cancelar</button>
                                    <button type="submit" class="btn btn-gold rounded-pill px-4">Confirmar</button>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>
                <% } %>

                <footer class="py-4 text-center mt-5 footer-dark rounded-4">
                    <small>© 2026 Clínica Privada del Norte — Portal Médico</small>
                </footer>
            </div>
        </div> <!-- main content close -->
        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
        <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                // Verificamos si la tabla existe en el HTML antes de llamar a DataTables
                if (document.getElementById('tablaPacientesProgramados')) {
                    let table = new DataTable('#tablaPacientesProgramados', {
                        language: {url: 'https://cdn.datatables.net/plug-ins/2.0.8/i18n/es-ES.json'}
                    });
                }
            });
            function abrirDelegar(idCita, nombrePaciente) {
                document.getElementById('delegarIdCita').value = idCita;
                document.getElementById('delegarPaciente').textContent = nombrePaciente || '-';
                new bootstrap.Modal(document.getElementById('modalDelegar')).show();
            }
            var calendar = new FullCalendar.Calendar(document.getElementById('calendarioAgenda'), {
                initialView: 'timeGridWeek',
                locale: 'es',
                headerToolbar: {left: 'prev,next today', center: 'title', right: 'dayGridMonth,timeGridWeek,listWeek'},
                height: 600,
                events: [<%= eventosJs.toString()%>]
            });
            calendar.render();
        </script>
    </body>
</html>