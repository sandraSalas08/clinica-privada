package pe.edu.servlet.Farmaceutico;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.conexion.Conexion;

@WebServlet(name = "FarmaceuticoHomeServlet", urlPatterns = {"/farmaceutico/home"})
public class FarmaceuticoHomeServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        String rol = session != null ? (String) session.getAttribute("rol") : null;
        if (!"FARMACEUTICO".equals(rol) && !"ADMIN".equals(rol)) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return;
        }

        try (Connection con = new Conexion().conecta()) {
            int totalMeds  = contar(con, "SELECT COUNT(*) FROM medicamento WHERE activo=1");
            int stockBajo  = contar(con, "SELECT COUNT(*) FROM medicamento WHERE stock < 10 AND activo=1");
            int recetasPend = contar(con, "SELECT COUNT(*) FROM receta WHERE estado='Pendiente'");
            int ventasHoy  = contar(con, "SELECT COUNT(*) FROM venta WHERE DATE(fecha)=CURDATE()");
            int lotesPorVencer = contar(con,
                "SELECT COUNT(*) FROM lotemedicamento WHERE fechaVencimiento <= DATE_ADD(CURDATE(), INTERVAL 30 DAY) AND cantidad > 0");

            request.setAttribute("totalMeds",   totalMeds);
            request.setAttribute("stockBajo",   stockBajo);
            request.setAttribute("recetasPend", recetasPend);
            request.setAttribute("ventasHoy",   ventasHoy);
            request.setAttribute("lotesPorVencer", lotesPorVencer);
        } catch (Exception e) {
            getServletContext().log("Error al cargar el panel de farmacia", e);
            request.setAttribute("panelError", Boolean.TRUE);
        }

        request.getRequestDispatcher("/farmaceutico/homeFarmaceutico.jsp").forward(request, response);
    }

    private int contar(Connection con, String sql) throws Exception {
        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }
}
