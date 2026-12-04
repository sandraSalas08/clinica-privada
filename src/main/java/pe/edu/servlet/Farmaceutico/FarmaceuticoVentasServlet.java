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
import pe.edu.clases.Paciente;
import pe.edu.conexion.Conexion;
import pe.edu.dao.ComprobanteDAO;
import pe.edu.dao.PacienteDAO;
import pe.edu.dao.RecetaDAO;
import pe.edu.dao.VentaDAO;

/** Ventas/recetas del farmaceutico, en su propia URL (ver
 *  FarmaceuticoMedicamentosServlet para el motivo del cambio). La venta
 *  directa (sin receta) tiene su propio panel: FarmaceuticoVentaDirectaServlet. */
@WebServlet(name = "FarmaceuticoVentasServlet", urlPatterns = {"/farmaceutico/ventas"})
public class FarmaceuticoVentasServlet extends HttpServlet {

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
            RecetaDAO recetaDAO = new RecetaDAO(con);
            VentaDAO ventaDAO = new VentaDAO(con);

            List<Map<String, Object>> pendientes = recetaDAO.listarPendientes();
            List<Map<String, Object>> ventas = ventaDAO.listarVentas(
                request.getParameter("fechaDesde"),
                request.getParameter("fechaHasta")
            );

            request.setAttribute("recetasPendientes", pendientes);
            request.setAttribute("listaVentas", ventas);
            request.getRequestDispatcher("/farmaceutico/ventas.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        Object rol = (session != null) ? session.getAttribute("rol") : null;
        if (session == null || !"FARMACEUTICO".equals(rol)) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        String action = request.getParameter("action");

        try (Connection con = new Conexion().conecta()) {

            if ("vender".equals(action)) {
                VentaDAO ventaDAO = new VentaDAO(con);
                int idPaciente = Integer.parseInt(request.getParameter("idPaciente"));
                int idVenta = ventaDAO.registrarVenta(
                    Integer.parseInt(request.getParameter("idReceta")),
                    idPaciente,
                    request.getParameter("metodoPago")
                );

                // Antes el comprobante de una venta por receta era un paso
                // manual aparte (boton "Comprobante" en el historial) que
                // facilmente se olvidaba. Ahora se emite automaticamente
                // como boleta con el DNI del paciente en el mismo momento
                // de despachar — sin pedirle datos extra al farmaceutico.
                if (idVenta > 0) {
                    Paciente paciente = new PacienteDAO(con).buscarPorId(idPaciente);
                    String dni = paciente != null ? paciente.getDni() : null;
                    new ComprobanteDAO(con).generar(idVenta, "BOLETA", dni, null);
                }
            }

            response.sendRedirect(request.getContextPath() + "/farmaceutico/ventas?msg=ok");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/farmaceutico/ventas?msg=error");
        }
    }
}
