package pe.edu.servlet.PersonalMedico;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import pe.edu.clases.PersonalMedico;
import pe.edu.conexion.Conexion;
import pe.edu.dao.AsignacionDAO;
import pe.edu.dao.SeguimientoDAO;

import java.io.IOException;
import java.sql.Connection;
import java.util.List;

@WebServlet(name = "SupervisarPracticanteServlet",
            urlPatterns = {"/personalMedico/supervisarPracticante"})
public class SupervisarPracticanteServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // ── Verificar sesión y rol base ───────────────────────────────────
        String rolSesion = session != null ? (String) session.getAttribute("rol") : null;
        if (session == null || !("MEDICO".equals(rolSesion) || "PRACTICANTE".equals(rolSesion))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        // Solo los DOCTORES pueden supervisar practicantes. tipoMedico se fija
        // una sola vez al iniciar sesion (LoginServlet), no hace falta cargarlo aqui.
        String tipoMedico = (String) session.getAttribute("tipoMedico");
        if (!"DOCTOR".equalsIgnoreCase(tipoMedico)) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return;
        }

        // ── Solo llega aquí si es DOCTOR ──────────────────────────────────
        cargarVista(request, response, session);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        String rolSesion = session != null ? (String) session.getAttribute("rol") : null;
        if (session == null || !("MEDICO".equals(rolSesion) || "PRACTICANTE".equals(rolSesion))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        // Bloquear POST también
        String tipoMedico = (String) session.getAttribute("tipoMedico");
        if (!"DOCTOR".equalsIgnoreCase(tipoMedico)) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return;
        }

        int    idSupervisor  = (int) session.getAttribute("idPersonalMedico");
        String redirect      = request.getContextPath() + "/personalMedico/supervisarPracticante";

        try {
            int    idPracticante = Integer.parseInt(request.getParameter("idPracticante"));
            int    calificacion  = Integer.parseInt(request.getParameter("calificacion"));
            String observaciones = request.getParameter("observaciones");

            if (calificacion < 1 || calificacion > 20) {
                request.setAttribute("formError", "La calificación debe estar entre 1 y 20.");
                cargarVista(request, response, session);
                return;
            }

            if (observaciones == null || observaciones.isBlank()) {
                request.setAttribute("formError", "Escribe las observaciones de la evaluación.");
                cargarVista(request, response, session);
                return;
            }

            try (Connection con = new Conexion().conecta()) {
                // Verificacion en servidor: que el practicante realmente este
                // asignado a este doctor (no solo confiar en que el <select>
                // del formulario no lo mostraba — alguien podria enviar
                // cualquier idPracticante a mano).
                boolean asignado = new AsignacionDAO(con).listarPracticantesPorDoctor(idSupervisor).stream()
                        .anyMatch(p -> p.getIdPersonalMedico() == idPracticante);
                if (!asignado) {
                    request.setAttribute("formError", "El practicante seleccionado ya no está asignado a tu supervisión.");
                    cargarVista(request, response, session);
                    return;
                }

                boolean ok = new SeguimientoDAO(con)
                        .registrar(idPracticante, idSupervisor, observaciones, calificacion);
                response.sendRedirect(redirect + "?msg=" + (ok ? "ok" : "error"));
            }

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("formError", "No se pudo registrar la evaluación. Revisa los datos e inténtalo de nuevo.");
            cargarVista(request, response, session);
        }
    }

    // ── Helper ────────────────────────────────────────────────────────────
    private void cargarVista(HttpServletRequest request, HttpServletResponse response,
                              HttpSession session)
            throws ServletException, IOException {

        int idSupervisor = (int) session.getAttribute("idPersonalMedico");

        try (Connection con = new Conexion().conecta()) {
            // Antes traia TODOS los practicantes de la clinica (cualquier
            // doctor podia evaluar a un practicante que ni siquiera
            // supervisa). Ahora solo los que estan realmente asignados a
            // este doctor (ver AsignacionDAO, mismo criterio que Registro de Horas).
            List<PersonalMedico> practicantes = new AsignacionDAO(con).listarPracticantesPorDoctor(idSupervisor);

            request.setAttribute("practicantes",    practicantes);
            request.setAttribute("misSeguimientos",
                    new SeguimientoDAO(con).listarPorSupervisor(idSupervisor));

        } catch (Exception e) {
            e.printStackTrace();
        }

        request.getRequestDispatcher("/personalMedico/supervisarPracticante.jsp").forward(request, response);
    }
}
