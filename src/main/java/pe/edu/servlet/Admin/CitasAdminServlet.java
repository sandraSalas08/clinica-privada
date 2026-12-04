package pe.edu.servlet.Admin;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import pe.edu.clases.Cita;
import pe.edu.clases.PersonalMedico;
import pe.edu.conexion.Conexion;
import pe.edu.dao.CitaDAO;
import pe.edu.dao.PersonalMedicoDAO;

import java.io.IOException;
import java.sql.Connection;
import java.util.List;

@WebServlet(name = "CitasAdminServlet", urlPatterns = {"/admin/citas"})
public class CitasAdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // ── Listar citas con filtros opcionales ───────────────────────────
        String estado     = req.getParameter("estado");
        String fechaDesde = req.getParameter("fechaDesde");
        String fechaHasta = req.getParameter("fechaHasta");
        boolean verTodas  = "1".equals(req.getParameter("todas"));

        // Antes esta pantalla siempre mostraba TODAS las citas de la
        // clinica (pasadas y futuras) y habia que apretar "Hoy" a mano
        // cada vez. Ahora, si no se pidio explicitamente "ver todas" ni
        // se paso un rango de fechas, se filtra por el dia de hoy de
        // entrada — que es lo que un admin quiere ver al abrir la pantalla.
        if (!verTodas && fechaDesde == null && fechaHasta == null) {
            fechaDesde = java.time.LocalDate.now().toString();
            fechaHasta = fechaDesde;
        }

        try (Connection con = new Conexion().conecta()) {
            CitaDAO        citaDAO    = new CitaDAO(con);
            PersonalMedicoDAO medDAO = new PersonalMedicoDAO(con);

            List<Cita>          listaCitas  = citaDAO.listarTodas(estado, fechaDesde, fechaHasta);
            // Solo doctores: transferir una cita a un practicante no tiene
            // sentido aqui (esa delegacion la hace el propio doctor
            // supervisor desde su Agenda, no el admin al voleo).
            List<PersonalMedico> listaMed   = medDAO.listarDoctoresCombo();

            req.setAttribute("listaCitas",  listaCitas);
            req.setAttribute("listaMedicos", listaMed);
            req.setAttribute("fechaDesdeAplicada", fechaDesde);
            req.setAttribute("fechaHastaAplicada", fechaHasta);

        } catch (Exception e) {
            e.printStackTrace();
        }

        req.getRequestDispatcher("/admin/citasAdmin.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");

        // Cancelar es una operacion con efecto secundario (cambia el estado
        // de la cita en la base de datos), asi que debe llegar por POST, no
        // por un <a href> en GET. Antes un simple link o un "recargar la
        // pagina" despues de hacer GET a esta URL con esos parametros podia
        // cancelar la cita otra vez sin que el usuario lo pidiera.
        
        if ("cancelar".equals(action)) {
            try {
                int idCita = Integer.parseInt(req.getParameter("idCita"));
                try (Connection con = new Conexion().conecta()) {
                    boolean ok = new CitaDAO(con).actualizarEstadoCita(idCita, "Cancelada");
                    resp.sendRedirect(req.getContextPath() + "/admin/citas?msg=" + (ok ? "cancelada" : "error"));
                }
            } catch (Exception e) {
                e.printStackTrace();
                resp.sendRedirect(req.getContextPath() + "/admin/citas?msg=error");
            }
            return;
        }

        // Eliminar: borra la cita por completo (cualquier estado) junto con
        // todo lo que dependa de ella (pago, teleconsulta, receta, historia).
        // Antes esta pantalla no tenia ninguna forma real de eliminar una
        // cita — el unico boton llamaba a un SP pensado para el autoservicio
        // del paciente, que rechazaba cualquier cita que no estuviera ya
        // Cancelada/Atendida, asi que nunca funcionaba desde Admin.
        if ("eliminar".equals(action)) {
            try {
                int idCita = Integer.parseInt(req.getParameter("idCita"));
                try (Connection con = new Conexion().conecta()) {
                    String resultado = new CitaDAO(con).eliminarCitaAdmin(idCita);
                    resp.sendRedirect(req.getContextPath() + "/admin/citas?msg=" + ("OK".equals(resultado) ? "eliminada" : "error"));
                }
            } catch (Exception e) {
                e.printStackTrace();
                resp.sendRedirect(req.getContextPath() + "/admin/citas?msg=error");
            }
            return;
        }

        // Cualquier otra accion (o ninguna) simplemente vuelve al listado.
        doGet(req, resp);
    }
}
