package pe.edu.servlet.Recepcionista;

import java.io.IOException;
import java.sql.Connection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.conexion.Conexion;
import pe.edu.dao.CitaDAO;
import pe.edu.dao.ComprobanteDAO;

@WebServlet(name = "PagoCitaRecepcionServlet", urlPatterns = {"/recepcionista/confirmarPago"})
public class PagoCitaRecepcionServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        String rol = session != null ? (String) session.getAttribute("rol") : null;
        if (!"RECEPCIONISTA".equals(rol) && !"ADMIN".equals(rol)) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return;
        }

        int idCita = Integer.parseInt(request.getParameter("idCita"));
        String tipo = request.getParameter("tipo");
        String rucDni = request.getParameter("rucDni");
        String razonSocial = request.getParameter("razonSocial");
        String direccionCliente = request.getParameter("direccionCliente");

        try (Connection con = new Conexion().conecta()) {
            new CitaDAO(con).confirmarPago(idCita, "Efectivo");

            // Antes cobrar en efectivo solo marcaba el pago como listo, sin
            // emitir ningun comprobante formal (boleta/factura) — a
            // diferencia de farmacia, que si lo pedia. Si la recepcionista
            // completo estos datos, se genera igual que en farmacia.
            if (tipo != null && !tipo.isBlank() && rucDni != null && !rucDni.isBlank()) {
                new ComprobanteDAO(con).generarParaCita(idCita, tipo, rucDni, razonSocial, direccionCliente);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        // Antes siempre volvia al Panel Principal, aunque se cobrara desde
        // "Gestion de Citas" — perdiendo el filtro de fechas que se tenia.
        String redirect = request.getParameter("redirect");
        // Solo se permite volver dentro del propio panel de recepcion (evita
        // que alguien arme un link con "redirect" apuntando a otro sitio).
        if (redirect == null || !redirect.startsWith("/recepcionista/")) redirect = "/recepcionista/home";
        response.sendRedirect(request.getContextPath() + redirect + "?msg=ok");
    }
}
