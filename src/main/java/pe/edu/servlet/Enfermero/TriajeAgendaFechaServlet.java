package pe.edu.servlet.Enfermero;

import java.io.IOException;
import java.sql.Connection;
import java.time.LocalDate;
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

/** Igual que TriajeAgendaServlet (agenda del dia), pero permitiendo elegir
 *  cualquier fecha — antes la enfermera solo podia ver la agenda de hoy,
 *  sin forma de revisar un dia pasado o futuro. */
@WebServlet(name = "TriajeAgendaFechaServlet", urlPatterns = {"/enfermero/agendaFecha"})
public class TriajeAgendaFechaServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String rol = session != null ? (String) session.getAttribute("rol") : null;
        if (session == null || !("ENFERMERO".equals(rol) || "ADMIN".equals(rol))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        String fecha = request.getParameter("fecha");
        if (fecha == null || fecha.isBlank()) {
            fecha = LocalDate.now().toString();
        }

        try (Connection con = new Conexion().conecta()) {
            TriajeDAO dao = new TriajeDAO(con);
            List<Cita> agenda = dao.listarAgendaPorFecha(fecha);
            request.setAttribute("agenda", agenda);
            request.setAttribute("fechaSeleccionada", fecha);

            request.getRequestDispatcher("/enfermero/triajePorFechaEnfermero.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/error.jsp");
        }
    }
}
