package pe.edu.servlet.Paciente;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.conexion.Conexion;
import pe.edu.dao.CitaDAO;

/**
 * Cancela una cita (cambia estado a CANCELADA via sp_CancelarCita).
 * Separado de EliminarCitaServlet que borra el registro físicamente.
 */
@WebServlet(name = "CancelarCitaServlet", urlPatterns = {"/CancelarCitaServlet"})
public class CancelarCitaServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("idPaciente") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        int idPaciente = (Integer) session.getAttribute("idPaciente");

        String idCitaParam = request.getParameter("idCita");
        if (idCitaParam == null || idCitaParam.isBlank()) {
            response.sendRedirect(request.getContextPath() + "/paciente/misCitas?msg=error");
            return;
        }

        int idCita = Integer.parseInt(idCitaParam);

        try (java.sql.Connection con = new Conexion().conecta()) {

            CitaDAO dao = new CitaDAO(con);

            // Usa sp_CancelarCita (OUT param p_resultado)
            boolean cancelado = dao.cancelarCita(idCita, idPaciente);

            if (cancelado) {
                response.sendRedirect(request.getContextPath() + "/paciente/misCitas?msg=cancelado");
            } else {
                response.sendRedirect(request.getContextPath() + "/paciente/misCitas?msg=error");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/paciente/misCitas?msg=error");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/paciente/misCitas");
    }
}
