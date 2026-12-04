<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="pe.edu.clases.Cita"%>
<%@ include file="/enfermero/security.jsp" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <%@ include file="/bootstrap.jsp" %>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <title>Panel Enfermería — Clínica UPN</title>
</head>
<body>
    <%@ include file="barraEnfermero.jsp" %>
    <div class="main-content">

        <section class="hero-admin text-center mb-4">
            <div class="container">
                <h1 class="mb-1">Panel de Enfermería</h1>
                <p class="mb-0 opacity-75">Bienvenida, <%= nombreEnf %> — Triaje y atención de pacientes</p>
            </div>
        </section>

        <div class="container pb-5" style="padding-top:90px;">

            <%-- STATS --%>
            <div class="row g-3 mb-4">
                <div class="col-md-4">
                    <div class="card stat-card p-4 h-100">
                        <p class="text-muted mb-1 small">Citas Hoy</p>
                        <div class="stat-num" style="color:var(--navy);">${totalHoy}</div>
                        <p class="text-muted small mb-0">Presencial / Domicilio</p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card stat-card p-4 h-100">
                        <p class="text-muted mb-1 small">Ya con Triaje</p>
                        <div class="stat-num" style="color:#198754;">${yaTriajeadas}</div>
                        <p class="text-muted small mb-0">Listas para el médico</p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card stat-card p-4 h-100">
                        <p class="text-muted mb-1 small">Pendientes de Triaje</p>
                        <div class="stat-num" style="color:#c4880a;">${pendientesTriaje}</div>
                        <p class="text-muted small mb-0">Por atender</p>
                    </div>
                </div>
            </div>

            <div class="row g-3 mb-4">
                <div class="col-md-6">
                    <a href="<%=request.getContextPath()%>/enfermero/triaje" class="text-decoration-none">
                        <div class="card p-4 h-100" style="border-left:4px solid #c4880a;">
                            <div class="d-flex align-items-center gap-3">
                                <i class="bi bi-clipboard2-pulse" style="font-size:2rem;color:#c4880a;"></i>
                                <div>
                                    <h5 class="mb-1" style="color:var(--navy);">Agenda / Triaje</h5>
                                    <p class="text-muted small mb-0">Ver la agenda del día y registrar signos vitales</p>
                                </div>
                            </div>
                        </div>
                    </a>
                </div>
                <div class="col-md-6">
                    <a href="<%=request.getContextPath()%>/enfermero/historial" class="text-decoration-none">
                        <div class="card p-4 h-100" style="border-left:4px solid #0d1f3c;">
                            <div class="d-flex align-items-center gap-3">
                                <i class="bi bi-graph-up" style="font-size:2rem;color:#0d1f3c;"></i>
                                <div>
                                    <h5 class="mb-1" style="color:var(--navy);">Historial de Pacientes</h5>
                                    <p class="text-muted small mb-0">Buscar tendencia de signos vitales por paciente</p>
                                </div>
                            </div>
                        </div>
                    </a>
                </div>
            </div>

            <%-- SIGUIENTE EN AGENDA --%>
            <div class="card p-4">
                <h5 class="logo-name mb-3">Próximos en agenda</h5>
                <%
                    List<Cita> agenda = (List<Cita>) request.getAttribute("agenda");
                %>
                <% if (agenda != null && !agenda.isEmpty()) { %>
                <div class="table-responsive">
                    <table class="table table-hover align-middle">
                        <thead><tr><th>Hora</th><th>Paciente</th><th>Tipo</th><th>Estado</th><th class="text-end">Acción</th></tr></thead>
                        <tbody>
                            <% int mostrados = 0; for (Cita c : agenda) { if (mostrados >= 5) break; mostrados++; %>
                            <tr>
                                <td><%= c.getHora() %></td>
                                <td><%= c.getNombrePaciente() %></td>
                                <td><span class="badge rounded-pill px-3 py-2" style="background:rgba(13,31,60,.08); color:#0d1f3c;"><%= c.getTipoCita() %></span></td>
                                <td>
                                    <% if (c.isTieneTriaje()) { %>
                                    <span class="badge rounded-pill px-3 py-2 bg-success">Triaje listo</span>
                                    <% } else { %>
                                    <span class="badge rounded-pill px-3 py-2 bg-warning text-dark">Pendiente</span>
                                    <% } %>
                                </td>
                                <td class="text-end">
                                    <a href="<%=request.getContextPath()%>/enfermero/atender?idCita=<%= c.getIdCita() %>" class="btn btn-sm btn-gold">
                                        <i class="bi bi-heart-pulse me-1"></i><%= c.isTieneTriaje() ? "Ver / Editar" : "Atender" %>
                                    </a>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
                <% } else { %>
                <div class="text-center py-5 text-muted">
                    <i class="bi bi-calendar-check fs-2 d-block mb-2"></i>
                    No hay citas presenciales/domicilio programadas para hoy.
                </div>
                <% } %>
            </div>

            <footer class="py-4 text-center mt-5 rounded-4" style="background:#080e1c; color:rgba(255,255,255,.5);">
                <small>© 2026 Clínica Privada del Norte — Portal Enfermería</small>
            </footer>
        </div>
    </div>
</body>
</html>
