package pe.edu.servlet.Admin;

import java.io.IOException;
import java.sql.Connection;
import java.util.LinkedHashMap;
import java.util.Map;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.conexion.Conexion;
import pe.edu.dao.ConfiguracionDAO;

/** Pantalla de configuracion general del sistema (Admin) — antes no existia
 *  ninguna forma de cambiar el nombre/RUC de la clinica, el IGV, los montos
 *  de consulta por defecto ni el horario general de atencion sin editar
 *  codigo directamente. */
@WebServlet(name = "ConfiguracionAdminServlet", urlPatterns = {"/admin/configuracion"})
public class ConfiguracionAdminServlet extends HttpServlet {

    private static final String[] CLAVES = {
        "nombreClinica", "rucClinica", "direccionClinica", "telefonoClinica",
        "igvPorcentaje", "montoConsultaPresencial", "montoConsultaDomicilio", "montoConsultaTeleconsulta",
        "horarioAtencionInicio", "horarioAtencionFin", "apiSunatToken", "apiSunatPersonaId", "apiRucToken"
    };

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        try (Connection con = new Conexion().conecta()) {
            request.setAttribute("config", new ConfiguracionDAO(con).obtenerTodas());
            request.getRequestDispatcher("/admin/configuracion.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/error.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        try (Connection con = new Conexion().conecta()) {
            Map<String, String> valores = new LinkedHashMap<>();
            for (String clave : CLAVES) {
                String v = request.getParameter(clave);
                if (v != null) valores.put(clave, v.trim());
            }
            new ConfiguracionDAO(con).actualizar(valores);
            response.sendRedirect(request.getContextPath() + "/admin/configuracion?msg=ok");
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("editError", "No se pudo completar el guardado. Revisa los valores antes de reintentar.");
            doGet(request, response);
        }
    }
}
