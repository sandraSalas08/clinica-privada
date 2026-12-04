package pe.edu.servlet.Admin;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import pe.edu.conexion.Conexion;
import pe.edu.dao.CitaDAO;
import pe.edu.dao.PersonalMedicoDAO;

import java.io.IOException;
import java.sql.Connection;

@WebServlet(name = "TransferirCitaServlet", urlPatterns = {"/TransferirCitaServlet"})
public class TransferirCitaServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String redirect = req.getContextPath() + "/admin/citas";

        // Este endpoint estaba fuera del prefijo /admin/ que protege
        // SessionFilter y no validaba nada por su cuenta: cualquier usuario
        // logueado (incluso un PACIENTE) podia transferir cualquier cita a
        // otro medico. Solo se usa desde citasAdmin.jsp.
        HttpSession session = req.getSession(false);
        String rol = (session != null) ? (String) session.getAttribute("rol") : null;
        if (session == null || !"ADMIN".equals(rol)) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        try {
            int idCita        = Integer.parseInt(req.getParameter("idCita"));
            int nuevoIdMedico = Integer.parseInt(req.getParameter("nuevoIdMedico"));

            try (Connection con = new Conexion().conecta()) {
                // El <select> del modal ya solo lista doctores, pero se
                // valida igual aqui por si llega un id manipulado a mano:
                // transferir una cita a un practicante no tiene sentido
                // (esa delegacion la hace el propio doctor supervisor).
                boolean esDoctor = new PersonalMedicoDAO(con).listarDoctoresCombo().stream()
                        .anyMatch(m -> m.getIdPersonalMedico() == nuevoIdMedico);
                if (!esDoctor) {
                    resp.sendRedirect(redirect + "?msg=error");
                    return;
                }

                String resultado = new CitaDAO(con).transferirCita(idCita, nuevoIdMedico);

                if ("OK".equals(resultado)) {
                    resp.sendRedirect(redirect + "?msg=transferida");
                } else {
                    // El SP devuelve CONFLICTO o ERROR — lo pasamos como parámetro
                    req.getSession().setAttribute("flashError", resultado);
                    resp.sendRedirect(redirect + "?msg=error");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(redirect + "?msg=error");
        }
    }
}
