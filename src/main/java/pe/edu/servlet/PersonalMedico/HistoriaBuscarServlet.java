package pe.edu.servlet.PersonalMedico;

import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import pe.edu.clases.Cita;
import pe.edu.conexion.Conexion;
import java.sql.Connection;
import jakarta.servlet.http.HttpSession;
import pe.edu.dao.HistoriaDAO;

/**
 * Historial clinico visto por el medico — restringido a SUS propios
 * pacientes (antes mostraba el historial de toda la clinica, un problema
 * de confidencialidad medica). Usa listaHistorias.jsp (con buscador); la
 * antigua detalleHistoria.jsp quedo deshabilitada por duplicada.
 */
@WebServlet(name = "HistoriaBuscarServlet", urlPatterns = {"/personalMedico/detalleHistoria"})
public class HistoriaBuscarServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession ss = request.getSession(false);

        String rolSesion = ss != null ? (String) ss.getAttribute("rol") : null;
        if (ss == null || !("MEDICO".equals(rolSesion) || "PRACTICANTE".equals(rolSesion))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        int idPersonalMedico = (int) ss.getAttribute("idPersonalMedico");

        try (Connection conn = new Conexion().conecta()) {
            HistoriaDAO dao = new HistoriaDAO(conn);
            List<Cita> lista = dao.buscarHistoriaCompletaPorMedico(null, null, idPersonalMedico);
            request.setAttribute("historia", lista);
        } catch (Exception e) {
            e.printStackTrace();
        }

        request.getRequestDispatcher("/personalMedico/listaHistorias.jsp")
               .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession ss = request.getSession(false);

        String rolSesion = ss != null ? (String) ss.getAttribute("rol") : null;
        if (ss == null || !("MEDICO".equals(rolSesion) || "PRACTICANTE".equals(rolSesion))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        int idPersonalMedico = (int) ss.getAttribute("idPersonalMedico");
        String nombre = request.getParameter("nombre");
        String dni = request.getParameter("dni");

        try (Connection conn = new Conexion().conecta()) {
            HistoriaDAO dao = new HistoriaDAO(conn);
            List<Cita> lista = dao.buscarHistoriaCompletaPorMedico(nombre, dni, idPersonalMedico);

            if (lista.isEmpty()) {
                request.setAttribute("mensaje", "No se encontró historial con esos datos entre tus pacientes.");
            }
            request.setAttribute("historia", lista);
            request.getRequestDispatcher("/personalMedico/listaHistorias.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/error.jsp");
        }
    }
}
