package pe.edu.servlet.Paciente;

import java.io.IOException;
import java.sql.Connection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.Cita;
import pe.edu.conexion.Conexion;
import pe.edu.dao.CitaDAO;
import pe.edu.dao.TeleconsultaDAO;
import pe.edu.util.EmailUtil;

@WebServlet(name = "PagarCitaServlet", urlPatterns = {"/paciente/pagarCita"})
public class PagarCitaServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || !"PACIENTE".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }
        request.getRequestDispatcher("/paciente/pagarCita.jsp").forward(request, response);
    }

    /**
     * Antes la cita se creaba en CitaPacienteServlet, antes de mostrar esta
     * pasarela — si el paciente abandonaba sin elegir un metodo de pago,
     * quedaba una cita "fantasma" reservada para siempre. Ahora la cita se
     * crea aqui mismo, recien cuando el paciente efectivamente elige y
     * confirma un metodo de pago (Tarjeta/Yape/Efectivo). Si no completa
     * este paso, nunca se llega a crear nada.
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || !"PACIENTE".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        String metodo = request.getParameter("metodoPago");
        if (metodo == null) {
            response.sendRedirect(request.getContextPath() + "/CitaPacienteServlet?msg=error");
            return;
        }

        // El formulario de tarjeta ya valida esto en el navegador (required +
        // pattern), pero eso no evita que alguien mande el POST directo sin
        // esos campos — antes el servlet ni los miraba, asi que se podia
        // "pagar" con tarjeta sin escribir ningun dato de la tarjeta.
        if ("Tarjeta".equals(metodo)) {
            String numero = request.getParameter("numeroTarjeta");
            String vencimiento = request.getParameter("vencimientoTarjeta");
            String cvv = request.getParameter("cvvTarjeta");
            String nombreTarjeta = request.getParameter("nombreTarjeta");
            boolean numeroValido = numero != null && numero.replaceAll("\\s", "").matches("\\d{16}");
            boolean vencimientoValido = vencimiento != null && vencimiento.matches("(0[1-9]|1[0-2])/\\d{2}");
            boolean cvvValido = cvv != null && cvv.matches("\\d{3}");
            boolean nombreValido = nombreTarjeta != null && !nombreTarjeta.isBlank();
            if (!numeroValido || !vencimientoValido || !cvvValido || !nombreValido) {
                response.sendRedirect(request.getContextPath() + "/paciente/pagarCita?msg=datosTarjeta"
                        + "&idPersonalMedico=" + request.getParameter("idPersonalMedico")
                        + "&fecha=" + java.net.URLEncoder.encode(request.getParameter("fecha"), "UTF-8")
                        + "&hora=" + java.net.URLEncoder.encode(request.getParameter("hora"), "UTF-8")
                        + "&tipoCita=" + java.net.URLEncoder.encode(request.getParameter("tipoCita"), "UTF-8")
                        + "&direccion=" + java.net.URLEncoder.encode(request.getParameter("direccion") != null ? request.getParameter("direccion") : "", "UTF-8")
                        + "&monto=" + request.getParameter("monto"));
                return;
            }
        }

        try {
            int idPaciente       = (Integer) session.getAttribute("idPaciente");
            int idPersonalMedico = Integer.parseInt(request.getParameter("idPersonalMedico"));
            String fecha         = request.getParameter("fecha");
            String hora          = request.getParameter("hora");
            String tipoCita      = request.getParameter("tipoCita");
            String direccion     = request.getParameter("direccion");
            double monto         = Double.parseDouble(request.getParameter("monto"));
            if (tipoCita == null || tipoCita.isBlank()) tipoCita = "Presencial";

            try (Connection con = new Conexion().conecta()) {
                CitaDAO dao = new CitaDAO(con);

                Cita c = new Cita();
                c.setIdPaciente(idPaciente);
                c.setIdPersonalMedico(idPersonalMedico);
                c.setFecha(fecha);
                c.setHora(hora);
                c.setEstado("Pendiente");

                String resultadoAgendar = dao.agendarCita(c);

                if (!"OK".equals(resultadoAgendar)) {
                    // El horario dejo de estar disponible justo mientras el
                    // paciente elegia como pagar (otro paciente lo tomo, se
                    // bloqueo, etc.) — no se le cobra nada y se le avisa que
                    // la cita no se pudo completar, con el motivo real.
                    String msgError;
                    if (resultadoAgendar != null && resultadoAgendar.contains("bloqueado")) {
                        msgError = "bloqueado";
                    } else if (resultadoAgendar != null && resultadoAgendar.contains("disponibilidad")) {
                        msgError = "fueraHorario";
                    } else if (resultadoAgendar != null && resultadoAgendar.contains("ocupado")) {
                        msgError = "conflicto";
                    } else {
                        msgError = "error";
                    }
                    response.sendRedirect(request.getContextPath() + "/CitaPacienteServlet?msg=" + msgError);
                    return;
                }

                int idCita = c.getIdCita();
                dao.actualizarExtras(idCita, tipoCita, direccion, monto);

                if ("Teleconsulta".equals(tipoCita)) {
                    try {
                        // Antes se creaba ya "ACTIVA" y el boton de unirse
                        // solo dependia de estar cerca de la hora agendada
                        // (10 min antes a 2h despues) — ni el medico ni el
                        // paciente tenian control real. Ahora arranca en
                        // "PROGRAMADA"; el propio medico la activa cuando
                        // quiere empezar (ver TeleconsultaServlet, accion
                        // "activar"), y recien ahi aparece el boton de
                        // unirse en ambos lados.
                        new TeleconsultaDAO(con).insertarTeleconsulta(idCita, "JITSI", "PROGRAMADA");
                    } catch (Exception exTele) {
                        exTele.printStackTrace();
                    }
                }

                String msgFinal;
                if ("Efectivo".equals(metodo)) {
                    dao.confirmarPago(idCita, "Efectivo-Pendiente");
                    msgFinal = "efectivo";
                } else {
                    dao.confirmarPago(idCita, metodo);
                    msgFinal = "pagado";
                }

                String emailPaciente = (String) session.getAttribute("emailPaciente");
                if (emailPaciente != null && !emailPaciente.isBlank()) {
                    EmailUtil.sendEmail(emailPaciente,
                            "Cita Agendada - Clinica UPN",
                            "Cita agendada para " + fecha + " a las " + hora + ".");
                }

                response.sendRedirect(request.getContextPath() + "/CitaPacienteServlet?msg=" + msgFinal);
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/CitaPacienteServlet?msg=error");
        }
    }
}
