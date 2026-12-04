<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ include file="/admin/security.jsp" %>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
<%@page import="pe.edu.clases.Paciente"%>
<%@page import="pe.edu.clases.PersonalMedico"%>
<%@page import="pe.edu.clases.Administrador"%>
<%@page import="pe.edu.clases.Farmaceutico"%>
<%@page import="pe.edu.clases.Recepcionista"%>
<%@page import="pe.edu.clases.Enfermero"%>
<%@page import="pe.edu.util.Html"%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <link rel="stylesheet" href="https://cdn.datatables.net/2.3.8/css/dataTables.dataTables.min.css">
        <title>Usuarios — Admin</title>
    </head>
    <body>

        <%@ include file="sidebar.jsp" %>

        <div class="main-content">

            <section class="hero-admin text-center mb-4">
                <div class="container">
                    <h1 class="mb-1">Usuarios</h1>
                    <p class="mb-0 opacity-75">Todas las cuentas del sistema, organizadas por rol</p>
                </div>
            </section>

            <div class="container pb-5">

                <%
                    String tipoActivo = (String) request.getAttribute("tipoActivo");
                    if (tipoActivo == null) tipoActivo = "paciente";
                    String ctxU = request.getContextPath();
                %>

                <%-- MENSAJES --%>
                <%  String msg = request.getParameter("msg");
                    if ("ok".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show"><i class="bi bi-check-circle me-2"></i>Registrado correctamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } else if ("actualizado".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show"><i class="bi bi-check-circle me-2"></i>Actualizado correctamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } else if ("eliminado".equals(msg)) { %>
                <div class="alert alert-warning alert-dismissible fade show"><i class="bi bi-exclamation-circle me-2"></i>Eliminado.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } else if ("desactivado".equals(msg)) { %>
                <div class="alert alert-warning alert-dismissible fade show"><i class="bi bi-slash-circle me-2"></i>Desactivado — su historial clínico se conservó.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } else if ("reactivado".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show"><i class="bi bi-arrow-counterclockwise me-2"></i>Reactivado correctamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } else if ("auto_desactivar".equals(msg)) { %>
                <div class="alert alert-danger alert-dismissible fade show"><i class="bi bi-exclamation-triangle me-2"></i>No puedes desactivar tu propia cuenta.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } else if ("error".equals(msg)) { %>
                <div class="alert alert-danger alert-dismissible fade show"><i class="bi bi-exclamation-triangle me-2"></i>Ocurrió un error. Intenta nuevamente.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
                <% } %>

                <%-- PESTAÑAS --%>
                <div class="d-flex flex-wrap gap-2 mb-4">
                    <% String[][] tabs = {
                        {"paciente", "Pacientes", "bi-people"},
                        {"medico", "Médicos", "bi-clipboard2-pulse"},
                        {"practicante", "Practicantes", "bi-mortarboard"},
                        {"administrador", "Administradores", "bi-shield-lock"},
                        {"farmaceutico", "Farmacéuticos", "bi-capsule-pill"},
                        {"recepcionista", "Recepcionistas", "bi-person-badge"},
                        {"enfermero", "Enfermeros", "bi-heart-pulse"}
                    };
                    for (String[] t : tabs) {
                        boolean activo = t[0].equals(tipoActivo);
                    %>
                    <a href="<%=ctxU%>/admin/usuarios?tipo=<%=t[0]%>"
                       class="btn btn-sm rounded-pill px-3 <%= activo ? "btn-gold" : "btn-outline-secondary" %>">
                        <i class="bi <%=t[2]%> me-1"></i><%=t[1]%>
                    </a>
                    <% } %>
                </div>

                <%-- ===================== PACIENTES ===================== --%>
                <% if ("paciente".equals(tipoActivo)) {
                    List<Paciente> lista = (List<Paciente>) request.getAttribute("listaPacientes");
                %>
                <div class="d-flex justify-content-end mb-3">
                    <a href="<%=ctxU%>/admin/gestionPacientes?action=nuevo" class="btn btn-gold">
                        <i class="bi bi-plus-lg me-1"></i>Nuevo Paciente
                    </a>
                </div>
                <div class="card p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="logo-name mb-0">Listado de Pacientes</h5>
                        <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;"><%= lista != null ? lista.size() : 0 %> resultados</span>
                    </div>
                    <div class="table-responsive">
                        <table id="tablaUsuarios" class="table table-hover align-middle">
                            <thead>
                                <tr><th>Nombre</th><th>DNI</th><th>Fecha Nac.</th><th>Sexo</th><th>Teléfono</th><th>Dirección</th><th>Estado</th><th class="text-end">Acciones</th></tr>
                            </thead>
                            <tbody>
                                <% if (lista != null && !lista.isEmpty()) {
                                    for (Paciente p : lista) {
                                        String sexo = p.getSexo();
                                        String sexoBadge = "M".equalsIgnoreCase(sexo) ? "background:rgba(66,133,244,.12); color:#3367d6;" : "background:rgba(214,51,132,.1); color:#a61e6f;";
                                %>
                                <tr class="<%= !p.isActivo() ? "text-muted" : "" %>">
                                    <td><div class="fw-semibold"><%= p.getNombre() != null ? Html.escape(p.getNombre()) : "-"%></div></td>
                                    <td><%= p.getDni() != null ? Html.escape(p.getDni()) : "-"%></td>
                                    <td><%= p.getFechaNacimiento() != null ? p.getFechaNacimiento() : "-"%></td>
                                    <td><span class="badge rounded-pill px-3 py-2" style="<%= sexoBadge%>"><%= sexo != null ? Html.escape(sexo) : "-"%></span></td>
                                    <td><%= p.getTelefono() != null ? Html.escape(p.getTelefono()) : "-"%></td>
                                    <td><%= p.getDireccion() != null ? Html.escape(p.getDireccion()) : "-"%></td>
                                    <td>
                                        <% if (p.isActivo()) { %>
                                        <span class="badge rounded-pill px-3 py-2 bg-success">Activo</span>
                                        <% } else { %>
                                        <span class="badge rounded-pill px-3 py-2 bg-secondary">Inactivo</span>
                                        <% } %>
                                    </td>
                                    <td class="text-end">
                                        <div class="d-flex gap-1 justify-content-end">
                                            <a class="btn btn-sm btn-outline-primary rounded-pill px-2" href="<%=ctxU%>/admin/gestionPacientes?action=editar&id=<%= p.getIdPaciente()%>" title="Editar"><i class="bi bi-pencil"></i> Editar</a>
                                            <% if (!p.isActivo()) { %>
                                            <form action="<%=ctxU%>/admin/gestionPacientes" method="post" class="d-inline" onsubmit="return confirmarAccion(this, '¿Reactivar a este paciente?');">
                                                <input type="hidden" name="action" value="reactivar">
                                                <input type="hidden" name="id" value="<%= p.getIdPaciente()%>">
                                                <button type="submit" class="btn btn-sm btn-outline-success rounded-pill px-2" title="Reactivar"><i class="bi bi-arrow-counterclockwise"></i> Reactivar</button>
                                            </form>
                                            <% } else if (p.isTieneHistorial()) { %>
                                            <button type="button" class="btn btn-sm btn-outline-warning rounded-pill px-2" title="Desactivar"
                                                    data-desactivar-url="<%=ctxU%>/admin/gestionPacientes" data-id="<%=p.getIdPaciente()%>" data-nombre="<%=Html.escape(p.getNombre())%>" data-rol="paciente">
                                                <i class="bi bi-slash-circle"></i> Desactivar</button>
                                            <% } else { %>
                                            <form action="<%=ctxU%>/admin/gestionPacientes" method="post" class="d-inline" onsubmit="return confirmarAccion(this, '¿Eliminar este paciente del sistema? No tiene historial clínico, se borrará por completo.');">
                                                <input type="hidden" name="action" value="eliminar">
                                                <input type="hidden" name="id" value="<%= p.getIdPaciente()%>">
                                                <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-2" title="Eliminar"><i class="bi bi-trash"></i></button>
                                            </form>
                                            <% } %>
                                        </div>
                                    </td>
                                </tr>
                                <% } } else { %>
                                
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
                <% } %>

                <%-- ===================== MÉDICOS ===================== --%>
                <% if ("medico".equals(tipoActivo)) {
                    List<PersonalMedico> lista = (List<PersonalMedico>) request.getAttribute("listaMedicos");
                %>
                <div class="d-flex justify-content-end mb-3">
                    <a href="<%=ctxU%>/admin/gestionMedicos?action=nuevo" class="btn btn-gold">
                        <i class="bi bi-plus-lg me-1"></i>Nuevo Médico
                    </a>
                </div>
                <div class="card p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="logo-name mb-0">Listado de Médicos</h5>
                        <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;"><%= lista != null ? lista.size() : 0 %> resultados</span>
                    </div>
                    <div class="table-responsive">
                        <table id="tablaUsuarios" class="table table-hover align-middle">
                            <thead>
                                <tr><th>Nombre</th><th>Login</th><th>Especialidad</th><th>N° Colegiatura</th><th>Estado</th><th class="text-end">Acciones</th></tr>
                            </thead>
                            <tbody>
                                <% if (lista != null && !lista.isEmpty()) {
                                    for (PersonalMedico m : lista) {
                                %>
                                <tr class="<%= !m.isActivo() ? "text-muted" : "" %>">
                                    <td><div class="fw-semibold"><%= m.getNombre() != null ? Html.escape(m.getNombre()) : "-"%></div></td>
                                    <td><span class="badge rounded-pill px-3 py-2" style="background:rgba(13,31,60,.08); color:#0d1f3c;"><%= m.getLogin() != null ? Html.escape(m.getLogin()) : "-"%></span></td>
                                    <td><%= m.getEspecialidad() != null ? Html.escape(m.getEspecialidad()) : "-"%></td>
                                    <td><%= m.getCodigoUniversitario() != null ? Html.escape(m.getCodigoUniversitario()) : "-"%></td>
                                    <td>
                                        <% if (m.isActivo()) { %>
                                        <span class="badge rounded-pill px-3 py-2 bg-success">Activo</span>
                                        <% } else { %>
                                        <span class="badge rounded-pill px-3 py-2 bg-secondary">Inactivo</span>
                                        <% } %>
                                    </td>
                                    <td class="text-end">
                                        <div class="d-flex gap-1 justify-content-end">
                                            <a class="btn btn-sm btn-outline-primary rounded-pill px-2" href="<%=ctxU%>/admin/gestionMedicos?action=editar&id=<%= m.getIdPersonalMedico()%>" title="Editar"><i class="bi bi-pencil"></i> Editar</a>
                                            <% if (!m.isActivo()) { %>
                                            <form action="<%=ctxU%>/admin/gestionMedicos" method="post" class="d-inline" onsubmit="return confirmarAccion(this, '¿Reactivar a este médico? Podrá volver a iniciar sesión y ser agendado.');">
                                                <input type="hidden" name="action" value="reactivar">
                                                <input type="hidden" name="id" value="<%= m.getIdPersonalMedico()%>">
                                                <button type="submit" class="btn btn-sm btn-outline-success rounded-pill px-2" title="Reactivar"><i class="bi bi-arrow-counterclockwise"></i> Reactivar</button>
                                            </form>
                                            <% } else if (m.isTieneHistorial()) { %>
                                            <button type="button" class="btn btn-sm btn-outline-warning rounded-pill px-2" title="Desactivar"
                                                    data-desactivar-url="<%=ctxU%>/admin/gestionMedicos" data-id="<%=m.getIdPersonalMedico()%>" data-nombre="<%=Html.escape(m.getNombre())%>" data-rol="médico">
                                                <i class="bi bi-slash-circle"></i> Desactivar</button>
                                            <% } else { %>
                                            <form action="<%=ctxU%>/admin/gestionMedicos" method="post" class="d-inline" onsubmit="return confirmarAccion(this, '¿Eliminar este médico del sistema? No tiene historial clínico, se borrará por completo.');">
                                                <input type="hidden" name="action" value="eliminar">
                                                <input type="hidden" name="id" value="<%= m.getIdPersonalMedico()%>">
                                                <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-2" title="Eliminar"><i class="bi bi-trash"></i></button>
                                            </form>
                                            <% } %>
                                        </div>
                                    </td>
                                </tr>
                                <% } } else { %>
                                <tr><td colspan="6" class="text-center py-5 text-muted"><i class="bi bi-clipboard2-pulse fs-2 d-block mb-2"></i>No hay médicos registrados.</td></tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
                <% } %>

                <%-- ===================== PRACTICANTES ===================== --%>
                <% if ("practicante".equals(tipoActivo)) {
                    List<PersonalMedico> lista = (List<PersonalMedico>) request.getAttribute("listaPracticantes");
                    Map<Integer, String> supervisorPorPracticante = (Map<Integer, String>) request.getAttribute("supervisorPorPracticante");
                %>
                <div class="d-flex justify-content-end gap-2 mb-3">
                    <a href="<%=ctxU%>/admin/asignaciones" class="btn btn-outline-secondary">
                        <i class="bi bi-link-45deg me-1"></i>Asignaciones
                    </a>
                    <a href="<%=ctxU%>/admin/gestionMedicos?action=nuevo&tipoDefault=PRACTICANTE" class="btn btn-gold">
                        <i class="bi bi-plus-lg me-1"></i>Nuevo Practicante
                    </a>
                </div>
                <div class="card p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="logo-name mb-0">Listado de Practicantes</h5>
                        <span class="badge rounded-pill px-3" style="background:rgba(196,136,10,.12); color:#9e6e08;"><%= lista != null ? lista.size() : 0 %> resultados</span>
                    </div>
                    <div class="table-responsive">
                        <table id="tablaUsuarios" class="table table-hover align-middle">
                            <thead>
                                <tr><th>Nombre</th><th>Login</th><th>Especialidad</th><th>Código universitario</th><th>Supervisor actual</th><th>Estado</th><th class="text-end">Acciones</th></tr>
                            </thead>
                            <tbody>
                                <% if (lista != null && !lista.isEmpty()) {
                                    for (PersonalMedico m : lista) {
                                        String supervisor = supervisorPorPracticante != null ? supervisorPorPracticante.get(m.getIdPersonalMedico()) : null;
                                %>
                                <tr class="<%= !m.isActivo() ? "text-muted" : "" %>">
                                    <td><div class="fw-semibold"><%= m.getNombre() != null ? Html.escape(m.getNombre()) : "-"%></div></td>
                                    <td><span class="badge rounded-pill px-3 py-2" style="background:rgba(13,31,60,.08); color:#0d1f3c;"><%= m.getLogin() != null ? Html.escape(m.getLogin()) : "-"%></span></td>
                                    <td><%= m.getEspecialidad() != null ? Html.escape(m.getEspecialidad()) : "-"%></td>
                                    <td><%= m.getCodigoUniversitario() != null ? Html.escape(m.getCodigoUniversitario()) : "-"%></td>
                                    <td>
                                        <% if (supervisor != null) { %>
                                        <span class="badge rounded-pill px-3 py-2" style="background:rgba(13,31,60,.08); color:#0d1f3c;"><i class="bi bi-mortarboard-fill me-1"></i><%= Html.escape(supervisor)%></span>
                                        <% } else { %>
                                        <span class="text-muted small">Sin asignar</span>
                                        <% } %>
                                    </td>
                                    <td>
                                        <% if (m.isActivo()) { %>
                                        <span class="badge rounded-pill px-3 py-2 bg-success">Activo</span>
                                        <% } else { %>
                                        <span class="badge rounded-pill px-3 py-2 bg-secondary">Inactivo</span>
                                        <% } %>
                                    </td>
                                    <td class="text-end">
                                        <div class="d-flex gap-1 justify-content-end">
                                            <a class="btn btn-sm btn-outline-primary rounded-pill px-2" href="<%=ctxU%>/admin/gestionMedicos?action=editar&id=<%= m.getIdPersonalMedico()%>" title="Editar"><i class="bi bi-pencil"></i> Editar</a>
                                            <% if (!m.isActivo()) { %>
                                            <form action="<%=ctxU%>/admin/gestionMedicos" method="post" class="d-inline" onsubmit="return confirmarAccion(this, '¿Reactivar a este practicante?');">
                                                <input type="hidden" name="action" value="reactivar">
                                                <input type="hidden" name="id" value="<%= m.getIdPersonalMedico()%>">
                                                <button type="submit" class="btn btn-sm btn-outline-success rounded-pill px-2" title="Reactivar"><i class="bi bi-arrow-counterclockwise"></i> Reactivar</button>
                                            </form>
                                            <% } else if (m.isTieneHistorial()) { %>
                                            <button type="button" class="btn btn-sm btn-outline-warning rounded-pill px-2" title="Desactivar"
                                                    data-desactivar-url="<%=ctxU%>/admin/gestionMedicos" data-id="<%=m.getIdPersonalMedico()%>" data-nombre="<%=Html.escape(m.getNombre())%>" data-rol="practicante">
                                                <i class="bi bi-slash-circle"></i> Desactivar</button>
                                            <% } else { %>
                                            <form action="<%=ctxU%>/admin/gestionMedicos" method="post" class="d-inline" onsubmit="return confirmarAccion(this, '¿Eliminar este practicante del sistema? No tiene historial clínico, se borrará por completo.');">
                                                <input type="hidden" name="action" value="eliminar">
                                                <input type="hidden" name="id" value="<%= m.getIdPersonalMedico()%>">
                                                <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-2" title="Eliminar"><i class="bi bi-trash"></i></button>
                                            </form>
                                            <% } %>
                                        </div>
                                    </td>
                                </tr>
                                <% } } else { %>
                                <tr><td colspan="7" class="text-center py-5 text-muted"><i class="bi bi-clipboard2-pulse fs-2 d-block mb-2"></i>No hay practicantes registrados.</td></tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
                <% } %>

                <%-- ===================== ADMINISTRADORES ===================== --%>
                <% if ("administrador".equals(tipoActivo)) {
                    List<Administrador> lista = (List<Administrador>) request.getAttribute("listaAdmins");
                %>
                <div class="d-flex justify-content-end mb-3">
                    <a href="<%=ctxU%>/admin/gestionAdministradores?action=nuevo" class="btn btn-gold">
                        <i class="bi bi-plus-lg me-1"></i>Nuevo Administrador
                    </a>
                </div>
                <div class="card p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="logo-name mb-0">Listado de Administradores</h5>
                        <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;"><%= lista != null ? lista.size() : 0 %> resultados</span>
                    </div>
                    <div class="table-responsive">
                        <table id="tablaUsuarios" class="table table-hover align-middle">
                            <thead>
                                <tr><th>Nombre</th><th>Login</th><th>Email</th><th>DNI</th><th>Estado</th><th class="text-end">Acciones</th></tr>
                            </thead>
                            <tbody>
                                <% if (lista != null && !lista.isEmpty()) {
                                    for (Administrador a : lista) {
                                %>
                                <tr class="<%= !a.isActivo() ? "text-muted" : "" %>">
                                    <td><div class="fw-semibold"><%= a.getNombre() != null ? Html.escape(a.getNombre()) : "-"%></div></td>
                                    <td><span class="badge rounded-pill px-3 py-2" style="background:rgba(13,31,60,.08); color:#0d1f3c;"><%= a.getLogin() != null ? Html.escape(a.getLogin()) : "-"%></span></td>
                                    <td><%= a.getEmail() != null ? Html.escape(a.getEmail()) : "-"%></td>
                                    <td><%= a.getDni() != null ? Html.escape(a.getDni()) : "-"%></td>
                                    <td>
                                        <% if (a.isActivo()) { %>
                                        <span class="badge rounded-pill px-3 py-2 bg-success">Activo</span>
                                        <% } else { %>
                                        <span class="badge rounded-pill px-3 py-2 bg-secondary">Inactivo</span>
                                        <% } %>
                                    </td>
                                    <td class="text-end">
                                        <% if (!a.isActivo()) { %>
                                        <form action="<%=ctxU%>/admin/gestionAdministradores" method="post" class="d-inline" onsubmit="return confirmarAccion(this, '¿Reactivar a este administrador?');">
                                            <input type="hidden" name="action" value="reactivar">
                                            <input type="hidden" name="id" value="<%= a.getIdAdministrador()%>">
                                            <button type="submit" class="btn btn-sm btn-outline-success rounded-pill px-2" title="Reactivar"><i class="bi bi-arrow-counterclockwise"></i> Reactivar</button>
                                        </form>
                                        <% } else { %>
                                        <button type="button" class="btn btn-sm btn-outline-warning rounded-pill px-2" title="Desactivar"
                                                data-desactivar-url="<%=ctxU%>/admin/gestionAdministradores" data-id="<%=a.getIdAdministrador()%>" data-nombre="<%=Html.escape(a.getNombre())%>" data-rol="administrador">
                                            <i class="bi bi-slash-circle"></i> Desactivar</button>
                                        <% } %>
                                    </td>
                                </tr>
                                <% } } else { %>
                                <tr><td colspan="6" class="text-center py-5 text-muted"><i class="bi bi-shield-lock fs-2 d-block mb-2"></i>No hay administradores registrados.</td></tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
                <% } %>

                <%-- ===================== FARMACÉUTICOS ===================== --%>
                <% if ("farmaceutico".equals(tipoActivo)) {
                    List<Farmaceutico> lista = (List<Farmaceutico>) request.getAttribute("listaFarmaceuticos");
                %>
                <div class="d-flex justify-content-end mb-3">
                    <a href="<%=ctxU%>/admin/gestionFarmaceuticos?action=nuevo" class="btn btn-gold">
                        <i class="bi bi-plus-lg me-1"></i>Nuevo Farmacéutico
                    </a>
                </div>
                <div class="card p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="logo-name mb-0">Listado de Farmacéuticos</h5>
                        <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;"><%= lista != null ? lista.size() : 0 %> resultados</span>
                    </div>
                    <div class="table-responsive">
                        <table id="tablaUsuarios" class="table table-hover align-middle">
                            <thead>
                                <tr><th>Nombre</th><th>Login</th><th>Email</th><th>DNI</th><th>Estado</th><th class="text-end">Acciones</th></tr>
                            </thead>
                            <tbody>
                                <% if (lista != null && !lista.isEmpty()) {
                                    for (Farmaceutico f : lista) {
                                %>
                                <tr class="<%= !f.isActivo() ? "text-muted" : "" %>">
                                    <td><div class="fw-semibold"><%= f.getNombre() != null ? Html.escape(f.getNombre()) : "-"%></div></td>
                                    <td><span class="badge rounded-pill px-3 py-2" style="background:rgba(13,31,60,.08); color:#0d1f3c;"><%= f.getLogin() != null ? Html.escape(f.getLogin()) : "-"%></span></td>
                                    <td><%= f.getEmail() != null ? Html.escape(f.getEmail()) : "-"%></td>
                                    <td><%= f.getDni() != null ? Html.escape(f.getDni()) : "-"%></td>
                                    <td>
                                        <% if (f.isActivo()) { %>
                                        <span class="badge rounded-pill px-3 py-2 bg-success">Activo</span>
                                        <% } else { %>
                                        <span class="badge rounded-pill px-3 py-2 bg-secondary">Inactivo</span>
                                        <% } %>
                                    </td>
                                    <td class="text-end">
                                        <% if (!f.isActivo()) { %>
                                        <form action="<%=ctxU%>/admin/gestionFarmaceuticos" method="post" class="d-inline" onsubmit="return confirmarAccion(this, '¿Reactivar a este farmacéutico?');">
                                            <input type="hidden" name="action" value="reactivar">
                                            <input type="hidden" name="id" value="<%= f.getIdUsuario()%>">
                                            <button type="submit" class="btn btn-sm btn-outline-success rounded-pill px-2" title="Reactivar"><i class="bi bi-arrow-counterclockwise"></i> Reactivar</button>
                                        </form>
                                        <% } else { %>
                                        <button type="button" class="btn btn-sm btn-outline-warning rounded-pill px-2" title="Desactivar"
                                                data-desactivar-url="<%=ctxU%>/admin/gestionFarmaceuticos" data-id="<%=f.getIdUsuario()%>" data-nombre="<%=Html.escape(f.getNombre())%>" data-rol="farmacéutico">
                                            <i class="bi bi-slash-circle"></i> Desactivar</button>
                                        <% } %>
                                    </td>
                                </tr>
                                <% } } else { %>
                                <tr><td colspan="6" class="text-center py-5 text-muted"><i class="bi bi-capsule-pill fs-2 d-block mb-2"></i>No hay farmacéuticos registrados.</td></tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
                <% } %>

                <%-- ===================== RECEPCIONISTAS ===================== --%>
                <% if ("recepcionista".equals(tipoActivo)) {
                    List<Recepcionista> lista = (List<Recepcionista>) request.getAttribute("listaRecepcionistas");
                %>
                <div class="d-flex justify-content-end mb-3">
                    <a href="<%=ctxU%>/admin/gestionRecepcionistas?action=nuevo" class="btn btn-gold">
                        <i class="bi bi-plus-lg me-1"></i>Nuevo Recepcionista
                    </a>
                </div>
                <div class="card p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="logo-name mb-0">Listado de Recepcionistas</h5>
                        <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;"><%= lista != null ? lista.size() : 0 %> resultados</span>
                    </div>
                    <div class="table-responsive">
                        <table id="tablaUsuarios" class="table table-hover align-middle">
                            <thead>
                                <tr><th>Nombre</th><th>Login</th><th>Email</th><th>DNI</th><th>Estado</th><th class="text-end">Acciones</th></tr>
                            </thead>
                            <tbody>
                                <% if (lista != null && !lista.isEmpty()) {
                                    for (Recepcionista r : lista) {
                                %>
                                <tr class="<%= !r.isActivo() ? "text-muted" : "" %>">
                                    <td><div class="fw-semibold"><%= r.getNombre() != null ? Html.escape(r.getNombre()) : "-"%></div></td>
                                    <td><span class="badge rounded-pill px-3 py-2" style="background:rgba(13,31,60,.08); color:#0d1f3c;"><%= r.getLogin() != null ? Html.escape(r.getLogin()) : "-"%></span></td>
                                    <td><%= r.getEmail() != null ? Html.escape(r.getEmail()) : "-"%></td>
                                    <td><%= r.getDni() != null ? Html.escape(r.getDni()) : "-"%></td>
                                    <td>
                                        <% if (r.isActivo()) { %>
                                        <span class="badge rounded-pill px-3 py-2 bg-success">Activo</span>
                                        <% } else { %>
                                        <span class="badge rounded-pill px-3 py-2 bg-secondary">Inactivo</span>
                                        <% } %>
                                    </td>
                                    <td class="text-end">
                                        <% if (!r.isActivo()) { %>
                                        <form action="<%=ctxU%>/admin/gestionRecepcionistas" method="post" class="d-inline" onsubmit="return confirmarAccion(this, '¿Reactivar a este recepcionista?');">
                                            <input type="hidden" name="action" value="reactivar">
                                            <input type="hidden" name="id" value="<%= r.getIdUsuario()%>">
                                            <button type="submit" class="btn btn-sm btn-outline-success rounded-pill px-2" title="Reactivar"><i class="bi bi-arrow-counterclockwise"></i> Reactivar</button>
                                        </form>
                                        <% } else { %>
                                        <button type="button" class="btn btn-sm btn-outline-warning rounded-pill px-2" title="Desactivar"
                                                data-desactivar-url="<%=ctxU%>/admin/gestionRecepcionistas" data-id="<%=r.getIdUsuario()%>" data-nombre="<%=Html.escape(r.getNombre())%>" data-rol="recepcionista">
                                            <i class="bi bi-slash-circle"></i> Desactivar</button>
                                        <% } %>
                                    </td>
                                </tr>
                                <% } } else { %>
                                <tr><td colspan="6" class="text-center py-5 text-muted"><i class="bi bi-person-badge fs-2 d-block mb-2"></i>No hay recepcionistas registrados.</td></tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
                <% } %>

                <%-- ===================== ENFERMEROS ===================== --%>
                <% if ("enfermero".equals(tipoActivo)) {
                    List<Enfermero> lista = (List<Enfermero>) request.getAttribute("listaEnfermeros");
                %>
                <div class="d-flex justify-content-end mb-3">
                    <a href="<%=ctxU%>/admin/gestionEnfermeros?action=nuevo" class="btn btn-gold">
                        <i class="bi bi-plus-lg me-1"></i>Nuevo Enfermero
                    </a>
                </div>
                <div class="card p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="logo-name mb-0">Listado de Enfermeros</h5>
                        <span class="badge rounded-pill px-3" style="background:rgba(13,31,60,.08); color:#0d1f3c;"><%= lista != null ? lista.size() : 0 %> resultados</span>
                    </div>
                    <div class="table-responsive">
                        <table id="tablaUsuarios" class="table table-hover align-middle">
                            <thead>
                                <tr><th>Nombre</th><th>Login</th><th>Email</th><th>DNI</th><th>Estado</th><th class="text-end">Acciones</th></tr>
                            </thead>
                            <tbody>
                                <% if (lista != null && !lista.isEmpty()) {
                                    for (Enfermero en : lista) {
                                %>
                                <tr class="<%= !en.isActivo() ? "text-muted" : "" %>">
                                    <td><div class="fw-semibold"><%= en.getNombre() != null ? Html.escape(en.getNombre()) : "-"%></div></td>
                                    <td><span class="badge rounded-pill px-3 py-2" style="background:rgba(13,31,60,.08); color:#0d1f3c;"><%= en.getLogin() != null ? Html.escape(en.getLogin()) : "-"%></span></td>
                                    <td><%= en.getEmail() != null ? Html.escape(en.getEmail()) : "-"%></td>
                                    <td><%= en.getDni() != null ? Html.escape(en.getDni()) : "-"%></td>
                                    <td>
                                        <% if (en.isActivo()) { %>
                                        <span class="badge rounded-pill px-3 py-2 bg-success">Activo</span>
                                        <% } else { %>
                                        <span class="badge rounded-pill px-3 py-2 bg-secondary">Inactivo</span>
                                        <% } %>
                                    </td>
                                    <td class="text-end">
                                        <% if (!en.isActivo()) { %>
                                        <form action="<%=ctxU%>/admin/gestionEnfermeros" method="post" class="d-inline" onsubmit="return confirmarAccion(this, '¿Reactivar a este enfermero?');">
                                            <input type="hidden" name="action" value="reactivar">
                                            <input type="hidden" name="id" value="<%= en.getIdUsuario()%>">
                                            <button type="submit" class="btn btn-sm btn-outline-success rounded-pill px-2" title="Reactivar"><i class="bi bi-arrow-counterclockwise"></i> Reactivar</button>
                                        </form>
                                        <% } else if (en.isTieneHistorial()) { %>
                                        <button type="button" class="btn btn-sm btn-outline-warning rounded-pill px-2" title="Desactivar"
                                                data-desactivar-url="<%=ctxU%>/admin/gestionEnfermeros" data-id="<%=en.getIdUsuario()%>" data-nombre="<%=Html.escape(en.getNombre())%>" data-rol="enfermero">
                                            <i class="bi bi-slash-circle"></i> Desactivar</button>
                                        <% } else { %>
                                        <form action="<%=ctxU%>/admin/gestionEnfermeros" method="post" class="d-inline" onsubmit="return confirmarAccion(this, '¿Eliminar este enfermero del sistema? No tiene historial clínico, se borrará por completo.');">
                                            <input type="hidden" name="action" value="eliminar">
                                            <input type="hidden" name="id" value="<%= en.getIdUsuario()%>">
                                            <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-2" title="Eliminar"><i class="bi bi-trash"></i></button>
                                        </form>
                                        <% } %>
                                    </td>
                                </tr>
                                <% } } else { %>
                                <tr><td colspan="6" class="text-center py-5 text-muted"><i class="bi bi-heart-pulse fs-2 d-block mb-2"></i>No hay enfermeros registrados.</td></tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
                <% } %>

            </div>

            <footer class="py-4 text-center border-top mt-3">
                <small class="text-muted">© 2026 Clínica UPN — Panel Administrativo</small>
            </footer>
        </div>

        <%-- MODAL "Desactivar" — reemplaza el confirm() nativo del navegador
             para medicos/practicantes con historial clinico (no se pueden
             borrar de verdad, solo desactivar). Un solo modal compartido,
             la fila hace onclick="abrirDesactivar(...)" para llenarlo. --%>
        <div class="modal fade" id="modalDesactivar" tabindex="-1" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content rounded-4">
                    <form id="formDesactivar" method="post">
                        <input type="hidden" name="action" value="eliminar">
                        <input type="hidden" name="id" id="desactivarId">
                        <div class="modal-header border-0">
                            <h5 class="modal-title logo-name"><i class="bi bi-slash-circle me-2" style="color:#c4880a;"></i>Desactivar cuenta</h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                        </div>
                        <div class="modal-body">
                            <p class="mb-3">Estás por desactivar a <strong id="desactivarNombre"></strong>.</p>
                            <div class="p-3 rounded-3" style="background:rgba(196,136,10,.08); border:1px solid rgba(196,136,10,.2);">
                                <ul class="mb-0 small ps-3">
                                    <li>No podrá volver a iniciar sesión.</li>
                                    <li>Ya no aparecerá para agendar nuevas citas.</li>
                                    <li><strong>Su historial clínico (atenciones, recetas) se conserva intacto.</strong></li>
                                    <li>Se puede reactivar en cualquier momento desde este mismo listado.</li>
                                </ul>
                            </div>
                        </div>
                        <div class="modal-footer border-0">
                            <button type="button" class="btn btn-outline-secondary rounded-pill" data-bs-dismiss="modal">Cancelar</button>
                            <button type="submit" class="btn btn-gold rounded-pill px-4">
                                <i class="bi bi-slash-circle me-1"></i>Sí, desactivar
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
                if (document.getElementById('tablaUsuarios')) {
                    new DataTable('#tablaUsuarios', {
                        language: window.CLINICA_DT_ES,
                        // Sin esto, DataTables ordena por "Nombre" (1ra columna) y
                        // pisa el orden por id DESC que ya trae el SP (mas reciente arriba).
                        order: []
                    });
                }
            });

            document.querySelectorAll('[data-desactivar-url]').forEach(function (boton) {
                boton.addEventListener('click', function () {
                    abrirDesactivar(this.dataset.desactivarUrl, this.dataset.id,
                            this.dataset.nombre, this.dataset.rol);
                });
            });

            function abrirDesactivar(actionUrl, id, nombre, rolTexto) {
                document.getElementById('formDesactivar').action = actionUrl;
                document.getElementById('desactivarId').value = id;
                document.getElementById('desactivarNombre').textContent = nombre + ' (' + rolTexto + ')';
                new bootstrap.Modal(document.getElementById('modalDesactivar')).show();
            }
        </script>
    </body>
</html>
