package pe.edu.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.util.Map;
import java.util.Set;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.conexion.Conexion;
import pe.edu.dao.ComprobanteDAO;
import pe.edu.dao.ConfiguracionDAO;
import pe.edu.service.EmisionSunatService;

/** Descarga el PDF oficial que genera la propia APISUNAT para un
 *  comprobante ya emitido (distinto del PDF propio de la app, ver
 *  ComprobantePdfServlet) — solo funciona si ese comprobante ya se emitio
 *  correctamente ante SUNAT (sunatDocumentId no nulo). */
@WebServlet(name = "SunatPdfServlet", urlPatterns = {"/sunatPdf"})
public class SunatPdfServlet extends HttpServlet {

    private static final Set<String> ROLES_PERMITIDOS = Set.of("ADMIN", "RECEPCIONISTA", "FARMACEUTICO");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String rol = (session != null) ? (String) session.getAttribute("rol") : null;
        if (session == null || !ROLES_PERMITIDOS.contains(rol)) {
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
            Map<String, Object> datos = new ComprobanteDAO(con).obtenerDatosSunat(idComprobante);
            String documentId = datos != null ? (String) datos.get("sunatDocumentId") : null;

            if (documentId == null || documentId.isBlank()) {
                response.sendRedirect(request.getContextPath() + "/error.jsp");
                return;
            }

            String rucEmisor = new ConfiguracionDAO(con).obtener("rucClinica", "");
            String tipoCode = "FACTURA".equalsIgnoreCase((String) datos.get("tipoComprobante")) ? "01" : "03";
            String serie = (String) datos.get("serie");
            int numero = (Integer) datos.get("numero");
            String fileName = rucEmisor + "-" + tipoCode + "-" + serie + "-" + String.format("%08d", numero);

            byte[] pdf = new EmisionSunatService().obtenerPdf(documentId, fileName, "A4");
            if (pdf == null) {
                response.sendRedirect(request.getContextPath() + "/error.jsp");
                return;
            }

            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition", "inline; filename=\"" + fileName + "-sunat.pdf\"");
            response.getOutputStream().write(pdf);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/error.jsp");
        }
    }
}
