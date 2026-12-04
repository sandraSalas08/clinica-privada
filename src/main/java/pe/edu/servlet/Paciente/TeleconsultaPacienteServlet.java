package pe.edu.servlet.Paciente;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import pe.edu.conexion.Conexion;

import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@WebServlet(name = "TeleconsultaPacienteServlet", urlPatterns = {"/paciente/teleconsulta"})
public class TeleconsultaPacienteServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("idPaciente") == null) {
            resp.sendRedirect(req.getContextPath() + "/loginServlet");
            return;
        }

        int idPaciente = (int) session.getAttribute("idPaciente");

        String sql = """
            SELECT t.idConsulta,
                   t.idCita,
                   t.plataforma,
                   t.estado,
                   c.fecha,
                   c.hora,
                   u.nombre AS nombreMedico
            FROM   teleconsulta t
            JOIN   cita           c  ON t.idCita          = c.idCita
            JOIN   personalmedico pm ON c.idPersonalMedico = pm.idPersonalMedico
            JOIN   usuario        u  ON pm.idUsuario       = u.idUsuario
            WHERE  c.idPaciente = ?
            ORDER  BY c.fecha DESC, c.hora DESC
            """;

        List<Map<String, Object>> lista = new ArrayList<>();

        try (Connection con = new Conexion().conecta();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, idPaciente);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("idConsulta",   rs.getInt   ("idConsulta"));
                    row.put("idCita",       rs.getInt   ("idCita"));
                    row.put("plataforma",   rs.getString("plataforma"));
                    row.put("estado",       rs.getString("estado"));
                    row.put("fecha",        rs.getString("fecha"));
                    row.put("hora",         rs.getString("hora"));
                    row.put("nombreMedico", rs.getString("nombreMedico"));
                    lista.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        req.setAttribute("teleconsultas", lista);
        req.getRequestDispatcher("/paciente/teleconsultaPaciente.jsp").forward(req, resp);
    }
}
