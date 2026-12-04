package pe.edu.servlet.Enfermero;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.AplicacionEnfermeria;
import pe.edu.clases.Paciente;
import pe.edu.clases.Triaje;
import pe.edu.conexion.Conexion;
import pe.edu.dao.AplicacionEnfermeriaDAO;
import pe.edu.dao.TriajeDAO;

/** Busqueda de un paciente (por DNI o nombre) y su historial completo de
 *  triajes/aplicaciones — permite ver tendencia de signos vitales. */
@WebServlet(name = "HistorialEnfermeriaServlet", urlPatterns = {"/enfermero/historial"})
public class HistorialEnfermeriaServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String rol = session != null ? (String) session.getAttribute("rol") : null;
        if (session == null || !("ENFERMERO".equals(rol) || "ADMIN".equals(rol))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        String busqueda = request.getParameter("busqueda");
        request.setAttribute("busqueda", busqueda);

        try (Connection con = new Conexion().conecta()) {

            if (busqueda != null && !busqueda.isBlank()) {
                List<Paciente> resultados = buscarPacientes(con, busqueda.trim());
                request.setAttribute("resultados", resultados);
            }

            String idPacienteParam = request.getParameter("idPaciente");
            if (idPacienteParam != null) {
                int idPaciente = Integer.parseInt(idPacienteParam);

                Paciente p = buscarPacientePorId(con, idPaciente);
                request.setAttribute("pacienteSeleccionado", p);

                List<Triaje> triajes = new TriajeDAO(con).historialPorPaciente(idPaciente);
                request.setAttribute("triajes", triajes);

                List<AplicacionEnfermeria> aplicaciones = new AplicacionEnfermeriaDAO(con).historialPorPaciente(idPaciente);
                request.setAttribute("aplicaciones", aplicaciones);
            }

            request.getRequestDispatcher("/enfermero/historialEnfermeria.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/error.jsp");
        }
    }

    private List<Paciente> buscarPacientes(Connection con, String texto) throws Exception {
        List<Paciente> lista = new ArrayList<>();
        String sql = "SELECT p.idPaciente, u.nombre, u.dni FROM paciente p "
                   + "JOIN usuario u ON p.idUsuario = u.idUsuario "
                   + "WHERE u.dni LIKE ? OR u.nombre LIKE ? ORDER BY u.nombre LIMIT 20";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            String like = "%" + texto + "%";
            ps.setString(1, like);
            ps.setString(2, like);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Paciente p = new Paciente();
                    p.setIdPaciente(rs.getInt("idPaciente"));
                    p.setNombre(rs.getString("nombre"));
                    p.setDni(rs.getString("dni"));
                    lista.add(p);
                }
            }
        }
        return lista;
    }

    private Paciente buscarPacientePorId(Connection con, int idPaciente) throws Exception {
        String sql = "SELECT p.idPaciente, u.nombre, u.dni FROM paciente p "
                   + "JOIN usuario u ON p.idUsuario = u.idUsuario WHERE p.idPaciente = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPaciente);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Paciente p = new Paciente();
                    p.setIdPaciente(rs.getInt("idPaciente"));
                    p.setNombre(rs.getString("nombre"));
                    p.setDni(rs.getString("dni"));
                    return p;
                }
            }
        }
        return null;
    }
}
