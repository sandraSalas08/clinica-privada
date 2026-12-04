<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
<%@page import="pe.edu.clases.Medicamento"%>

<%@ include file="/personalMedico/security.jsp" %>

<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <link rel="stylesheet" href="https://cdn.datatables.net/2.3.8/css/dataTables.dataTables.min.css">
        <title>Receta M&#233;dica — Cl&#237;nica UPN</title>
    </head>
    <body>

        <%@ include file="barraMedico.jsp" %>

        <div class="main-content">

            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Receta M&#233;dica</h1>
                    <p class="mb-0 opacity-75">Emisi&#243;n de receta para el paciente</p>
                </div>
            </section>

            <%
                String msg = request.getParameter("msg");
                // Antes veian por parametro de URL (nunca enviado por ningun
                // caller); ahora el servlet los busca en BD via idAtencion.
                String pacienteNombre = request.getAttribute("pacienteNombre") != null
                        ? String.valueOf(request.getAttribute("pacienteNombre")) : "";
                String diagnostico = request.getAttribute("diagnosticoAtencion") != null
                        ? String.valueOf(request.getAttribute("diagnosticoAtencion")) : "";
                // idAtencion viene del servlet RecetaServlet como atributo o como parametro
                String idAtencion = request.getAttribute("idAtencion") != null
                        ? String.valueOf(request.getAttribute("idAtencion"))
                        : (request.getParameter("idAtencion") != null ? request.getParameter("idAtencion") : "");
                String idPaciente = request.getAttribute("idPaciente") != null
                        ? String.valueOf(request.getAttribute("idPaciente"))
                        : (request.getParameter("idPaciente") != null ? request.getParameter("idPaciente") : "");

                @SuppressWarnings("unchecked")
                List<Medicamento> listaMedicamentos = (List<Medicamento>) request.getAttribute("listaMedicamentos");
                @SuppressWarnings("unchecked")
                List<Map<String, Object>> misRecetas = (List<Map<String, Object>>) request.getAttribute("misRecetas");
                @SuppressWarnings("unchecked")
                List<Map<String, Object>> atencionesSinReceta = (List<Map<String, Object>>) request.getAttribute("atencionesSinReceta");
                boolean modoSelector = idAtencion.isEmpty();
            %>

            <div class="container pb-5">

                <%-- MENSAJES --%>
                <% if ("atendido".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show"><i class="bi bi-check-circle me-2"></i>Atención guardada correctamente. Ahora puedes recetar al paciente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } else if ("ok".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show"><i class="bi bi-check-circle me-2"></i>Receta emitida correctamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } else if ("error".equals(msg)) { %>
                <div class="alert alert-danger alert-dismissible fade show"><i class="bi bi-exclamation-triangle me-2"></i>Error al emitir la receta.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } %>

                <% if (modoSelector) { %>
                <%-- SELECTOR: elegir para cual atencion emitir receta --%>
                <div class="card p-4 mb-4">
                    <h5 class="logo-name mb-1"><i class="bi bi-clipboard2-pulse me-2"></i>Elige una atenci&#243;n para prescribir</h5>
                    <p class="text-muted small mb-3">Solo se listan tus atenciones que todav&#237;a no tienen receta emitida.</p>
                    <% if (atencionesSinReceta != null && !atencionesSinReceta.isEmpty()) { %>
                    <div class="table-responsive">
                        <table class="table table-hover align-middle">
                            <thead><tr><th>Paciente</th><th>Diagn&#243;stico</th><th>Fecha</th><th></th></tr></thead>
                            <tbody>
                                <% for (Map<String, Object> a : atencionesSinReceta) { %>
                                <tr>
                                    <td class="fw-semibold"><%= a.get("nombrePaciente") %></td>
                                    <td><small class="text-muted"><%= a.get("diagnostico") != null ? a.get("diagnostico") : "-" %></small></td>
                                    <td><small class="text-muted"><%= a.get("fecha") %></small></td>
                                    <td class="text-end">
                                        <a class="btn btn-sm btn-gold rounded-pill"
                                           href="<%=request.getContextPath()%>/personalMedico/receta?idAtencion=<%= a.get("idAtencion") %>&idPaciente=<%= a.get("idPaciente") %>">
                                            <i class="bi bi-prescription2 me-1"></i>Prescribir
                                        </a>
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                    <% } else { %>
                    <div class="text-center py-4 text-muted">
                        <i class="bi bi-clipboard2-check fs-2 d-block mb-2"></i>
                        No tienes atenciones pendientes de receta. Se emiten desde el bot&#243;n "Crear Receta" que aparece al guardar una atenci&#243;n, o vuelve aqu&#237; despu&#233;s.
                    </div>
                    <% } %>
                </div>
                <% } else { %>

                <%-- INFO PACIENTE --%>
                <div class="card p-4 mb-4" style="border-left: 4px solid var(--gold, #c4880a);">
                    <div class="d-flex align-items-center gap-3">
                        <div style="width:48px;height:48px;border-radius:50%;background:rgba(196,136,10,.12);display:flex;align-items:center;justify-content:center;">
                            <i class="bi bi-person-circle" style="font-size:1.4rem; color:#c4880a;"></i>
                        </div>
                        <div>
                            <h5 class="logo-name mb-1">Paciente: <%= pacienteNombre.isEmpty() ? "No especificado" : pacienteNombre %></h5>
                            <p class="text-muted mb-0"><i class="bi bi-clipboard2-pulse me-1"></i>Diagn&#243;stico: <%= diagnostico.isEmpty() ? "No especificado" : diagnostico %></p>
                        </div>
                    </div>
                </div>

                <%-- FORMULARIO RECETA --%>
                <div class="card p-4">
                    <h5 class="logo-name mb-4"><i class="bi bi-prescription2 me-2"></i>Medicamentos</h5>
                    <form action="<%=request.getContextPath()%>/personalMedico/receta" method="post" id="formReceta">
                        <input type="hidden" name="idAtencion" value="<%= idAtencion %>">
                        <input type="hidden" name="idPaciente" value="<%= idPaciente %>">

                        <div class="table-responsive">
                            <table class="table table-hover align-middle" id="tablaMedicamentos">
                                <thead>
                                    <tr>
                                        <th>Medicamento</th>
                                        <th>Cantidad</th>
                                        <th>Indicaciones</th>
                                        <th style="width:60px;"></th>
                                    </tr>
                                </thead>
                                <tbody id="tbodyMedicamentos">
                                    <tr id="fila_0">
                                        <td>
                                            <select name="idMedicamento" class="form-select rounded-3" required>
                                                <option value="">-- Seleccionar --</option>
                                                <% if (listaMedicamentos != null) {
                                                        for (Medicamento med : listaMedicamentos) { %>
                                                <option value="<%= med.getIdMedicamento() %>">
                                                    <%= med.getNombre() != null ? med.getNombre() : "-" %>
                                                </option>
                                                <%      }
                                                    } %>
                                            </select>
                                        </td>
                                        <td>
                                            <input type="number" name="cantidad" class="form-control rounded-3" min="1" value="1" required>
                                        </td>
                                        <td>
                                            <input type="text" name="indicaciones" class="form-control rounded-3"
                                                   placeholder="Ej: 1 cada 8 horas por 7 d&#237;as" required>
                                        </td>
                                        <td>
                                            <button type="button" class="btn btn-sm btn-outline-danger rounded-pill" onclick="eliminarFila(0)" title="Eliminar">
                                                <i class="bi bi-trash"></i>
                                            </button>
                                        </td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>

                        <div class="d-flex flex-wrap justify-content-between gap-2 mt-3">
                            <button type="button" class="btn btn-outline-primary" onclick="agregarFila()">
                                <i class="bi bi-plus-lg me-1"></i>Agregar Medicamento
                            </button>
                            <button type="submit" class="btn btn-gold">
                                <i class="bi bi-check2-circle me-1"></i>Emitir Receta
                            </button>
                        </div>
                    </form>
                </div>
                <% } %>

                <%-- MIS RECETAS EMITIDAS --%>
                <div class="card p-4 mt-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="logo-name mb-0"><i class="bi bi-clock-history me-2"></i>Mis Recetas Emitidas</h5>
                        <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;">
                            <%= misRecetas != null ? misRecetas.size() : 0 %> recetas
                        </span>
                    </div>
                    <% if (misRecetas != null && !misRecetas.isEmpty()) { %>
                    <div class="table-responsive">
                        <table id="tablaMisRecetas" class="table table-hover align-middle">
                            <thead>
                                <tr>
                                    <th>Paciente</th>
                                    <th>Fecha</th>
                                    <th>Estado</th>
                                    <th>Medicamentos</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Map<String, Object> r : misRecetas) {
                                        String estado = String.valueOf(r.get("estado"));
                                        String badgeClass = "Dispensada".equalsIgnoreCase(estado) ? "bg-success" : "bg-warning text-dark";
                                %>
                                <tr>
                                    <td class="fw-semibold"><%= r.get("nombrePaciente") %></td>
                                    <td><small class="text-muted"><%= r.get("fecha") %></small></td>
                                    <td><span class="badge <%= badgeClass %> rounded-pill px-2"><%= estado %></span></td>
                                    <td><small><%= r.get("medicamentos") != null ? r.get("medicamentos") : "-" %></small></td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                    <% } else { %>
                    <div class="text-center py-4 text-muted">
                        <i class="bi bi-prescription2 fs-2 d-block mb-2"></i>
                        Todav&#237;a no has emitido recetas.
                    </div>
                    <% } %>
                </div>

            </div>

            <footer class="py-4 text-center border-top mt-3 rounded-4" style="background:#080e1c; color:rgba(255,255,255,.5);">
                <small>&copy; 2026 Cl&#237;nica Privada del Norte — Portal M&#233;dico</small>
            </footer>
        </div>

        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
        <script src="https://cdn.datatables.net/2.3.8/js/dataTables.min.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                if (document.getElementById('tablaMisRecetas')) {
                    new DataTable('#tablaMisRecetas', {
                        language: {url: 'https://cdn.datatables.net/plug-ins/2.0.8/i18n/es-ES.json'},
                        order: [[1, 'desc']]
                    });
                }
            });
            var contadorFilas = 1;

            var opcionesMedicamentos = '';
            <% if (listaMedicamentos != null) {
                    for (Medicamento med : listaMedicamentos) { %>
            opcionesMedicamentos += '<option value="<%= med.getIdMedicamento() %>"><%= med.getNombre() != null ? med.getNombre() : "-" %></option>';
            <%      }
                } %>

            function agregarFila() {
                var idx = contadorFilas;
                var html = '<tr id="fila_' + idx + '">' +
                    '<td><select name="idMedicamento" class="form-select rounded-3" required>' +
                    '<option value="">-- Seleccionar --</option>' + opcionesMedicamentos + '</select></td>' +
                    '<td><input type="number" name="cantidad" class="form-control rounded-3" min="1" value="1" required></td>' +
                    '<td><input type="text" name="indicaciones" class="form-control rounded-3" placeholder="Ej: 1 cada 8 horas por 7 días" required></td>' +
                    '<td><button type="button" class="btn btn-sm btn-outline-danger rounded-pill" onclick="eliminarFila(' + idx + ')" title="Eliminar"><i class="bi bi-trash"></i></button></td>' +
                    '</tr>';
                document.getElementById('tbodyMedicamentos').insertAdjacentHTML('beforeend', html);
                contadorFilas++;
            }

            function eliminarFila(idx) {
                var filas = document.getElementById('tbodyMedicamentos').getElementsByTagName('tr');
                if (filas.length <= 1) {
                    avisoPersonalizado('Debe haber al menos un medicamento.');
                    return;
                }
                var fila = document.getElementById('fila_' + idx);
                if (fila) fila.remove();
            }
        </script>
    </body>
</html>
