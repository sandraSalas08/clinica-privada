package pe.edu.servlet.Farmaceutico;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.util.ArrayList;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.Paciente;
import pe.edu.conexion.Conexion;
import pe.edu.dao.ComprobanteDAO;
import pe.edu.dao.MedicamentoDAO;
import pe.edu.dao.PacienteDAO;
import pe.edu.dao.VentaDAO;

/**
 * Panel propio de Venta Directa (mostrador, sin receta): el farmaceutico
 * busca al paciente por DNI y despacha medicamentos de venta libre, sin
 * necesidad de una receta medica de por medio. Separado de
 * /farmaceutico/ventas (que gestiona recetas pendientes e historial), a
 * pedido explicito para que sea su propio panel.
 */
@WebServlet(name = "FarmaceuticoVentaDirectaServlet", urlPatterns = {"/farmaceutico/ventaDirecta"})
public class FarmaceuticoVentaDirectaServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        Object rol = (session != null) ? session.getAttribute("rol") : null;
        if (session == null || !"FARMACEUTICO".equals(rol)) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        if ("buscarDni".equals(request.getParameter("action"))) {
            buscarPacientePorDniJson(request, response);
            return;
        }

        try (Connection con = new Conexion().conecta()) {
            request.setAttribute("listaMedicamentos", new MedicamentoDAO(con).listarMedicamentos());
            request.getRequestDispatcher("/farmaceutico/ventaDirecta.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private void buscarPacientePorDniJson(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String dni = request.getParameter("dni");
        response.setContentType("application/json;charset=UTF-8");
        try (Connection con = new Conexion().conecta(); PrintWriter out = response.getWriter()) {
            Paciente p = (dni != null && dni.trim().length() >= 6) ? new PacienteDAO(con).buscarPorDni(dni.trim()) : null;
            if (p == null) {
                out.print("{\"encontrado\":false}");
            } else {
                out.print("{\"encontrado\":true,\"idPaciente\":" + p.getIdPaciente()
                        + ",\"nombre\":\"" + (p.getNombre() != null ? p.getNombre().replace("\"", "") : "") + "\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            try (PrintWriter out = response.getWriter()) {
                out.print("{\"encontrado\":false}");
            }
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

            // Emitir el comprobante (boleta/factura) de la venta recien
            // registrada, sin salir de este panel.
            if ("comprobante".equals(action)) {
                new ComprobanteDAO(con).generar(
                    Integer.parseInt(request.getParameter("idVenta")),
                    request.getParameter("tipo"),
                    request.getParameter("rucDni"),
                    request.getParameter("razonSocial"),
                    request.getParameter("direccionCliente")
                );
                response.sendRedirect(request.getContextPath() + "/farmaceutico/comprobantes");
                return;
            }

            int idPaciente = Integer.parseInt(request.getParameter("idPaciente"));
            String metodoPago = request.getParameter("metodoPago");
            String[] idsMed = request.getParameterValues("idMedicamento");
            String[] cants = request.getParameterValues("cantidad");

            if (idsMed == null || idsMed.length == 0) {
                response.sendRedirect(request.getContextPath() + "/farmaceutico/ventaDirecta?msg=error");
                return;
            }

            List<Integer> idMedicamentos = new ArrayList<>();
            List<Integer> cantidades = new ArrayList<>();
            for (int i = 0; i < idsMed.length; i++) {
                if (idsMed[i] == null || idsMed[i].isBlank()) continue;
                idMedicamentos.add(Integer.parseInt(idsMed[i]));
                cantidades.add(Integer.parseInt(cants[i]));
            }

            int idVenta = new VentaDAO(con).registrarVentaDirecta(idPaciente, metodoPago, idMedicamentos, cantidades);
            // Antes la venta quedaba registrada pero sin ninguna forma directa
            // de emitir su comprobante (boleta/factura) — el farmaceutico
            // tenia que acordarse de ir a "Recetas / Ventas" a buscarla. Se
            // pasa el idVenta para poder generarlo de una vez aqui mismo.
            response.sendRedirect(request.getContextPath() + "/farmaceutico/ventaDirecta?msg=ok&idVenta=" + idVenta);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/farmaceutico/ventaDirecta?msg=error");
        }
    }
}
