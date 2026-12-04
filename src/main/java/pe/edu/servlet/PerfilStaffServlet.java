package pe.edu.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.conexion.Conexion;

/**
 * Perfil de "personal" (Admin, Doctor/Practicante, Farmacéutico, Recepcionista).
 * Un solo servlet/JSP compartido, adaptado según el rol de sesión —
 * evita duplicar la misma pantalla 4 veces para cuentas que solo difieren
 * en unos pocos datos extra (especialidad/tipo para el personal médico).
 */
@WebServlet(name = "PerfilStaffServlet", urlPatterns = {
    "/admin/perfil", "/personalMedico/perfil", "/farmaceutico/perfil", "/recepcionista/perfil", "/enfermero/perfil"
})
public class PerfilStaffServlet extends HttpServlet {

    private static final java.util.Set<String> ROLES_STAFF = java.util.Set.of(
            "ADMIN", "MEDICO", "PRACTICANTE", "FARMACEUTICO", "RECEPCIONISTA", "ENFERMERO");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String rol = session != null ? (String) session.getAttribute("rol") : null;
        if (session == null || !ROLES_STAFF.contains(rol)) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        int idUsuario = (int) session.getAttribute("idUsuario");

        try (Connection con = new Conexion().conecta()) {

            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT nombre, email, login, dni FROM usuario WHERE idUsuario = ?")) {
                ps.setInt(1, idUsuario);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        String nombre = rs.getString("nombre");
                        request.setAttribute("nombre", nombre);
                        request.setAttribute("inicial", nombre != null && !nombre.isEmpty()
                                ? String.valueOf(nombre.charAt(0)).toUpperCase() : "?");
                        request.setAttribute("email", rs.getString("email"));
                        request.setAttribute("login", rs.getString("login"));
                        request.setAttribute("dni", rs.getString("dni"));
                    }
                }
            }

            if ("MEDICO".equals(rol) || "PRACTICANTE".equals(rol)) {
                int idPersonalMedico = (int) session.getAttribute("idPersonalMedico");
                String sql = "SELECT e.especialidad, "
                        + "CASE WHEN d.idPersonalMedico IS NOT NULL THEN 'DOCTOR' ELSE 'PRACTICANTE' END AS tipo, "
                        + "COALESCE(d.numeroColegiatura, p.codigoUniversitario) AS codigo "
                        + "FROM personalmedico m "
                        + "LEFT JOIN especialidad e ON m.idEspecialidad = e.idEspecialidad "
                        + "LEFT JOIN doctor d ON d.idPersonalMedico = m.idPersonalMedico "
                        + "LEFT JOIN practicante p ON p.idPersonalMedico = m.idPersonalMedico "
                        + "WHERE m.idPersonalMedico = ?";
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, idPersonalMedico);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            request.setAttribute("especialidad", rs.getString("especialidad"));
                            request.setAttribute("tipoPersonal", rs.getString("tipo"));
                            request.setAttribute("codigoPersonal", rs.getString("codigo"));
                        }
                    }
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        request.setAttribute("rolStaff", rol);
        String vista = switch (rol) {
            case "ADMIN" -> "/admin/perfilAdmin.jsp";
            case "MEDICO", "PRACTICANTE" -> "/personalMedico/perfilMedico.jsp";
            case "FARMACEUTICO" -> "/farmaceutico/perfilFarmaceutico.jsp";
            case "RECEPCIONISTA" -> "/recepcionista/perfilRecepcionista.jsp";
            case "ENFERMERO" -> "/enfermero/perfilEnfermero.jsp";
            default -> "/index.jsp";
        };
        request.getRequestDispatcher(vista).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String rol = session != null ? (String) session.getAttribute("rol") : null;
        if (session == null || !ROLES_STAFF.contains(rol)) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        if ("eliminarCuenta".equals(request.getParameter("action"))) {
            int idUsuario = (int) session.getAttribute("idUsuario");
            try (Connection con = new Conexion().conecta();
                 PreparedStatement ps = con.prepareStatement("UPDATE usuario SET activo = 0 WHERE idUsuario = ?")) {
                ps.setInt(1, idUsuario);
                ps.executeUpdate();
            } catch (Exception e) {
                e.printStackTrace();
            }
            session.invalidate();
            response.sendRedirect(request.getContextPath() + "/index.jsp?cuentaEliminada=1");
        }
    }
}
