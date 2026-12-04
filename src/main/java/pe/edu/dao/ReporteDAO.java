/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package pe.edu.dao;

import java.util.List;
import jakarta.servlet.http.HttpServletResponse;
import pe.edu.clases.Cita;

import jakarta.servlet.annotation.WebServlet;


// PDF
import com.itextpdf.text.Document;
import com.itextpdf.text.Paragraph;
import com.itextpdf.text.pdf.PdfWriter;

/**
 *
 * @author xyw
 */
public class ReporteDAO {
    
    private void generarPDF(List<Cita> lista, HttpServletResponse response) throws Exception {

        response.setContentType("application/pdf");
        response.setHeader("Content-Disposition", "attachment; filename=historia.pdf");

        Document doc = new Document();
        PdfWriter.getInstance(doc, response.getOutputStream());

        doc.open();

        doc.add(new Paragraph("HISTORIA CLÍNICA COMPLETA\n\n"));

        for (Cita c : lista) {
            doc.add(new Paragraph(
                    "Paciente: " + c.getNombrePaciente() + "\n" +
                    "Fecha: " + c.getFecha() + " Hora: " + c.getHora() + "\n" +
                    "Diagnóstico: " + c.getDiagnostico() + "\n" +
                    "Tratamiento: " + c.getTratamiento() + "\n" +
                    "Observaciones: " + c.getObservaciones() + "\n\n"
            ));
        }

        doc.close();
    }
}
