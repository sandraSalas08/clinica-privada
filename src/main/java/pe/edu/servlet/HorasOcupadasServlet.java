package pe.edu.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import pe.edu.conexion.Conexion;
import pe.edu.dao.CitaDAO;

/**
 * Devuelve en JSON las horas ya ocupadas de un medico en una fecha, para
 * marcarlas en rojo en el selector de hora al agendar (paciente e invitado)
 * en vez de que el paciente recien se entere despues de intentar agendar.
 * Es de solo lectura (disponibilidad, nada sensible) asi que no exige login
 * — tambien lo usa el formulario publico de agendar como invitado.
 */
@WebServlet(name = "HorasOcupadasServlet", urlPatterns = {"/horasOcupadas"})
public class HorasOcupadasServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");

        int idPersonalMedico;
        String fecha = request.getParameter("fecha");
        try {
            idPersonalMedico = Integer.parseInt(request.getParameter("idPersonalMedico"));
        } catch (Exception e) {
            response.getWriter().write("[]");
            return;
        }

        try (Connection con = new Conexion().conecta()) {
            CitaDAO dao = new CitaDAO(con);
            List<String> horas = dao.listarHorasOcupadas(idPersonalMedico, fecha);
            List<String> bloqueos = dao.listarBloqueosDelDia(idPersonalMedico, fecha);

            StringBuilder json = new StringBuilder("{\"ocupadas\":[");
            for (int i = 0; i < horas.size(); i++) {
                if (i > 0) json.append(",");
                json.append("\"").append(horas.get(i)).append("\"");
            }
            json.append("],\"bloqueadas\":[");
            for (int i = 0; i < bloqueos.size(); i++) {
                if (i > 0) json.append(",");
                String[] partes = bloqueos.get(i).split("-");
                json.append("{\"hi\":\"").append(partes[0]).append("\",\"hf\":\"").append(partes[1]).append("\"}");
            }
            json.append("]}");
            response.getWriter().write(json.toString());
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("{\"ocupadas\":[],\"bloqueadas\":[]}");
        }
    }
}
