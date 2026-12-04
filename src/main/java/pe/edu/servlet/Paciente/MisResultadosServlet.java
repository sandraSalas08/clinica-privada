package pe.edu.servlet.Paciente;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.conexion.Conexion;

@WebServlet(name = "MisResultadosServlet", urlPatterns = {"/paciente/misResultados"})
public class MisResultadosServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("idPaciente") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        int idPaciente = (int) session.getAttribute("idPaciente");

        String sql = "SELECT rc.idReporte, rc.descripcion, rc.fecha, "
                   + "COALESCE(u.nombre, 'Médico') AS nombreMedico "
                   + "FROM reporteclinico rc "
                   + "LEFT JOIN atencionmedica am ON rc.idAtencion = am.idAtencion "
                   + "LEFT JOIN cita c ON am.idCita = c.idCita "
                   + "LEFT JOIN personalmedico pm ON c.idPersonalMedico = pm.idPersonalMedico "
                   + "LEFT JOIN usuario u ON pm.idUsuario = u.idUsuario "
                   + "WHERE rc.idPaciente = ? ORDER BY rc.fecha DESC";

        List<Map<String, Object>> lista = new ArrayList<>();
        try (Connection con = new Conexion().conecta();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPaciente);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("idReporte",    rs.getInt("idReporte"));
                    row.put("descripcion",  rs.getString("descripcion"));
                    row.put("fecha",        rs.getString("fecha"));
                    row.put("nombreMedico", rs.getString("nombreMedico"));
                    lista.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        request.setAttribute("listaResultados", lista);
        request.getRequestDispatcher("/paciente/misResultadosPaciente.jsp").forward(request, response);
    }
}
