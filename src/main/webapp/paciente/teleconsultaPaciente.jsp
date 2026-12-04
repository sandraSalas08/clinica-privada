<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>

<%@ include file="/paciente/security.jsp" %>

<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <link rel="stylesheet" href="https://cdn.datatables.net/2.3.8/css/dataTables.dataTables.min.css">
        <title>Teleconsulta — Clínica UPN</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/teleconsultaPaciente.css">
    </head>
    <body>

        <%@ include file="barraPaciente.jsp" %>
        <div class="main-content">

            <section class="tele-hero text-center">
                <div class="container">
                    <div class="mb-3">
                        <span style="background:rgba(196,136,10,.2); color:#f0a830; border:1px solid rgba(196,136,10,.3); border-radius:50px; padding:.3rem 1rem; font-size:.85rem;">
                            <i class="bi bi-camera-video me-1"></i>Telemedicina
                        </span>
                    </div>
                    <h1 class="mb-2">Teleconsulta Médica</h1>
                    <p class="mb-0 opacity-75">Conecta con tu médico desde casa, de forma segura y cómoda.</p>
                </div>
            </section>

            <%        int idPaciente = (int) session.getAttribute("idPaciente");
                @SuppressWarnings(
                        
                
                "unchecked")
                List<Map<String, Object>> teleconsultas = (List<Map<String, Object>>) request.getAttribute("teleconsultas");
            %>

            <div class="container py-5">

                <%-- INFO GENERAL --%>
                <div class="row g-4 mb-5">
                    <div class="col-md-6">
                        <div class="p-4" style="background:#fff; border-radius:20px; text-align:center; border:1px solid rgba(13,31,60,.08);">
                            <div style="background:rgba(25,135,84,.1); width:60px; height:60px; border-radius:16px; display:inline-flex; align-items:center; justify-content:center; font-size:1.6rem; color:#198754; margin-bottom:1rem;">
                                <i class="bi bi-camera-reels-fill"></i>
                            </div>
                            <h6 style="color:#0d1f3c;">Jitsi Meet</h6>
                            <p class="text-muted small">Plataforma abierta y segura, sin necesidad de cuenta ni instalar nada.</p>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="p-4" style="background:#fff; border-radius:20px; text-align:center; border:1px solid rgba(13,31,60,.08);">
                            <div style="background:rgba(196,136,10,.1); width:60px; height:60px; border-radius:16px; display:inline-flex; align-items:center; justify-content:center; font-size:1.6rem; color:#c4880a; margin-bottom:1rem;">
                                <i class="bi bi-shield-check-fill"></i>
                            </div>
                            <h6 style="color:#0d1f3c;">100% Seguro</h6>
                            <p class="text-muted small">Conexión cifrada. Tu privacidad y datos médicos protegidos.</p>
                        </div>
                    </div>
                </div>

                <%-- MIS TELECONSULTAS --%>
                <div class="card p-4">
                    <h5 class="logo-name mb-4">Mis Teleconsultas</h5>

                    <div class="table-responsive">
                        <table id="tablaMisTeleconsultas" class="table table-hover align-middle">
                            <thead>
                                <tr>
                                    <th>Médico</th>
                                    <th>Fecha</th>
                                    <th>Hora</th>
                                    <th>Estado</th>
                                    <th class="text-end">Acción</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    if (teleconsultas != null && !teleconsultas.isEmpty()) {
                                        for (Map<String, Object> t : teleconsultas) {
                                            String estado = (String) t.get("estado");
                                            String nombreMed = (String) t.get("nombreMedico");
                                            String fecha = (String) t.get("fecha");
                                            String hora = (String) t.get("hora");

                                            String statusClass = "status-activa";
                                            if ("PROGRAMADA".equalsIgnoreCase(estado)) statusClass = "status-programada";
                                            else if ("EN CURSO".equalsIgnoreCase(estado)) statusClass = "status-curso";
                                            else if ("FINALIZADO".equalsIgnoreCase(estado)) statusClass = "status-finalizado";

                                            // Misma sala que usa el medico para que se encuentren en la misma llamada
                                            String sala = "clinicaupn-cita-" + t.get("idCita");
                                            String link = "https://meet.jit.si/" + sala;

                                            // Ya no depende de la hora — el boton de unirse aparece recien
                                            // cuando el medico activa la teleconsulta desde su panel.
                                            boolean programada = "PROGRAMADA".equalsIgnoreCase(estado);
                                %>
                                <tr>
                                    <td><div class="fw-semibold"><%= nombreMed != null ? nombreMed : "-"%></div></td>
                                    <td><%= fecha != null ? fecha : "-"%></td>
                                    <td><%= hora != null ? hora : "-"%></td>
                                    <td><span class="badge rounded-pill px-3 py-2 <%= statusClass%>"><%= estado != null ? estado : "-"%></span></td>
                                    <td class="text-end">
                                        <% if ("FINALIZADO".equalsIgnoreCase(estado)) { %>
                                        <span class="text-muted small"><i class="bi bi-check-circle me-1"></i>Finalizada</span>
                                        <% } else if (programada) { %>
                                        <span class="text-muted small"><i class="bi bi-hourglass-split me-1"></i>Esperando que el médico la active</span>
                                        <% } else { %>
                                        <a href="<%= link%>" target="_blank" class="btn btn-gold btn-sm px-3 rounded-pill">
                                            <i class="bi bi-box-arrow-up-right me-1"></i>Unirme
                                        </a>
                                        <% } %>
                                    </td>
                                </tr>
                                <%
                                    }
                                } else {
                                %>
                                <tr>
                                    <td colspan="5" class="text-center py-5 text-muted">
                                        <i class="bi bi-camera-video-off fs-2 d-block mb-2"></i>
                                        Sin teleconsultas programadas.
                                    </td>
                                </tr>
                                <% }%>
                            </tbody>
                        </table>
                    </div>
                </div>

                <%-- INSTRUCCIONES --%>
                <div class="mt-5 p-4" style="background:#fff; border-radius:20px; border:1px solid rgba(13,31,60,.08);">
                    <h5 class="logo-name mb-3">¿Cómo funciona?</h5>
                    <div class="row g-3">
                        <div class="col-md-3 text-center">
                            <div style="background:rgba(13,31,60,.06); width:44px; height:44px; border-radius:12px; display:inline-flex; align-items:center; justify-content:center; margin-bottom:.75rem;">
                                <i class="bi bi-calendar-check" style="color:#0d1f3c;"></i>
                            </div>
                            <p class="small fw-semibold" style="color:#0d1f3c;">1. Agenda tu cita</p>
                            <p class="text-muted" style="font-size:.78rem;">El médico configura la plataforma de videollamada.</p>
                        </div>
                        <div class="col-md-3 text-center">
                            <div style="background:rgba(196,136,10,.08); width:44px; height:44px; border-radius:12px; display:inline-flex; align-items:center; justify-content:center; margin-bottom:.75rem;">
                                <i class="bi bi-clock-history" style="color:#c4880a;"></i>
                            </div>
                            <p class="small fw-semibold" style="color:#0d1f3c;">2. Espera tu cita</p>
                            <p class="text-muted" style="font-size:.78rem;">Cuando esté activa, aparecerá el botón "Unirme".</p>
                        </div>
                        <div class="col-md-3 text-center">
                            <div style="background:rgba(66,133,244,.1); width:44px; height:44px; border-radius:12px; display:inline-flex; align-items:center; justify-content:center; margin-bottom:.75rem;">
                                <i class="bi bi-camera-video-fill" style="color:#4285f4;"></i>
                            </div>
                            <p class="small fw-semibold" style="color:#0d1f3c;">3. Únete a la llamada</p>
                            <p class="text-muted" style="font-size:.78rem;">Haz clic en "Unirme" para entrar a la videollamada.</p>
                        </div>
                        <div class="col-md-3 text-center">
                            <div style="background:rgba(25,135,84,.1); width:44px; height:44px; border-radius:12px; display:inline-flex; align-items:center; justify-content:center; margin-bottom:.75rem;">
                                <i class="bi bi-file-medical" style="color:#198754;"></i>
                            </div>
                            <p class="small fw-semibold" style="color:#0d1f3c;">4. Recibe tu diagnóstico</p>
                            <p class="text-muted" style="font-size:.78rem;">El médico registra tu atención en tu historia clínica.</p>
                        </div>
                    </div>
                </div>

            </div>
            <footer class="py-4 text-center" style="background:#080e1c; color:rgba(255,255,255,.5);">
                <small>© 2026 Clínica Privada del Norte — Pacientes</small>
            </footer>
        </div>


        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
        <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                if (document.getElementById('tablaMisTeleconsultas')) {
                    new DataTable('#tablaMisTeleconsultas', {
                        language: {url: 'https://cdn.datatables.net/plug-ins/2.0.8/i18n/es-ES.json'},
                        order: [[2, 'desc'], [3, 'desc']]
                    });
                }
            });
        </script>
    </body>
</html>
