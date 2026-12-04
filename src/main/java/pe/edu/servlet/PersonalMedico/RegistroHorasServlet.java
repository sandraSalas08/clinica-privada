package pe.edu.servlet.PersonalMedico;

import java.io.IOException;
import java.sql.Connection;
import java.util.List;
import java.util.Map;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.conexion.Conexion;
import pe.edu.dao.AsignacionDAO;
import pe.edu.dao.RegistroHorasDAO;

@WebServlet(name = "RegistroHorasServlet", urlPatterns = {"/personalMedico/registroHoras"})
public class RegistroHorasServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String rolSesion = session != null ? (String) session.getAttribute("rol") : null;
        if (session == null || !("MEDICO".equals(rolSesion) || "PRACTICANTE".equals(rolSesion))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }
        // Solo doctores pueden gestionar horas de practicantes (un practicante
        // esta autenticado correctamente, pero esta seccion no es para el).
        if (!"DOCTOR".equalsIgnoreCase((String) session.getAttribute("tipoMedico"))) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return;
        }

        int idPersonalMedico = (int) session.getAttribute("idPersonalMedico");

        try (Connection con = new Conexion().conecta()) {
            RegistroHorasDAO dao = new RegistroHorasDAO(con);
            AsignacionDAO asignacionDao = new AsignacionDAO(con);

            List<Map<String, Object>> lista = dao.listarPorSupervisor(idPersonalMedico);
            request.setAttribute("registroHoras", lista);
            request.setAttribute("practicantesAsignados", asignacionDao.listarPracticantesPorDoctor(idPersonalMedico));
            request.getRequestDispatcher("/personalMedico/registroHorasMedico.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String rolSesion = session != null ? (String) session.getAttribute("rol") : null;
        if (session == null || !("MEDICO".equals(rolSesion) || "PRACTICANTE".equals(rolSesion))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }
        // Solo doctores pueden gestionar horas de practicantes (un practicante
        // esta autenticado correctamente, pero esta seccion no es para el).
        if (!"DOCTOR".equalsIgnoreCase((String) session.getAttribute("tipoMedico"))) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return;
        }

        int idPersonalMedico = (int) session.getAttribute("idPersonalMedico");
        String action = request.getParameter("action");

        try (Connection con = new Conexion().conecta()) {
            RegistroHorasDAO dao = new RegistroHorasDAO(con);

            if ("entrada".equals(action)) {
                String resultado = dao.registrarEntrada(
                    Integer.parseInt(request.getParameter("idPracticante")),
                    idPersonalMedico,
                    request.getParameter("actividad")
                );
                if (!"OK".equals(resultado)) {
                    // Ej: "ERROR: Ya tiene una entrada abierta hoy sin registrar salida"
                    response.sendRedirect(request.getContextPath()
                        + "/personalMedico/registroHoras?msg=error&detalle="
                        + java.net.URLEncoder.encode(resultado, "UTF-8"));
                    return;
                }
                response.sendRedirect(request.getContextPath() + "/personalMedico/registroHoras?msg=entrada");
                return;
            }

            else if ("salida".equals(action)) {
                int idRegistro = Integer.parseInt(request.getParameter("idRegistro"));
                dao.registrarSalida(idRegistro);
                response.sendRedirect(request.getContextPath() + "/personalMedico/registroHoras?msg=salida");
                return;
            }

            response.sendRedirect(request.getContextPath() + "/personalMedico/registroHoras?msg=ok");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/personalMedico/registroHoras?msg=error");
        }
    }
}
