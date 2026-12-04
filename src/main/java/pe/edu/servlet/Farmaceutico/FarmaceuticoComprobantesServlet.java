package pe.edu.servlet.Farmaceutico;

import java.io.IOException;
import java.sql.Connection;
import java.util.List;
import java.util.Map;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.conexion.Conexion;
import pe.edu.dao.ComprobanteDAO;

/** Comprobantes del farmaceutico, en su propia URL (ver
 *  FarmaceuticoMedicamentosServlet para el motivo del cambio). */
@WebServlet(name = "FarmaceuticoComprobantesServlet", urlPatterns = {"/farmaceutico/comprobantes"})
public class FarmaceuticoComprobantesServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        Object rol = (session != null) ? session.getAttribute("rol") : null;
        if (session == null || !"FARMACEUTICO".equals(rol)) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        try (Connection con = new Conexion().conecta()) {
            ComprobanteDAO dao = new ComprobanteDAO(con);

            String fechaDesde = request.getParameter("fechaInicio");
            String fechaHasta = request.getParameter("fechaFin");
            List<Map<String, Object>> lista = dao.listarComprobantes(fechaDesde, fechaHasta);

            request.setAttribute("listaComprobantes", lista);
            request.getRequestDispatcher("/farmaceutico/comprobantes.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
