package pe.edu.servlet.Admin;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

/** La pantalla de Estadisticas se fusiono dentro del Dashboard (compartian
 *  la mitad de sus indicadores). Este servlet se conserva solo para no
 *  romper marcadores/enlaces viejos a /admin/estadisticas. */
@WebServlet(name = "EstadisticasAdminServlet", urlPatterns = {"/admin/estadisticas"})
public class EstadisticasAdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
    }
}
