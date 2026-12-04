package pe.edu.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import pe.edu.conexion.Conexion;
import pe.edu.dao.CitaDAO;

@WebServlet(name = "EstadoCitaServlet", urlPatterns = {"/EstadoCitaServlet"})
public final class EstadoCitaServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        String rol = session == null ? null : (String) session.getAttribute("rol");
        if (!"ADMIN".equals(rol) && !"MEDICO".equals(rol) && !"PRACTICANTE".equals(rol)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        if (!"cambiarEstado".equals(request.getParameter("accion"))) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        final int idCita;
        try {
            idCita = Integer.parseInt(request.getParameter("idCita"));
        } catch (RuntimeException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        String nuevoEstado = request.getParameter("nuevoEstado");
        String destino = "ADMIN".equals(rol)
                ? request.getContextPath() + "/admin/citas"
                : request.getContextPath() + "/personalMedico/agenda";

        try (Connection con = new Conexion().conecta()) {
            if (con == null) {
                response.sendRedirect(request.getContextPath() + "/error.jsp");
                return;
            }
            CitaDAO citaDAO = new CitaDAO(con);
            boolean actualizado;
            if ("ADMIN".equals(rol)) {
                actualizado = citaDAO.actualizarEstadoCita(idCita, nuevoEstado);
            } else {
                Object idSesion = session.getAttribute("idPersonalMedico");
                int idMedico = idSesion instanceof Integer id ? id : 0;
                actualizado = citaDAO.actualizarEstadoCitaDeMedico(idCita, idMedico, nuevoEstado);
            }
            response.sendRedirect(destino + (actualizado ? "?msg=actualizada" : "?msg=error"));
        } catch (Exception e) {
            getServletContext().log("No se pudo actualizar el estado de la cita.", e);
            response.sendRedirect(request.getContextPath() + "/error.jsp");
        }
    }
}
