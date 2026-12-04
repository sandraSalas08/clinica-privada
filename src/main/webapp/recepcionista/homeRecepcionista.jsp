<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List, java.util.Map"%>
<%@ include file="/recepcionista/security.jsp" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <%@ include file="/bootstrap.jsp" %>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="https://cdn.datatables.net/2.3.8/css/dataTables.dataTables.min.css">
    <title>Recepción — Clínica UPN</title>
</head>
<body>
    <%@ include file="barraRecepcionista.jsp" %>
    <div class="main-content">

        <section class="hero-admin text-center mb-4">
            <div class="container">
                <h1 class="mb-1">Panel de Recepción</h1>
                <p class="mb-0 opacity-75">Bienvenida, <%= nombreRec %> — Gestión de citas y cobros</p>
            </div>
        </section>

        <div class="container pb-5" style="padding-top:90px;">

            <% String msg = request.getParameter("msg"); %>
            <% if ("ok".equals(msg)) { %>
            <div class="alert alert-success alert-dismissible fade show"><i class="bi bi-check-circle me-2"></i>Pago confirmado correctamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
            <% } %>

            <%-- STATS --%>
            <div class="row g-3 mb-4">
                <div class="col-md-4">
                    <div class="card stat-card p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <p class="text-muted mb-1 small">Citas Hoy</p>
                                <div class="stat-num" style="color:var(--navy);">${totalHoy}</div>
                                <p class="text-muted small mb-0">Programadas</p>
                            </div>
                            <span style="font-size:2.5rem;">📅</span>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card stat-card p-4 h-100" style="border-left-color:#dc3545;">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <p class="text-muted mb-1 small">Cobros Pendientes (Efectivo)</p>
                                <div class="stat-num text-danger">${pendientesEfectivo}</div>
                                <p class="text-muted small mb-0">Esperan pago en caja</p>
                            </div>
                            <span style="font-size:2.5rem;">💵</span>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card stat-card p-4 h-100" style="border-left-color:#198754;">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <p class="text-muted mb-1 small">Ya Pagadas</p>
                                <div class="stat-num text-success">${yaAtendidas}</div>
                                <p class="text-muted small mb-0">Confirmadas</p>
                            </div>
                            <span style="font-size:2.5rem;">✅</span>
                        </div>
                    </div>
                </div>
            </div>

            <%-- TABLA CITAS HOY --%>
            <div class="card p-4">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h5 class="logo-name mb-0"><i class="bi bi-calendar-day me-2" style="color:var(--gold);"></i>Citas de Hoy</h5>
                    <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08);color:#0d1f3c;">${totalHoy} citas</span>
                </div>

                <div class="table-responsive">
                    <table id="tablaCitasHoy" class="table table-hover align-middle">
                        <thead>
                            <tr>
                                <th>Hora</th>
                                <th>Paciente</th>
                                <th>Médico</th>
                                <th>Tipo</th>
                                <th>Monto</th>
                                <th>Estado Pago</th>
                                <th>Cita</th>
                                <th class="text-end">Acción</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                                List<Map<String,Object>> citasHoy = (List<Map<String,Object>>) request.getAttribute("citasHoy");
                                if (citasHoy != null) for (Map<String,Object> cita : citasHoy) {
                                    String pagoEstado = (String) cita.get("pagoEstado");
                                    boolean pagado    = "Pagado".equals(pagoEstado);
                                    boolean efectPend = "Efectivo-Pendiente".equals(cita.get("metodoPago"));
                                    String tipoCita   = (String) cita.get("tipoCita");
                                    String estadoCita = (String) cita.get("estado");
                                    Object monto      = cita.get("montoCita");
                                    String dir        = (String) cita.get("direccionAtencion");
                                    int idCita        = (int) cita.get("idCita");

                                    String pagoStyle = pagado
                                        ? "background:rgba(25,135,84,.12);color:#0a5c36;"
                                        : efectPend
                                            ? "background:rgba(255,193,7,.2);color:#856404;"
                                            : "background:rgba(220,53,69,.1);color:#842029;";
                                    String pagoLabel = pagado ? "Pagado"
                                        : efectPend ? "Efectivo — pendiente" : "Sin pago";

                                    String tipoStyle = "Domicilio".equals(tipoCita)
                                        ? "background:rgba(111,66,193,.12);color:#4b2c8f;"
                                        : "Ambulancia".equals(tipoCita)
                                            ? "background:rgba(220,53,69,.12);color:#842029;"
                                            : "background:rgba(13,31,60,.08);color:var(--navy);";
                            %>
                            <tr>
                                <td class="fw-semibold"><%= cita.get("hora") != null ? cita.get("hora") : "-" %></td>
                                <td><%= cita.get("nombrePaciente") != null ? cita.get("nombrePaciente") : "-" %></td>
                                <td class="small"><%= cita.get("nombreMedico") != null ? cita.get("nombreMedico") : "-" %></td>
                                <td>
                                    <span class="badge rounded-pill px-2" style="<%= tipoStyle %>">
                                        <i class="bi <%= "Domicilio".equals(tipoCita) ? "bi-house-door" : "Ambulancia".equals(tipoCita) ? "bi-truck" : "bi-hospital" %> me-1"></i>
                                        <%= tipoCita != null ? tipoCita : "Presencial" %>
                                    </span>
                                    <% if (dir != null && !dir.isBlank()) { %>
                                    <div class="small text-muted mt-1"><i class="bi bi-geo-alt me-1"></i><%= dir %></div>
                                    <% } %>
                                </td>
                                <td><strong>S/ <%= monto != null ? String.format("%.2f", monto) : "50.00" %></strong></td>
                                <td><span class="badge rounded-pill px-3 py-2" style="<%= pagoStyle %>"><%= pagoLabel %></span></td>
                                <td>
                                    <span class="badge rounded-pill px-2" style="background:rgba(13,31,60,.06);color:var(--navy);">
                                        <%= estadoCita != null ? estadoCita : "-" %>
                                    </span>
                                </td>
                                <td class="text-end">
                                    <% if (efectPend) { %>
                                    <button type="button" class="btn btn-sm btn-success rounded-pill px-3"
                                            onclick="abrirModalCobro('<%= idCita %>', '<%= cita.get("nombrePaciente") != null ? cita.get("nombrePaciente") : "" %>')">
                                        <i class="bi bi-cash-coin me-1"></i>Cobrar
                                    </button>
                                    <% } else if (pagado) { %>
                                    <span class="text-success small"><i class="bi bi-check-circle me-1"></i>Listo</span>
                                    <% } else { %>
                                    <span class="text-muted small">—</span>
                                    <% } %>
                                </td>
                            </tr>
                            <% } %>
                            <% if (citasHoy == null || citasHoy.isEmpty()) { %>
                            <tr>
                                <td colspan="8" class="text-center py-5 text-muted">
                                    <i class="bi bi-calendar-x fs-2 d-block mb-2"></i>
                                    No hay citas programadas para hoy.
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <%-- ACCESOS RÁPIDOS --%>
            <h5 class="text-muted mt-5 mb-3">Accesos rápidos</h5>
            <div class="row g-3">
                <div class="col-6 col-md-3">
                    <a href="<%=request.getContextPath()%>/recepcionista/citas" class="text-decoration-none">
                        <div class="card p-3 text-center h-100" style="cursor:pointer;" onmouseover="this.style.transform='translateY(-3px)'" onmouseout="this.style.transform=''">
                            <i class="bi bi-calendar3" style="font-size:1.8rem;color:var(--navy);"></i>
                            <p class="mb-0 mt-2 small fw-semibold" style="color:var(--navy);">Gestión de Citas</p>
                        </div>
                    </a>
                </div>
                <div class="col-6 col-md-3">
                    <a href="<%=request.getContextPath()%>/recepcionista/pacientes" class="text-decoration-none">
                        <div class="card p-3 text-center h-100" style="cursor:pointer;" onmouseover="this.style.transform='translateY(-3px)'" onmouseout="this.style.transform=''">
                            <i class="bi bi-person-plus" style="font-size:1.8rem;color:var(--gold);"></i>
                            <p class="mb-0 mt-2 small fw-semibold" style="color:var(--navy);">Registrar Paciente</p>
                        </div>
                    </a>
                </div>
            </div>
        </div>

        <footer class="py-4 text-center border-top mt-4">
            <small class="text-muted">© 2026 Clínica UPN — Recepción</small>
        </footer>
    </div>

    <%-- MODAL COBRO EN EFECTIVO + COMPROBANTE --%>
    <div class="modal fade" id="modalCobro" tabindex="-1" aria-labelledby="modalCobroLabel" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content">
                <form action="<%=request.getContextPath()%>/recepcionista/confirmarPago" method="post">
                    <input type="hidden" name="idCita" id="cobroIdCita">
                    <input type="hidden" name="redirect" value="/recepcionista/home">
                    <div class="modal-header">
                        <h5 class="modal-title logo-name" id="modalCobroLabel">Cobrar en Efectivo</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                    </div>
                    <div class="modal-body">
                        <p class="text-muted mb-3">Paciente: <strong id="cobroPacienteInfo"></strong></p>
                        <div class="mb-3">
                            <label class="form-label fw-semibold small">Tipo de Comprobante</label>
                            <select name="tipo" id="cobroTipo" class="form-select rounded-3" required onchange="toggleRazonSocialCobro()">
                                <option value="">-- Seleccionar --</option>
                                <option value="BOLETA">Boleta</option>
                                <option value="FACTURA">Factura</option>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-semibold small">RUC / DNI</label>
                            <input type="text" name="rucDni" id="cobroRucDni" class="form-control rounded-3" required
                                   maxlength="20" placeholder="Ej: 12345678 o 20123456789">
                        </div>
                        <div class="mb-3" id="cobroDivRazonSocial" style="display:none;">
                            <label class="form-label fw-semibold small">Raz&#243;n Social</label>
                            <input type="text" name="razonSocial" id="cobroRazonSocial" class="form-control rounded-3"
                                   maxlength="200" placeholder="Nombre de la empresa">
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                        <button type="submit" class="btn btn-gold">
                            <i class="bi bi-cash-coin me-1"></i>Confirmar Cobro
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
    <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', function () {
            new DataTable('#tablaCitasHoy', {
                language: {url: 'https://cdn.datatables.net/plug-ins/2.0.8/i18n/es-ES.json'},
                order: [[0, 'asc']]
            });
        });

        function abrirModalCobro(idCita, nombrePaciente) {
            document.getElementById('cobroIdCita').value = idCita;
            document.getElementById('cobroPacienteInfo').textContent = nombrePaciente;
            new bootstrap.Modal(document.getElementById('modalCobro')).show();
        }
        function toggleRazonSocialCobro() {
            var tipo = document.getElementById('cobroTipo').value;
            document.getElementById('cobroDivRazonSocial').style.display = (tipo === 'FACTURA') ? 'block' : 'none';
        }
    </script>
</body>
</html>
