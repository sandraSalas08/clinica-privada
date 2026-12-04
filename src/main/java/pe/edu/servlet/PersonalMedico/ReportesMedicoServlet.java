package pe.edu.servlet.PersonalMedico;

import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.Cita;
import pe.edu.conexion.Conexion;
import pe.edu.dao.HistoriaDAO;
import java.sql.Connection;

/**
 * Muestra la página de reportes del médico con vista previa de la historia clínica.
 * El botón "Descargar PDF" llama a ReporteHistoriaServlet (que ya genera el PDF).
 */
@WebServlet(name = "ReportesMedicoServlet", urlPatterns = {"/personalMedico/reportes"})
public class ReportesMedicoServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String rolSesion = session != null ? (String) session.getAttribute("rol") : null;
        if (session == null || !("MEDICO".equals(rolSesion) || "PRACTICANTE".equals(rolSesion))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        int idPersonalMedico = (Integer) session.getAttribute("idPersonalMedico");

        try (Connection con = new Conexion().conecta()) {

            HistoriaDAO dao = new HistoriaDAO(con);
            List<Cita> lista = dao.reporteHistoriaCompleta(idPersonalMedico);
            request.setAttribute("listaReporte", lista);
            request.getRequestDispatcher("/personalMedico/reportesMedico.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/personalMedico/agenda");
        }
    }
}
