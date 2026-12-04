/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package pe.edu.servlet.PersonalMedico;

import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.Cita;
import pe.edu.clases.PersonalMedico;
import pe.edu.conexion.Conexion;
import pe.edu.dao.AsignacionDAO;
import pe.edu.dao.CitaDAO;

/**
 *
 * @author xyw
 */
@WebServlet(name = "agendaMedicoServlet", urlPatterns = {"/personalMedico/agenda"})
public class AgendaMedicoServlet extends HttpServlet {

    // <editor-fold defaultstate="collapsed" desc="HttpServlet methods. Click on the + sign on the left to edit the code.">
    /**
     * Handles the HTTP <code>GET</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        

        HttpSession ss = request.getSession(false);

        String rolSesion = ss != null ? (String) ss.getAttribute("rol") : null;
        if (ss == null || !("MEDICO".equals(rolSesion) || "PRACTICANTE".equals(rolSesion))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        Integer idUsuario = (Integer) ss.getAttribute("idUsuario");

        if (idUsuario == null) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        Conexion conDB = new Conexion();

        try (java.sql.Connection conn = conDB.conecta()) {

            CitaDAO dao = new CitaDAO(conn);

            int idPersonalMedico = dao.obtenerIdPersonalMedico(idUsuario);

            List<Cita> listaCitas = dao.listarPorMedico(idPersonalMedico);

            request.setAttribute("listaCitas", listaCitas);

            String tipoMedico = (String) ss.getAttribute("tipoMedico");
            if ("DOCTOR".equalsIgnoreCase(tipoMedico)) {
                // Solo un doctor puede delegar citas a sus practicantes.
                List<PersonalMedico> practicantes = new AsignacionDAO(conn).listarPracticantesPorDoctor(idPersonalMedico);
                request.setAttribute("practicantesAsignados", practicantes);
            } else if ("PRACTICANTE".equalsIgnoreCase(tipoMedico)) {
                // Todas sus citas llegan por delegacion de su supervisor.
                request.setAttribute("nombreSupervisor", new AsignacionDAO(conn).obtenerNombreSupervisor(idPersonalMedico));
            }

            request.getRequestDispatcher("/personalMedico/agendaMedico.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/error.jsp");
        }
    }

    /**
     * Handles the HTTP <code>POST</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession ss = request.getSession(false);
        String rolSesion = ss != null ? (String) ss.getAttribute("rol") : null;
        String redirect = request.getContextPath() + "/personalMedico/agenda";

        if (ss == null || !("MEDICO".equals(rolSesion) || "PRACTICANTE".equals(rolSesion))
                || !"DOCTOR".equalsIgnoreCase((String) ss.getAttribute("tipoMedico"))) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return;
        }

        try {
            int idDoctor      = (int) ss.getAttribute("idPersonalMedico");
            int idCita        = Integer.parseInt(request.getParameter("idCita"));
            int idPracticante = Integer.parseInt(request.getParameter("idPracticante"));

            try (java.sql.Connection conn = new Conexion().conecta()) {
                // El practicante debe estar realmente asignado a este doctor
                // (no confiar solo en que el <select> del formulario no
                // mostraba otras opciones).
                boolean asignado = new AsignacionDAO(conn).listarPracticantesPorDoctor(idDoctor).stream()
                        .anyMatch(p -> p.getIdPersonalMedico() == idPracticante);
                if (!asignado) {
                    response.sendRedirect(redirect + "?msg=errorDelegar");
                    return;
                }

                boolean ok = new CitaDAO(conn).delegarAPracticante(idCita, idDoctor, idPracticante);
                response.sendRedirect(redirect + "?msg=" + (ok ? "delegado" : "errorDelegar"));
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(redirect + "?msg=errorDelegar");
        }
    }

    /**
     * Returns a short description of the servlet.
     *
     * @return a String containing servlet description
     */
    @Override
    public String getServletInfo() {
        return "Short description";
    }// </editor-fold>

}
