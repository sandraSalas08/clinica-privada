package pe.edu.servlet.Admin;

import java.io.IOException;
import java.sql.Connection;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.Enfermero;
import pe.edu.conexion.Conexion;
import pe.edu.dao.EnfermeroDAO;
import pe.edu.dao.UsuarioDAO;

@WebServlet(name = "EnfermeroAdminServlet", urlPatterns = {"/admin/gestionEnfermeros"})
public class EnfermeroAdminServlet extends HttpServlet {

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
            EnfermeroDAO dao = new EnfermeroDAO(con);

            if ("nuevo".equals(action)) {
                request.getRequestDispatcher("/admin/enfermeroAddEdit.jsp").forward(request, response);
                return;
            }

            // El listado independiente (gestionarEnfermeros.jsp) quedo
            // reemplazado por la pestaña "Enfermeros" del panel unificado.
            response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=enfermero");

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
            EnfermeroDAO dao = new EnfermeroDAO(con);

            if ("insertar".equals(action)) {
                String nombre   = request.getParameter("nombre");
                String email    = request.getParameter("email");
                String password = request.getParameter("password");
                String dni      = request.getParameter("dni");

                String dniOwner = new UsuarioDAO(con).verificarDniDisponible(dni, 0);
                if (dniOwner != null) {
                    response.sendRedirect(request.getContextPath() + "/admin/gestionEnfermeros?action=nuevo&msg=dni_duplicado&dniOwner="
                            + java.net.URLEncoder.encode(dniOwner, "UTF-8"));
                    return;
                }

                boolean ok = dao.insertar(nombre, email, password, dni);
                response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=enfermero&msg=" + (ok ? "ok" : "error"));

            } else if ("eliminar".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                if (dao.tieneHistorialClinico(id)) {
                    dao.desactivar(id);
                    response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=enfermero&msg=desactivado");
                } else {
                    dao.eliminar(id);
                    response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=enfermero&msg=eliminado");
                }

            } else if ("reactivar".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                dao.reactivar(id);
                response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=enfermero&msg=reactivado");

            } else {
                response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=enfermero");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=enfermero&msg=error");
        }
    }
}
