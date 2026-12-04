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
import pe.edu.dao.RegistroHorasDAO;

@WebServlet(name = "RegistroHorasAdminServlet", urlPatterns = {"/admin/registroHoras"})
public class RegistroHorasAdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        try (Connection con = new Conexion().conecta()) {
            RegistroHorasDAO dao = new RegistroHorasDAO(con);

            List<Map<String, Object>> resumen = dao.resumenHoras();
            request.setAttribute("resumenHoras", resumen);
            request.getRequestDispatcher("/admin/registroHorasAdmin.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
