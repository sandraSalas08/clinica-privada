package pe.edu.servlet.Admin;

import com.itextpdf.text.BaseColor;
import com.itextpdf.text.Document;
import com.itextpdf.text.Element;
import com.itextpdf.text.Font;
import com.itextpdf.text.FontFactory;
import com.itextpdf.text.PageSize;
import com.itextpdf.text.Paragraph;
import com.itextpdf.text.pdf.PdfPCell;
import com.itextpdf.text.pdf.PdfPTable;
import com.itextpdf.text.pdf.PdfWriter;
import java.io.IOException;
import java.sql.Connection;
import java.util.Map;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.conexion.Conexion;
import pe.edu.dao.ComprobanteDAO;
import pe.edu.dao.ConfiguracionDAO;

/** Genera el PDF de un comprobante (boleta/factura) individual, con el
 *  encabezado de la clinica (nombre/RUC/direccion/telefono) tomado de
 *  Configuracion — antes esos 4 campos del panel de Configuracion no se
 *  usaban en ningun lado del sistema. */
@WebServlet(name = "ComprobantePdfServlet", urlPatterns = {"/ComprobantePdfServlet"})
public class ComprobantePdfServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String rol = (session != null) ? (String) session.getAttribute("rol") : null;
        if (session == null || !("ADMIN".equals(rol) || "FARMACEUTICO".equals(rol))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        int idComprobante;
        try {
            idComprobante = Integer.parseInt(request.getParameter("id"));
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/error.jsp");
            return;
        }

        try (Connection con = new Conexion().conecta()) {
            Map<String, Object> c = new ComprobanteDAO(con).buscarPorId(idComprobante);
            if (c == null) {
                response.sendRedirect(request.getContextPath() + "/error.jsp");
                return;
            }

            ConfiguracionDAO configDao = new ConfiguracionDAO(con);
            String nombreClinica = configDao.obtener("nombreClinica", "Clínica UPN");
            String rucClinica = configDao.obtener("rucClinica", "-");
            String direccionClinica = configDao.obtener("direccionClinica", "-");
            String telefonoClinica = configDao.obtener("telefonoClinica", "-");

            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition",
                    "attachment; filename=" + c.get("numeroComprobante") + ".pdf");

            Document doc = new Document(PageSize.A4, 40, 40, 50, 40);
            PdfWriter.getInstance(doc, response.getOutputStream());
            doc.open();

            Font fTitulo = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 16, new BaseColor(13, 31, 60));
            Font fSub = FontFactory.getFont(FontFactory.HELVETICA, 10, BaseColor.DARK_GRAY);
            Font fLabel = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 10);
            Font fValor = FontFactory.getFont(FontFactory.HELVETICA, 10);
            Font fTotal = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 13, new BaseColor(13, 31, 60));

            Paragraph titulo = new Paragraph(nombreClinica, fTitulo);
            titulo.setAlignment(Element.ALIGN_CENTER);
            doc.add(titulo);

            Paragraph datosClinica = new Paragraph(
                    "RUC: " + rucClinica + "  |  " + direccionClinica + "  |  Tel: " + telefonoClinica, fSub);
            datosClinica.setAlignment(Element.ALIGN_CENTER);
            datosClinica.setSpacingAfter(20);
            doc.add(datosClinica);

            String tipo = String.valueOf(c.get("tipoComprobante"));
            Paragraph tipoComprobante = new Paragraph(tipo + " ELECTRÓNICA " + c.get("numeroComprobante"), fLabel);
            tipoComprobante.setAlignment(Element.ALIGN_CENTER);
            tipoComprobante.setSpacingAfter(20);
            doc.add(tipoComprobante);

            PdfPTable datos = new PdfPTable(2);
            datos.setWidthPercentage(100);
            datos.setSpacingAfter(15);
            agregarFila(datos, "Fecha de emisión:", String.valueOf(c.get("fecha")), fLabel, fValor);
            agregarFila(datos, "Cliente:", String.valueOf(c.get("nombrePaciente")), fLabel, fValor);
            agregarFila(datos, "RUC/DNI:", String.valueOf(c.get("rucDni")), fLabel, fValor);
            agregarFila(datos, "Razón social:", String.valueOf(c.get("razonSocial")), fLabel, fValor);
            agregarFila(datos, "Forma de pago:", String.valueOf(c.get("metodoPago")), fLabel, fValor);
            agregarFila(datos, "Estado:", String.valueOf(c.get("estado")), fLabel, fValor);
            doc.add(datos);

            String concepto;
            Integer idCita = (Integer) c.get("idCita");
            if (idCita != null && idCita > 0) {
                concepto = "Consulta médica (" + c.get("tipoCita") + ")"
                        + (c.get("nombreMedico") != null ? " — Dr(a). " + c.get("nombreMedico") : "");
            } else {
                concepto = "Venta de productos de farmacia";
            }

            PdfPTable tablaConcepto = new PdfPTable(new float[]{4, 1});
            tablaConcepto.setWidthPercentage(100);
            tablaConcepto.setSpacingAfter(15);
            tablaConcepto.addCell(celda("Descripción", fLabel, true));
            tablaConcepto.addCell(celda("Importe", fLabel, true));
            tablaConcepto.addCell(celda(concepto, fValor, false));
            tablaConcepto.addCell(celda("S/ " + String.format("%.2f", (Double) c.get("subtotal")), fValor, false));
            doc.add(tablaConcepto);

            PdfPTable totales = new PdfPTable(2);
            totales.setWidthPercentage(45);
            totales.setHorizontalAlignment(Element.ALIGN_RIGHT);
            agregarFila(totales, "Subtotal:", "S/ " + String.format("%.2f", (Double) c.get("subtotal")), fLabel, fValor);
            agregarFila(totales, "IGV (18%):", "S/ " + String.format("%.2f", (Double) c.get("igv")), fLabel, fValor);
            PdfPCell lblTotal = new PdfPCell(new com.itextpdf.text.Phrase("TOTAL:", fTotal));
            lblTotal.setBorder(0);
            PdfPCell valTotal = new PdfPCell(new com.itextpdf.text.Phrase("S/ " + String.format("%.2f", (Double) c.get("total")), fTotal));
            valTotal.setBorder(0);
            totales.addCell(lblTotal);
            totales.addCell(valTotal);
            doc.add(totales);

            Paragraph pie = new Paragraph("\n\nDocumento generado por el sistema — Clínica UPN", fSub);
            pie.setAlignment(Element.ALIGN_CENTER);
            pie.setSpacingBefore(30);
            doc.add(pie);

            doc.close();

        } catch (Exception e) {
            e.printStackTrace();
            try {
                response.sendRedirect(request.getContextPath() + "/error.jsp");
            } catch (IOException ignored) {
            }
        }
    }

    private void agregarFila(PdfPTable tabla, String label, String valor, Font fLabel, Font fValor) {
        PdfPCell c1 = new PdfPCell(new com.itextpdf.text.Phrase(label, fLabel));
        c1.setBorder(0);
        c1.setPaddingBottom(4);
        PdfPCell c2 = new PdfPCell(new com.itextpdf.text.Phrase(valor, fValor));
        c2.setBorder(0);
        c2.setPaddingBottom(4);
        tabla.addCell(c1);
        tabla.addCell(c2);
    }

    private PdfPCell celda(String texto, Font font, boolean encabezado) {
        PdfPCell cell = new PdfPCell(new com.itextpdf.text.Phrase(texto, font));
        cell.setPadding(6);
        if (encabezado) {
            cell.setBackgroundColor(new BaseColor(13, 31, 60));
            cell.setPhrase(new com.itextpdf.text.Phrase(texto, FontFactory.getFont(FontFactory.HELVETICA_BOLD, 10, BaseColor.WHITE)));
        }
        return cell;
    }
}
