<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="pe.edu.clases.PersonalMedico"%>
<%@page import="java.util.List"%>
<%@ include file="/paciente/security.jsp" %>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <title>Mi Panel — Clínica UPN</title>
        <style>
            .chip-especialidad {
                border: 2px solid rgba(13,31,60,.15);
                background: #fff;
                color: var(--navy);
                border-radius: 50px;
                padding: .4rem 1rem;
                font-size: .85rem;
                font-weight: 600;
                cursor: pointer;
                transition: .15s;
            }
            .chip-especialidad:hover { border-color: var(--gold); }
            .chip-especialidad.active {
                background: var(--gold);
                border-color: var(--gold);
                color: #fff;
            }
            .tarjeta-medico {
                border: 2px solid rgba(13,31,60,.12);
                cursor: pointer;
                transition: .15s;
                background: #fff;
                position: relative;
            }
            .tarjeta-medico:hover {
                border-color: var(--gold);
                transform: translateY(-2px);
            }
            .tarjeta-medico.selected {
                border-color: var(--gold);
                background: rgba(196,136,10,.06);
            }
            .tarjeta-medico-avatar-img {
                width: 42px;
                height: 42px;
                border-radius: 50%;
                flex-shrink: 0;
                object-fit: cover;
                background: var(--cream-dark);
                border: 1px solid rgba(196,136,10,.55);
            }
            .tarjeta-medico-check {
                display: none;
                color: var(--gold);
                font-size: 1.2rem;
            }
            .tarjeta-medico.selected .tarjeta-medico-check { display: block; }
            .especialidad-grupo.colapsado .tarjeta-medico-wrap[data-extra="1"] { display: none; }
            .btn-ver-todos {
                background: rgba(13,31,60,.05);
                border: 1px solid rgba(13,31,60,.12);
                color: var(--navy);
                border-radius: 50px;
                padding: .35rem 1rem;
                font-size: .8rem;
                font-weight: 600;
                display: inline-flex;
                align-items: center;
                gap: .4rem;
                cursor: pointer;
                transition: .15s;
            }
            .btn-ver-todos:hover {
                border-color: var(--gold);
                color: var(--gold);
                background: rgba(196,136,10,.06);
            }
            .btn-ver-todos-icon {
                transition: transform .2s;
                font-size: .7rem;
            }
            .btn-ver-todos.expandido .btn-ver-todos-icon { transform: rotate(180deg); }
        </style>
    </head>
    <body>
        <%@ include file="barraPaciente.jsp" %>
        <div class="main-content">

            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Bienvenido/a, ${nombre}</h1>
                    <p class="mb-0 opacity-75">Tu portal de paciente en Clínica UPN</p>
                </div>
            </section>

            <div class="container pb-5">

                <div class="d-flex justify-content-end mb-4">
                    <a href="<%=request.getContextPath()%>/paciente/perfil"
                       class="d-flex align-items-center gap-2 text-decoration-none p-2 pe-4 rounded-pill"
                       style="background:#fff; border:1px solid rgba(13,31,60,.1);">
                        <div class="avatar" style="width:40px;height:40px;font-size:1.1rem;border-width:2px;">${inicial}</div>
                        <div>
                            <div class="small fw-semibold" style="color:var(--navy);">${nombre}</div>
                            <div class="small text-muted">Ver perfil</div>
                        </div>
                    </a>
                </div>

                <%-- ACCESOS RÁPIDOS --%>
                <div class="row g-3 mb-5">
                    <div class="col-6 col-md-3">
                        <a href="<%=request.getContextPath()%>/paciente/misCitas" class="text-decoration-none">
                            <div class="card p-3 text-center h-100" style="transition:.2s; cursor:pointer;"
                                 onmouseover="this.style.transform = 'translateY(-3px)'" onmouseout="this.style.transform = ''">
                                <i class="bi bi-calendar3" style="font-size:1.8rem;color:var(--navy);"></i>
                                <p class="mb-0 mt-2 small fw-semibold" style="color:var(--navy);">Mis Citas</p>
                            </div>
                        </a>
                    </div>
                    <div class="col-6 col-md-3">
                        <a href="<%=request.getContextPath()%>/paciente/teleconsulta" class="text-decoration-none">
                            <div class="card p-3 text-center h-100" style="transition:.2s; cursor:pointer;"
                                 onmouseover="this.style.transform = 'translateY(-3px)'" onmouseout="this.style.transform = ''">
                                <i class="bi bi-camera-video" style="font-size:1.8rem;color:var(--green);"></i>
                                <p class="mb-0 mt-2 small fw-semibold" style="color:var(--navy);">Teleconsulta</p>
                            </div>
                        </a>
                    </div>
                    <div class="col-6 col-md-3">
                        <a href="<%=request.getContextPath()%>/paciente/perfil" class="text-decoration-none">
                            <div class="card p-3 text-center h-100" style="transition:.2s; cursor:pointer;"
                                 onmouseover="this.style.transform = 'translateY(-3px)'" onmouseout="this.style.transform = ''">
                                <i class="bi bi-person-circle" style="font-size:1.8rem;color:var(--gold);"></i>
                                <p class="mb-0 mt-2 small fw-semibold" style="color:var(--navy);">Mi Perfil</p>
                            </div>
                        </a>
                    </div>
                    <div class="col-6 col-md-3">
                        <a href="<%=request.getContextPath()%>/CambiarPasswordServlet" class="text-decoration-none">
                            <div class="card p-3 text-center h-100" style="transition:.2s; cursor:pointer;"
                                 onmouseover="this.style.transform = 'translateY(-3px)'" onmouseout="this.style.transform = ''">
                                <i class="bi bi-key" style="font-size:1.8rem;color:#6f42c1;"></i>
                                <p class="mb-0 mt-2 small fw-semibold" style="color:var(--navy);">Contraseña</p>
                            </div>
                        </a>
                    </div>
                    <div class="col-6 col-md-3">
                        <a href="<%=request.getContextPath()%>/paciente/misResultados" class="text-decoration-none">
                            <div class="card p-3 text-center h-100" style="transition:.2s; cursor:pointer;"
                                 onmouseover="this.style.transform = 'translateY(-3px)'" onmouseout="this.style.transform = ''">
                                <i class="bi bi-file-medical" style="font-size:1.8rem;color:#0d6efd;"></i>
                                <p class="mb-0 mt-2 small fw-semibold" style="color:var(--navy);">Mis Resultados</p>
                            </div>
                        </a>
                    </div>
                    <div class="col-6 col-md-3">
                        <a href="<%=request.getContextPath()%>/paciente/misPagos" class="text-decoration-none">
                            <div class="card p-3 text-center h-100" style="transition:.2s; cursor:pointer;"
                                 onmouseover="this.style.transform = 'translateY(-3px)'" onmouseout="this.style.transform = ''">
                                <i class="bi bi-receipt" style="font-size:1.8rem;color:#198754;"></i>
                                <p class="mb-0 mt-2 small fw-semibold" style="color:var(--navy);">Mis Pagos</p>
                            </div>
                        </a>
                    </div>
                </div>

                <%-- FORMULARIO AGENDAR --%>
                <div class="card p-4 mb-4">
                    <h5 class="logo-name mb-1">
                        <i class="bi bi-calendar-plus me-2" style="color:var(--gold);"></i>Agendar Nueva Cita
                    </h5>
                    <p class="text-muted small mb-4">Selecciona un especialista, elige fecha y hora disponible.</p>

                    <%-- MENSAJES --%>
                    <%
                        String msg = request.getParameter("msg");
                        if ("ok".equals(msg)) {
                    %><div class="alert alert-success rounded-3"><i class="bi bi-check-circle me-2"></i>¡Cita agendada correctamente! Revisa <a href="<%=request.getContextPath()%>/paciente/misCitas">Mis Citas</a>.</div><%
                    } else if ("pagado".equals(msg)) {
                    %><div class="alert alert-success rounded-3"><i class="bi bi-credit-card me-2"></i>¡Pago confirmado! Tu cita está reservada. Revisa <a href="<%=request.getContextPath()%>/paciente/misCitas">Mis Citas</a>.</div><%
                    } else if ("efectivo".equals(msg)) {
                    %><div class="alert alert-info rounded-3"><i class="bi bi-cash-coin me-2"></i>Cita reservada. Recuerda <strong>pagar en recepción</strong> antes de tu consulta.</div><%
                    } else if ("conflicto".equals(msg)) {
                    %><div class="alert alert-warning rounded-3"><i class="bi bi-exclamation-triangle me-2"></i>El médico ya tiene una cita en ese horario. Elige otra hora.</div><%
                    } else if ("bloqueado".equals(msg)) {
                    %><div class="alert alert-warning rounded-3"><i class="bi bi-exclamation-triangle me-2"></i>El médico bloqueó ese horario (no disponible). Elige otro horario.</div><%
                    } else if ("fueraHorario".equals(msg)) {
                    %><div class="alert alert-warning rounded-3"><i class="bi bi-exclamation-triangle me-2"></i>Ese horario está fuera del horario de atención del médico. Elige otro día u hora.</div><%
                    } else if ("error".equals(msg)) {
                    %><div class="alert alert-danger rounded-3"><i class="bi bi-x-circle me-2"></i>Error al agendar la cita. Intenta de nuevo.</div><%
                        }
                    %>

                    <form action="CitaPacienteServlet" method="post" id="formCita">
                        <input type="hidden" name="idPaciente"
                               value="<%= session.getAttribute("idPaciente") != null ? session.getAttribute("idPaciente") : 0%>">

                        <div class="row g-3">

                            <%-- TIPO DE CITA --%>
                            <div class="col-md-12">
                                <label class="form-label fw-semibold small"><i class="bi bi-clipboard2-pulse me-1 text-muted"></i>Tipo de atención</label>
                                <div class="d-flex gap-3 flex-wrap">
                                    <label class="d-flex align-items-center gap-2 p-3 rounded-3 flex-grow-1" style="border:2px solid rgba(13,31,60,.15);cursor:pointer;" id="lbl-presencial">
                                        <input type="radio" name="tipoCita" value="Presencial" checked onchange="actualizarTipo()">
                                        <i class="bi bi-hospital" style="font-size:1.3rem;color:var(--navy);"></i>
                                        <div><div class="fw-semibold small">Presencial</div><div class="text-muted" style="font-size:.75rem;">S/ <%= request.getAttribute("montoPresencial") %> — Clínica</div></div>
                                    </label>
                                    <label class="d-flex align-items-center gap-2 p-3 rounded-3 flex-grow-1" style="border:2px solid rgba(13,31,60,.15);cursor:pointer;" id="lbl-teleconsulta">
                                        <input type="radio" name="tipoCita" value="Teleconsulta" onchange="actualizarTipo()">
                                        <i class="bi bi-camera-video" style="font-size:1.3rem;color:#198754;"></i>
                                        <div><div class="fw-semibold small">Teleconsulta</div><div class="text-muted" style="font-size:.75rem;">S/ <%= request.getAttribute("montoTeleconsulta") %> — Videollamada</div></div>
                                    </label>
                                    <label class="d-flex align-items-center gap-2 p-3 rounded-3 flex-grow-1" style="border:2px solid rgba(13,31,60,.15);cursor:pointer;" id="lbl-domicilio">
                                        <input type="radio" name="tipoCita" value="Domicilio" onchange="actualizarTipo()">
                                        <i class="bi bi-house-door" style="font-size:1.3rem;color:#6f42c1;"></i>
                                        <div><div class="fw-semibold small">A Domicilio</div><div class="text-muted" style="font-size:.75rem;">S/ <%= request.getAttribute("montoDomicilio") %> — Doctor va a tu casa</div></div>
                                    </label>
                                </div>
                                <div class="form-text">¿Necesitas una ambulancia? Es un servicio de emergencia — llama directo desde el menú lateral, no se agenda aquí.</div>
                            </div>

                            <%-- DIRECCIÓN (solo domicilio) --%>
                            <div class="col-md-12" id="divDireccion" style="display:none;">
                                <label class="form-label fw-semibold small"><i class="bi bi-geo-alt me-1 text-muted"></i>Dirección de atención</label>
                                <input type="text" name="direccionAtencion" id="inputDireccion" class="form-control"
                                       placeholder="Ej: Av. Los Pinos 123, Urb. Los Jardines, Trujillo">
                            </div>

                            <%
                                List<PersonalMedico> listaMedicos
                                        = (List<PersonalMedico>) request.getAttribute("listaMedicos");
                                java.util.LinkedHashSet<String> especialidadesSet = new java.util.LinkedHashSet<>();
                                if (listaMedicos != null) {
                                    for (PersonalMedico mx : listaMedicos) {
                                        String espVal = mx.getEspecialidad() != null ? mx.getEspecialidad() : "General";
                                        especialidadesSet.add(espVal);
                                    }
                                }
                                java.util.Map<Integer, String> diasAtencion =
                                        (java.util.Map<Integer, String>) request.getAttribute("diasAtencion");
                                java.util.Map<Integer, String> horariosMedico =
                                        (java.util.Map<Integer, String>) request.getAttribute("horariosMedico");
                                int diaHoyBD = java.time.LocalDate.now().getDayOfWeek().getValue(); // 1=Lunes..7=Domingo, igual que la BD
                                String[] nombresDiaCorto = {"", "Lun", "Mar", "Mié", "Jue", "Vie", "Sáb", "Dom"};
                            %>

                            <%-- ESPECIALIDAD: chips clicables --%>
                            <div class="col-md-12" id="colEspecialidad">
                                <label class="form-label fw-semibold small">
                                    <i class="bi bi-funnel me-1 text-muted"></i>Especialidad
                                </label>
                                <div class="d-flex flex-wrap gap-2" id="chipsEspecialidad">
                                    <button type="button" class="chip-especialidad active" data-esp="" onclick="seleccionarEspecialidad(this)">
                                        Todas
                                    </button>
                                    <% for (String espItem : especialidadesSet) { %>
                                    <button type="button" class="chip-especialidad" data-esp="<%= espItem %>" onclick="seleccionarEspecialidad(this)">
                                        <%= espItem %>
                                    </button>
                                    <% } %>
                                </div>
                            </div>

                            <%-- MÉDICO: tarjetas clicables --%>
                            <div class="col-md-12" id="colMedico">
                                <label class="form-label fw-semibold small">
                                    <i class="bi bi-person-badge me-1 text-muted"></i>Médico / Especialista
                                </label>
                                <input type="hidden" name="idPersonalMedico" id="inputIdMedico" required>
                                <div class="input-group mb-2">
                                    <span class="input-group-text bg-white border-end-0"><i class="bi bi-search text-muted"></i></span>
                                    <input type="text" class="form-control border-start-0" id="buscarMedico"
                                           placeholder="Buscar por nombre..." oninput="filtrarMedicosPorNombre()">
                                </div>
                                <div id="sinResultadosMedico" class="text-muted small mb-2" style="display:none;">
                                    <i class="bi bi-emoji-frown me-1"></i>Ningún médico coincide con tu búsqueda.
                                </div>
                                <div id="gridMedicos">
                                    <%
                                        if (listaMedicos == null || listaMedicos.isEmpty()) {
                                    %>
                                    <div class="text-muted small">No hay médicos disponibles.</div>
                                    <%
                                        }
                                        for (String espGrupo : especialidadesSet) {
                                            int countGrupo = 0;
                                            for (PersonalMedico mChk : listaMedicos) {
                                                String espChk = mChk.getEspecialidad() != null ? mChk.getEspecialidad() : "General";
                                                if (espChk.equals(espGrupo)) countGrupo++;
                                            }
                                            if (countGrupo == 0) continue;
                                            int indiceEnGrupo = 0;
                                    %>
                                    <div class="especialidad-grupo mb-3 <%= countGrupo > 3 ? "colapsado" : "" %>" data-esp-grupo="<%= espGrupo %>">
                                        <h6 class="text-muted small text-uppercase fw-semibold mb-2" style="letter-spacing:.05em;"><%= espGrupo %></h6>
                                        <div class="row g-2">
                                            <%
                                                for (PersonalMedico m : listaMedicos) {
                                                    String esp = m.getEspecialidad() != null ? m.getEspecialidad() : "General";
                                                    if (!esp.equals(espGrupo)) continue;
                                                    boolean esExtra = indiceEnGrupo >= 3;
                                                    indiceEnGrupo++;
                                                    String tipo = "DOCTOR".equalsIgnoreCase(m.getTipo()) ? "Dr." : "Pract.";
                                                    String dias = diasAtencion != null ? diasAtencion.get(m.getIdPersonalMedico()) : null;
                                                    String horarios = horariosMedico != null ? horariosMedico.get(m.getIdPersonalMedico()) : null;
                                                    String nombreMed = m.getNombre() != null ? m.getNombre() : "-";
                                                    java.util.List<String> diasList = new java.util.ArrayList<>();
                                                    if (dias != null) {
                                                        for (String d : dias.split(",")) if (!d.isBlank()) diasList.add(nombresDiaCorto[Integer.parseInt(d)]);
                                                    }
                                                    boolean disponibleHoy = dias != null && java.util.Arrays.asList(dias.split(",")).contains(String.valueOf(diaHoyBD));
                                            %>
                                            <div class="col-md-6 col-lg-4 tarjeta-medico-wrap" data-esp="<%= esp %>" data-extra="<%= esExtra ? "1" : "0" %>">
                                                <div class="tarjeta-medico p-3 rounded-3"
                                                     data-id="<%= m.getIdPersonalMedico() %>"
                                                     data-esp="<%= esp %>"
                                                     data-tipo="<%= m.getTipo() != null ? m.getTipo() : "" %>"
                                                     data-dias="<%= dias != null ? dias : "" %>"
                                                     data-horarios="<%= horarios != null ? horarios : "" %>"
                                                     data-nombre="<%= nombreMed %>"
                                                     onclick="seleccionarMedico(this)">
                                                    <% if (disponibleHoy) { %>
                                                    <span class="badge rounded-pill" style="position:absolute; top:-8px; right:10px; background:#198754; font-size:.65rem;">Disponible hoy</span>
                                                    <% } %>
                                                    <div class="d-flex align-items-center gap-2">
                                                        <img src="<%= request.getContextPath() %>/assets/medico-placeholder.svg" alt="" class="tarjeta-medico-avatar-img" loading="lazy" decoding="async">
                                                        <div class="flex-grow-1" style="min-width:0;">
                                                            <div class="fw-semibold small text-truncate"><%= tipo %> <%= nombreMed %></div>
                                                            <div class="text-muted text-truncate" style="font-size:.75rem;"><%= esp %></div>
                                                            <div class="text-muted" style="font-size:.7rem;">
                                                                <% if (!diasList.isEmpty()) { %>
                                                                <i class="bi bi-calendar3 me-1"></i>Atiende: <%= String.join(", ", diasList) %>
                                                                <% } else { %>
                                                                <i class="bi bi-calendar3 me-1"></i>Sin horario registrado
                                                                <% } %>
                                                            </div>
                                                        </div>
                                                        <i class="bi bi-check-circle-fill tarjeta-medico-check"></i>
                                                    </div>
                                                </div>
                                            </div>
                                            <% } %>
                                        </div>
                                        <% if (countGrupo > 3) { %>
                                        <button type="button" class="btn-ver-todos mt-2" data-total="<%= countGrupo %>" onclick="toggleGrupo(this)">
                                            <span class="btn-ver-todos-texto">Ver todos (<%= countGrupo %>)</span>
                                            <i class="bi bi-chevron-down btn-ver-todos-icon"></i>
                                        </button>
                                        <% } %>
                                    </div>
                                    <% } %>
                                </div>
                                <%-- Chip de info del médico seleccionado --%>
                                <div id="infoMedico" class="mt-2" style="display:none;">
                                    <span class="badge rounded-pill px-3 py-2" id="chipDias"
                                          style="background:rgba(25,135,84,.1); color:#0a5c36; display:none;"></span>
                                </div>
                            </div>

                            <div class="col-md-6" id="colFecha">
                                <label class="form-label fw-semibold small">
                                    <i class="bi bi-calendar3 me-1 text-muted"></i>Fecha de la cita
                                </label>
                                <select name="fecha" id="selectFecha" class="form-select" required>
                                    <option value="">-- Primero selecciona un médico --</option>
                                </select>
                                <div class="form-text">Solo se muestran los días en que el médico atiende.</div>
                            </div>

                            <div class="col-md-6" id="colHora">
                                <label class="form-label fw-semibold small">
                                    <i class="bi bi-clock me-1 text-muted"></i>Hora de la cita
                                </label>
                                <select name="hora" id="selectHora" class="form-select" required>
                                    <option value="">-- Primero selecciona fecha --</option>
                                </select>
                                <div class="form-text">Solo se muestran horas dentro del horario del médico.</div>
                            </div>

                            <div class="col-12" id="colSubmit">
                                <button type="submit" class="btn btn-gold px-5">
                                    <i class="bi bi-calendar-check me-1"></i>Agendar Cita
                                </button>
                            </div>

                        </div>
                    </form>
                </div>

                <%-- TIP --%>
                <div class="p-3 rounded-3" style="background:rgba(196,136,10,.08); border:1px solid rgba(196,136,10,.2);">
                    <div class="d-flex gap-3 align-items-start">
                        <i class="bi bi-lightbulb-fill" style="color:var(--gold); font-size:1.2rem; flex-shrink:0;"></i>
                        <div>
                            <p class="mb-1 fw-semibold small" style="color:var(--navy);">Recuerda</p>
                            <p class="mb-0 small text-muted">
                                Puedes cancelar una cita hasta antes de que sea atendida desde
                                <a href="<%=request.getContextPath()%>/paciente/misCitas" style="color:var(--gold);">Mis Citas</a>.
                                Para teleconsultas, ingresa desde el menú
                                <a href="<%=request.getContextPath()%>/paciente/teleconsulta" style="color:var(--gold);">Teleconsulta</a>.
                            </p>
                        </div>
                    </div>
                </div>

            </div>
            <footer class="py-4 text-center mt-4 footer-dark">
                <small>© 2026 Clínica Privada del Norte</small>
            </footer>
        </div>



        <script>
            function actualizarTipo() {
                const tipo = document.querySelector('[name="tipoCita"]:checked').value;

                const divDir = document.getElementById('divDireccion');
                const inputDir = document.getElementById('inputDireccion');
                if (tipo === 'Domicilio') {
                    divDir.style.display = 'block';
                    inputDir.required = true;
                } else {
                    divDir.style.display = 'none';
                    inputDir.required = false;
                }

                ['presencial','teleconsulta','domicilio'].forEach(function(t) {
                    const lbl = document.getElementById('lbl-'+t);
                    if (lbl) lbl.style.borderColor = (t === tipo.toLowerCase())
                        ? 'var(--gold)' : 'rgba(13,31,60,.15)';
                });
            }
            let medicoSeleccionado = null;

            function toggleGrupo(btn) {
                const grupo = btn.closest('.especialidad-grupo');
                const texto = btn.querySelector('.btn-ver-todos-texto');
                const expandido = !grupo.classList.contains('colapsado');
                if (expandido) {
                    grupo.classList.add('colapsado');
                    btn.classList.remove('expandido');
                    texto.textContent = 'Ver todos (' + btn.dataset.total + ')';
                } else {
                    grupo.classList.remove('colapsado');
                    btn.classList.add('expandido');
                    texto.textContent = 'Ver menos';
                }
            }

            function seleccionarEspecialidad(btn) {
                document.querySelectorAll('.chip-especialidad').forEach(c => c.classList.remove('active'));
                btn.classList.add('active');
                aplicarFiltrosMedico();
            }
            function filtrarMedicosPorNombre() {
                aplicarFiltrosMedico();
            }
            function aplicarFiltrosMedico() {
                const chipActivo = document.querySelector('.chip-especialidad.active');
                const filtroEsp = chipActivo ? chipActivo.dataset.esp : '';
                const texto = document.getElementById('buscarMedico').value.trim().toLowerCase();
                let visibles = 0;
                document.querySelectorAll('.especialidad-grupo').forEach(function (grupo) {
                    const perteneceAlFiltro = !filtroEsp || grupo.dataset.espGrupo === filtroEsp;
                    let visiblesEnGrupo = 0;
                    grupo.querySelectorAll('.tarjeta-medico-wrap').forEach(function (wrap) {
                        const tarjeta = wrap.querySelector('.tarjeta-medico');
                        const coincideTexto = !texto || (tarjeta.dataset.nombre || '').toLowerCase().includes(texto);
                        const visible = perteneceAlFiltro && coincideTexto;
                        // Si hay busqueda de texto y coincide, se fuerza a mostrar aunque el grupo
                        // este colapsado (con estilo inline, que pisa la regla CSS de colapsado).
                        if (visible && texto && wrap.dataset.extra === '1') {
                            wrap.style.display = 'block';
                        } else {
                            wrap.style.display = visible ? '' : 'none';
                        }
                        if (visible) visiblesEnGrupo++;
                    });
                    // Con busqueda de texto activa el boton "Ver todos" no hace falta (ya se ven los que coinciden)
                    const btnVerTodos = grupo.querySelector('.btn-ver-todos');
                    if (btnVerTodos) btnVerTodos.style.display = texto ? 'none' : '';

                    grupo.style.display = visiblesEnGrupo > 0 ? '' : 'none';
                    visibles += visiblesEnGrupo;
                });
                document.getElementById('sinResultadosMedico').style.display = visibles === 0 ? 'block' : 'none';

                // Si el medico seleccionado quedo oculto por el filtro, se deselecciona
                if (medicoSeleccionado) {
                    const tarjetaSel = document.querySelector('.tarjeta-medico.selected');
                    const wrapSel = tarjetaSel ? tarjetaSel.closest('.tarjeta-medico-wrap') : null;
                    if (!wrapSel || wrapSel.style.display === 'none') {
                        document.querySelectorAll('.tarjeta-medico').forEach(t => t.classList.remove('selected'));
                        medicoSeleccionado = null;
                        document.getElementById('inputIdMedico').value = '';
                        document.getElementById('infoMedico').style.display = 'none';
                        llenarFechasDisponibles([]);
                    }
                }
            }
            const NOMBRES_DIA = {1:'Lun', 2:'Mar', 3:'Mié', 4:'Jue', 5:'Vie', 6:'Sáb', 7:'Dom'};
            function seleccionarMedico(tarjeta) {
                document.querySelectorAll('.tarjeta-medico').forEach(t => t.classList.remove('selected'));
                tarjeta.classList.add('selected');

                medicoSeleccionado = {
                    id: tarjeta.dataset.id,
                    esp: tarjeta.dataset.esp,
                    tipo: tarjeta.dataset.tipo,
                    dias: tarjeta.dataset.dias,
                    horarios: tarjeta.dataset.horarios,
                    nombre: tarjeta.dataset.nombre
                };
                document.getElementById('inputIdMedico').value = medicoSeleccionado.id;

                const info = document.getElementById('infoMedico');
                const chipDias = document.getElementById('chipDias');
                const dias = (medicoSeleccionado.dias || '').split(',').filter(Boolean);
                if (dias.length) {
                    chipDias.textContent = 'Atiende: ' + dias.map(d => NOMBRES_DIA[d] || d).join(', ');
                    chipDias.style.display = 'inline-block';
                } else {
                    chipDias.style.display = 'none';
                }
                info.style.display = 'block';
                llenarFechasDisponibles(dias);
            }
            const NOMBRES_DIA_LARGO = {1:'Lun', 2:'Mar', 3:'Mié', 4:'Jue', 5:'Vie', 6:'Sáb', 7:'Dom'};
            const MESES_CORTO = ['ene','feb','mar','abr','may','jun','jul','ago','sep','oct','nov','dic'];
            function llenarFechasDisponibles(dias) {
                const select = document.getElementById('selectFecha');
                select.innerHTML = '';
                const hoy = new Date();
                let agregadas = 0;
                // Antes empezaba en i=1 (recien desde mañana) — el paciente no
                // podia agendar una cita para el mismo dia aunque el medico
                // todavia tuviera horas libres hoy.
                for (let i = 0; agregadas < 10 && i <= 60; i++) {
                    const fecha = new Date(hoy);
                    fecha.setDate(hoy.getDate() + i);
                    const jsDay = fecha.getDay();
                    const diaBD = jsDay === 0 ? 7 : jsDay;
                    if (dias.length && !dias.includes(String(diaBD))) continue;
                    // OJO: toISOString() convierte a UTC. En horas de la noche
                    // (Peru es UTC-5) eso corre la fecha al dia siguiente y el
                    // valor enviado terminaba siendo otro dia distinto al que
                    // decia la etiqueta (ej: decia "Vie" pero mandaba sabado),
                    // por eso no coincidian las horas con el horario real.
                    const iso = fecha.getFullYear() + '-' + String(fecha.getMonth() + 1).padStart(2, '0')
                            + '-' + String(fecha.getDate()).padStart(2, '0');
                    const etiqueta = (i === 0 ? 'Hoy · ' : '') + NOMBRES_DIA_LARGO[diaBD] + ' ' + fecha.getDate() + ' ' + MESES_CORTO[fecha.getMonth()];
                    const opt = document.createElement('option');
                    opt.value = iso;
                    opt.textContent = etiqueta;
                    select.appendChild(opt);
                    agregadas++;
                }
                if (!agregadas) {
                    const opt = document.createElement('option');
                    opt.value = '';
                    opt.textContent = 'Sin fechas disponibles próximamente';
                    select.appendChild(opt);
                }
                llenarHorasDisponibles();
            }
            function llenarHorasDisponibles() {
                const selectHora = document.getElementById('selectHora');
                const fechaVal = document.getElementById('selectFecha').value;
                selectHora.innerHTML = '';

                if (!medicoSeleccionado || !fechaVal) {
                    selectHora.innerHTML = '<option value="">-- Primero selecciona fecha --</option>';
                    return;
                }

                const jsDay = new Date(fechaVal + 'T00:00:00').getDay();
                const diaBD = jsDay === 0 ? 7 : jsDay;
                const bloques = (medicoSeleccionado.horarios || '')
                        .split(',').filter(Boolean)
                        .map(b => { const [dia, rango] = b.split('|'); const [hi, hf] = rango.split('-'); return {dia: Number(dia), hi, hf}; })
                        .filter(b => b.dia === diaBD);

                // Si el medico no tiene horario registrado ese dia, se usa el horario general de la clinica
                const rangos = bloques.length ? bloques : [{hi: '07:00', hf: '20:00'}];

                rangos.forEach(function (r) {
                    let [h, m] = r.hi.split(':').map(Number);
                    const [hFin, mFin] = r.hf.split(':').map(Number);
                    while (h < hFin || (h === hFin && m < mFin)) {
                        const etiqueta = String(h).padStart(2, '0') + ':' + String(m).padStart(2, '0');
                        const opt = document.createElement('option');
                        opt.value = etiqueta;
                        opt.textContent = etiqueta;
                        selectHora.appendChild(opt);
                        m += 30;
                        if (m >= 60) { m -= 60; h++; }
                    }
                });

                // Si la fecha elegida es hoy, no tiene sentido ofrecer horas
                // que ya pasaron — se deshabilitan con 30 min de margen para
                // que al paciente le de tiempo de llegar/conectarse.
                const ahora = new Date();
                const esHoy = fechaVal === (ahora.getFullYear() + '-' + String(ahora.getMonth() + 1).padStart(2, '0') + '-' + String(ahora.getDate()).padStart(2, '0'));
                if (esHoy) {
                    const minutosAhora = ahora.getHours() * 60 + ahora.getMinutes() + 30;
                    Array.from(selectHora.options).forEach(function (opt) {
                        if (!opt.value) return;
                        const [h, m] = opt.value.split(':').map(Number);
                        if ((h * 60 + m) < minutosAhora) {
                            selectHora.removeChild(opt);
                        }
                    });
                }

                if (!selectHora.options.length) {
                    selectHora.innerHTML = '<option value="">Sin horas disponibles ese día</option>';
                    return;
                }

                // Marcar en rojo las horas que el medico ya tiene ocupadas ese
                // dia (cada cita reserva 1 hora). Antes el paciente recien se
                // enteraba de esto despues de intentar agendar y fallar.
                fetch('<%=request.getContextPath()%>/horasOcupadas?idPersonalMedico=' + medicoSeleccionado.id + '&fecha=' + fechaVal)
                    .then(function (r) { return r.json(); })
                    .then(function (datos) {
                        function aMinutos(hhmm) {
                            const partes = hhmm.split(':').map(Number);
                            return partes[0] * 60 + partes[1];
                        }
                        Array.from(selectHora.options).forEach(function (opt) {
                            if (!opt.value) return;
                            const minOpt = aMinutos(opt.value);
                            const ocupada = (datos.ocupadas || []).some(function (h) { return Math.abs(aMinutos(h) - minOpt) < 60; });
                            const bloqueada = (datos.bloqueadas || []).some(function (b) {
                                return minOpt >= aMinutos(b.hi) && minOpt < aMinutos(b.hf);
                            });
                            if (ocupada || bloqueada) {
                                opt.disabled = true;
                                opt.style.color = '#dc3545';
                                opt.textContent = opt.value + (bloqueada ? ' — Bloqueado' : ' — Ocupado');
                            }
                        });
                    })
                    .catch(function () {});
            }
            document.getElementById('selectFecha').addEventListener('change', llenarHorasDisponibles);

            // Recupera la selección sugerida por el asistente, pero deja el envío
            // y la confirmación final al formulario transaccional existente.
            (function cargarSeleccionAsistente() {
                const stored = sessionStorage.getItem('assistantSuggestedSlot');
                if (!stored) return;
                sessionStorage.removeItem('assistantSuggestedSlot');
                try {
                    const slot = JSON.parse(stored);
                    const selector = '.tarjeta-medico[data-id="' + CSS.escape(String(slot.id)) + '"]';
                    const card = document.querySelector(selector);
                    if (!card) return;
                    seleccionarMedico(card);
                    const selectFecha = document.getElementById('selectFecha');
                    if (!Array.from(selectFecha.options).some(function (option) { return option.value === slot.date; })) {
                        const option = document.createElement('option');
                        option.value = slot.date;
                        option.textContent = slot.date + ' (consultada en el asistente)';
                        selectFecha.appendChild(option);
                    }
                    selectFecha.value = slot.date;
                    llenarHorasDisponibles();
                    const selectHora = document.getElementById('selectHora');
                    if (!Array.from(selectHora.options).some(function (option) { return option.value === slot.time; })) {
                        const option = document.createElement('option');
                        option.value = slot.time;
                        option.textContent = slot.time;
                        selectHora.appendChild(option);
                    }
                    selectHora.value = slot.time;
                    document.getElementById('formCita').scrollIntoView({behavior: 'smooth', block: 'start'});
                } catch (error) {
                    console.warn('No se pudo cargar la selección del asistente.', error);
                }
            })();
        </script>
        <button type="button" class="btn btn-outline-secondary rounded-pill px-3"
                style="position:fixed; bottom:24px; left:24px; z-index:1050;"
                onclick="llenarCitaPrueba()" title="Solo para pruebas">
            <i class="bi bi-magic me-1"></i>Datos de prueba
        </button>
        <script>
            function llenarCitaPrueba() {
                // Asegura que se vean todas las tarjetas (por si habia un filtro de especialidad o busqueda activo)
                document.getElementById('buscarMedico').value = '';
                document.querySelectorAll('.chip-especialidad').forEach(c => c.classList.remove('active'));
                document.querySelector('.chip-especialidad[data-esp=""]').classList.add('active');
                document.querySelectorAll('.especialidad-grupo').forEach(g => g.style.display = '');
                document.querySelectorAll('.tarjeta-medico-wrap').forEach(w => w.style.display = '');
                document.getElementById('sinResultadosMedico').style.display = 'none';

                // Solo entre las visibles por defecto (no las "extra" escondidas tras "Ver todos")
                const tarjetas = Array.from(document.querySelectorAll('.tarjeta-medico-wrap:not([data-extra="1"]) .tarjeta-medico'));
                if (tarjetas.length) {
                    seleccionarMedico(tarjetas[Math.floor(Math.random() * tarjetas.length)]);
                }

                const selectFecha = document.getElementById('selectFecha');
                const fechasValidas = Array.from(selectFecha.options).filter(o => o.value);
                if (fechasValidas.length)
                    selectFecha.value = fechasValidas[Math.floor(Math.random() * fechasValidas.length)].value;
                llenarHorasDisponibles();

                const selectHora = document.getElementById('selectHora');
                const horasValidas = Array.from(selectHora.options).filter(o => o.value);
                if (horasValidas.length)
                    selectHora.value = horasValidas[Math.floor(Math.random() * horasValidas.length)].value;
            }
        </script>
    </body>
</html>
