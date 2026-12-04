package pe.edu.servlet;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.dao.SoporteDAO;

@WebServlet(name = "LogoutServlet", urlPatterns = {"/LogoutServlet"})
public class LogoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma",        "no-cache");
        response.setDateHeader("Expires",   0);

        HttpSession session = request.getSession(false);
        if (session != null) {
            if ("PACIENTE".equals(session.getAttribute("rol"))
                    && session.getAttribute("idPaciente") instanceof Number pacienteId) {
                try {
                    new SoporteDAO().finalizarPaciente(pacienteId.longValue());
                } catch (java.sql.SQLException e) {
                    getServletContext().log("No se pudo finalizar la atención de soporte al cerrar sesión.", e);
                }
            }
            session.invalidate();
        }

        response.sendRedirect(request.getContextPath() + "/loginServlet");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
