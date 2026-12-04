package pe.edu.servlet.PersonalMedico;

import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import pe.edu.clases.Cita;
import pe.edu.conexion.Conexion;
import pe.edu.dao.HistoriaDAO;
import java.sql.Connection;

@WebServlet(name = "ReporteExcelServlet", urlPatterns = {"/ReporteExcelServlet"})
public class ReporteExcelServlet extends HttpServlet {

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

            response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
            response.setHeader("Content-Disposition", "attachment; filename=historia_clinica.xlsx");

            try (Workbook wb = new XSSFWorkbook()) {

                Sheet sheet = wb.createSheet("Historia Clinica");

                // -- Estilo encabezado --
                CellStyle headerStyle = wb.createCellStyle();
                Font headerFont = wb.createFont();
                headerFont.setBold(true);
                headerFont.setFontHeightInPoints((short) 11);
                headerStyle.setFont(headerFont);
                headerStyle.setFillForegroundColor(IndexedColors.DARK_BLUE.getIndex());
                headerStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
                headerFont.setColor(IndexedColors.WHITE.getIndex());

                // -- Encabezados --
                String[] headers = {"Paciente", "Fecha", "Hora", "Diagnostico", "Tratamiento", "Observaciones"};
                Row headerRow = sheet.createRow(0);
                for (int i = 0; i < headers.length; i++) {
                    Cell cell = headerRow.createCell(i);
                    cell.setCellValue(headers[i]);
                    cell.setCellStyle(headerStyle);
                }

                // -- Datos --
                int rowIdx = 1;
                for (Cita c : lista) {
                    Row row = sheet.createRow(rowIdx++);
                    row.createCell(0).setCellValue(c.getNombrePaciente() != null ? c.getNombrePaciente() : "");
                    row.createCell(1).setCellValue(c.getFecha() != null ? c.getFecha() : "");
                    row.createCell(2).setCellValue(c.getHora() != null ? c.getHora() : "");
                    row.createCell(3).setCellValue(c.getDiagnostico() != null ? c.getDiagnostico() : "");
                    row.createCell(4).setCellValue(c.getTratamiento() != null ? c.getTratamiento() : "");
                    row.createCell(5).setCellValue(c.getObservaciones() != null ? c.getObservaciones() : "");
                }

                // -- Auto-ajustar columnas --
                for (int i = 0; i < headers.length; i++) {
                    sheet.autoSizeColumn(i);
                }

                wb.write(response.getOutputStream());
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error al generar el reporte Excel");
        }
    }
}
