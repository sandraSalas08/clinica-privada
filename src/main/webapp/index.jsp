<%-- 
    Document   : index
    Created on : 23 abr 2026, 11:33:20 p.m.
    Author     : xyw
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Map"%>
<%@page import="java.util.LinkedHashMap"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.ResultSet"%>
<%
    // Equipo médico real de la clínica para la landing pública (antes eran 3
    // nombres inventados a mano). Solo doctores activos (no practicantes).
    // La BD no almacena fotos; las vistas usan un avatar médico local.
    List<Map<String,String>> medicosPublico = new ArrayList<>();
    try (Connection conMedicos = new pe.edu.conexion.Conexion().conecta()) {
        String sqlMedicos = "SELECT u.nombre AS nombre, e.especialidad AS especialidad, m.idPersonalMedico AS id "
                          + "FROM personalmedico m "
                          + "JOIN usuario u ON m.idUsuario = u.idUsuario "
                          + "JOIN doctor d ON d.idPersonalMedico = m.idPersonalMedico "
                          + "LEFT JOIN especialidad e ON m.idEspecialidad = e.idEspecialidad "
                          + "WHERE m.activo = 1 "
                          + "ORDER BY u.nombre";
        // Dias/horas reales de cada medico, para que el modal de agendar como
        // invitado solo ofrezca fechas/horas en las que realmente atiende
        // (antes eran un <input type="date"> y <input type="time"> libres,
        // sin ninguna restriccion — se podia elegir cualquier dia u hora).
        pe.edu.dao.PersonalMedicoDAO dispDao = new pe.edu.dao.PersonalMedicoDAO(conMedicos);
        java.util.Map<Integer, String> diasPorMedico = dispDao.obtenerDiasAtencionPorMedico();
        java.util.Map<Integer, String> horariosPorMedico = dispDao.obtenerHorariosPorMedico();
        try (PreparedStatement psMedicos = conMedicos.prepareStatement(sqlMedicos);
             ResultSet rsMedicos = psMedicos.executeQuery()) {
            while (rsMedicos.next()) {
                String nombreMed = rsMedicos.getString("nombre");
                String especialidadMed = rsMedicos.getString("especialidad");
                if (especialidadMed == null) especialidadMed = "Medicina General";
                int idMed = rsMedicos.getInt("id");
                Map<String,String> med = new LinkedHashMap<>();
                med.put("id", String.valueOf(idMed));
                med.put("nombre", nombreMed);
                med.put("especialidad", especialidadMed);
                med.put("dias", diasPorMedico.getOrDefault(idMed, ""));
                med.put("horarios", horariosPorMedico.getOrDefault(idMed, ""));
                medicosPublico.add(med);
            }
        }
    } catch (Exception eMedicos) {
        eMedicos.printStackTrace();
    }

    // Especialidades reales de la BD para la seccion publica (antes eran 6
    // tarjetas escritas a mano que no reflejaban el catalogo real).
    List<Map<String,String>> especialidadesPublico = new ArrayList<>();
    try (Connection conEsp = new pe.edu.conexion.Conexion().conecta();
         PreparedStatement psEsp = conEsp.prepareStatement("SELECT especialidad FROM especialidad ORDER BY especialidad");
         ResultSet rsEsp = psEsp.executeQuery()) {
        while (rsEsp.next()) {
            Map<String,String> e = new LinkedHashMap<>();
            e.put("nombre", rsEsp.getString("especialidad"));
            especialidadesPublico.add(e);
        }
    } catch (Exception eEsp) {
        eEsp.printStackTrace();
    }
    // Rotacion fija de icono/color (la tabla especialidad no tiene columna
    // de icono) para que cada tarjeta se vea distinta sin tener que mantener
    // un mapeo manual por nombre.
    String[] espIconos = {"bi-heart-pulse", "bi-gender-female", "bi-egg-fried", "bi-brain",
                          "bi-activity", "bi-person-walking", "bi-eye", "bi-lungs",
                          "bi-emoji-smile", "bi-bandaid", "bi-droplet-half", "bi-moon-stars"};
    String[] espColores = {"var(--navy)", "var(--gold)", "#198754", "#6f42c1", "#0dcaf0", "#fd7e14"};

    // Monto real de la consulta presencial (Configuracion), para mostrarlo
    // en el paso de pago del modal de agendar como invitado.
    String montoInvitado = "50.00";
    try (Connection conMonto = new pe.edu.conexion.Conexion().conecta()) {
        montoInvitado = new pe.edu.dao.ConfiguracionDAO(conMonto).obtener("montoConsultaPresencial", "50.00");
    } catch (Exception eMonto) {
        eMonto.printStackTrace();
    }
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <%@include file="bootstrap.jsp"%>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/asistente.css?v=6">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <title>Clínica UPN — Privada del Norte</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/index.css?v=2">
        <style>
            .metodo-pago-card {
                border: 2px solid rgba(13,31,60,.12);
                border-radius: 14px;
                padding: 14px 8px;
                text-align: center;
                cursor: pointer;
                color: var(--navy, #0d1f3c);
                background: #fff;
                font: inherit;
                min-height: 82px;
                transition: border-color .15s, background-color .15s;
            }
            .metodo-pago-card:hover { background: rgba(196,136,10,.06); }
            .metodo-pago-card:focus-visible { outline: 3px solid rgba(196,136,10,.45); outline-offset: 2px; }
            .metodo-pago-card.selected {
                border-color: var(--gold, #c4880a);
                background: rgba(196,136,10,.1);
                font-weight: 600;
            }
        </style>
    </head>
    <body>

        <% if (request.getAttribute("guestError") != null) { %>
        <div class="alert alert-danger alert-dismissible fade show m-0 rounded-0 text-center" role="alert" style="margin-top:76px !important;">
            <i class="bi bi-exclamation-triangle-fill me-1"></i> <%= request.getAttribute("guestError") %>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
        </div>
        <% } %>
        <% if ("1".equals(request.getParameter("cuentaEliminada"))) { %>
        <div class="alert alert-success alert-dismissible fade show m-0 rounded-0 text-center" role="alert" style="margin-top:76px !important;">
            <i class="bi bi-check-circle-fill me-1"></i> Tu cuenta fue eliminada correctamente.
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
        </div>
        <% } %>

        <nav class="navbar navbar-expand-lg fixed-top">
            <div class="container">
                <a class="navbar-brand logo-name" href="#"><i class="bi bi-hospital me-1"></i> Cl&#237;nica UPN</a>
                <button class="navbar-toggler border-0" type="button" data-bs-toggle="collapse" data-bs-target="#navMenu" aria-controls="navMenu" aria-expanded="false" aria-label="Abrir menú principal">
                    <span class="navbar-toggler-icon"></span>
                </button>
                <div class="collapse navbar-collapse" id="navMenu">
                    <ul class="navbar-nav mx-auto gap-1">
                        <li class="nav-item"><a class="nav-link" href="#especialidades">Especialidades</a></li>
                        <li class="nav-item"><a class="nav-link" href="#telemedicina">Telemedicina</a></li>
                        <li class="nav-item"><a class="nav-link" href="#equipo">Equipo</a></li>
                        <li class="nav-item"><a class="nav-link" href="#contacto">Contacto</a></li>
                    </ul>
                    <a href="${pageContext.request.contextPath}/loginServlet" class="btn btn-gold">
                        <i class="bi bi-person-circle me-1"></i> Ingresar
                    </a>
                </div>
            </div>
        </nav>

        <!-- ──────────── HERO ──────────── -->
        <section class="hero pt-5">
            <div class="container py-5">
                <div class="row align-items-center g-5">
                    <div class="col-lg-7">
                        <span class="hero-badge"><i class="bi bi-shield-check me-1"></i> Acreditada · Certificada ISO</span>
                        <h1 class="mb-4">Cuidamos tu salud<br>con tecnología y<br>profesionales.</h1>
                        <p class="lead mb-5">Atención médica de excelencia con especialistas certificados, historia clínica digital y telemedicina integrada.</p>
                        <div class="d-flex flex-wrap gap-3">
                            <button type="button" class="btn btn-gold btn-lg px-4" onclick="abrirAgendarInvitado()">
                                Agendar Cita como Invitado <i class="bi bi-calendar-plus ms-1"></i>
                            </button>
                            <a href="#especialidades" class="btn btn-outline-navy btn-lg px-4" style="border-color:rgba(255,255,255,.4);color:#fff;">
                                Ver Especialidades
                            </a>
                        </div>
                    </div>
                    <div class="col-lg-5">
                        <div class="row g-3">
                            <div class="col-6"><div class="hero-stat"><div class="hero-stat-num">+500</div><small class="text-white-50">Pacientes atendidos</small></div></div>
                            <div class="col-6"><div class="hero-stat"><div class="hero-stat-num">+<%= especialidadesPublico.size() %></div><small class="text-white-50">Especialidades</small></div></div>
                            <div class="col-6"><div class="hero-stat"><div class="hero-stat-num">24/7</div><small class="text-white-50">Atención continua</small></div></div>
                            <div class="col-6"><div class="hero-stat"><div class="hero-stat-num">100%</div><small class="text-white-50">Historial digital</small></div></div>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- ──────────── ESPECIALIDADES ──────────── -->
        <section id="especialidades" class="py-6" style="padding: 6rem 0;">
            <div class="container">
                <div class="text-center mb-5">
                    <span class="section-tag">Nuestros servicios</span>
                    <h2 class="mt-2" style="color:var(--navy);">Especialidades Médicas</h2>
                    <p class="text-muted">Cobertura completa de atención primaria y especializada</p>
                </div>
                <div class="row g-4">
                    <%
                        for (int iEsp = 0; iEsp < especialidadesPublico.size(); iEsp++) {
                            String espNombre = especialidadesPublico.get(iEsp).get("nombre");
                            String espIcono = espIconos[iEsp % espIconos.length];
                            String espColor = espColores[iEsp % espColores.length];
                    %>
                    <div class="col-md-4 col-sm-6">
                        <div class="esp-card">
                            <div class="esp-icon" style="background:rgba(13,31,60,.08);"><i class="bi <%= espIcono %>" style="color:<%= espColor %>;"></i></div>
                            <h5 style="color:var(--navy);"><%= espNombre %></h5>
                            <p class="text-muted small">Atención especializada con profesionales certificados de Clínica UPN.</p>
                        </div>
                    </div>
                    <%
                        }
                        if (especialidadesPublico.isEmpty()) {
                    %>
                    <div class="col-12 text-center text-muted py-4">No hay especialidades registradas en este momento.</div>
                    <% } %>
                </div>
            </div>
        </section>

        <!-- ──────────── QUIÉN PUEDE ATENDERSE ──────────── -->
        <section style="padding: 5rem 0;">
            <div class="container">
                <div class="text-center mb-5">
                    <span class="section-tag">Comunidad UPN</span>
                    <h2 class="mt-2" style="color:var(--navy);">¿Quién puede atenderse aquí?</h2>
                    <p class="text-muted">Somos el centro de salud de la Universidad Privada del Norte, abierto también a la comunidad</p>
                </div>
                <div class="row g-4">
                    <div class="col-md-3 col-sm-6">
                        <div class="esp-card">
                            <div class="esp-icon" style="background:rgba(13,31,60,.08);"><i class="bi bi-mortarboard" style="color:var(--navy);"></i></div>
                            <h5 style="color:var(--navy);">Estudiantes UPN</h5>
                            <p class="text-muted small">Presentando tu carné universitario: 2 consultas gratuitas al año en Medicina General.</p>
                        </div>
                    </div>
                    <div class="col-md-3 col-sm-6">
                        <div class="esp-card">
                            <div class="esp-icon" style="background:rgba(196,136,10,.1);"><i class="bi bi-person-workspace" style="color:var(--gold);"></i></div>
                            <h5 style="color:var(--navy);">Docentes y Personal</h5>
                            <p class="text-muted small">Tarifa preferencial para docentes y personal administrativo de la universidad.</p>
                        </div>
                    </div>
                    <div class="col-md-3 col-sm-6">
                        <div class="esp-card">
                            <div class="esp-icon" style="background:rgba(25,135,84,.1);"><i class="bi bi-people" style="color:#198754;"></i></div>
                            <h5 style="color:var(--navy);">Familiares Directos</h5>
                            <p class="text-muted small">Acceso a tarifa reducida presentando el código del titular (estudiante o personal).</p>
                        </div>
                    </div>
                    <div class="col-md-3 col-sm-6">
                        <div class="esp-card">
                            <div class="esp-icon" style="background:rgba(111,66,193,.1);"><i class="bi bi-globe-americas" style="color:#6f42c1;"></i></div>
                            <h5 style="color:var(--navy);">Público en General</h5>
                            <p class="text-muted small">Abrimos también nuestras puertas a la comunidad, a tarifa regular.</p>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- ──────────── CÓMO FUNCIONA ──────────── -->
        <section style="background:var(--cream-dark); padding: 5rem 0;">
            <div class="container">
                <div class="text-center mb-5">
                    <span class="section-tag">Proceso simple</span>
                    <h2 class="mt-2" style="color:var(--navy);">¿Cómo funciona?</h2>
                </div>
                <div class="row g-4 align-items-start">
                    <div class="col-md-3 text-center">
                        <div class="step-circle mb-3">1</div>
                        <h6 style="color:var(--navy);">Regístrate</h6>
                        <p class="text-muted small">Crea tu cuenta de paciente con tus datos básicos.</p>
                    </div>
                    <div class="col-md-3 text-center">
                        <div class="step-circle mb-3">2</div>
                        <h6 style="color:var(--navy);">Elige especialidad</h6>
                        <p class="text-muted small">Selecciona la especialidad y el médico de tu preferencia.</p>
                    </div>
                    <div class="col-md-3 text-center">
                        <div class="step-circle mb-3">3</div>
                        <h6 style="color:var(--navy);">Agenda tu cita</h6>
                        <p class="text-muted small">Escoge fecha y hora disponible. Presencial o teleconsulta.</p>
                    </div>
                    <div class="col-md-3 text-center">
                        <div class="step-circle mb-3">4</div>
                        <h6 style="color:var(--navy);">Recibe atención</h6>
                        <p class="text-muted small">Tu historia clínica queda registrada digitalmente.</p>
                    </div>
                </div>
            </div>
        </section>

        <!-- ──────────── TELEMEDICINA ──────────── -->
        <section id="telemedicina" style="padding: 5rem 0;">
            <div class="container">
                <div class="tele-section">
                    <div class="row align-items-center g-4">
                        <div class="col-lg-7">
                            <span class="tele-badge"><i class="bi bi-camera-video me-1"></i> Teleconsulta</span>
                            <h2 style="color:#fff;" class="mb-3">Consulta desde<br>donde estés</h2>
                            <p style="color:rgba(255,255,255,.75);" class="mb-4">
                                Conecta con tu médico vía Google Meet o Jitsi. Recibe diagnóstico y receta sin salir de casa. Disponible para todas las especialidades.
                            </p>
                            <div class="row g-3 mb-4">
                                <div class="col-6">
                                    <div style="background:rgba(255,255,255,.08); border-radius:12px; padding:1rem;">
                                        <i class="bi bi-camera-video-fill" style="color:var(--gold-light); font-size:1.5rem;"></i>
                                        <p class="mb-0 mt-2 text-white small fw-semibold">Google Meet</p>
                                    </div>
                                </div>
                                <div class="col-6">
                                    <div style="background:rgba(255,255,255,.08); border-radius:12px; padding:1rem;">
                                        <i class="bi bi-camera-reels-fill" style="color:var(--gold-light); font-size:1.5rem;"></i>
                                        <p class="mb-0 mt-2 text-white small fw-semibold">Jitsi Meet</p>
                                    </div>
                                </div>
                            </div>
                            <a href="${pageContext.request.contextPath}/loginServlet" class="btn btn-gold px-4">
                                Iniciar Teleconsulta <i class="bi bi-arrow-right ms-1"></i>
                            </a>
                        </div>
                        <div class="col-lg-5 text-center">
                            <div style="background:rgba(255,255,255,.06); border-radius:24px; padding:3rem; border:1px solid rgba(255,255,255,.1);">
                                <i class="bi bi-laptop" style="font-size:5rem; color:rgba(255,255,255,.6);"></i>
                                <p class="text-white-50 mt-3 small">Disponible 24/7 para emergencias</p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- ──────────── EQUIPO MÉDICO ──────────── -->
        <section id="equipo" style="background:var(--cream-dark); padding: 5rem 0;">
            <div class="container">
                <div class="text-center mb-5">
                    <span class="section-tag">Profesionales</span>
                    <h2 class="mt-2" style="color:var(--navy);">Nuestro Equipo Médico</h2>
                    <p class="text-muted">Especialistas certificados comprometidos con tu bienestar</p>
                </div>
                <div class="row g-4">
                    <%
                        if (medicosPublico.isEmpty()) {
                    %>
                    <div class="col-12 text-center text-muted py-4">
                        No hay médicos activos registrados en este momento.
                    </div>
                    <%
                        }
                        for (Map<String,String> med : medicosPublico) {
                            String medNombre = med.get("nombre");
                            String medEspecialidad = med.get("especialidad");
                    %>
                    <div class="col-md-4">
                        <div class="team-card">
                            <img src="<%= request.getContextPath() %>/assets/medico-placeholder.svg" alt="Avatar del personal médico" class="team-avatar" style="object-fit:cover;" loading="lazy" decoding="async">
                            <h5 style="color:var(--navy);"><%= medNombre %></h5>
                            <span class="badge rounded-pill px-3 py-2" style="background:rgba(196,136,10,.12); color:var(--gold);"><%= medEspecialidad %></span>
                            <p class="text-muted small mt-3">Especialista certificado de Clínica UPN, disponible para tu atención.</p>
                        </div>
                    </div>
                    <%
                        }
                    %>
                </div>
                <div class="mt-5 p-4 rounded-4 text-center" style="background:#fff; border:1px solid rgba(13,31,60,.08);">
                    <i class="bi bi-mortarboard-fill" style="font-size:1.8rem; color:var(--gold);"></i>
                    <p class="mb-0 mt-2 text-muted">
                        Además, nuestros <strong>practicantes de Medicina de la UPN</strong> atienden siempre bajo la
                        supervisión directa de un médico certificado — parte de nuestro programa de formación clínica.
                    </p>
                </div>
            </div>
        </section>

        <!-- ──────────── TESTIMONIOS ──────────── -->
        <section style="padding: 5rem 0;">
            <div class="container">
                <div class="text-center mb-5">
                    <span class="section-tag">Testimonios</span>
                    <h2 class="mt-2" style="color:var(--navy);">Lo que dice nuestra comunidad</h2>
                </div>
                <div class="row g-4">
                    <div class="col-md-4">
                        <div class="contact-card h-100">
                            <i class="bi bi-quote" style="font-size:1.6rem; color:var(--gold);"></i>
                            <p class="text-muted small mt-2">"Pude sacar cita entre clases y me atendieron rapidísimo. Como estudiante, la consulta me salió gratis."</p>
                            <p class="fw-semibold mb-0 mt-3" style="color:var(--navy);">— Estudiante de Ingeniería de Sistemas</p>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="contact-card h-100">
                            <i class="bi bi-quote" style="font-size:1.6rem; color:var(--gold);"></i>
                            <p class="text-muted small mt-2">"Excelente atención del personal administrativo y tarifa preferencial. Se nota que piensan en la comunidad universitaria."</p>
                            <p class="fw-semibold mb-0 mt-3" style="color:var(--navy);">— Docente, Facultad de Ciencias de la Salud</p>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="contact-card h-100">
                            <i class="bi bi-quote" style="font-size:1.6rem; color:var(--gold);"></i>
                            <p class="text-muted small mt-2">"Me atendió un practicante supervisado por su doctor asignado, muy profesional. Buena iniciativa de la universidad."</p>
                            <p class="fw-semibold mb-0 mt-3" style="color:var(--navy);">— Paciente de la comunidad</p>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- ──────────── CONTACTO ──────────── -->
        <section id="contacto" style="padding: 5rem 0;">
            <div class="container">
                <div class="text-center mb-5">
                    <span class="section-tag">Ubícanos</span>
                    <h2 class="mt-2" style="color:var(--navy);">Contáctanos</h2>
                </div>
                <div class="row g-4 justify-content-center">
                    <div class="col-md-4">
                        <div class="contact-card text-center">
                            <i class="bi bi-geo-alt-fill" style="font-size:2rem; color:var(--gold);"></i>
                            <h6 class="mt-3" style="color:var(--navy);">Dirección</h6>
                            <p class="text-muted small">Dentro del Campus UPN, Pabellón de Bienestar Estudiantil<br>Av. Universitaria 1234, Los Olivos, Lima — Perú</p>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="contact-card text-center">
                            <i class="bi bi-telephone-fill" style="font-size:2rem; color:var(--gold);"></i>
                            <h6 class="mt-3" style="color:var(--navy);">Teléfono</h6>
                            <p class="text-muted small">(01) 123-4567<br>+51 987 654 321</p>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="contact-card text-center">
                            <i class="bi bi-clock-fill" style="font-size:2rem; color:var(--gold);"></i>
                            <h6 class="mt-3" style="color:var(--navy);">Horario</h6>
                            <p class="text-muted small">Ciclo regular: Lun–Vie 7:00 am – 8:00 pm<br>Vacaciones/receso: Lun–Vie 8:00 am – 2:00 pm</p>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- ──────────── FOOTER ──────────── -->
        <footer class="py-5">
            <div class="container">
                <div class="row g-4 mb-4">
                    <div class="col-md-4">
                        <p class="footer-brand mb-2"><i class="bi bi-hospital me-1"></i> Cl&#237;nica UPN</p>
                        <p class="small" style="color:rgba(255,255,255,.55);">Comprometidos con la salud y el bienestar de nuestra comunidad.</p>
                    </div>
                    <div class="col-md-4">
                        <p class="fw-semibold text-white mb-2">Especialidades</p>
                        <ul class="list-unstyled small" style="color:rgba(255,255,255,.55);">
                            <%
                                int limiteFooterEsp = Math.min(6, especialidadesPublico.size());
                                for (int iFe = 0; iFe < limiteFooterEsp; iFe++) {
                            %>
                            <li><%= especialidadesPublico.get(iFe).get("nombre") %></li>
                            <% }
                                if (especialidadesPublico.size() > limiteFooterEsp) { %>
                            <li>y <%= especialidadesPublico.size() - limiteFooterEsp %> más</li>
                            <% } %>
                        </ul>
                    </div>
                    <div class="col-md-4">
                        <p class="fw-semibold text-white mb-2">Acceso</p>
                        <ul class="list-unstyled small" style="color:rgba(255,255,255,.55);">
                            <li><a href="${pageContext.request.contextPath}/loginServlet" style="color:rgba(255,255,255,.55); text-decoration:none;">Portal Paciente</a></li>
                        </ul>
                    </div>
                </div>
                <hr style="border-color:rgba(255,255,255,.1);">
                <p class="text-center mb-0 small" style="color:rgba(255,255,255,.4);">© 2026 Clínica Privada del Norte — UPN. Todos los derechos reservados.</p>
            </div>
        </footer>

        <!-- ──────────── MODAL: ¿TIENES CUENTA? (gate antes de agendar) ──────────── -->
        <div class="modal fade" id="modalTienesCuenta" tabindex="-1" aria-labelledby="modalTienesCuentaLabel" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content">
                    <div class="modal-header border-0 pb-0">
                        <h5 class="modal-title" id="modalTienesCuentaLabel" style="color:var(--navy);">
                            <i class="bi bi-person-check me-2"></i>¿Ya tienes una cuenta?
                        </h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                    </div>
                    <div class="modal-body pt-2">
                        <p class="text-muted mb-0">Para poder llevarte al lugar correcto, cuéntanos si ya tienes una cuenta en Clínica UPN.</p>
                    </div>
                    <div class="modal-footer border-0 d-flex flex-column gap-2">
                        <a href="${pageContext.request.contextPath}/loginServlet" class="btn btn-outline-navy w-100">
                            <i class="bi bi-box-arrow-in-right me-1"></i> Sí, ya tengo cuenta
                        </a>
                        <button type="button" class="btn btn-gold w-100" onclick="continuarComoInvitado()">
                            <i class="bi bi-calendar-plus me-1"></i> No, quiero agendar como invitado
                        </button>
                    </div>
                </div>
            </div>
        </div>

        <!-- ──────────── MODAL: AGENDAR CITA COMO INVITADO (sin cuenta, 3 pasos) ──────────── -->
        <div class="modal fade" id="modalAgendarInvitado" tabindex="-1" aria-labelledby="modalAgendarInvitadoLabel" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content">
                    <form id="formAgendarInvitado" action="${pageContext.request.contextPath}/publico/agendar" method="post">
                        <input type="hidden" name="metodoPago" id="giMetodoPago">
                        <div class="modal-header">
                            <h5 class="modal-title" id="modalAgendarInvitadoLabel" style="color:var(--navy);">
                                <i class="bi bi-calendar-plus me-2"></i>Agendar cita como invitado
                                <small class="d-block text-muted fw-normal mt-1" id="giPasoIndicador" style="font-size:.75rem;">Paso 1 de 3 — Elige médico y horario</small>
                            </h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                        </div>
                        <div class="modal-body">

                            <%-- PASO 1: MEDICO / FECHA / HORA --%>
                            <div id="giPaso1">
                                <div class="mb-3">
                                    <label class="form-label small fw-semibold">Médico</label>
                                    <select class="form-select" name="idPersonalMedico" id="modalIdMedico" required
                                            onchange="modalLlenarFechas()">
                                        <option value="" disabled selected>Selecciona un médico</option>
                                        <%
                                            for (Map<String,String> med : medicosPublico) {
                                        %>
                                        <option value="<%= med.get("id") %>"
                                                data-dias="<%= med.get("dias") %>"
                                                data-horarios="<%= med.get("horarios") %>">
                                            <%= med.get("nombre") %> — <%= med.get("especialidad") %>
                                        </option>
                                        <%
                                            }
                                        %>
                                    </select>
                                </div>

                                <div class="row g-2 mb-2">
                                    <div class="col-6">
                                        <label class="form-label small fw-semibold" for="modalFecha">Fecha</label>
                                        <select class="form-select" name="fecha" id="modalFecha" required onchange="modalLlenarHoras()">
                                            <option value="">-- Primero elige médico --</option>
                                        </select>
                                    </div>
                                    <div class="col-6">
                                        <label class="form-label small fw-semibold" for="modalHora">Hora</label>
                                        <select class="form-select" name="hora" id="modalHora" required>
                                            <option value="">-- Primero elige fecha --</option>
                                        </select>
                                    </div>
                                </div>

                                <div class="mb-1">
                                    <label class="form-label small fw-semibold">Motivo (opcional)</label>
                                    <input type="text" class="form-control" name="motivo" maxlength="300" placeholder="Ej. Dolor de cabeza persistente">
                                </div>
                            </div>

                            <%-- PASO 2: METODO DE PAGO --%>
                            <div id="giPaso2" style="display:none;">
                                <p class="text-muted small mb-3">Monto de la consulta: <strong>S/ <%= montoInvitado %></strong></p>
                                <p class="small text-muted">Demostraci&oacute;n: no se realizan cargos bancarios reales.</p>
                                <div class="row g-2">
                                    <div class="col-4">
                                        <button type="button" class="metodo-pago-card w-100" data-valor="Efectivo" aria-pressed="false" onclick="giElegirMetodo(this)">
                                            <i class="bi bi-cash-coin fs-4"></i>
                                            <div class="small mt-1">Efectivo</div>
                                        </button>
                                    </div>
                                    <div class="col-4">
                                        <button type="button" class="metodo-pago-card w-100" data-valor="Tarjeta" aria-pressed="false" onclick="giElegirMetodo(this)">
                                            <i class="bi bi-credit-card fs-4"></i>
                                            <div class="small mt-1">Tarjeta</div>
                                        </button>
                                    </div>
                                    <div class="col-4">
                                        <button type="button" class="metodo-pago-card w-100" data-valor="Yape/Plin" aria-pressed="false" onclick="giElegirMetodo(this)">
                                            <i class="bi bi-phone fs-4"></i>
                                            <div class="small mt-1">Yape / Plin</div>
                                        </button>
                                    </div>
                                </div>
                                <div class="form-text mt-2">Si eliges Efectivo, pagas al llegar a recepción.</div>
                            </div>

                            <%-- PASO 3: DATOS PERSONALES --%>
                            <div id="giPaso3" style="display:none;">
                                <p class="text-muted small mb-2">Con estos datos creamos tu cuenta, para que luego puedas ingresar y gestionar tu cita.</p>
                                <div class="row g-2 mb-2">
                                    <div class="col-6">
                                    <label class="form-label small fw-semibold" for="giNombres">Nombres</label>
                                    <input type="text" class="form-control" id="giNombres" name="nombres" maxlength="60" autocomplete="given-name" required>
                                    </div>
                                    <div class="col-6">
                                    <label class="form-label small fw-semibold" for="giApellidos">Apellidos</label>
                                    <input type="text" class="form-control" id="giApellidos" name="apellidos" maxlength="60" autocomplete="family-name" required>
                                    </div>
                                </div>

                                <div class="row g-2 mb-2">
                                    <div class="col-6">
                                        <label class="form-label small fw-semibold">DNI</label>
                                        <input type="text" class="form-control" id="giDni" name="dni" maxlength="8" inputmode="numeric" autocomplete="off" pattern="\d{8}" title="8 dígitos numéricos" required>
                                    </div>
                                    <div class="col-6">
                                        <label class="form-label small fw-semibold">Teléfono</label>
                                        <input type="text" class="form-control" id="giTelefono" name="telefono" maxlength="9" inputmode="numeric" autocomplete="tel" pattern="\d{9}" title="9 dígitos" required>
                                    </div>
                                </div>

                                <div class="mb-1">
                                    <label class="form-label small fw-semibold">Correo (opcional)</label>
                                    <input type="email" class="form-control" id="giEmail" name="email" maxlength="100" autocomplete="email">
                                </div>
                            </div>

                        </div>
                        <div class="modal-footer">
                            <button type="button" class="btn btn-outline-navy" id="giBtnAtras" onclick="giIrPaso(-1)" style="display:none;">
                                <i class="bi bi-arrow-left me-1"></i> Atrás
                            </button>
                            <button type="button" class="btn btn-outline-navy" data-bs-dismiss="modal" id="giBtnCancelar">Cancelar</button>
                            <button type="button" class="btn btn-gold" id="giBtnSiguiente" onclick="giIrPaso(1)">
                                Siguiente <i class="bi bi-arrow-right ms-1"></i>
                            </button>
                            <button type="submit" class="btn btn-gold" id="giBtnConfirmar" style="display:none;">
                                <i class="bi bi-check2-circle me-1"></i> Confirmar cita
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>

        <script>
            // El botón "Agendar Cita como Invitado" ya no abre el formulario
            // directo — primero pregunta si la persona ya tiene cuenta (para
            // mandarla a login en vez de crearle una duplicada sin querer).
            function abrirAgendarInvitado() {
                if (typeof window.iniciarReservaInvitado === 'function') {
                    window.iniciarReservaInvitado();
                    return;
                }
                var launcher = document.getElementById('assistantLauncher');
                if (launcher) launcher.click();
            }

            function continuarComoInvitado() {
                abrirAgendarInvitado();
            }

            // ── Wizard de 3 pasos (médico/horario → pago → datos personales) ──
            let giPasoActual = 1;
            const GI_TITULOS = {
                1: 'Paso 1 de 3 — Elige médico y horario',
                2: 'Paso 2 de 3 — Método de pago',
                3: 'Paso 3 de 3 — Tus datos'
            };

            function giReiniciarWizard() {
                giPasoActual = 1;
                document.querySelectorAll('#formAgendarInvitado .metodo-pago-card').forEach(function (c) { c.classList.remove('selected'); c.setAttribute('aria-pressed', 'false'); });
                document.getElementById('giMetodoPago').value = '';
                giMostrarPaso();
            }

            function giValidarPasoActual() {
                var paso = document.getElementById('giPaso' + giPasoActual);
                var campos = paso.querySelectorAll('input, select');
                for (var i = 0; i < campos.length; i++) {
                    if (!campos[i].reportValidity()) return false;
                }
                if (giPasoActual === 2 && !document.getElementById('giMetodoPago').value) {
                    avisoPersonalizado('Elige cómo vas a pagar tu consulta.');
                    return false;
                }
                return true;
            }

            function giIrPaso(delta) {
                if (delta > 0 && !giValidarPasoActual()) return;
                giPasoActual = Math.min(3, Math.max(1, giPasoActual + delta));
                giMostrarPaso();
            }

            function giMostrarPaso() {
                [1, 2, 3].forEach(function (n) {
                    document.getElementById('giPaso' + n).style.display = (n === giPasoActual) ? 'block' : 'none';
                });
                document.getElementById('giPasoIndicador').textContent = GI_TITULOS[giPasoActual];
                document.getElementById('giBtnAtras').style.display = giPasoActual > 1 ? 'inline-block' : 'none';
                document.getElementById('giBtnCancelar').style.display = giPasoActual === 1 ? 'inline-block' : 'none';
                document.getElementById('giBtnSiguiente').style.display = giPasoActual < 3 ? 'inline-block' : 'none';
                document.getElementById('giBtnConfirmar').style.display = giPasoActual === 3 ? 'inline-block' : 'none';
            }

            function giElegirMetodo(el) {
                document.querySelectorAll('#formAgendarInvitado .metodo-pago-card').forEach(function (c) { c.classList.remove('selected'); c.setAttribute('aria-pressed', 'false'); });
                el.classList.add('selected');
                el.setAttribute('aria-pressed', 'true');
                document.getElementById('giMetodoPago').value = el.dataset.valor;
            }

            // Restringe fecha/hora a los dias y horas reales del medico elegido
            // (antes eran un <input type="date">/<input type="time"> libres, sin
            // ninguna relacion con el horario real del medico).
            const NOMBRES_DIA_INVITADO = {1:'Lun', 2:'Mar', 3:'Mié', 4:'Jue', 5:'Vie', 6:'Sáb', 7:'Dom'};
            const MESES_CORTO_INVITADO = ['ene','feb','mar','abr','may','jun','jul','ago','sep','oct','nov','dic'];

            function modalLlenarFechas() {
                const selMedico = document.getElementById('modalIdMedico');
                const opt = selMedico.options[selMedico.selectedIndex];
                const dias = (opt && opt.dataset.dias ? opt.dataset.dias : '').split(',').filter(Boolean);

                const selFecha = document.getElementById('modalFecha');
                selFecha.innerHTML = '';
                if (!dias.length) {
                    const sinHorario = document.createElement('option');
                    sinHorario.value = '';
                    sinHorario.textContent = 'Este profesional no tiene horarios publicados; elige otro.';
                    selFecha.appendChild(sinHorario);
                    document.getElementById('modalHora').innerHTML = '<option value="">No hay horarios disponibles</option>';
                    return;
                }
                const hoy = new Date();
                let agregadas = 0;
                for (let i = 1; agregadas < 10 && i <= 60; i++) {
                    const fecha = new Date(hoy);
                    fecha.setDate(hoy.getDate() + i);
                    const jsDay = fecha.getDay();
                    const diaBD = jsDay === 0 ? 7 : jsDay;
                    if (!dias.includes(String(diaBD))) continue;
                    // toISOString() usa UTC: de noche (Peru es UTC-5) la fecha
                    // se corre al dia siguiente y no coincide con la etiqueta local.
                    const iso = fecha.getFullYear() + '-' + String(fecha.getMonth() + 1).padStart(2, '0')
                            + '-' + String(fecha.getDate()).padStart(2, '0');
                    const etiqueta = NOMBRES_DIA_INVITADO[diaBD] + ' ' + fecha.getDate() + ' ' + MESES_CORTO_INVITADO[fecha.getMonth()];
                    const o = document.createElement('option');
                    o.value = iso; o.textContent = etiqueta;
                    selFecha.appendChild(o);
                    agregadas++;
                }
                if (!agregadas) {
                    const o = document.createElement('option');
                    o.value = ''; o.textContent = 'Sin fechas disponibles próximamente';
                    selFecha.appendChild(o);
                }
                const sugerencia = window.assistantSuggestedSlot;
                if (sugerencia && String(sugerencia.id) === selMedico.value) {
                    if (!Array.from(selFecha.options).some(function (o) { return o.value === sugerencia.date; })) {
                        const partesFecha = sugerencia.date.split('-').map(Number);
                        const fechaSugerida = new Date(partesFecha[0], partesFecha[1] - 1, partesFecha[2]);
                        const diaSugerido = fechaSugerida.getDay() || 7;
                        const extra = document.createElement('option');
                        extra.value = sugerencia.date;
                        extra.textContent = NOMBRES_DIA_INVITADO[diaSugerido] + ' ' + fechaSugerida.getDate() + ' ' + MESES_CORTO_INVITADO[fechaSugerida.getMonth()];
                        selFecha.appendChild(extra);
                    }
                    selFecha.value = sugerencia.date;
                }
                modalLlenarHoras();
            }

            function modalLlenarHoras() {
                const selMedico = document.getElementById('modalIdMedico');
                const opt = selMedico.options[selMedico.selectedIndex];
                const horarios = opt && opt.dataset.horarios ? opt.dataset.horarios : '';
                const fechaVal = document.getElementById('modalFecha').value;
                const selHora = document.getElementById('modalHora');
                selHora.innerHTML = '';

                if (!fechaVal) {
                    selHora.innerHTML = '<option value="">-- Primero elige fecha --</option>';
                    return;
                }

                const jsDay = new Date(fechaVal + 'T00:00:00').getDay();
                const diaBD = jsDay === 0 ? 7 : jsDay;
                const bloques = horarios.split(',').filter(Boolean)
                        .map(function (b) {
                            const partes = b.split('|'); const rango = partes[1].split('-');
                            return {dia: Number(partes[0]), hi: rango[0], hf: rango[1]};
                        })
                        .filter(function (b) { return b.dia === diaBD; });

                const rangos = bloques;
                if (!rangos.length) {
                    const sinHorario = document.createElement('option');
                    sinHorario.value = '';
                    sinHorario.textContent = 'No hay horario publicado para esta fecha.';
                    selHora.appendChild(sinHorario);
                    return;
                }
                rangos.forEach(function (r) {
                    let partesHi = r.hi.split(':').map(Number), h = partesHi[0], m = partesHi[1];
                    const partesHf = r.hf.split(':').map(Number), hFin = partesHf[0], mFin = partesHf[1];
                    while (h < hFin || (h === hFin && m < mFin)) {
                        const etiqueta = String(h).padStart(2, '0') + ':' + String(m).padStart(2, '0');
                        const o = document.createElement('option');
                        o.value = etiqueta; o.textContent = etiqueta;
                        selHora.appendChild(o);
                        m += 30;
                        if (m >= 60) { m -= 60; h++; }
                    }
                });
                if (!selHora.options.length) {
                    selHora.innerHTML = '<option value="">Sin horas disponibles ese día</option>';
                    return;
                }

                // Marcar en rojo las horas que el medico ya tiene ocupadas
                // ese dia (cada cita reserva 1 hora).
                const idMedicoConsulta = selMedico.value;
                const numeroConsulta = ++giDisponibilidadRequest;
                Array.from(selHora.options).forEach(function (o) { if (o.value) o.disabled = true; });
                return fetch('${pageContext.request.contextPath}/horasOcupadas?idPersonalMedico=' + encodeURIComponent(idMedicoConsulta) + '&fecha=' + encodeURIComponent(fechaVal))
                    .then(function (r) { if (!r.ok) throw new Error('No se pudo consultar disponibilidad.'); return r.json(); })
                    .then(function (datos) {
                        if (numeroConsulta !== giDisponibilidadRequest || selMedico.value !== idMedicoConsulta || document.getElementById('modalFecha').value !== fechaVal) return;
                        function aMinutos(hhmm) {
                            const partes = hhmm.split(':').map(Number);
                            return partes[0] * 60 + partes[1];
                        }
                        Array.from(selHora.options).forEach(function (o) {
                            if (!o.value) return;
                            const minOpt = aMinutos(o.value);
                            const ocupada = (datos.ocupadas || []).some(function (h) { return Math.abs(aMinutos(h) - minOpt) < 60; });
                            const bloqueada = (datos.bloqueadas || []).some(function (b) {
                                return minOpt >= aMinutos(b.hi) && minOpt < aMinutos(b.hf);
                            });
                            o.disabled = ocupada || bloqueada;
                            if (ocupada || bloqueada) {
                                o.style.color = '#dc3545';
                                o.textContent = o.value + (bloqueada ? ' — Bloqueado' : ' — Ocupado');
                            }
                        });
                        const sugerencia = window.assistantSuggestedSlot;
                        if (sugerencia && String(sugerencia.id) === selMedico.value && sugerencia.date === fechaVal) {
                            const horaSugerida = Array.from(selHora.options).find(function (o) { return o.value === sugerencia.time && !o.disabled; });
                            if (horaSugerida) selHora.value = sugerencia.time;
                            window.assistantSuggestedSlot = null;
                        }
                    })
                    .catch(function () {
                        if (numeroConsulta === giDisponibilidadRequest && selMedico.value === idMedicoConsulta && document.getElementById('modalFecha').value === fechaVal) {
                            selHora.innerHTML = '<option value="">No se pudo verificar la disponibilidad. Vuelve a elegir la fecha.</option>';
                        }
                        return null;
                    });
            }
            let giDisponibilidadRequest = 0;

            document.getElementById('formAgendarInvitado').addEventListener('submit', function () {
                const boton = document.getElementById('giBtnConfirmar');
                if (boton.disabled) return;
                boton.disabled = true;
                boton.innerHTML = '<span class="spinner-border spinner-border-sm me-1" aria-hidden="true"></span>Enviando solicitud…';
            });
        </script>

        <%@include file="asistente.jsp"%>
    </body>
</html>
