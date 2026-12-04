<%-- 
    Document   : homeAdmin
    Created on : 24 abr 2026, 10:57:09 p.m.
    Author     : xyw
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%-- Verificación de sesión y rol (seguridad a nivel JSP) --%>
<%@ include file="/admin/security.jsp" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <title>Panel Admin</title>
        <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
    </head>

    <body>

        <%@ include file="sidebar.jsp" %>
        <div class="main-content">

            <!-- HERO -->
            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Panel de Administración</h1>
                    <p class="mb-0 opacity-75">Bienvenido, <%= nombreAdmin%> — control total del sistema</p>
                </div>
            </section>

            <div class="container pb-5" style="padding-top:90px;">

                <% if (request.getAttribute("errorDashboard") != null) { %>
                <div class="alert alert-danger">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i>${errorDashboard}
                </div>
                <% } %>

                <!-- ── ESTADÍSTICAS PRINCIPALES ──────────────────────────────── -->
                <h5 class="text-muted mb-3">Resumen del sistema</h5>
                <div class="row g-3 mb-5">

                    <div class="col-12 col-sm-6 col-md-4">
                        <div class="card stat-card p-4 h-100">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <p class="text-muted mb-1 small">Pacientes</p>
                                    <div class="stat-num" style="color:#0d1f3c;">${pacientes}</div>
                                    <p class="text-muted small mb-0">Registrados</p>
                                </div>
                                <span style="font-size:2.5rem;">🧑‍⚕️</span>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-sm-6 col-md-4">
                        <div class="card stat-card gold p-4 h-100">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <p class="text-muted mb-1 small">Personal Médico</p>
                                    <div class="stat-num" style="color:#c4880a;">${medicos}</div>
                                    <p class="text-muted small mb-0">${doctores} doctores · ${practicantes} practicantes</p>
                                </div>
                                <span style="font-size:2.5rem;">👨‍⚕️</span>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-sm-6 col-md-4">
                        <div class="card stat-card p-4 h-100">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <p class="text-muted mb-1 small">Administradores</p>
                                    <div class="stat-num" style="color:#0d1f3c;">${admins}</div>
                                    <p class="text-muted small mb-0">Control del sistema</p>
                                </div>
                                <span style="font-size:2.5rem;">🔐</span>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-sm-6 col-md-4">
                        <div class="card stat-card p-4 h-100">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <p class="text-muted mb-1 small">Farmacéuticos</p>
                                    <div class="stat-num" style="color:#0d1f3c;">${farmaceuticos}</div>
                                    <p class="text-muted small mb-0">Personal de farmacia</p>
                                </div>
                                <span style="font-size:2.5rem;">💊</span>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-sm-6 col-md-4">
                        <div class="card stat-card p-4 h-100">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <p class="text-muted mb-1 small">Recepcionistas</p>
                                    <div class="stat-num" style="color:#0d1f3c;">${recepcionistas}</div>
                                    <p class="text-muted small mb-0">Atención al público</p>
                                </div>
                                <span style="font-size:2.5rem;">🗂️</span>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-sm-6 col-md-4">
                        <div class="card stat-card p-4 h-100">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <p class="text-muted mb-1 small">Practicantes</p>
                                    <div class="stat-num" style="color:#0d1f3c;">${practicantes}</div>
                                    <p class="text-muted small mb-0">En formación</p>
                                </div>
                                <span style="font-size:2.5rem;">🩺</span>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-sm-6">
                        <div class="card stat-card green p-4 h-100">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <p class="text-muted mb-1 small">Citas Hoy</p>
                                    <div class="stat-num text-success">${citasHoy}</div>
                                    <p class="text-muted small mb-0">Programadas para hoy</p>
                                </div>
                                <span style="font-size:2.5rem;">📅</span>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-sm-6">
                        <div class="card stat-card p-4 h-100" style="border-left-color:#dc3545;">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <p class="text-muted mb-1 small">Citas Pendientes</p>
                                    <div class="stat-num text-danger">${citasPendientes}</div>
                                    <p class="text-muted small mb-0">En espera de atención</p>
                                </div>
                                <span style="font-size:2.5rem;">⏳</span>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-sm-6">
                        <div class="card stat-card p-4 h-100" style="border-left-color:#198754;">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <p class="text-muted mb-1 small">Ingresos del Mes</p>
                                    <div class="stat-num text-success">S/ ${ingresosDelMes}</div>
                                    <p class="text-muted small mb-0">Ventas farmacia</p>
                                </div>
                                <span style="font-size:2.5rem;">💰</span>
                            </div>
                        </div>
                    </div>

                </div>

                <!-- ── GRÁFICOS ───────────────────────────────────────────── -->
                <h5 class="text-muted mb-3">Estadísticas</h5>
                <div class="row g-4 mb-5">
                    <div class="col-md-6">
                        <div class="card p-4">
                            <h6 class="logo-name mb-3">Citas por mes (últimos 6 meses)</h6>
                            <canvas id="chartCitas" height="200"></canvas>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="card p-4">
                            <h6 class="logo-name mb-3">Ingresos por mes (S/)</h6>
                            <canvas id="chartIngresos" height="200"></canvas>
                        </div>
                    </div>
                </div>

                <!-- ── GESTIÓN DEL SISTEMA ───────────────────────────────────── -->
                <h5 class="text-muted mb-3">Gestión del sistema</h5>
                <div class="row g-4 mb-5">

                    <div class="col-md-4">
                        <div class="card p-4 text-center h-100">
                            <span style="font-size:2.5rem;">🧑‍⚕️</span>
                            <h5 class="mt-2">Pacientes</h5>
                            <p class="text-muted small">Alta, edición y baja de pacientes</p>
                            <a href="${pageContext.request.contextPath}/admin/usuarios?tipo=paciente"
                               class="btn btn-gold mt-auto">Gestionar</a>
                        </div>
                    </div>

                    <div class="col-md-4">
                        <div class="card p-4 text-center h-100">
                            <span style="font-size:2.5rem;">👨‍⚕️</span>
                            <h5 class="mt-2">Personal Médico</h5>
                            <p class="text-muted small">Doctores y practicantes</p>
                            <a href="${pageContext.request.contextPath}/admin/usuarios?tipo=medico"
                               class="btn btn-gold mt-auto">Gestionar</a>
                        </div>
                    </div>

                    <div class="col-md-4">
                        <div class="card p-4 text-center h-100">
                            <span style="font-size:2.5rem;">👤</span>
                            <h5 class="mt-2">Administradores</h5>
                            <p class="text-muted small">Control de acceso al sistema</p>
                            <a href="${pageContext.request.contextPath}/admin/usuarios?tipo=administrador"
                               class="btn btn-gold mt-auto">Gestionar</a>
                        </div>
                    </div>

                </div>

            </div>

            <!-- FOOTER -->
            <footer class="py-4 text-center mt-auto border-top">
                <small class="text-muted">© 2026 Clínica UPN</small>
            </footer>

        </div>
    <script>
    (function(){
        const navy = '#0d1f3c', gold = '#c4880a';
        new Chart(document.getElementById('chartCitas'), {
            type: 'bar',
            data: {
                labels: ${citasLabels},
                datasets: [{label:'Citas', data: ${citasData},
                    backgroundColor: 'rgba(13,31,60,.7)', borderRadius:6}]
            },
            options: {responsive:true, plugins:{legend:{display:false}},
                scales:{y:{beginAtZero:true, ticks:{stepSize:1}}}}
        });
        new Chart(document.getElementById('chartIngresos'), {
            type: 'line',
            data: {
                labels: ${ingresosLabels},
                datasets: [{label:'Ingresos S/', data: ${ingresosData},
                    borderColor: gold, backgroundColor: 'rgba(196,136,10,.1)',
                    fill:true, tension:0.4, pointBackgroundColor: gold}]
            },
            options: {responsive:true, plugins:{legend:{display:false}},
                scales:{y:{beginAtZero:true}}}
        });
    })();
    </script>
    </body>
</html>
