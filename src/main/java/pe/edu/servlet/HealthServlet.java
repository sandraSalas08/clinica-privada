package pe.edu.servlet;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;
import pe.edu.conexion.Conexion;

/** Health endpoints for a load balancer or process supervisor. */
@WebServlet(name = "HealthServlet", urlPatterns = {"/health/live", "/health/ready"})
public final class HealthServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");
        response.setHeader("X-Content-Type-Options", "nosniff");

        if (request.getServletPath().endsWith("/live")) {
            response.setStatus(HttpServletResponse.SC_OK);
            response.getWriter().write("{\"status\":\"UP\"}");
            return;
        }

        try (Connection connection = new Conexion().conecta()) {
            if (connection != null && connection.isValid(3)) {
                response.setStatus(HttpServletResponse.SC_OK);
                response.getWriter().write("{\"status\":\"READY\",\"database\":\"UP\"}");
                return;
            }
        } catch (SQLException e) {
            getServletContext().log("Readiness check failed (SQLState=" + e.getSQLState() + ").");
        }

        response.setStatus(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
        response.getWriter().write("{\"status\":\"NOT_READY\",\"database\":\"DOWN\"}");
    }
}
