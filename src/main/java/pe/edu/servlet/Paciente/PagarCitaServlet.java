package pe.edu.servlet.Paciente;

import java.io.IOException;
import java.sql.Connection;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.util.Set;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.Cita;
import pe.edu.conexion.Conexion;
import pe.edu.dao.CitaDAO;
import pe.edu.dao.ConfiguracionDAO;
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
        if (metodo == null || !Set.of("Tarjeta", "Yape/Plin", "Efectivo").contains(metodo)) {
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
                response.sendRedirect(request.getContextPath() + "/CitaPacienteServlet?msg=datosTarjeta");
                return;
            }
        }

        try {
            Object idPacienteSession = session.getAttribute("idPaciente");
            if (!(idPacienteSession instanceof Integer)) throw new IllegalArgumentException("Sesión de paciente inválida");
            int idPaciente = (Integer) idPacienteSession;
            int idPersonalMedico = Integer.parseInt(request.getParameter("idPersonalMedico"));
            String fecha         = request.getParameter("fecha");
            String hora          = request.getParameter("hora");
            String tipoCita      = request.getParameter("tipoCita");
            String direccion     = request.getParameter("direccion");
            if (tipoCita == null || tipoCita.isBlank()) tipoCita = "Presencial";
            if (idPersonalMedico <= 0 || !Set.of("Presencial", "Domicilio", "Teleconsulta").contains(tipoCita)) {
                throw new IllegalArgumentException("Datos de cita inválidos");
            }
            LocalDate fechaCita = LocalDate.parse(fecha);
            LocalTime horaCita = LocalTime.parse(hora);
            if (fechaCita.isBefore(LocalDate.now(ZoneId.of("America/Lima")))
                    || horaCita.getMinute() % 30 != 0 || horaCita.getSecond() != 0) {
                throw new IllegalArgumentException("Fecha u hora inválida");
            }
            if ("Domicilio".equals(tipoCita) && (direccion == null || direccion.isBlank())) {
                throw new IllegalArgumentException("Indica la dirección de atención");
            }

            try (Connection con = new Conexion().conecta()) {
                if (con == null) throw new IllegalStateException("No se pudo conectar con la base de datos");
                ConfiguracionDAO configuracion = new ConfiguracionDAO(con);
                String claveMonto;
                String montoPorDefecto;
                switch (tipoCita) {
                    case "Domicilio" -> { claveMonto = "montoConsultaDomicilio"; montoPorDefecto = "120.00"; }
                    case "Teleconsulta" -> { claveMonto = "montoConsultaTeleconsulta"; montoPorDefecto = "40.00"; }
                    default -> { claveMonto = "montoConsultaPresencial"; montoPorDefecto = "50.00"; }
                }
                double monto = Double.parseDouble(configuracion.obtener(claveMonto, montoPorDefecto));
                if (!Double.isFinite(monto) || monto <= 0) throw new IllegalStateException("Precio de cita inválido");
                CitaDAO dao = new CitaDAO(con);
                con.setTransactionIsolation(Connection.TRANSACTION_READ_COMMITTED);
                con.setAutoCommit(false);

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
                    con.rollback();
                    response.sendRedirect(request.getContextPath() + "/CitaPacienteServlet?msg=" + msgError);
                    return;
                }

                int idCita = c.getIdCita();
                dao.actualizarExtras(idCita, tipoCita, direccion, monto);

                if ("Teleconsulta".equals(tipoCita)) {
                    // La reserva, el pago y la teleconsulta deben confirmarse juntos.
                    new TeleconsultaDAO(con).insertarTeleconsulta(idCita, "JITSI", "PROGRAMADA");
                }

                String msgFinal;
                if ("Efectivo".equals(metodo)) {
                    if (!dao.confirmarPago(idCita, "Efectivo-Pendiente")) throw new IllegalStateException("No se pudo registrar el pago pendiente");
                    msgFinal = "efectivo";
                } else {
                    if (!dao.confirmarPago(idCita, metodo)) throw new IllegalStateException("No se pudo confirmar el pago");
                    msgFinal = "pagado";
                }

                con.commit();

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
