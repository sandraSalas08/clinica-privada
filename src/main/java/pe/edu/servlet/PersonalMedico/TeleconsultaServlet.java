package pe.edu.servlet.PersonalMedico;

import java.io.IOException;
import java.sql.Connection;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.Cita;
import pe.edu.conexion.Conexion;
import pe.edu.dao.TeleconsultaDAO;

/**
 * El paciente crea la teleconsulta al agendar su cita (ver
 * CitaPacienteServlet) — el medico solo la ve aqui y la atiende/finaliza,
 * no la crea manualmente.
 */
@WebServlet(name = "TeleconsultaServlet", urlPatterns = {"/personalMedico/teleconsulta"})
public class TeleconsultaServlet extends HttpServlet {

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
            TeleconsultaDAO teleDAO = new TeleconsultaDAO(con);
            List<Cita> listaTele = teleDAO.listarTeleconsultasPorMedico(idPersonalMedico);

            request.setAttribute("lista",       listaTele);
            request.setAttribute("nombreAdmin",  nombreDoc);

        } catch (Exception e) {
            e.printStackTrace();
        }

        request.getRequestDispatcher("/personalMedico/telemedicinaMedico.jsp")
               .forward(request, response);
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

        String redirect = request.getContextPath() + "/personalMedico/teleconsulta";
        String action = request.getParameter("action");

        // "activar": el medico enciende la sala manualmente (con o sin
        // confirmacion de "no esta cerca de la hora" desde el navegador) —
        // recien ahi el boton de unirse aparece tanto para el como para el
        // paciente. Antes esto no existia: la teleconsulta nacia "ACTIVA"
        // sola y el unico control era un calculo de horario en el JSP.
        if ("activar".equals(action)) {
            try (Connection con = new Conexion().conecta()) {
                int idConsulta = Integer.parseInt(request.getParameter("idConsulta"));
                Object idSesion = session.getAttribute("idPersonalMedico");
                int idPersonalMedico = idSesion instanceof Integer id ? id : 0;
                boolean actualizado = new TeleconsultaDAO(con)
                        .actualizarEstado(idConsulta, idPersonalMedico, "ACTIVA");
                response.sendRedirect(redirect + (actualizado ? "?msg=activada" : "?msg=error"));
            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect(redirect + "?msg=error");
            }
            return;
        }

        // "finalizar" (modal simplificado de 3 campos) quedo reemplazado por
        // el flujo completo de /personalMedico/atenderCita, que ahora
        // tambien finaliza la teleconsulta al guardar la atencion.
        response.sendRedirect(redirect + "?msg=error");
    }
}
