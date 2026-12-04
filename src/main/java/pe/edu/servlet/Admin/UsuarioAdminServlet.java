package pe.edu.servlet.Admin;

import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.Administrador;
import pe.edu.conexion.Conexion;
import pe.edu.dao.AdminDAO;
import pe.edu.dao.UsuarioDAO;
import java.sql.Connection;

@WebServlet(name = "UsuarioAdminServlet", urlPatterns = {"/admin/gestionAdministradores"})
public class UsuarioAdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String action = request.getParameter("action");

        try (Connection con = new Conexion().conecta()) {
            AdminDAO dao = new AdminDAO(con);

            if ("nuevo".equals(action)) {
                request.getRequestDispatcher("/admin/adminAddEdit.jsp").forward(request, response);
                return;
            }

            // El listado independiente (gestionarAdministradores.jsp) quedo
            // reemplazado por la pestaña "Administradores" del panel unificado.
            response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=administrador");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/homeAdmin");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String action = request.getParameter("action");

        try (Connection con = new Conexion().conecta()) {
            AdminDAO dao = new AdminDAO(con);

            if ("insertar".equals(action)) {
                String nombre   = request.getParameter("nombre");
                String email    = request.getParameter("email");
                String password = request.getParameter("password");
                String dni      = request.getParameter("dni");

                String dniOwner = new UsuarioDAO(con).verificarDniDisponible(dni, 0);
                if (dniOwner != null) {
                    response.sendRedirect(request.getContextPath() + "/admin/gestionAdministradores?action=nuevo&msg=dni_duplicado&dniOwner="
                            + java.net.URLEncoder.encode(dniOwner, "UTF-8"));
                    return;
                }

                boolean ok = dao.insertarAdmin(nombre, email, password, dni);
                response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=administrador&msg=" + (ok ? "ok" : "error"));

            } else if ("eliminar".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                // Un admin no puede desactivar su propia cuenta — se quedaria
                // sin forma de revertirlo (nadie mas podria reactivarlo).
                Integer idUsuarioSesion = (Integer) session.getAttribute("idUsuario");
                if (idUsuarioSesion != null && idUsuarioSesion == id) {
                    response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=administrador&msg=auto_desactivar");
                    return;
                }
                dao.desactivar(id);
                response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=administrador&msg=desactivado");

            } else if ("reactivar".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                dao.reactivar(id);
                response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=administrador&msg=reactivado");

            } else {
                response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=administrador");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=administrador&msg=error");
        }
    }
}
