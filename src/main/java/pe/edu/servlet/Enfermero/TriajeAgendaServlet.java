package pe.edu.servlet.Enfermero;

import java.io.IOException;
import java.sql.Connection;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.Cita;
import pe.edu.conexion.Conexion;
import pe.edu.dao.TriajeDAO;

/** Listado completo de la agenda del dia (presencial/domicilio) con estado
 *  de triaje, para que la enfermera elija a quien atender. */
@WebServlet(name = "TriajeAgendaServlet", urlPatterns = {"/enfermero/triaje"})
public class TriajeAgendaServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String rol = session != null ? (String) session.getAttribute("rol") : null;
        if (session == null || !("ENFERMERO".equals(rol) || "ADMIN".equals(rol))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        try (Connection con = new Conexion().conecta()) {
            TriajeDAO dao = new TriajeDAO(con);
            List<Cita> agenda = dao.listarAgendaDelDia();
            request.setAttribute("agenda", agenda);

            request.getRequestDispatcher("/enfermero/triajeEnfermero.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/error.jsp");
        }
    }
}
