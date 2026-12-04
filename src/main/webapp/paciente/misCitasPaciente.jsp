<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="pe.edu.clases.Cita"%>
<%@ include file="/paciente/security.jsp" %>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <link rel="stylesheet" href="https://cdn.datatables.net/2.3.8/css/dataTables.dataTables.min.css">
        <title>Mis Citas — Clínica UPN</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/misCitasPaciente.css">
    </head>
    <body>
        <%@ include file="barraPaciente.jsp" %>
        <div class="main-content">

            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Mis Citas Médicas</h1>
                    <p class="mb-0 opacity-75">Gestiona tu historial y citas activas</p>
                </div>
            </section>

            <div class="container pb-5">

                <%-- MENSAJES --%>
                <%        String msg = request.getParameter("msg");
                    List<Cita> citas = (List<Cita>) request.getAttribute("listaCitas");
                    // Calcular stats
                    int total = 0, pendientes = 0, atendidas = 0, canceladas = 0;
                    if (citas != null) {
                        total = citas.size();
                        for (Cita c : citas) {
                            String e = c.getEstado();
                            if ("Pendiente".equalsIgnoreCase(e)) {
                                pendientes++;
                            } else if ("Atendida".equalsIgnoreCase(e) || "Finalizada".equalsIgnoreCase(e)) {
                                atendidas++;
                            } else if ("Cancelada".equalsIgnoreCase(e)) {
                                canceladas++;
                            }
                        }
                    }
                %>
                <% if ("cancelado".equals(msg)) { %><div class="alert alert-success alert-dismissible fade show rounded-3"><i class="bi bi-check-circle me-2"></i>Cita cancelada correctamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div><% } %>
                <% if ("eliminado".equals(msg)) { %><div class="alert alert-warning alert-dismissible fade show rounded-3"><i class="bi bi-trash me-2"></i>Cita eliminada del historial.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div><% } %>
                <% if ("error".equals(msg)) { %><div class="alert alert-danger alert-dismissible fade show rounded-3"><i class="bi bi-exclamation-triangle me-2"></i>No se pudo procesar la operación.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div><% }%>

                <%-- COLA DE ESPERA --%>
                <%
                    java.util.Map<String,Object> citaHoy = (java.util.Map<String,Object>) request.getAttribute("citaHoy");
                    if (citaHoy != null) {
                        String estadoHoy = (String) citaHoy.get("estado");
                        String horaHoy   = (String) citaHoy.get("hora");
                        String medHoy    = (String) citaHoy.get("nombreMedico");
                        int posHoy       = (int)    citaHoy.get("posicion");
                        boolean enAtencion = "En Atencion".equalsIgnoreCase(estadoHoy) || "En Atención".equalsIgnoreCase(estadoHoy);
                        String alertStyle = enAtencion
                            ? "background:linear-gradient(135deg,#ff6b35,#f7931e); color:#fff;"
                            : "background:linear-gradient(135deg,#0d1f3c,#1a3a6b); color:#fff;";
                %>
                <div class="rounded-4 p-4 mb-4" style="<%= alertStyle %>">
                    <div class="d-flex align-items-center justify-content-between flex-wrap gap-3">
                        <div class="d-flex align-items-center gap-3">
                            <div style="width:56px;height:56px;border-radius:50%;background:rgba(255,255,255,.2);
                                        display:flex;align-items:center;justify-content:center;font-size:1.8rem;">
                                <%= enAtencion ? "🩺" : "🕐" %>
                            </div>
                            <div>
                                <div class="fw-bold fs-5 mb-1">
                                    <%= enAtencion ? "¡Estás siendo atendido!" : "Cita programada hoy" %>
                                </div>
                                <div class="opacity-90 small">
                                    <i class="bi bi-clock me-1"></i><%= horaHoy %> &nbsp;·&nbsp;
                                    <i class="bi bi-person-badge me-1"></i><%= medHoy %>
                                </div>
                            </div>
                        </div>
                        <% if (!enAtencion) { %>
                        <div class="text-center" style="background:rgba(255,255,255,.15); border-radius:16px; padding:12px 24px;">
                            <div style="font-size:2rem; font-weight:700; line-height:1;"><%= posHoy %></div>
                            <div class="small opacity-90">Tu turno en cola</div>
                        </div>
                        <% } else { %>
                        <div class="text-center" style="background:rgba(255,255,255,.15); border-radius:16px; padding:12px 24px;">
                            <i class="bi bi-activity" style="font-size:2rem;"></i>
                            <div class="small opacity-90 mt-1">En consulta</div>
                        </div>
                        <% } %>
                    </div>
                </div>
                <% } %>

                <%-- ENCABEZADO --%>
                <div class="d-flex justify-content-end mb-3">
                    <a href="<%=request.getContextPath()%>/CitaPacienteServlet" class="btn btn-gold px-4">
                        <i class="bi bi-calendar-plus me-1"></i>Agendar nueva cita
                    </a>
                </div>

                <%-- STATS MINI --%>
                <div class="row g-3 mb-4">
                    <div class="col-6 col-md-3">
                        <div class="stat-mini">
                            <div class="stat-num" style="color:#0d1f3c;"><%= total%></div>
                            <small class="text-muted">Total</small>
                        </div>
                    </div>
                    <div class="col-6 col-md-3">
                        <div class="stat-mini">
                            <div class="stat-num" style="color:#856404;"><%= pendientes%></div>
                            <small class="text-muted">Pendientes</small>
                        </div>
                    </div>
                    <div class="col-6 col-md-3">
                        <div class="stat-mini">
                            <div class="stat-num" style="color:#0a5c36;"><%= atendidas%></div>
                            <small class="text-muted">Atendidas</small>
                        </div>
                    </div>
                    <div class="col-6 col-md-3">
                        <div class="stat-mini">
                            <div class="stat-num" style="color:#842029;"><%= canceladas%></div>
                            <small class="text-muted">Canceladas</small>
                        </div>
                    </div>
                </div>

                <%-- TABLA DE CITAS --%>
                <div class="card p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="logo-name mb-0">Historial de Citas</h5>
                        <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;">
                            <%= total%> registros
                        </span>
                    </div>

                    <div class="table-responsive">
                        <table id="tablaMisCitas" class="table table-hover align-middle">
                            <thead>
                                <tr>
                                    <th>Médico</th>
                                    <th>Tipo</th>
                                    <th>Fecha</th>
                                    <th>Hora</th>
                                    <th>Estado</th>
                                    <th class="text-end">Acciones</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    if (citas != null && !citas.isEmpty()) {
                                        for (Cita c : citas) {
                                            String estado = c.getEstado();
                                            boolean esAtendida = "Atendida".equalsIgnoreCase(estado) || "Finalizada".equalsIgnoreCase(estado);
                                            String etiqueta = esAtendida ? "Atendida" : (estado != null ? estado : "-");
                                            String badgeStyle;
                                            String badgeIcon;
                                            if (esAtendida) {
                                                badgeStyle = "background:rgba(25,135,84,.12);color:#0a5c36;";
                                                badgeIcon = "bi-check-circle";
                                            } else if ("Cancelada".equalsIgnoreCase(estado)) {
                                                badgeStyle = "background:rgba(220,53,69,.1);color:#842029;";
                                                badgeIcon = "bi-x-circle";
                                            } else if ("Confirmada".equalsIgnoreCase(estado)) {
                                                badgeStyle = "background:rgba(13,110,253,.12);color:#084298;";
                                                badgeIcon = "bi-calendar-check";
                                            } else if ("En Espera".equalsIgnoreCase(estado)) {
                                                badgeStyle = "background:rgba(255,193,7,.2);color:#856404;";
                                                badgeIcon = "bi-hourglass-split";
                                            } else if ("En Atencion".equalsIgnoreCase(estado) || "En Atención".equalsIgnoreCase(estado)) {
                                                badgeStyle = "background:rgba(255,107,53,.15);color:#c05000;";
                                                badgeIcon = "bi-activity";
                                            } else {
                                                badgeStyle = "background:rgba(255,193,7,.15);color:#856404;";
                                                badgeIcon = "bi-clock";
                                            }
                                %>
                                <%
                                    String tipoCita = c.getTipoCita() != null ? c.getTipoCita() : "Presencial";
                                    String tipoIcon = "Teleconsulta".equalsIgnoreCase(tipoCita) ? "bi-camera-video"
                                            : "Domicilio".equalsIgnoreCase(tipoCita) ? "bi-house-door" : "bi-hospital";
                                    String tipoColor = "Teleconsulta".equalsIgnoreCase(tipoCita) ? "#198754"
                                            : "Domicilio".equalsIgnoreCase(tipoCita) ? "#6f42c1" : "#0d1f3c";
                                %>
                                <tr>
                                    <td><div class="fw-semibold"><%= c.getNombreMedico() != null ? c.getNombreMedico() : "Médico"%></div></td>
                                    <td>
                                        <span class="badge rounded-pill px-3 py-2" style="background:rgba(0,0,0,.06); color:<%= tipoColor %>;">
                                            <i class="bi <%= tipoIcon %> me-1"></i><%= tipoCita %>
                                        </span>
                                    </td>
                                    <td><%= c.getFecha() != null ? c.getFecha() : "-"%></td>
                                    <td><%= c.getHora() != null ? c.getHora() : "-"%></td>
                                    <td>
                                        <span class="badge rounded-pill px-3 py-2" style="<%= badgeStyle %>"><i class="bi <%= badgeIcon %> me-1"></i><%= etiqueta %></span>
                                        <% if ("Pendiente".equalsIgnoreCase(c.getPagoEstado())) { %>
                                        <span class="badge rounded-pill px-3 py-2 bg-danger d-block mt-1" style="width:fit-content;">
                                            <i class="bi bi-cash-coin me-1"></i>Falta pagar
                                        </span>
                                        <% } %>
                                    </td>
                                    <td class="text-end">
                                        <div class="d-flex gap-1 justify-content-end">
                                            <% if ("Teleconsulta".equalsIgnoreCase(tipoCita) && !esAtendida && !"Cancelada".equalsIgnoreCase(estado)) {%>
                                            <a href="<%=request.getContextPath()%>/paciente/teleconsulta"
                                               class="btn btn-sm btn-outline-success rounded-pill px-3">
                                                <i class="bi bi-camera-video me-1"></i>Ir a Teleconsulta
                                            </a>
                                            <% } %>
                                            <% if ("Pendiente".equalsIgnoreCase(estado)) {%>
                                            <form action="<%=request.getContextPath()%>/CancelarCitaServlet" method="post"
                                                  class="d-inline" onsubmit="return confirmarAccion(this, '¿Cancelar esta cita?');">
                                                <input type="hidden" name="idCita" value="<%= c.getIdCita()%>">
                                                <button type="submit" class="btn btn-sm btn-outline-warning rounded-pill px-3">
                                                    <i class="bi bi-x-circle me-1"></i>Cancelar
                                                </button>
                                            </form>
                                            <% } %>
                                        </div>
                                    </td>
                                </tr>
                                <%
                                    }
                                } else {
                                %>
                                <tr>
                                    <td colspan="6" class="text-center py-5 text-muted">
                                        <i class="bi bi-calendar-x fs-2 d-block mb-2"></i>
                                        Todavía no tienes citas registradas.
                                    </td>
                                </tr>
                                <% }%>
                            </tbody>
                        </table>
                    </div>
                </div>

            </div>
            <footer class="py-4 text-center mt-3" style="background:#080e1c; color:rgba(255,255,255,.45);">
                <small>© 2026 Clínica Privada del Norte</small>
            </footer>
        </div>

        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
        <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                if (document.getElementById('tablaMisCitas')) {
                    new DataTable('#tablaMisCitas', {
                        language: {url: 'https://cdn.datatables.net/plug-ins/2.0.8/i18n/es-ES.json'},
                        // Antes ordenaba por fecha/hora de la cita (columnas 3 y 4);
                        // ahora se respeta el orden del SP (fechaCreacion DESC).
                        order: []
                    });
                }
            });
        </script>
    </body>
</html>
