package pe.edu.servlet.Admin;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import pe.edu.clases.PersonalMedico;
import pe.edu.conexion.Conexion;
import pe.edu.dao.AsignacionDAO;
import pe.edu.dao.PersonalMedicoDAO;
import pe.edu.dao.SeguimientoDAO;

import java.io.IOException;
import java.sql.Connection;
import java.util.List;
import java.util.stream.Collectors;

@WebServlet(name = "SeguimientoAdminServlet", urlPatterns = {"/admin/seguimiento"})
public class SeguimientoAdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        cargarVista(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String redirect = req.getContextPath() + "/admin/seguimiento";

        try {
            int    idPracticante      = Integer.parseInt(req.getParameter("idPracticante"));
            int    calificacion       = Integer.parseInt(req.getParameter("calificacion"));
            String observaciones      = req.getParameter("observaciones");

            // Validar rango
            if (calificacion < 1 || calificacion > 20) {
                resp.sendRedirect(redirect + "?msg=error");
                return;
            }

            try (Connection con = new Conexion().conecta()) {
                // El supervisor ya no lo elige el admin: se toma de la
                // asignacion activa del practicante, para que nunca quede
                // una evaluacion con un supervisor que no es el real.
                int idDoctorSupervisor = new AsignacionDAO(con).obtenerIdSupervisorActivo(idPracticante);
                if (idDoctorSupervisor == 0) {
                    resp.sendRedirect(redirect + "?msg=sin_asignacion");
                    return;
                }
                boolean ok = new SeguimientoDAO(con)
                        .registrar(idPracticante, idDoctorSupervisor, observaciones, calificacion);
                resp.sendRedirect(redirect + "?msg=" + (ok ? "ok" : "error"));
            }

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(redirect + "?msg=error");
        }
    }

    // ── helper ────────────────────────────────────────────────────────────
    private void cargarVista(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try (Connection con = new Conexion().conecta()) {
            PersonalMedicoDAO medDAO = new PersonalMedicoDAO(con);
            SeguimientoDAO    segDAO = new SeguimientoDAO(con);

            List<PersonalMedico> todos = medDAO.listarMedicos();

            // Separar practicantes y doctores
            List<PersonalMedico> practicantes = todos.stream()
                    .filter(m -> "PRACTICANTE".equalsIgnoreCase(m.getTipo()))
                    .collect(Collectors.toList());

            List<PersonalMedico> doctores = todos.stream()
                    .filter(m -> "DOCTOR".equalsIgnoreCase(m.getTipo()))
                    .collect(Collectors.toList());

            req.setAttribute("practicantes", practicantes);
            req.setAttribute("doctores",     doctores);
            req.setAttribute("seguimientos", segDAO.listarTodos());
            req.setAttribute("supervisorPorPracticante",
                    new AsignacionDAO(con).obtenerSupervisorActualPorPracticante());

        } catch (Exception e) {
            e.printStackTrace();
        }
        req.getRequestDispatcher("/admin/seguimientoAdmin.jsp").forward(req, resp);
    }
}
