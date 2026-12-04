package pe.edu.servlet.Paciente;

import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import pe.edu.conexion.Conexion;
import java.sql.Connection;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.PersonalMedico;
import pe.edu.dao.ConfiguracionDAO;
import pe.edu.dao.PersonalMedicoDAO;

/**
 *
 * @author xyw
 */
@WebServlet(name = "CitaPacienteServlet", urlPatterns = {"/CitaPacienteServlet"})
public class CitaPacienteServlet extends HttpServlet {

    /**
     * Handles the HTTP <code>GET</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);

        if (session == null || !"PACIENTE".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        String rol = (String) session.getAttribute("rol");

        if (!"PACIENTE".equals(rol)) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return;
        }

        // Antes la conexion se abria sin try-with-resources y nunca se
        // cerraba: esta es la pagina de inicio del paciente, asi que cada
        // vez que alguien entraba a su home se quedaba una conexion mas
        // abierta en el pool de MySQL.
        try (Connection con = new Conexion().conecta()) {
            PersonalMedicoDAO dao = new PersonalMedicoDAO(con);

            List<PersonalMedico> lista = dao.listarDoctoresCombo();

            request.setAttribute("listaMedicos", lista);
            request.setAttribute("diasAtencion", dao.obtenerDiasAtencionPorMedico());
            request.setAttribute("horariosMedico", dao.obtenerHorariosPorMedico());

            // Los montos que se muestran junto a cada tipo de cita (antes
            // hardcodeados en el JSP) ahora salen de Configuracion — si el
            // admin cambia el precio, el paciente lo ve reflejado aqui mismo,
            // antes de elegir, y no solo despues en la pasarela de pago.
            ConfiguracionDAO configDao = new ConfiguracionDAO(con);
            request.setAttribute("montoPresencial", configDao.obtener("montoConsultaPresencial", "50.00"));
            request.setAttribute("montoDomicilio", configDao.obtener("montoConsultaDomicilio", "120.00"));
            request.setAttribute("montoTeleconsulta", configDao.obtener("montoConsultaTeleconsulta", "40.00"));

            request.getRequestDispatcher("/paciente/homePaciente.jsp")
                   .forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/error.jsp");
        }
    }

    /**
     * Handles the HTTP <code>POST</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || !"PACIENTE".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        try {
            int idPersonalMedico = Integer.parseInt(request.getParameter("idPersonalMedico"));
            String fecha     = request.getParameter("fecha");
            String hora      = request.getParameter("hora");
            String tipoCita  = request.getParameter("tipoCita");
            String direccion = request.getParameter("direccionAtencion");
            if (tipoCita == null || tipoCita.isBlank()) tipoCita = "Presencial";
            if (idPersonalMedico <= 0
                    || fecha == null || fecha.length() != 10
                    || hora == null || hora.length() > 5
                    || !java.util.Set.of("Presencial", "Domicilio", "Teleconsulta").contains(tipoCita)
                    || (direccion != null && direccion.length() > 255)) {
                response.sendRedirect(request.getContextPath() + "/CitaPacienteServlet?msg=error");
                return;
            }

            double monto;
            try (Connection con = new Conexion().conecta()) {
                ConfiguracionDAO configDao = new ConfiguracionDAO(con);
                String clave, porDefecto;
                switch (tipoCita) {
                    case "Domicilio" -> { clave = "montoConsultaDomicilio"; porDefecto = "120.00"; }
                    case "Teleconsulta" -> { clave = "montoConsultaTeleconsulta"; porDefecto = "40.00"; }
                    default -> { clave = "montoConsultaPresencial"; porDefecto = "50.00"; }
                }
                monto = Double.parseDouble(configDao.obtener(clave, porDefecto));
            }

            // La cita YA NO se crea aqui. Antes se creaba de inmediato (con
            // su pago en estado Pendiente) y recien despues se mostraba la
            // pasarela de pago — si el paciente abandonaba esa pantalla sin
            // elegir un metodo, la cita quedaba reservada "fantasma" para
            // siempre. Ahora solo se pasan los datos a la pasarela; la cita
            // se crea de verdad en PagarCitaServlet, recien cuando el
            // paciente efectivamente completa un metodo de pago.
            response.sendRedirect(request.getContextPath()
                + "/paciente/pagarCita?idPersonalMedico=" + idPersonalMedico
                + "&fecha=" + java.net.URLEncoder.encode(fecha, "UTF-8")
                + "&hora=" + java.net.URLEncoder.encode(hora, "UTF-8")
                + "&tipoCita=" + java.net.URLEncoder.encode(tipoCita, "UTF-8")
                + "&direccion=" + java.net.URLEncoder.encode(direccion != null ? direccion : "", "UTF-8")
                + "&monto=" + monto);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/CitaPacienteServlet?msg=error");
        }
    }
}
