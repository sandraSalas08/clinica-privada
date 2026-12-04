package pe.edu.servlet.Admin;

import com.itextpdf.text.Document;
import com.itextpdf.text.Font;
import com.itextpdf.text.Paragraph;
import com.itextpdf.text.pdf.PdfWriter;
import java.io.IOException;
import java.sql.Connection;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.FillPatternType;
import org.apache.poi.ss.usermodel.IndexedColors;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import pe.edu.clases.Cita;
import pe.edu.conexion.Conexion;
import pe.edu.dao.HistoriaDAO;

/**
 * Busqueda de historia clinica SIN restringir por medico — a diferencia del
 * panel del medico (que solo ve sus propios pacientes), el admin necesita
 * supervision completa de la clinica. Incluye descarga en PDF.
 */
@WebServlet(name = "AdminHistoriaServlet", urlPatterns = {"/admin/historiaClinica"})
public class AdminHistoriaServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        if ("1".equals(request.getParameter("pdf"))) {
            generarPdf(request, response);
            return;
        }
        if ("1".equals(request.getParameter("excel"))) {
            generarExcel(request, response);
            return;
        }
        if ("1".equals(request.getParameter("csv"))) {
            generarCsv(request, response);
            return;
        }

        // Antes el doGet (entrar por el link del sidebar) nunca cargaba
        // nada — solo el doPost (boton "Buscar") consultaba la BD. Al
        // admin le aparecia la pantalla vacia aunque si hubiera historias,
        // porque nunca se disparaba una busqueda inicial. Ahora el doGet
        // hace la misma busqueda (sin filtros = todo el historial).
        String nombre = request.getParameter("nombre");
        String dni = request.getParameter("dni");

        try (Connection con = new Conexion().conecta()) {
            HistoriaDAO dao = new HistoriaDAO(con);
            List<Cita> lista = dao.buscarHistoriaCompleta(nombre, dni);

            if (lista.isEmpty()) {
                request.setAttribute("mensaje", "No se encontró historial con esos datos.");
            }
            request.setAttribute("historia", lista);
            request.setAttribute("nombreBuscado", nombre);
            request.setAttribute("dniBuscado", dni);

        } catch (Exception e) {
            e.printStackTrace();
        }

        request.getRequestDispatcher("/admin/historiaClinica.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        String nombre = request.getParameter("nombre");
        String dni = request.getParameter("dni");

        try (Connection con = new Conexion().conecta()) {
            HistoriaDAO dao = new HistoriaDAO(con);
            List<Cita> lista = dao.buscarHistoriaCompleta(nombre, dni);

            if (lista.isEmpty()) {
                request.setAttribute("mensaje", "No se encontró historial con esos datos.");
            }
            request.setAttribute("historia", lista);
            request.setAttribute("nombreBuscado", nombre);
            request.setAttribute("dniBuscado", dni);

        } catch (Exception e) {
            e.printStackTrace();
        }

        request.getRequestDispatcher("/admin/historiaClinica.jsp").forward(request, response);
    }

    private void generarPdf(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String nombre = request.getParameter("nombre");
        String dni = request.getParameter("dni");

        try (Connection con = new Conexion().conecta()) {
            HistoriaDAO dao = new HistoriaDAO(con);
            List<Cita> lista = dao.buscarHistoriaCompleta(nombre, dni);

            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition", "attachment; filename=historia_clinica.pdf");

            Font tituloFont = new Font(Font.FontFamily.HELVETICA, 16, Font.BOLD);
            Font pacienteFont = new Font(Font.FontFamily.HELVETICA, 12, Font.BOLD);
            Font labelFont = new Font(Font.FontFamily.HELVETICA, 10, Font.BOLD);
            Font textoFont = new Font(Font.FontFamily.HELVETICA, 10, Font.NORMAL);

            Document doc = new Document();
            PdfWriter.getInstance(doc, response.getOutputStream());
            doc.open();

            doc.add(new Paragraph("Clínica UPN — Historia Clínica\n\n", tituloFont));
            if (nombre != null && !nombre.isBlank()) doc.add(new Paragraph("Filtro por nombre: " + nombre, textoFont));
            if (dni != null && !dni.isBlank()) doc.add(new Paragraph("Filtro por DNI: " + dni, textoFont));
            doc.add(new Paragraph(" "));

            if (lista.isEmpty()) {
                doc.add(new Paragraph("No se encontraron registros.", textoFont));
            }

            for (Cita c : lista) {
                doc.add(new Paragraph(
                        (c.getNombrePaciente() != null ? c.getNombrePaciente() : "-")
                        + (c.getDniPaciente() != null ? " — DNI " + c.getDniPaciente() : ""),
                        pacienteFont));
                doc.add(new Paragraph("Fecha: " + (c.getFecha() != null ? c.getFecha() : "-")
                        + "   Hora: " + (c.getHora() != null ? c.getHora() : "-")
                        + "   Médico: " + (c.getNombreMedico() != null ? c.getNombreMedico() : "-"), textoFont));
                doc.add(new Paragraph("Diagnóstico: ", labelFont));
                doc.add(new Paragraph(c.getDiagnostico() != null && !c.getDiagnostico().isBlank() ? c.getDiagnostico() : "—", textoFont));
                doc.add(new Paragraph("Tratamiento: ", labelFont));
                doc.add(new Paragraph(c.getTratamiento() != null && !c.getTratamiento().isBlank() ? c.getTratamiento() : "—", textoFont));
                if (c.getObservaciones() != null && !c.getObservaciones().isBlank()) {
                    doc.add(new Paragraph("Observaciones: ", labelFont));
                    doc.add(new Paragraph(c.getObservaciones(), textoFont));
                }
                doc.add(new Paragraph("\n"));
            }

            doc.close();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private void generarExcel(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String nombre = request.getParameter("nombre");
        String dni = request.getParameter("dni");

        try (Connection con = new Conexion().conecta()) {
            HistoriaDAO dao = new HistoriaDAO(con);
            List<Cita> lista = dao.buscarHistoriaCompleta(nombre, dni);

            response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
            response.setHeader("Content-Disposition", "attachment; filename=historia_clinica.xlsx");

            try (Workbook wb = new XSSFWorkbook()) {
                Sheet sheet = wb.createSheet("Historia Clinica");

                CellStyle headerStyle = wb.createCellStyle();
                org.apache.poi.ss.usermodel.Font headerFont = wb.createFont();
                headerFont.setBold(true);
                headerFont.setColor(IndexedColors.WHITE.getIndex());
                headerStyle.setFont(headerFont);
                headerStyle.setFillForegroundColor(IndexedColors.DARK_BLUE.getIndex());
                headerStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);

                String[] headers = {"Paciente", "DNI", "Médico", "Fecha", "Hora", "Diagnóstico", "Tratamiento", "Observaciones", "Estado"};
                Row headerRow = sheet.createRow(0);
                for (int i = 0; i < headers.length; i++) {
                    Cell cell = headerRow.createCell(i);
                    cell.setCellValue(headers[i]);
                    cell.setCellStyle(headerStyle);
                }

                int rowIdx = 1;
                for (Cita c : lista) {
                    Row row = sheet.createRow(rowIdx++);
                    row.createCell(0).setCellValue(c.getNombrePaciente() != null ? c.getNombrePaciente() : "");
                    row.createCell(1).setCellValue(c.getDniPaciente() != null ? c.getDniPaciente() : "");
                    row.createCell(2).setCellValue(c.getNombreMedico() != null ? c.getNombreMedico() : "");
                    row.createCell(3).setCellValue(c.getFecha() != null ? c.getFecha() : "");
                    row.createCell(4).setCellValue(c.getHora() != null ? c.getHora() : "");
                    row.createCell(5).setCellValue(c.getDiagnostico() != null ? c.getDiagnostico() : "");
                    row.createCell(6).setCellValue(c.getTratamiento() != null ? c.getTratamiento() : "");
                    row.createCell(7).setCellValue(c.getObservaciones() != null ? c.getObservaciones() : "");
                    row.createCell(8).setCellValue(c.getEstado() != null ? c.getEstado() : "");
                }

                for (int i = 0; i < headers.length; i++) {
                    sheet.autoSizeColumn(i);
                }

                wb.write(response.getOutputStream());
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /** CSV plano — sin ninguna libreria adicional, solo texto separado por
     *  comas con comillas para escapar campos que puedan traer comas o
     *  saltos de linea. */
    private void generarCsv(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String nombre = request.getParameter("nombre");
        String dni = request.getParameter("dni");

        try (Connection con = new Conexion().conecta()) {
            HistoriaDAO dao = new HistoriaDAO(con);
            List<Cita> lista = dao.buscarHistoriaCompleta(nombre, dni);

            response.setContentType("text/csv;charset=UTF-8");
            response.setHeader("Content-Disposition", "attachment; filename=historia_clinica.csv");
            response.getWriter().write("﻿"); // BOM: para que Excel abra bien los acentos

            StringBuilder csv = new StringBuilder();
            csv.append("Paciente,DNI,Medico,Fecha,Hora,Diagnostico,Tratamiento,Observaciones,Estado\n");
            for (Cita c : lista) {
                csv.append(csvEscapar(c.getNombrePaciente())).append(',')
                   .append(csvEscapar(c.getDniPaciente())).append(',')
                   .append(csvEscapar(c.getNombreMedico())).append(',')
                   .append(csvEscapar(c.getFecha())).append(',')
                   .append(csvEscapar(c.getHora())).append(',')
                   .append(csvEscapar(c.getDiagnostico())).append(',')
                   .append(csvEscapar(c.getTratamiento())).append(',')
                   .append(csvEscapar(c.getObservaciones())).append(',')
                   .append(csvEscapar(c.getEstado())).append('\n');
            }
            response.getWriter().write(csv.toString());

        } catch (Exception e) {
            e.printStackTrace();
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
