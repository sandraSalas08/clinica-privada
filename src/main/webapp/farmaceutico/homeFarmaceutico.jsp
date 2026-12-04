<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ include file="/farmaceutico/security.jsp" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <%@ include file="/bootstrap.jsp" %>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <title>Panel Farmacia — Clínica UPN</title>
</head>
<body>
    <%@ include file="barraFarmaceutico.jsp" %>
    <div class="main-content">

        <section class="hero-admin text-center mb-4">
            <div class="container">
                <h1 class="mb-1">Panel de Farmacia</h1>
                <p class="mb-0 opacity-75">Bienvenido/a, <%= nombreFar %> — Gestión de medicamentos y ventas</p>
            </div>
        </section>

        <div class="container pb-5">
<% if (Boolean.TRUE.equals(request.getAttribute("panelError"))) { %><div class="alert alert-danger" role="alert">No se pudieron cargar los datos del panel. Actualiza la página para volver a intentarlo.</div><% } %>

            <%-- STATS --%>
            <div class="row g-3 mb-5">
                <div class="col-md-3 col-sm-6">
                    <div class="card stat-card p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <p class="text-muted mb-1 small">Medicamentos activos</p>
                                <div class="stat-num" style="color:var(--navy);">${empty totalMeds ? '—' : totalMeds}</div>
                                <p class="text-muted small mb-0">En catálogo</p>
                            </div>
                            <span style="font-size:2.5rem;">💊</span>
                        </div>
                    </div>
                </div>
                <div class="col-md-3 col-sm-6">
                    <div class="card stat-card p-4 h-100" style="border-left-color:#dc3545;">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <p class="text-muted mb-1 small">Stock bajo (&lt; 10 und.)</p>
                                <div class="stat-num text-danger">${empty stockBajo ? '—' : stockBajo}</div>
                                <p class="text-muted small mb-0">Requieren reposición</p>
                            </div>
                            <span style="font-size:2.5rem;">⚠️</span>
                        </div>
                    </div>
                </div>
                <div class="col-md-3 col-sm-6">
                    <div class="card stat-card gold p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <p class="text-muted mb-1 small">Recetas pendientes</p>
                                <div class="stat-num" style="color:var(--gold);">${empty recetasPend ? '—' : recetasPend}</div>
                                <p class="text-muted small mb-0">Por despachar</p>
                            </div>
                            <span style="font-size:2.5rem;">📋</span>
                        </div>
                    </div>
                </div>
                <div class="col-md-3 col-sm-6">
                    <div class="card stat-card green p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <p class="text-muted mb-1 small">Ventas de hoy</p>
                                <div class="stat-num text-success">${empty ventasHoy ? '—' : ventasHoy}</div>
                                <p class="text-muted small mb-0">Despachadas</p>
                            </div>
                            <span style="font-size:2.5rem;">🛒</span>
                        </div>
                    </div>
                </div>
            </div>

            <%-- ALERTAS STOCK BAJO --%>
            <% if (request.getAttribute("stockBajo") instanceof Number && ((Number)request.getAttribute("stockBajo")).intValue() > 0) { %>
            <div class="alert alert-warning d-flex align-items-center gap-2 mb-4">
                <i class="bi bi-exclamation-triangle-fill fs-5"></i>
                <span>Hay <strong>${empty stockBajo ? '—' : stockBajo}</strong> medicamentos con stock crítico (menos de 10 unidades). <a href="<%=request.getContextPath()%>/farmaceutico/medicamentos" class="alert-link">Ver medicamentos</a></span>
            </div>
            <% } %>

            <%-- ALERTA VENCIMIENTO PRÓXIMO --%>
            <% if (request.getAttribute("lotesPorVencer") instanceof Number && ((Number)request.getAttribute("lotesPorVencer")).intValue() > 0) { %>
            <div class="alert alert-danger d-flex align-items-center gap-2 mb-4">
                <i class="bi bi-hourglass-split fs-5"></i>
                <span><strong>${empty lotesPorVencer ? '—' : lotesPorVencer}</strong> lote(s) vencidos o que vencen en los próximos 30 días. <a href="<%=request.getContextPath()%>/farmaceutico/medicamentos" class="alert-link">Revisar en Medicamentos → Lotes</a></span>
            </div>
            <% } %>

            <%-- ACCIONES RÁPIDAS --%>
            <h5 class="text-muted mb-3">Acciones rápidas</h5>
            <div class="row g-4">
                <div class="col-md-4">
                    <div class="card p-4 text-center h-100">
                        <span style="font-size:2.5rem;">💊</span>
                        <h5 class="mt-2">Medicamentos</h5>
                        <p class="text-muted small">Agregar, editar y controlar stock</p>
                        <a href="<%=request.getContextPath()%>/farmaceutico/medicamentos" class="btn btn-gold mt-auto">Gestionar</a>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card p-4 text-center h-100">
                        <span style="font-size:2.5rem;">📋</span>
                        <h5 class="mt-2">Recetas &amp; Ventas</h5>
                        <p class="text-muted small">Despachar recetas médicas y registrar ventas</p>
                        <a href="<%=request.getContextPath()%>/farmaceutico/ventas" class="btn btn-gold mt-auto position-relative">
                            Despachar
                            <% if (request.getAttribute("recetasPend") instanceof Number && ((Number)request.getAttribute("recetasPend")).intValue() > 0) { %>
                            <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" style="font-size:.65rem;">${empty recetasPend ? '—' : recetasPend}</span>
                            <% } %>
                        </a>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card p-4 text-center h-100">
                        <span style="font-size:2.5rem;">🧾</span>
                        <h5 class="mt-2">Comprobantes</h5>
                        <p class="text-muted small">Boletas y facturas emitidas</p>
                        <a href="<%=request.getContextPath()%>/farmaceutico/comprobantes" class="btn btn-gold mt-auto">Ver</a>
                    </div>
                </div>
            </div>

        </div>

        <footer class="py-4 text-center border-top mt-4">
            <small class="text-muted">© 2026 Clínica UPN — Farmacia</small>
        </footer>
    </div>
</body>
</html>
