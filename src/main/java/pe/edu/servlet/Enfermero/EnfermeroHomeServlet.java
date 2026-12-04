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

@WebServlet(name = "EnfermeroHomeServlet", urlPatterns = {"/enfermero/home"})
public class EnfermeroHomeServlet extends HttpServlet {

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
            List<Cita> agenda = new TriajeDAO(con).listarAgendaDelDia();
            request.setAttribute("agenda", agenda);

            int total = agenda.size();
            long yaTriajeadas = agenda.stream().filter(Cita::isTieneTriaje).count();

            request.setAttribute("totalHoy", total);
            request.setAttribute("yaTriajeadas", yaTriajeadas);
            request.setAttribute("pendientesTriaje", total - yaTriajeadas);

            request.getRequestDispatcher("/enfermero/homeEnfermero.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/error.jsp");
        }
    }

    private long contarConTriaje(Connection con) throws Exception {
        String sql = "SELECT COUNT(*) FROM cita c JOIN triaje t ON t.idCita = c.idCita "
                   + "WHERE c.fecha = CURDATE() AND c.tipoCita IN ('Presencial','Domicilio')";
        try (var ps = con.prepareStatement(sql); var rs = ps.executeQuery()) {
            return rs.next() ? rs.getLong(1) : 0;
        }
    }
}
