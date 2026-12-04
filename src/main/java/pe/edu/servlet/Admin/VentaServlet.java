package pe.edu.servlet.Admin;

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
import pe.edu.dao.RecetaDAO;
import pe.edu.dao.VentaDAO;

@WebServlet(name = "VentaServlet", urlPatterns = {"/admin/ventas"})
public class VentaServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        Object rol = (session != null) ? session.getAttribute("rol") : null;
        // El farmaceutico ahora tiene su propia pantalla en
        // /farmaceutico/ventas — esta sigue siendo exclusiva de Admin.
        if (session == null || !"ADMIN".equals(rol)) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        try (Connection con = new Conexion().conecta()) {
            RecetaDAO recetaDAO = new RecetaDAO(con);
            VentaDAO ventaDAO = new VentaDAO(con);

            List<Map<String, Object>> pendientes = recetaDAO.listarPendientes();
            List<Map<String, Object>> ventas = ventaDAO.listarVentas(
                request.getParameter("fechaDesde"),
                request.getParameter("fechaHasta")
            );

            request.setAttribute("recetasPendientes", pendientes);
            request.setAttribute("listaVentas", ventas);
            request.getRequestDispatcher("/admin/ventas.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        Object rol = (session != null) ? session.getAttribute("rol") : null;
        // El farmaceutico ahora tiene su propia pantalla en
        // /farmaceutico/ventas — esta sigue siendo exclusiva de Admin.
        if (session == null || !"ADMIN".equals(rol)) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        String action = request.getParameter("action");

        try (Connection con = new Conexion().conecta()) {

            if ("vender".equals(action)) {
                VentaDAO ventaDAO = new VentaDAO(con);
                ventaDAO.registrarVenta(
                    Integer.parseInt(request.getParameter("idReceta")),
                    Integer.parseInt(request.getParameter("idPaciente")),
                    request.getParameter("metodoPago")
                );
            }

            else if ("comprobante".equals(action)) {
                ComprobanteDAO compDAO = new ComprobanteDAO(con);
                compDAO.generar(
                    Integer.parseInt(request.getParameter("idVenta")),
                    request.getParameter("tipo"),
                    request.getParameter("rucDni"),
                    request.getParameter("razonSocial"),
                    request.getParameter("direccionCliente")
                );
                response.sendRedirect(request.getContextPath() + "/admin/comprobantes");
                return;
            }

            response.sendRedirect(request.getContextPath() + "/admin/ventas?msg=ok");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/ventas?msg=error");
        }
    }
}
