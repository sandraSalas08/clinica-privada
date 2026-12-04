package pe.edu.servlet.PersonalMedico;

import java.io.IOException;
import java.sql.Connection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.conexion.Conexion;
import pe.edu.dao.SeguimientoDAO;

/**
 * Notas/evaluaciones que el practicante recibe de su medico supervisor.
 * Solo para practicantes: el doctor no tiene evaluaciones que ver aqui.
 */
@WebServlet(name = "MisNotasServlet", urlPatterns = {"/personalMedico/misNotas"})
public class MisNotasServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String rolSesion = session != null ? (String) session.getAttribute("rol") : null;
        if (session == null || !("MEDICO".equals(rolSesion) || "PRACTICANTE".equals(rolSesion))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }
        if (!"PRACTICANTE".equalsIgnoreCase((String) session.getAttribute("tipoMedico"))) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return;
        }

        int idPersonalMedico = (int) session.getAttribute("idPersonalMedico");

        try (Connection con = new Conexion().conecta()) {
            request.setAttribute("misNotas", new SeguimientoDAO(con).listarPorPracticante(idPersonalMedico));
        } catch (Exception e) {
            e.printStackTrace();
        }

        request.getRequestDispatcher("/personalMedico/misNotas.jsp").forward(request, response);
    }
}
