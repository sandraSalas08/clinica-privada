package pe.edu.servlet.Paciente;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * Antes dejaba al paciente borrar fisicamente su propio registro de cita
 * (incluidas citas Atendidas, es decir, historial clinico real). Un
 * paciente no deberia poder hacer desaparecer su propio historial — el
 * boton se quito de la pantalla, y este servlet ahora rechaza la accion
 * tambien del lado del servidor por si alguien arma el POST a mano.
 */
@WebServlet(name = "EliminarCitaServlet", urlPatterns = {"/EliminarCitaServlet"})
public class EliminarCitaServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/paciente/misCitas?msg=error");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/paciente/misCitas");
    }
}
