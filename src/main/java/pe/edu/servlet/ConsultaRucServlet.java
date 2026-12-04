package pe.edu.servlet;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.util.Set;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.conexion.Conexion;
import pe.edu.dao.ConfiguracionDAO;
import pe.edu.service.ConsultaRucService;
import pe.edu.service.ConsultaRucService.ResultadoRuc;

/** Autocompleta la razón social al emitir una factura (RUC del cliente),
 *  usando la consulta RUC gratuita de decolecta.com — antes ese campo era
 *  texto libre, sin ninguna forma de validar que el RUC existiera de
 *  verdad o que el nombre fuera el real. */
@WebServlet(name = "ConsultaRucServlet", urlPatterns = {"/consultaRuc"})
public class ConsultaRucServlet extends HttpServlet {

    private static final Set<String> ROLES_PERMITIDOS = Set.of("ADMIN", "RECEPCIONISTA", "FARMACEUTICO");
    private final ConsultaRucService servicio = new ConsultaRucService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String rol = session != null ? (String) session.getAttribute("rol") : null;
        response.setContentType("application/json;charset=UTF-8");

        if (session == null || !ROLES_PERMITIDOS.contains(rol)) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            escribir(response, "{\"ok\":false,\"mensaje\":\"No autorizado.\"}");
            return;
        }

        String ruc = request.getParameter("ruc");

        try (Connection con = new Conexion().conecta()) {
            String token = new ConfiguracionDAO(con).obtener("apiRucToken", "");
            ResultadoRuc resultado = servicio.consultar(ruc, token);

            if (resultado.ok) {
                escribir(response, "{\"ok\":true,\"razonSocial\":\"" + escapar(resultado.razonSocial)
                        + "\",\"estado\":\"" + escapar(resultado.estado)
                        + "\",\"direccion\":\"" + escapar(resultado.direccion) + "\"}");
            } else {
                escribir(response, "{\"ok\":false,\"mensaje\":\"" + escapar(resultado.mensaje) + "\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            escribir(response, "{\"ok\":false,\"mensaje\":\"Error interno al consultar el RUC.\"}");
        }
    }

    private void escribir(HttpServletResponse response, String json) throws IOException {
        try (PrintWriter out = response.getWriter()) {
            out.print(json);
        }
    }

    private String escapar(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
