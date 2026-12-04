package pe.edu.servlet.PersonalMedico;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * El doctor ya no puede configurar su propio horario semanal (lo asigna el
 * administrador al contratarlo, segun disponibilidad real acordada con la
 * universidad) — este servlet queda deshabilitado a proposito.
 */
@WebServlet(name = "DisponibilidadServlet", urlPatterns = {"/personalMedico/disponibilidad"})
public class DisponibilidadServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
    }
}
