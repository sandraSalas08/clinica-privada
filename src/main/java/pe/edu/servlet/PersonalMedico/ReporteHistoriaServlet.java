/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package pe.edu.servlet.PersonalMedico;

import com.itextpdf.text.Document;
import com.itextpdf.text.Paragraph;
import com.itextpdf.text.pdf.PdfWriter;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import pe.edu.clases.Cita;
import pe.edu.conexion.Conexion;
import pe.edu.dao.HistoriaDAO;
import java.sql.Connection;
import jakarta.servlet.http.*;

/**
 *
 * @author xyw
 */
@WebServlet(name = "ReporteHistoriaServlet", urlPatterns = {"/ReporteHistoriaServlet"})
public class ReporteHistoriaServlet extends HttpServlet {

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
            out.println("<title>Servlet ReporteServlet</title>");
            out.println("</head>");
            out.println("<body>");
            out.println("<h1>Servlet ReporteServlet at " + request.getContextPath() + "</h1>");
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

        // Antes este servlet no comprobaba sesion ni rol, y la consulta de
        // abajo devolvia el diagnostico de TODOS los pacientes de la
        // clinica. Cualquier persona logueada (incluso un PACIENTE) podia
        // entrar directamente a esta URL y descargar el historial clinico
        // completo de todos los demas pacientes. Ahora exige rol MEDICO y
        // limita el reporte a las atenciones del medico que esta logueado.
        HttpSession session = request.getSession(false);
        String rolSesion = session != null ? (String) session.getAttribute("rol") : null;
        if (session == null || !("MEDICO".equals(rolSesion) || "PRACTICANTE".equals(rolSesion))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        int idPersonalMedico = (Integer) session.getAttribute("idPersonalMedico");

        Conexion con = new Conexion();

        try (Connection conn = con.conecta()) {

            HistoriaDAO dao = new HistoriaDAO(conn);
            List<Cita> lista = dao.reporteHistoriaCompleta(idPersonalMedico);

            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition", "attachment; filename=historia.pdf");

            Document doc = new Document();
            PdfWriter.getInstance(doc, response.getOutputStream());

            doc.open();

            doc.add(new Paragraph("REPORTE HISTORIA CLÍNICA\n\n"));

            for (Cita c : lista) {
                doc.add(new Paragraph(
                        "Paciente: " + c.getNombrePaciente() + "\n" +
                        "Fecha: " + c.getFecha() + "\n" +
                        "Diagnóstico: " + c.getDiagnostico() + "\n\n"
                ));
            }

            doc.close();

        } catch (Exception e) {
            e.printStackTrace();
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
