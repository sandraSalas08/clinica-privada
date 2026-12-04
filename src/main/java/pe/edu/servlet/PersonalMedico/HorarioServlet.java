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
import pe.edu.dao.HorarioDAO;
import pe.edu.dao.PersonalMedicoDAO;

@WebServlet(name = "HorarioServlet", urlPatterns = {"/personalMedico/horarios"})
public class HorarioServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String rolSesion = session != null ? (String) session.getAttribute("rol") : null;
        if (session == null || !("MEDICO".equals(rolSesion) || "PRACTICANTE".equals(rolSesion))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }
        // El practicante trabaja con el horario que le asigna el administrador;
        // solo el doctor puede bloquear franjas de su propia disponibilidad.
        if (!"DOCTOR".equalsIgnoreCase((String) session.getAttribute("tipoMedico"))) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return;
        }

        int idPersonalMedico = (int) session.getAttribute("idPersonalMedico");

        try (Connection con = new Conexion().conecta()) {
            HorarioDAO dao = new HorarioDAO(con);
            List<Map<String, Object>> bloqueos = dao.listarPorMedico(idPersonalMedico);
            request.setAttribute("bloqueos", bloqueos);

            // Dias/horas en que este medico realmente atiende, para que el
            // formulario de bloqueo solo ofrezca fechas/horas reales (nada de
            // escribir manualmente una fecha en la que ni siquiera trabaja).
            PersonalMedicoDAO pmDao = new PersonalMedicoDAO(con);
            String dias = pmDao.obtenerDiasAtencionPorMedico().get(idPersonalMedico);
            String horarios = pmDao.obtenerHorariosPorMedico().get(idPersonalMedico);
            request.setAttribute("diasMedico", dias != null ? dias : "");
            request.setAttribute("horariosMedico", horarios != null ? horarios : "");
        } catch (Exception e) {
            e.printStackTrace();
        }

        request.getRequestDispatcher("/personalMedico/horariosBloqueo.jsp").forward(request, response);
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
        // El practicante trabaja con el horario que le asigna el administrador;
        // solo el doctor puede bloquear franjas de su propia disponibilidad.
        if (!"DOCTOR".equalsIgnoreCase((String) session.getAttribute("tipoMedico"))) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return;
        }

        int idPersonalMedico = (int) session.getAttribute("idPersonalMedico");
        String action = request.getParameter("action");

        try (Connection con = new Conexion().conecta()) {
            HorarioDAO dao = new HorarioDAO(con);

            if ("bloquear".equals(action)) {
                String fecha = request.getParameter("fecha");
                String horaInicio = request.getParameter("horaInicio");
                String horaFin = request.getParameter("horaFin");
                String motivo = request.getParameter("motivo");

                String resultado = dao.bloquear(idPersonalMedico, fecha, horaInicio, horaFin, motivo);
                if ("OK".equals(resultado)) {
                    response.sendRedirect(request.getContextPath() + "/personalMedico/horarios?msg=ok");
                } else {
                    response.sendRedirect(request.getContextPath() + "/personalMedico/horarios?msg=error");
                }
                return;

            } else if ("eliminar".equals(action)) {
                int idBloqueo = Integer.parseInt(request.getParameter("idBloqueo"));
                String resultado = dao.eliminar(idBloqueo);
                if ("OK".equals(resultado)) {
                    response.sendRedirect(request.getContextPath() + "/personalMedico/horarios?msg=eliminado");
                } else {
                    response.sendRedirect(request.getContextPath() + "/personalMedico/horarios?msg=error");
                }
                return;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        response.sendRedirect(request.getContextPath() + "/personalMedico/horarios?msg=error");
    }
}
