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
import pe.edu.clases.Recepcionista;
import pe.edu.conexion.Conexion;
import pe.edu.dao.RecepcionistaDAO;
import pe.edu.dao.UsuarioDAO;

@WebServlet(name = "RecepcionistaAdminServlet", urlPatterns = {"/admin/gestionRecepcionistas"})
public class RecepcionistaAdminServlet extends HttpServlet {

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
            RecepcionistaDAO dao = new RecepcionistaDAO(con);

            if ("nuevo".equals(action)) {
                request.getRequestDispatcher("/admin/recepcionistaAddEdit.jsp").forward(request, response);
                return;
            }

            // El listado independiente (gestionarRecepcionistas.jsp) quedo
            // reemplazado por la pestaña "Recepcionistas" del panel unificado.
            response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=recepcionista");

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
            RecepcionistaDAO dao = new RecepcionistaDAO(con);

            if ("insertar".equals(action)) {
                String nombre   = request.getParameter("nombre");
                String email    = request.getParameter("email");
                String password = request.getParameter("password");
                String dni      = request.getParameter("dni");

                String dniOwner = new UsuarioDAO(con).verificarDniDisponible(dni, 0);
                if (dniOwner != null) {
                    response.sendRedirect(request.getContextPath() + "/admin/gestionRecepcionistas?action=nuevo&msg=dni_duplicado&dniOwner="
                            + java.net.URLEncoder.encode(dniOwner, "UTF-8"));
                    return;
                }

                boolean ok = dao.insertar(nombre, email, password, dni);
                response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=recepcionista&msg=" + (ok ? "ok" : "error"));

            } else if ("eliminar".equals(action)) {
                // El personal (recepcion, farmacia, admin) siempre se
                // desactiva, nunca se borra fisicamente — igual que en una
                // clinica real, la cuenta queda como registro/auditoria.
                int id = Integer.parseInt(request.getParameter("id"));
                dao.desactivar(id);
                response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=recepcionista&msg=desactivado");

            } else if ("reactivar".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                dao.reactivar(id);
                response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=recepcionista&msg=reactivado");

            } else {
                response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=recepcionista");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=recepcionista&msg=error");
        }
    }
}
