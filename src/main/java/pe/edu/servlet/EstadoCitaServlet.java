package pe.edu.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import pe.edu.conexion.Conexion;
import pe.edu.dao.CitaDAO;

@WebServlet(name = "EstadoCitaServlet", urlPatterns = {"/EstadoCitaServlet"})
public class EstadoCitaServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Antes este servlet no validaba sesion ni rol: cualquier usuario
        // autenticado (incluso un PACIENTE) podia mandar un POST y cambiar
        // el estado de cualquier cita. Solo ADMIN y MEDICO usan esta accion
        // desde la interfaz (citasAdmin.jsp y agendaMedico.jsp).
        HttpSession session = request.getSession(false);
        String rol = (session != null) ? (String) session.getAttribute("rol") : null;

        if (session == null || !("ADMIN".equals(rol) || "MEDICO".equals(rol) || "PRACTICANTE".equals(rol))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String accion = request.getParameter("accion");
        int idCita = Integer.parseInt(request.getParameter("idCita"));

        Conexion cnx = new Conexion();
        try (Connection con = cnx.conecta()) {
            CitaDAO citaDAO = new CitaDAO(con);

            if ("cambiarEstado".equals(accion)) {
                String nuevoEstado = request.getParameter("nuevoEstado");
                boolean exito = citaDAO.actualizarEstadoCita(idCita, nuevoEstado);

                if (exito) {
                    request.getSession().setAttribute("msgExito", "Estado actualizado a " + nuevoEstado);
                } else {
                    request.getSession().setAttribute("msgError", "Error al actualizar el estado");
                }

                // Redirigir a la misma pagina (referer)
                String referer = request.getHeader("Referer");
                response.sendRedirect(referer != null ? referer : request.getContextPath() + "/admin/listaCitas.jsp");
            }
            // Nota: la rama "finalizarAtencion" que existia aqui se elimino.
            // Llamaba a sp_FinalizarAtencionTx y redirigia a
            // /personalMedico/dashboardPersonalMedico.jsp, una pagina que no
            // existe en el proyecto, y ningun JSP enviaba esa accion. El
            // flujo real y vigente para finalizar una atencion es
            // AtenderCitaMedicoServlet (boton "Finalizar Atencion" en
            // agendaMedico.jsp), que usa TransaccionService /
            // sp_RegistrarAtencionCompleta.
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/login.jsp");
        }
    }
}

