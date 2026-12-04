package pe.edu.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import pe.edu.clases.Cita;
import pe.edu.conexion.Conexion;
import pe.edu.dao.CitaDAO;
import pe.edu.dao.EstadisticasDAO;
import pe.edu.util.Html;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.time.LocalDate;
import java.util.List;

@WebServlet(name = "DashboardDatosServlet", urlPatterns = {"/admin/dashboardDatos"})
public class DashboardDatosServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("rol"))) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        try (Connection con = new Conexion().conecta()) {
            EstadisticasDAO statsDAO = new EstadisticasDAO(con);

            int totalPacientes  = statsDAO.contarPacientes();
            int totalMedicos    = statsDAO.contarMedicos();
            int citasHoy        = statsDAO.contarCitasHoy();
            int citasAtendidas  = statsDAO.contarCitas("Atendida") + statsDAO.contarCitas("Finalizada");
            double tasaCancelacion = statsDAO.tasaCancelacion();

            String hoy = LocalDate.now().toString();
            List<Cita> citasDeHoy = new CitaDAO(con).listarTodas(null, hoy, hoy);

            StringBuilder json = new StringBuilder();
            json.append("{");
            json.append("\"totalPacientes\":").append(totalPacientes).append(",");
            json.append("\"totalMedicos\":").append(totalMedicos).append(",");
            json.append("\"citasHoy\":").append(citasHoy).append(",");
            json.append("\"citasAtendidas\":").append(citasAtendidas).append(",");
            json.append("\"tasaCancelacionPct\":").append(tasaCancelacion).append(",");
            json.append("\"agendaHoy\":[");
            for (int i = 0; i < citasDeHoy.size(); i++) {
                Cita c = citasDeHoy.get(i);
                if (i > 0) json.append(",");
                json.append("{");
                json.append("\"hora\":\"").append(esc(c.getHora())).append("\",");
                json.append("\"paciente\":\"").append(esc(Html.escape(c.getNombrePaciente()))).append("\",");
                json.append("\"medico\":\"").append(esc(Html.escape(c.getNombreMedico()))).append("\",");
                json.append("\"estado\":\"").append(esc(c.getEstado())).append("\"");
                json.append("}");
            }
            json.append("]}");

            response.setContentType("application/json;charset=UTF-8");
            try (PrintWriter out = response.getWriter()) {
                out.print(json);
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private String esc(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}