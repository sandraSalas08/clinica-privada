<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="pe.edu.clases.Paciente"%>
<%@page import="pe.edu.clases.Triaje"%>
<%@page import="pe.edu.clases.AplicacionEnfermeria"%>
<%@ include file="/enfermero/security.jsp" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <%@ include file="/bootstrap.jsp" %>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <title>Historial de Pacientes — Clínica UPN</title>
</head>
<body>
    <%@ include file="barraEnfermero.jsp" %>
    <div class="main-content">

        <section class="hero-admin text-center mb-4">
            <div class="container">
                <h1 class="mb-1">Historial de Pacientes</h1>
                <p class="mb-0 opacity-75">Busca un paciente para ver la evolución de sus signos vitales</p>
            </div>
        </section>

        <div class="container pb-5" style="padding-top:90px;">

            <div class="card p-4 mb-4">
                <form action="<%=request.getContextPath()%>/enfermero/historial" method="get" class="d-flex gap-2">
                    <input type="text" name="busqueda" class="form-control" placeholder="Buscar por DNI o nombre..."
                           value="<%= request.getAttribute("busqueda") != null ? request.getAttribute("busqueda") : "" %>">
                    <button type="submit" class="btn btn-gold px-4"><i class="bi bi-search me-1"></i>Buscar</button>
                </form>
            </div>

            <%
                List<Paciente> resultados = (List<Paciente>) request.getAttribute("resultados");
                if (resultados != null) {
            %>
            <div class="card p-4 mb-4">
                <h6 class="fw-semibold mb-3">Resultados</h6>
                <% if (!resultados.isEmpty()) { %>
                <div class="list-group">
                    <% for (Paciente p : resultados) { %>
                    <a href="<%=request.getContextPath()%>/enfermero/historial?idPaciente=<%= p.getIdPaciente() %>"
                       class="list-group-item list-group-item-action d-flex justify-content-between align-items-center">
                        <span><%= p.getNombre() %></span>
                        <span class="text-muted small">DNI <%= p.getDni() %></span>
                    </a>
                    <% } %>
                </div>
                <% } else { %>
                <p class="text-muted mb-0">No se encontraron pacientes.</p>
                <% } %>
            </div>
            <% } %>

            <%
                Paciente sel = (Paciente) request.getAttribute("pacienteSeleccionado");
                if (sel != null) {
                    List<Triaje> triajes = (List<Triaje>) request.getAttribute("triajes");
                    List<AplicacionEnfermeria> aplicaciones = (List<AplicacionEnfermeria>) request.getAttribute("aplicaciones");
            %>
            <div class="card p-4 mb-4">
                <h5 class="logo-name mb-3"><i class="bi bi-person-fill me-2"></i><%= sel.getNombre() %> <span class="text-muted small">— DNI <%= sel.getDni() %></span></h5>

                <h6 class="fw-semibold mt-4 mb-3"><i class="bi bi-heart-pulse me-2" style="color:var(--gold);"></i>Historial de Triaje</h6>
                <% if (triajes != null && !triajes.isEmpty()) { %>
                <div class="table-responsive">
                    <table class="table table-hover align-middle">
                        <thead>
                            <tr>
                                <th>Fecha</th><th>Peso</th><th>Talla</th><th>IMC</th><th>P. Arterial</th>
                                <th>Temp.</th><th>FC</th><th>FR</th><th>SatO2</th><th>Enfermero(a)</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Triaje t : triajes) { %>
                            <tr>
                                <td><small><%= t.getFechaHora() %></small></td>
                                <td><%= t.getPeso() != null ? t.getPeso() + " kg" : "—" %></td>
                                <td><%= t.getTalla() != null ? t.getTalla() + " cm" : "—" %></td>
                                <td><%= t.getImc() != null ? t.getImc() : "—" %></td>
                                <td><%= t.getPresionArterial() != null ? t.getPresionArterial() : "—" %></td>
                                <td><%= t.getTemperatura() != null ? t.getTemperatura() + "°C" : "—" %></td>
                                <td><%= t.getFrecuenciaCardiaca() != null ? t.getFrecuenciaCardiaca() + " lpm" : "—" %></td>
                                <td><%= t.getFrecuenciaRespiratoria() != null ? t.getFrecuenciaRespiratoria() + " rpm" : "—" %></td>
                                <td><%= t.getSaturacionOxigeno() != null ? t.getSaturacionOxigeno() + "%" : "—" %></td>
                                <td><small class="text-muted"><%= t.getNombreEnfermero() %></small></td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
                <% } else { %>
                <p class="text-muted small">Sin registros de triaje aún.</p>
                <% } %>

                <h6 class="fw-semibold mt-4 mb-3"><i class="bi bi-syringe me-2" style="color:var(--gold);"></i>Procedimientos Administrados</h6>
                <% if (aplicaciones != null && !aplicaciones.isEmpty()) { %>
                <ul class="list-group">
                    <% for (AplicacionEnfermeria a : aplicaciones) { %>
                    <li class="list-group-item">
                        <div class="d-flex justify-content-between">
                            <div>
                                <div class="fw-semibold"><%= a.getDescripcion() %></div>
                                <% if (a.getObservaciones() != null && !a.getObservaciones().isBlank()) { %>
                                <div class="text-muted small"><%= a.getObservaciones() %></div>
                                <% } %>
                            </div>
                            <div class="text-muted small text-end"><%= a.getFechaHora() %><br><%= a.getNombreEnfermero() %></div>
                        </div>
                    </li>
                    <% } %>
                </ul>
                <% } else { %>
                <p class="text-muted small">Sin procedimientos registrados aún.</p>
                <% } %>
            </div>
            <% } %>

            <footer class="py-4 text-center mt-5 rounded-4" style="background:#080e1c; color:rgba(255,255,255,.5);">
                <small>© 2026 Clínica Privada del Norte — Portal Enfermería</small>
            </footer>
        </div>
    </div>
</body>
</html>
