package pe.edu.servlet.Admin;

import java.io.IOException;
import java.sql.Connection;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.PersonalMedico;
import pe.edu.conexion.Conexion;
import pe.edu.dao.AsignacionDAO;
import pe.edu.dao.PersonalMedicoDAO;

@WebServlet(name = "AsignacionServlet", urlPatterns = {"/admin/asignaciones"})
public class AsignacionServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        try (Connection con = new Conexion().conecta()) {
            AsignacionDAO asigDAO = new AsignacionDAO(con);
            PersonalMedicoDAO pmDAO = new PersonalMedicoDAO(con);

            List<Map<String, Object>> asignaciones = asigDAO.listarTodas();
            List<PersonalMedico> todos = pmDAO.listarMedicos();

            List<PersonalMedico> practicantes = todos.stream()
                    .filter(m -> "PRACTICANTE".equalsIgnoreCase(m.getTipo()))
                    .collect(Collectors.toList());

            List<PersonalMedico> doctores = todos.stream()
                    .filter(m -> "DOCTOR".equalsIgnoreCase(m.getTipo()))
                    .collect(Collectors.toList());

            request.setAttribute("asignaciones", asignaciones);
            request.setAttribute("practicantes", practicantes);
            request.setAttribute("doctores", doctores);
            request.setAttribute("supervisorPorPracticante", asigDAO.obtenerSupervisorActualPorPracticante());
            request.getRequestDispatcher("/admin/asignaciones.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        String action = request.getParameter("action");

        try (Connection con = new Conexion().conecta()) {
            AsignacionDAO dao = new AsignacionDAO(con);

            if ("asignar".equals(action)) {
                dao.asignar(
                    Integer.parseInt(request.getParameter("idPracticante")),
                    Integer.parseInt(request.getParameter("idDoctor")),
                    request.getParameter("fechaInicio")
                );
            }

            else if ("eliminar".equals(action)) {
                int id = Integer.parseInt(request.getParameter("idAsignacion"));
                dao.eliminar(id);
            }

            String msg = "ok";
            if ("eliminar".equals(action)) msg = "eliminado";

            response.sendRedirect(request.getContextPath() + "/admin/asignaciones?msg=" + msg);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/asignaciones?msg=error");
        }
    }
}
