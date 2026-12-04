<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="pe.edu.clases.Cita"%>
<%@page import="pe.edu.clases.PersonalMedico"%>
<%@page import="java.util.List"%>
<%@page import="java.time.LocalDate"%>

<%@ include file="/admin/security.jsp" %>

<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <title>Gestión de Citas — Admin</title>
        <link rel="stylesheet" href="https://cdn.datatables.net/2.3.8/css/dataTables.dataTables.min.css">
    </head>
    <body>

        <%@ include file="sidebar.jsp" %>

        <div class="main-content">

            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Gestión de Citas</h1>
                    <p class="mb-0 opacity-75">Control completo de todas las citas de la clínica</p>
                </div>
            </section>

            <div class="container pb-5">

                <%-- MENSAJES --%>
                <% String msg = request.getParameter("msg");
                    if ("transferida".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show"><i class="bi bi-check-circle me-2"></i>Cita transferida correctamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                    <% } else if ("cancelada".equals(msg)) { %>
                <div class="alert alert-warning alert-dismissible fade show"><i class="bi bi-x-circle me-2"></i>Cita cancelada.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                    <% } else if ("eliminada".equals(msg)) { %>
                <div class="alert alert-warning alert-dismissible fade show"><i class="bi bi-trash me-2"></i>Cita eliminada junto con todos sus datos relacionados (pago, receta, historia, etc.).<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                    <% } else if ("error".equals(msg)) { %>
                <div class="alert alert-danger alert-dismissible fade show"><i class="bi bi-exclamation-triangle me-2"></i>Error en la operación.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                    <% }%>

                <%-- FILTRO POR FECHA — por defecto (sin parametros) el servlet ya
                     filtra por hoy, asi que estos valores reflejan el filtro
                     REALMENTE aplicado, no lo que llego crudo en la URL. --%>
                <%
                    String hoy = LocalDate.now().toString();
                    String fDesde = (String) request.getAttribute("fechaDesdeAplicada");
                    String fHasta = (String) request.getAttribute("fechaHastaAplicada");
                    boolean soloHoy = hoy.equals(fDesde) && hoy.equals(fHasta);
                %>
                <div class="card p-4 mb-4">
                    <h5 class="logo-name mb-3"><i class="bi bi-funnel me-2"></i>Filtrar por Fecha</h5>
                    <form action="<%=request.getContextPath()%>/admin/citas" method="get" class="row g-3 align-items-end">
                        <div class="col-md-3">
                            <label class="form-label fw-semibold small">Fecha Inicio</label>
                            <input type="date" name="fechaDesde" class="form-control rounded-3"
                                   value="<%= fDesde != null ? fDesde : "" %>">
                        </div>
                        <div class="col-md-3">
                            <label class="form-label fw-semibold small">Fecha Fin</label>
                            <input type="date" name="fechaHasta" class="form-control rounded-3"
                                   value="<%= fHasta != null ? fHasta : "" %>">
                        </div>
                        <div class="col-md-6">
                            <button type="submit" class="btn btn-gold">
                                <i class="bi bi-search me-1"></i>Buscar
                            </button>
                            <a href="<%=request.getContextPath()%>/admin/citas?fechaDesde=<%=hoy%>&fechaHasta=<%=hoy%>"
                               class="btn <%= soloHoy ? "btn-gold" : "btn-outline-secondary" %> ms-2">
                                <i class="bi bi-calendar-day me-1"></i>Hoy
                            </a>
                            <a href="<%=request.getContextPath()%>/admin/citas?todas=1" class="btn <%= !soloHoy && fDesde == null ? "btn-gold" : "btn-outline-secondary" %> ms-2">
                                <i class="bi bi-arrow-counterclockwise me-1"></i>Ver todas
                            </a>
                        </div>
                    </form>
                </div>

                <%-- TABLA --%>
                <div class="card p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="logo-name mb-0">Listado de Citas</h5>
                        <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;">
                            <%
                                List<Cita> listaCitas = (List<Cita>) request.getAttribute("listaCitas");
                                out.print(listaCitas != null ? listaCitas.size() : 0);
                            %> resultados
                        </span>
                    </div>

                    <div class="table-responsive">
                        <table id="tablaCitas" class="table table-hover align-middle">
                            <thead>
                                <tr>
                                    <th>Paciente</th>
                                    <th>Médico</th>
                                    <th>Fecha</th>
                                    <th>Hora</th>
                                    <th>Estado</th>
                                    <th class="text-end">Acciones</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    if (listaCitas != null && !listaCitas.isEmpty()) {
                                        for (Cita c : listaCitas) {
                                            String est = c.getEstado();
                                            String bc = "badge-pendiente";
                                            if ("Atendida".equalsIgnoreCase(est))
                                                bc = "badge-atendida";
                                            else if ("Cancelada".equalsIgnoreCase(est))
                                                bc = "badge-cancelada";
                                %>
                                <tr>
                                    <td>
                                        <div class="fw-semibold"><%= c.getNombrePaciente() != null ? c.getNombrePaciente() : "-"%></div>
                                        <small class="text-muted">ID Pac: <%= c.getIdPaciente()%></small>
                                    </td>
                                    <td>
                                        <div><%= c.getNombreMedico() != null ? c.getNombreMedico() : "-"%></div>
                                    </td>
                                    <td><%= c.getFecha() != null ? c.getFecha() : "-"%></td>
                                    <td><%= c.getHora() != null ? c.getHora() : "-"%></td>
                                    <td>
                                        <span class="badge rounded-pill px-3 py-2 <%= bc%>"><%= est%></span>
                                    </td>
                                    <td class="text-end">
                                        <div class="d-flex gap-1 justify-content-end">
                                            <% if ("Pendiente".equalsIgnoreCase(est) || "Solicitada".equalsIgnoreCase(est)) {%>
                                            <%-- Botón Confirmar (Recepcionista/Admin) --%>
                                            <form action="<%=request.getContextPath()%>/EstadoCitaServlet" method="post" class="d-inline">
                                                <input type="hidden" name="accion" value="cambiarEstado">
                                                <input type="hidden" name="idCita" value="<%= c.getIdCita()%>">
                                                <input type="hidden" name="nuevoEstado" value="Confirmada">
                                                <button type="submit" class="btn btn-sm btn-success rounded-pill px-2" title="Confirmar Cita">
                                                    <i class="bi bi-check-circle"></i> Confirmar
                                                </button>
                                            </form>
                                            <%-- Botón transferir --%>
                                            <button class="btn btn-sm btn-outline-primary rounded-pill px-2"
                                                    data-bs-toggle="modal" data-bs-target="#modalTransferir"
                                                    data-idcita="<%= c.getIdCita()%>"
                                                    data-paciente="<%= c.getNombrePaciente() != null ? c.getNombrePaciente() : ""%>">
                                                <i class="bi bi-arrow-left-right"></i> Transferir
                                            </button>
                                            <%-- Botón cancelar --%>
                                            <form action="<%=request.getContextPath()%>/admin/citas" method="post" class="d-inline"
                                                  onsubmit="return confirmarAccion(this, '¿Cancelar esta cita?')">
                                                <input type="hidden" name="action" value="cancelar">
                                                <input type="hidden" name="idCita" value="<%= c.getIdCita()%>">
                                                <input type="hidden" name="idPaciente" value="<%= c.getIdPaciente()%>">
                                                <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-2">
                                                    <i class="bi bi-x-circle"></i>
                                                </button>
                                            </form>
                                            <% } else if ("Confirmada".equalsIgnoreCase(est)) {%>
                                            <%-- Botón En Espera (Cuando paciente llega) --%>
                                            <form action="<%=request.getContextPath()%>/EstadoCitaServlet" method="post" class="d-inline">
                                                <input type="hidden" name="accion" value="cambiarEstado">
                                                <input type="hidden" name="idCita" value="<%= c.getIdCita()%>">
                                                <input type="hidden" name="nuevoEstado" value="En Espera">
                                                <button type="submit" class="btn btn-sm btn-info text-white rounded-pill px-2" title="Marcar En Espera">
                                                    <i class="bi bi-person-bounding-box"></i> Lleg&#243;
                                                </button>
                                            </form>
                                            <% } %>
                                            <%-- Botón Eliminar: disponible siempre, en cualquier estado.
                                                 Borra la cita y todo lo relacionado (pago, teleconsulta,
                                                 receta, historia clínica) — antes no existía ninguna forma
                                                 real de borrar una cita desde Admin. --%>
                                            <form action="<%=request.getContextPath()%>/admin/citas" method="post" class="d-inline"
                                                  onsubmit="return confirmarAccion(this, '¿Eliminar esta cita por completo? Se borrará también su pago, receta e historia clínica asociados. Esta acción no se puede deshacer.')">
                                                <input type="hidden" name="action" value="eliminar">
                                                <input type="hidden" name="idCita" value="<%= c.getIdCita()%>">
                                                <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-2" title="Eliminar cita por completo">
                                                    <i class="bi bi-trash"></i>
                                                </button>
                                            </form>
                                        </div>
                                    </td>
                                </tr>
                                <%
                                    }
                                } else {
                                %>
                                <tr>
                                    <td colspan="7" class="text-center py-5 text-muted">
                                        <i class="bi bi-calendar-x fs-2 d-block mb-2"></i>
                                        No se encontraron citas con los filtros aplicados.
                                    </td>
                                </tr>
                                <% }%>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <!-- ──── MODAL TRANSFERIR ──── -->
            <div class="modal fade" id="modalTransferir" tabindex="-1">
                <div class="modal-dialog modal-dialog-centered">
                    <div class="modal-content" style="border-radius:20px; border:none;">
                        <div class="modal-header border-0 pb-0">
                            <h5 class="modal-title logo-name">Transferir Cita</h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                        </div>
                        <div class="modal-body pt-2">
                            <p class="text-muted small mb-3">Reasignar la cita de <strong id="lblPaciente"></strong> a otro médico disponible.</p>
                            <form action="<%=request.getContextPath()%>/TransferirCitaServlet" method="post" id="formTransferir">
                                <input type="hidden" name="idCita" id="inputIdCita">
                                <div class="mb-3">
                                    <label class="form-label fw-semibold small">Nuevo Médico</label>
                                    <select name="nuevoIdMedico" class="form-select rounded-pill" required>
                                        <option value="">-- Selecciona un médico --</option>
                                        <%
                                            List<PersonalMedico> listaMedicos = (List<PersonalMedico>) request.getAttribute("listaMedicos");
                                            if (listaMedicos != null) {
                                                for (PersonalMedico m : listaMedicos) {
                                        %>
                                        <option value="<%= m.getIdPersonalMedico()%>">
                                            <%= m.getNombre() != null ? m.getNombre() : "-"%> — <%= m.getEspecialidad() != null ? m.getEspecialidad() : "General"%> (<%= m.getTipo() != null ? m.getTipo() : "-"%>)
                                        </option>
                                        <% }
                                            }%>
                                    </select>
                                </div>
                            </form>
                        </div>
                        <div class="modal-footer border-0">
                            <button type="button" class="btn btn-outline-secondary rounded-pill" data-bs-dismiss="modal">Cancelar</button>
                            <button type="submit" form="formTransferir" class="btn btn-gold rounded-pill px-4">
                                <i class="bi bi-arrow-left-right me-1"></i>Transferir
                            </button>
                        </div>
                    </div>
                </div>
            </div>

            <footer class="py-4 text-center border-top mt-3">
                <small class="text-muted">© 2026 Clínica UPN — Panel Administrativo</small>
            </footer>
        </div> <!-- Cierre main-content -->
        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>

        <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>

        <script>
                                                      // 3. Esperar a que el HTML cargue completamente
                                                      document.addEventListener('DOMContentLoaded', function () {

                                                          // Activar DataTables
                                                          let table = new DataTable('#tablaCitas', {
                                                              language: {
                                                                  url: 'https://cdn.datatables.net/plug-ins/2.0.8/i18n/es-ES.json'
                                                              },
                                                              // Sin esto, DataTables ordena por la 1ra columna (ascendente)
                                                              // y pisa el ORDER BY fechaCreacion DESC que ya trae del SP.
                                                              order: []
                                                          });

                                                          // 4. Recuperé tu código del Modal "Transferir Cita" para que siga funcionando
                                                          const modalEl = document.getElementById('modalTransferir');
                                                          if (modalEl) {
                                                              modalEl.addEventListener('show.bs.modal', e => {
                                                                  const btn = e.relatedTarget;
                                                                  document.getElementById('inputIdCita').value = btn.dataset.idcita;
                                                                  document.getElementById('lblPaciente').textContent = btn.dataset.paciente;
                                                              });
                                                          }

                                                      });
        </script>
    </body>
</html>
