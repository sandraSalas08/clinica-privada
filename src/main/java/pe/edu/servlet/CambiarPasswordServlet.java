package pe.edu.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import pe.edu.conexion.Conexion;
import pe.edu.dao.UsuarioDAO;

import java.io.IOException;
import java.sql.Connection;

@WebServlet(name = "CambiarPasswordServlet", urlPatterns = {"/CambiarPasswordServlet"})
public class CambiarPasswordServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        // Solo mostrar la página (la seguridad la maneja el JSP)
        req.getRequestDispatcher("/cambiarPassword.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session  = req.getSession(false);
        String redirect      = req.getContextPath() + "/CambiarPasswordServlet";

        if (session == null || session.getAttribute("idUsuario") == null) {
            resp.sendRedirect(req.getContextPath() + "/loginServlet");
            return;
        }

        int    idUsuario          = (int)    session.getAttribute("idUsuario");
        String passwordActual     = req.getParameter("passwordActual");
        String passwordNueva      = req.getParameter("passwordNueva");
        String passwordConfirmar  = req.getParameter("passwordConfirmar");

        // ── Validaciones básicas ──────────────────────────────────────────
        if (passwordNueva == null || passwordNueva.length() < 6) {
            resp.sendRedirect(redirect + "?msg=corta");
            return;
        }
        if (!passwordNueva.equals(passwordConfirmar)) {
            resp.sendRedirect(redirect + "?msg=no_coinciden");
            return;
        }

        // ── Verificar contraseña actual y actualizar ──────────────────────
        try (Connection con = new Conexion().conecta()) {
            UsuarioDAO dao = new UsuarioDAO(con);

            // Verificar contraseña actual (usa el mismo login sin email)
            boolean actualCorrecta = dao.verificarPassword(idUsuario, passwordActual);
            if (!actualCorrecta) {
                resp.sendRedirect(redirect + "?msg=error_actual");
                return;
            }

            boolean ok = dao.actualizarPassword(idUsuario, passwordNueva);
            resp.sendRedirect(redirect + "?msg=" + (ok ? "ok" : "error"));

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(redirect + "?msg=error");
        }
    }
}
