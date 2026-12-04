/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package pe.edu.servlet.Paciente;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.Cita;
import pe.edu.conexion.Conexion;
import pe.edu.dao.CitaDAO;

/**
 *
 * @author xyw
 */
@WebServlet(name = "ListaCitasServlet", urlPatterns = {"/paciente/misCitas"})
public class ListaCitasServlet extends HttpServlet {

    /**
     * Processes requests for both HTTP <code>GET</code> and <code>POST</code>
     * methods.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        try (PrintWriter out = response.getWriter()) {
            /* TODO output your page here. You may use following sample code. */
            out.println("<!DOCTYPE html>");
            out.println("<html>");
            out.println("<head>");
            out.println("<title>Servlet ListaCitasServlet</title>");
            out.println("</head>");
            out.println("<body>");
            out.println("<h1>Servlet ListaCitasServlet at " + request.getContextPath() + "</h1>");
            out.println("</body>");
            out.println("</html>");
        }
    }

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
       
        HttpSession session = request.getSession(false);
        
        if (session == null || session.getAttribute("idPaciente") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        int idPaciente = (Integer) session.getAttribute("idPaciente");

        Conexion conDB = new Conexion();
        try (java.sql.Connection conn = conDB.conecta()) {

            CitaDAO dao = new CitaDAO(conn);
            List<Cita> lista = dao.listarPorPaciente(idPaciente);
            request.setAttribute("listaCitas", lista);

            // Cola de espera: cita de HOY no finalizada
            String sqlCola = "SELECT c.idCita, c.hora, c.estado, u.nombre AS nombreMedico, "
                + "(SELECT COUNT(*) FROM cita c2 "
                + " WHERE c2.idPersonalMedico = c.idPersonalMedico AND c2.fecha = CURDATE() "
                + " AND c2.estado IN ('Pendiente','Confirmada','En Espera') AND c2.hora < c.hora) + 1 AS posicion "
                + "FROM cita c "
                + "JOIN personalmedico pm ON c.idPersonalMedico = pm.idPersonalMedico "
                + "JOIN usuario u ON pm.idUsuario = u.idUsuario "
                + "WHERE c.idPaciente = ? AND c.fecha = CURDATE() "
                + "AND c.estado NOT IN ('Cancelada','Finalizada','Atendida') ORDER BY c.hora ASC LIMIT 1";
            try (java.sql.PreparedStatement ps = conn.prepareStatement(sqlCola)) {
                ps.setInt(1, idPaciente);
                try (java.sql.ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        java.util.Map<String,Object> citaHoy = new java.util.LinkedHashMap<>();
                        citaHoy.put("hora",         rs.getString("hora"));
                        citaHoy.put("estado",       rs.getString("estado"));
                        citaHoy.put("nombreMedico", rs.getString("nombreMedico"));
                        citaHoy.put("posicion",     rs.getInt("posicion"));
                        request.setAttribute("citaHoy", citaHoy);
                    }
                }
            }

            request.getRequestDispatcher("/paciente/misCitasPaciente.jsp").forward(request, response);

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
        processRequest(request, response);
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
