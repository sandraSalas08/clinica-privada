package pe.edu.servlet.Admin;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/** Alta/edicion/baja de practicantes se hace desde /admin/gestionMedicos
 *  (mismo formulario, seleccionando tipo Practicante); el listado vive en
 *  la pestaña "Practicantes" del panel unificado /admin/usuarios. */
@WebServlet(name = "PracticanteAdminServlet", urlPatterns = {"/admin/gestionPracticantes"})
public class PracticanteAdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=practicante");
    }
}
