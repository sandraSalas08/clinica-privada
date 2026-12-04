package pe.edu.servlet.PersonalMedico;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.Cita;
import pe.edu.conexion.Conexion;
import pe.edu.dao.CitaDAO;

@WebServlet(name = "MedicoServlet", urlPatterns = {"/personalMedico/home"})
public class MedicoServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String rolSesion = session != null ? (String) session.getAttribute("rol") : null;
        if (session == null || !("MEDICO".equals(rolSesion) || "PRACTICANTE".equals(rolSesion))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        int    idPersonalMedico = (int)    session.getAttribute("idPersonalMedico");
        String nombreDoc        = (String) session.getAttribute("nombreUsuario");

        try (Connection con = new Conexion().conecta()) {

            // tipoMedico (DOCTOR/PRACTICANTE) se fija una sola vez al iniciar
            // sesion (LoginServlet), asi que aqui ya esta disponible siempre.

            // ── Citas de HOY en estado Pendiente ──────────────────────
            CitaDAO dao = new CitaDAO(con);
            List<Cita> listaCitas = dao.listarHoyPorMedico(idPersonalMedico);

            request.setAttribute("listaCitas", listaCitas);
            request.setAttribute("nombreAdmin", nombreDoc); // el JSP lo lee como nombreAdmin

            // ── Para practicantes: obtener resumen de horas ──────────
            String tipoMed = (String) session.getAttribute("tipoMedico");
            if ("PRACTICANTE".equalsIgnoreCase(tipoMed)) {
                // Total de horas acumuladas
                String sqlHoras = "SELECT COALESCE(SUM(totalHoras), 0) AS totalHoras, "
                    + "COUNT(*) AS totalRegistros "
                    + "FROM registrohoras WHERE idPracticante = ?";
                try (PreparedStatement psH = con.prepareStatement(sqlHoras)) {
                    psH.setInt(1, idPersonalMedico);
                    try (ResultSet rsH = psH.executeQuery()) {
                        if (rsH.next()) {
                            request.setAttribute("totalHorasAcumuladas", rsH.getDouble("totalHoras"));
                            request.setAttribute("totalRegistros", rsH.getInt("totalRegistros"));
                        }
                    }
                }

                // Obtener nombre del doctor supervisor (via la asignacion activa)
                String sqlSupervisor = "SELECT u.nombre AS nombreDoctor "
                    + "FROM asignacionpracticante a "
                    + "JOIN personalmedico sup ON a.idDoctorSupervisor = sup.idPersonalMedico "
                    + "JOIN usuario u ON sup.idUsuario = u.idUsuario "
                    + "WHERE a.idPracticante = ? "
                    + "ORDER BY a.fechaInicio DESC LIMIT 1";
                try (PreparedStatement psSup = con.prepareStatement(sqlSupervisor)) {
                    psSup.setInt(1, idPersonalMedico);
                    try (ResultSet rsSup = psSup.executeQuery()) {
                        if (rsSup.next()) {
                            request.setAttribute("nombreDoctorSupervisor", rsSup.getString("nombreDoctor"));
                        }
                    }
                } catch (Exception ex) {
                    ex.printStackTrace();
                }
            }

        } catch (Exception e) {
            getServletContext().log("Error al cargar el panel médico", e);
            request.setAttribute("panelError", Boolean.TRUE);
        }

        request.getRequestDispatcher("/personalMedico/homePersonalMedico.jsp").forward(request, response);
    }
}
