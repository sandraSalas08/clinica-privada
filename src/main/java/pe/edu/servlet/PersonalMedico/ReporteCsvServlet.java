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
import pe.edu.conexion.Conexion;
import pe.edu.dao.HistoriaDAO;
import java.sql.Connection;

/** CSV del historial de atenciones del medico logueado (mismo alcance que
 *  ReporteExcelServlet/ReporteHistoriaServlet — sin libreria extra, solo
 *  texto separado por comas). */
@WebServlet(name = "ReporteCsvServlet", urlPatterns = {"/ReporteCsvServlet"})
public class ReporteCsvServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String rolSesion = session != null ? (String) session.getAttribute("rol") : null;
        if (session == null || !("MEDICO".equals(rolSesion) || "PRACTICANTE".equals(rolSesion))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        int idPersonalMedico = (Integer) session.getAttribute("idPersonalMedico");

        try (Connection conn = new Conexion().conecta()) {
            HistoriaDAO dao = new HistoriaDAO(conn);
            List<Cita> lista = dao.reporteHistoriaCompleta(idPersonalMedico);

            response.setContentType("text/csv;charset=UTF-8");
            response.setHeader("Content-Disposition", "attachment; filename=historia_clinica.csv");
            response.getWriter().write("﻿"); // BOM: para que Excel abra bien los acentos

            StringBuilder csv = new StringBuilder();
            csv.append("Paciente,Fecha,Hora,Diagnostico,Tratamiento,Observaciones\n");
            for (Cita c : lista) {
                csv.append(csvEscapar(c.getNombrePaciente())).append(',')
                   .append(csvEscapar(c.getFecha())).append(',')
                   .append(csvEscapar(c.getHora())).append(',')
                   .append(csvEscapar(c.getDiagnostico())).append(',')
                   .append(csvEscapar(c.getTratamiento())).append(',')
                   .append(csvEscapar(c.getObservaciones())).append('\n');
            }
            response.getWriter().write(csv.toString());

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error al generar el reporte CSV");
        }
    }

    private String csvEscapar(String valor) {
        if (valor == null) return "";
        String v = valor.replace("\"", "\"\"");
        if (v.contains(",") || v.contains("\"") || v.contains("\n")) {
            return "\"" + v + "\"";
        }
        return v;
    }
}
