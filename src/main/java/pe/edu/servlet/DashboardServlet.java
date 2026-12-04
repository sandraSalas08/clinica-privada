package pe.edu.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.time.LocalDate;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import pe.edu.clases.Cita;
import pe.edu.conexion.Conexion;
import pe.edu.dao.CitaDAO;
import pe.edu.dao.EstadisticasDAO;
import pe.edu.dao.AdminDAO;

@WebServlet(name = "DashboardServlet", urlPatterns = {"/admin/dashboard"})
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        Conexion cnx = new Conexion();
        try (Connection con = cnx.conecta()) {
            if (con == null) throw new java.sql.SQLException("DATABASE_UNAVAILABLE");
            EstadisticasDAO statsDAO = new EstadisticasDAO(con);
            AdminDAO adminDAO = new AdminDAO(con);

            int totalPacientes = statsDAO.contarPacientes();
            int totalMedicos = statsDAO.contarMedicos();
            int citasHoy = statsDAO.contarCitasHoy();
            int citasAtendidas = statsDAO.contarCitas("Atendida") + statsDAO.contarCitas("Finalizada");

            // Antes vivian en la pantalla separada "Estadisticas" (fusionada
            // aqui): total de citas pendientes, distribucion por especialidad
            // y por mes, y el resumen de farmacia.
            int citasPendientes = statsDAO.contarCitas("Pendiente");
            Map<String, Integer> citasPorEspecialidad = statsDAO.citasPorEspecialidad();
            Map<String, Integer> citasPorMes = statsDAO.citasPorMes();
            int totalReportes = statsDAO.contarReportesClinicos();
            int totalMedicamentos = statsDAO.contarMedicamentos();
            int totalVentas = statsDAO.contarVentas();
            int recetasPendientes = statsDAO.contarRecetasPendientes();

            String hoy = LocalDate.now().toString();
            List<Cita> citasDeHoy = new CitaDAO(con).listarTodas(null, hoy, hoy);
            Map<String, Integer> topMedicos = statsDAO.topMedicosPorAtenciones(5);

            int citasSinDiagnostico = statsDAO.contarCitasSinDiagnostico();
            double tasaCancelacionPct = statsDAO.tasaCancelacion();
            Map<String, Double> topPracticantes = statsDAO.topPracticantesPorCalificacion(5);
            List<Map<String, Object>> teleconsultasActivas = statsDAO.teleconsultasActivas(5);
            List<Map<String, Object>> actividadReciente = statsDAO.actividadReciente(5);

            // Datos para los 3 graficos nuevos (donas)
            Map<String, Integer> citasHoyPorEstado = new LinkedHashMap<>();
            for (Cita c : citasDeHoy) {
                citasHoyPorEstado.merge(c.getEstado(), 1, Integer::sum);
            }
            Map<String, Integer> teleconsultasPorPlataforma = statsDAO.teleconsultasPorPlataforma();
            int citasCanceladas = statsDAO.contarCitas("Cancelada");
            int totalCitas = statsDAO.contarCitas(null);
            int citasNoCanceladas = totalCitas - citasCanceladas;

            request.setAttribute("totalPacientes", totalPacientes);
            request.setAttribute("totalMedicos", totalMedicos);
            request.setAttribute("totalAdministradores", adminDAO.contarAdministradores());
            request.setAttribute("totalFarmaceuticos", adminDAO.contarFarmaceuticos());
            request.setAttribute("totalRecepcionistas", adminDAO.contarRecepcionistas());
            request.setAttribute("totalEnfermeros", adminDAO.contarEnfermeros());
            request.setAttribute("ingresosMes", adminDAO.ingresosDelMes());
            request.setAttribute("citasHoy", citasHoy);
            request.setAttribute("citasAtendidas", citasAtendidas);
            request.setAttribute("citasDeHoy", citasDeHoy);
            request.setAttribute("topMedicos", topMedicos);
            request.setAttribute("citasSinDiagnostico", citasSinDiagnostico);
            request.setAttribute("tasaCancelacionPct", tasaCancelacionPct);
            request.setAttribute("topPracticantes", topPracticantes);
            request.setAttribute("teleconsultasActivas", teleconsultasActivas);
            request.setAttribute("actividadReciente", actividadReciente);
            request.setAttribute("citasHoyPorEstado", citasHoyPorEstado);
            request.setAttribute("teleconsultasPorPlataforma", teleconsultasPorPlataforma);
            request.setAttribute("citasCanceladas", citasCanceladas);
            request.setAttribute("citasNoCanceladas", citasNoCanceladas);
            request.setAttribute("totalCitas", totalCitas);
            request.setAttribute("citasPendientes", citasPendientes);
            request.setAttribute("citasPorEspecialidad", citasPorEspecialidad);
            request.setAttribute("citasPorMes", citasPorMes);
            request.setAttribute("totalReportes", totalReportes);
            request.setAttribute("totalMedicamentos", totalMedicamentos);
            request.setAttribute("totalVentas", totalVentas);
            request.setAttribute("recetasPendientes", recetasPendientes);

            request.getRequestDispatcher("/admin/dashboardAdmin.jsp").forward(request, response);

        } catch (Exception e) {
            getServletContext().log("Error al cargar el dashboard administrativo", e);
            response.sendError(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
        }
    }
}
