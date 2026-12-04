package pe.edu.servlet.Paciente;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.conexion.Conexion;

@WebServlet(name = "MisPagosServlet", urlPatterns = {"/paciente/misPagos"})
public class MisPagosServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("idPaciente") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        int idPaciente = (int) session.getAttribute("idPaciente");

        // Antes solo se mostraban los comprobantes de farmacia (venta de
        // medicamentos). El pago de una cita (consulta) se guarda en la
        // tabla "pago", un sistema totalmente separado, asi que nunca
        // aparecia aqui aunque el paciente ya hubiera pagado su consulta.
        //
        // Ademas, la venta de farmacia solo aparecia si el farmaceutico ya
        // habia generado el comprobante (boleta/factura) — una venta recien
        // registrada (sin comprobante todavia) quedaba invisible aunque el
        // paciente ya hubiera pagado. Se cambia a LEFT JOIN desde venta para
        // que se vea de inmediato, con datos genericos hasta que se emita
        // el comprobante formal.
        // El divisor de IGV ya no queda fijo en 1.18 — se lee de
        // configuracion.igvPorcentaje (con 18 como respaldo si faltara la fila).
        String sqlDivisorIgv = "(1 + COALESCE((SELECT CAST(valor AS DECIMAL(5,2)) FROM configuracion WHERE clave = 'igvPorcentaje'), 18) / 100)";

        String sql = "SELECT COALESCE(c.tipoComprobante, 'Farmacia') AS tipoComprobante, "
                   + "COALESCE(CONCAT(c.serie, '-', LPAD(c.numero, 8, '0')), CONCAT('VENTA-', v.idVenta)) AS numeroComprobante, "
                   + "COALESCE(c.subtotal, ROUND(v.total / " + sqlDivisorIgv + ", 2)) AS subtotal, "
                   + "COALESCE(c.igv, ROUND(v.total - v.total / " + sqlDivisorIgv + ", 2)) AS igv, "
                   + "COALESCE(c.total, v.total) AS total, "
                   + "DATE(v.fecha) AS fecha, COALESCE(c.estado, 'Pagado') AS estado, v.metodoPago, NULL AS tipoAtencion, "
                   + "(SELECT GROUP_CONCAT(m.nombre SEPARATOR ', ') FROM detalleventa dv "
                   + " JOIN medicamento m ON dv.idMedicamento = m.idMedicamento WHERE dv.idVenta = v.idVenta) AS medicamento "
                   + "FROM venta v "
                   + "LEFT JOIN comprobante c ON c.idVenta = v.idVenta "
                   + "WHERE v.idPaciente = ? "
                   + "UNION ALL "
                   // El pago de una cita ahora tambien puede tener su propio
                   // comprobante (boleta/factura) si la recepcionista lo
                   // genero al cobrar — antes esto no existia y siempre se
                   // mostraba el numero generico "CITA-x".
                   + "SELECT COALESCE(cc.tipoComprobante, 'Cita') AS tipoComprobante, "
                   + "COALESCE(CONCAT(cc.serie, '-', LPAD(cc.numero, 8, '0')), CONCAT('CITA-', p.idCita)) AS numeroComprobante, "
                   + "COALESCE(cc.subtotal, ROUND(p.monto / " + sqlDivisorIgv + ", 2)) AS subtotal, "
                   + "COALESCE(cc.igv, ROUND(p.monto - p.monto / " + sqlDivisorIgv + ", 2)) AS igv, "
                   + "COALESCE(cc.total, p.monto) AS total, "
                   + "ci.fecha AS fecha, p.estado AS estado, p.metodoPago, ci.tipoCita AS tipoAtencion, "
                   + "NULL AS medicamento "
                   + "FROM pago p "
                   + "JOIN cita ci ON p.idCita = ci.idCita "
                   + "LEFT JOIN comprobante cc ON cc.idCita = ci.idCita "
                   + "WHERE ci.idPaciente = ? "
                   + "ORDER BY fecha DESC";

        List<Map<String, Object>> lista = new ArrayList<>();
        try (Connection con = new Conexion().conecta();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPaciente);
            ps.setInt(2, idPaciente);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("tipoComprobante",   rs.getString("tipoComprobante"));
                    row.put("numeroComprobante",  rs.getString("numeroComprobante"));
                    row.put("subtotal",           rs.getDouble("subtotal"));
                    row.put("igv",                rs.getDouble("igv"));
                    row.put("total",              rs.getDouble("total"));
                    row.put("fecha",              rs.getString("fecha"));
                    row.put("estado",             rs.getString("estado"));
                    row.put("metodoPago",         rs.getString("metodoPago"));
                    row.put("tipoAtencion",       rs.getString("tipoAtencion"));
                    row.put("medicamento",        rs.getString("medicamento"));
                    lista.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        request.setAttribute("listaPagos", lista);
        request.getRequestDispatcher("/paciente/misPagosPaciente.jsp").forward(request, response);
    }
}
