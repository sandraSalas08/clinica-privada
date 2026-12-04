package pe.edu.servlet.Recepcionista;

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
import pe.edu.dao.CitaDAO;

@WebServlet(name = "RecepcionistaHomeServlet", urlPatterns = {"/recepcionista/home"})
public class RecepcionistaHomeServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("rol") == null) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }
        String rol = (String) session.getAttribute("rol");
        if (!"RECEPCIONISTA".equals(rol) && !"ADMIN".equals(rol)) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return;
        }

        try (Connection con = new Conexion().conecta()) {
            CitaDAO dao = new CitaDAO(con);
            List<Map<String,Object>> citasHoy = dao.citasHoyRecepcion();

            long pendientesEfectivo = citasHoy.stream()
                .filter(r -> "Efectivo-Pendiente".equals(r.get("metodoPago"))).count();
            long citasTotalHoy = citasHoy.size();
            long yaAtendidas = citasHoy.stream()
                .filter(r -> "Pagado".equals(r.get("pagoEstado"))).count();

            request.setAttribute("citasHoy",          citasHoy);
            request.setAttribute("totalHoy",          citasTotalHoy);
            request.setAttribute("pendientesEfectivo", pendientesEfectivo);
            request.setAttribute("yaAtendidas",        yaAtendidas);
        } catch (Exception e) {
            getServletContext().log("Error al cargar el panel de recepción", e);
            request.setAttribute("panelError", Boolean.TRUE);
        }

        request.getRequestDispatcher("/recepcionista/homeRecepcionista.jsp").forward(request, response);
    }
}
