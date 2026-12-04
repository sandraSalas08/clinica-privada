<%@page pageEncoding="UTF-8"%>
<%-- /medico/security.jsp — Segunda capa de seguridad a nivel JSP --%>
<%-- Se incluye en TODOS los JSPs del portal médico --%>
<%@page import="pe.edu.clases.Cita"%>
<%@page import="java.util.List"%>
<%
    // ── Verificar sesión y rol ──────────────────────────────────────────
    String rolCheck = (String) session.getAttribute("rol");
    if (rolCheck == null || !("MEDICO".equals(rolCheck) || "PRACTICANTE".equals(rolCheck))) {
        response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
        return;
    }

    String paginaActual = request.getServletPath();
    if (paginaActual != null && (paginaActual.contains("supervisarPracticante")
            || paginaActual.contains("registroHoras")
            || paginaActual.contains("/horarios"))) {
        String tipoCheck = (String) session.getAttribute("tipoMedico");
        if (!"DOCTOR".equalsIgnoreCase(tipoCheck)) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return;
        }
    }
    // "Mis Notas" es al reves: solo el practicante tiene evaluaciones que ver.
    if (paginaActual != null && paginaActual.contains("misNotas")) {
        String tipoCheck = (String) session.getAttribute("tipoMedico");
        if (!"PRACTICANTE".equalsIgnoreCase(tipoCheck)) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return;
        }
    }

    // ── Recuperar datos de sesión para los JSPs ─────────────────────────
    List<Cita> listaCitas = (List<Cita>) request.getAttribute("listaCitas");
    String nombreDoc = (String) request.getAttribute("nombreAdmin");
    if (nombreDoc == null)
        nombreDoc = (String) session.getAttribute("nombreUsuario");
%>