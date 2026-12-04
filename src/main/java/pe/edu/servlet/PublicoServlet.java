package pe.edu.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.Cita;
import pe.edu.clases.Paciente;
import pe.edu.conexion.Conexion;
import pe.edu.dao.CitaDAO;
import pe.edu.dao.PacienteDAO;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.format.DateTimeParseException;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.Set;
import java.util.regex.Pattern;

/**
 * Servlet PÚBLICO (sin chequeo de sesión) que permite a un visitante sin
 * cuenta agendar una cita con un doctor real de la clínica.
 *
 * Flujo: valida los datos (siempre con PreparedStatement, nunca concatenando
 * SQL), busca si el DNI ya pertenece a un paciente registrado (reusa el
 * patrón "existeEnUsuario" de GenerarDatosPruebaServlet); si no existe, crea
 * usuario+paciente nuevo reutilizando PacienteDAO.insertar (que ya hashea la
 * contraseña con PasswordUtil vía sp_InsertarPaciente y ya asigna
 * login = DNI, ver docs/migracion_login.sql); valida doble-reserva exacta
 * con CitaDAO.existeCita antes de intentar agendar, y finalmente agenda con
 * CitaDAO.agendarCita (sp_AgendarCita ya revalida ocupación + bloqueos +
 * disponibilidad del médico de forma transaccional).
 *
 * NOTA IMPORTANTE (avisar Clean & Build): este es un servlet NUEVO, requiere
 * Clean & Build + Run completo del proyecto para que NetBeans lo registre.
 */
@WebServlet(name = "PublicoServlet", urlPatterns = {"/publico/agendar", "/publico/registro-chat"})
public class PublicoServlet extends HttpServlet {

    private static final Pattern DNI_RGX      = Pattern.compile("\\d{8}");
    private static final Pattern HORA_RGX     = Pattern.compile("([01]\\d|2[0-3]):[0-5]\\d");
    private static final Pattern TELEFONO_RGX = Pattern.compile("\\d{9}");
    private static final Pattern EMAIL_RGX    = Pattern.compile("[^\\s@]+@[^\\s@]+\\.[^\\s@]+");

    // Contraseña temporal para las cuentas creadas desde el flujo de invitado.
    private static final SecureRandom RANDOM = new SecureRandom();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        // Esta acción solo se procesa por POST (nunca se agenda por GET / por URL).
        response.sendRedirect(request.getContextPath() + "/index.jsp#equipo");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (request.getServletPath().endsWith("/registro-chat")) {
            crearCuentaConversacional(request, response);
            return;
        }
        if ("1".equals(request.getParameter("assistantFlow")) && !validarSolicitudAsistente(request, response)) return;

        String idMedicoStr = trim(request.getParameter("idPersonalMedico"));
        String fechaStr     = trim(request.getParameter("fecha"));
        String horaStr      = trim(request.getParameter("hora"));
        String motivo        = trim(request.getParameter("motivo"));
        String metodoPago     = trim(request.getParameter("metodoPago"));
        String dni            = trim(request.getParameter("dni"));
        String nombres        = trim(request.getParameter("nombres"));
        String apellidos      = trim(request.getParameter("apellidos"));
        String telefono       = trim(request.getParameter("telefono"));
        String email           = trim(request.getParameter("email"));

        if (metodoPago == null || !Set.of("Efectivo", "Tarjeta", "Yape/Plin").contains(metodoPago)) {
            mostrarError(request, response, "Elige cómo vas a pagar tu consulta.");
            return;
        }

        // ───────── Validaciones de servidor (nunca confiar solo en el HTML) ─────────
        int idPersonalMedico;
        try {
            idPersonalMedico = Integer.parseInt(idMedicoStr);
        } catch (Exception e) {
            idPersonalMedico = 0;
        }
        if (idPersonalMedico <= 0) {
            mostrarError(request, response, "Selecciona un médico válido.");
            return;
        }
        if (dni.isEmpty() || !DNI_RGX.matcher(dni).matches()) {
            mostrarError(request, response, "El DNI debe tener exactamente 8 dígitos numéricos.");
            return;
        }
        if (nombres.isEmpty() || apellidos.isEmpty()) {
            mostrarError(request, response, "Ingresa tus nombres y apellidos.");
            return;
        }
        String nombreCompleto = (nombres + " " + apellidos).trim().replaceAll("\\s+", " ");
        if (nombreCompleto.length() > 100) {
            mostrarError(request, response, "El nombre ingresado es demasiado largo (máx. 100 caracteres).");
            return;
        }
        if (telefono.isEmpty() || !TELEFONO_RGX.matcher(telefono).matches()) {
            mostrarError(request, response, "Ingresa un teléfono válido (9 dígitos numéricos).");
            return;
        }
        if (!email.isEmpty() && (email.length() > 100 || !EMAIL_RGX.matcher(email).matches())) {
            mostrarError(request, response, "El correo ingresado no es válido.");
            return;
        }
        if (motivo.length() > 300) {
            motivo = motivo.substring(0, 300);
        }

        LocalDate fecha;
        try {
            fecha = LocalDate.parse(fechaStr); // formato yyyy-MM-dd de <input type="date">
        } catch (DateTimeParseException e) {
            mostrarError(request, response, "La fecha ingresada no es válida.");
            return;
        }
        if (fecha.isBefore(LocalDate.now(ZoneId.of("America/Lima")))) {
            mostrarError(request, response, "La fecha no puede ser anterior a hoy.");
            return;
        }
        if (horaStr.isEmpty() || !HORA_RGX.matcher(horaStr).matches()) {
            mostrarError(request, response, "La hora ingresada no es válida.");
            return;
        }

        try (Connection con = new Conexion().conecta()) {

            if (con == null) {
                mostrarError(request, response, "Error de conexión con la base de datos.");
                return;
            }

            if (!existeDoctorActivo(con, idPersonalMedico)) {
                mostrarError(request, response, "El médico seleccionado ya no está disponible. Elige otro.");
                return;
            }

            CitaDAO citaDAO = new CitaDAO(con);

            // Evita doble-reserva exacta (mismo doctor + fecha + hora) antes de crear nada.
            if (citaDAO.existeCita(idPersonalMedico, fecha.toString(), horaStr)) {
                mostrarError(request, response,
                        "Ese médico ya tiene una cita reservada en la fecha y hora elegidas. Por favor elige otro horario.");
                return;
            }

            // ¿El DNI ya pertenece a un paciente registrado? (mismo patrón que
            // existeEnUsuario en GenerarDatosPruebaServlet, pero acotado a paciente).
            int idPaciente = buscarIdPacientePorDni(con, dni);
            if (idPaciente > 0) {
                mostrarError(request, response,
                        "Ese DNI ya está asociado a una cuenta. Inicia sesión para reservar desde tu perfil; no se creó ninguna cita.");
                return;
            }
            boolean nuevoPaciente = true;
            String passwordGenerada = null;

            if (nuevoPaciente) {
                Paciente p = new Paciente();
                p.setNombre(nombreCompleto);
                p.setTelefono(telefono);
                // Formulario público simple: no se piden fechaNacimiento/sexo/direccion
                // (la tabla paciente los acepta NULL, ver docs/SqlOficial.sql).

                // Contraseña temporal fija para toda cuenta creada desde este
                // flujo (pedido explicito del usuario). El invitado la ve en
                // la pantalla de confirmacion junto a su DNI, y se le
                // recomienda cambiarla apenas ingrese.
                passwordGenerada = generarPasswordTemporal();

                PacienteDAO pacienteDAO = new PacienteDAO(con);
                try {
                    idPaciente = pacienteDAO.insertar(p, email.isEmpty() ? null : email, passwordGenerada, dni);
                } catch (SQLException ex) {
                    if (esDuplicado(ex)) {
                        mostrarError(request, response,
                                "El correo ingresado ya está en uso por otra cuenta. Déjalo vacío o usa otro correo.");
                        return;
                    }
                    throw ex;
                }
                if (idPaciente <= 0) {
                    mostrarError(request, response, "No se pudo registrar tus datos. Intenta nuevamente.");
                    return;
                }
            }

            // La cita, sus extras y el estado del pago se escriben como una
            // sola unidad. El alta de paciente, si hizo falta, ya terminó
            // antes de abrir esta transacción.
            con.setTransactionIsolation(Connection.TRANSACTION_READ_COMMITTED);
            con.setAutoCommit(false);

            Cita c = new Cita();
            c.setIdPaciente(idPaciente);
            c.setIdPersonalMedico(idPersonalMedico);
            c.setFecha(fecha.toString());
            c.setHora(horaStr);

            String resultadoAgendar = citaDAO.agendarCita(c);
            if (!"OK".equals(resultadoAgendar)) {
                con.rollback();
                String motivoTexto = resultadoAgendar != null && resultadoAgendar.contains("bloqueado")
                        ? "el médico bloqueó ese horario"
                        : resultadoAgendar != null && resultadoAgendar.contains("disponibilidad")
                        ? "está fuera del horario de atención del médico"
                        : "ese horario ya está ocupado";
                mostrarError(request, response,
                        "No se pudo agendar la cita: " + motivoTexto + ". Prueba otra fecha/hora.");
                return;
            }
            int idCita = c.getIdCita();

            // Pasarela de pago: igual que en el autoservicio del paciente ya
            // logueado, "Efectivo" aqui significa "pagara al llegar a
            // recepcion" (Efectivo-Pendiente); Tarjeta/Yape quedan pagadas
            // de una vez.
            double monto = Double.parseDouble(
                    new pe.edu.dao.ConfiguracionDAO(con).obtener("montoConsultaPresencial", "50.00"));
            citaDAO.actualizarExtras(idCita, "Presencial", null, monto);
            if (!citaDAO.confirmarPago(idCita, "Efectivo".equals(metodoPago) ? "Efectivo-Pendiente" : metodoPago)) {
                con.rollback();
                throw new SQLException("No se pudo registrar el estado del pago");
            }
            con.commit();

            if ("1".equals(request.getParameter("assistantFlow"))) {
                response.setCharacterEncoding("UTF-8");
                response.setContentType("application/json;charset=UTF-8");
                response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
                String reply = "La cita quedó registrada con " + obtenerNombreMedico(con, idPersonalMedico)
                        + " para " + fecha + " a las " + horaStr + ". También se creó tu cuenta de paciente; inicia sesión con tu DNI y cambia la clave temporal.";
                response.getWriter().write("{\"ok\":true,\"reply\":\"" + jsonEscape(reply)
                        + "\",\"temporaryPassword\":\"" + jsonEscape(passwordGenerada) + "\"}");
                return;
            }

            request.setAttribute("idCita", idCita);
            request.setAttribute("nombrePaciente", nombreCompleto);
            request.setAttribute("dniPaciente", dni);
            request.setAttribute("nombreMedico", obtenerNombreMedico(con, idPersonalMedico));
            request.setAttribute("fechaCita", fecha.toString());
            request.setAttribute("horaCita", horaStr);
            request.setAttribute("motivoCita", motivo);
            request.setAttribute("metodoPago", metodoPago);
            request.setAttribute("monto", monto);
            request.setAttribute("esNuevoPaciente", nuevoPaciente);
            request.setAttribute("passwordGenerada", passwordGenerada);

            request.getRequestDispatcher("/confirmacionCitaPublico.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            mostrarError(request, response, "Ocurrió un error interno. Intenta nuevamente.");
        }
    }

    private void mostrarError(HttpServletRequest request, HttpServletResponse response, String mensaje)
            throws ServletException, IOException {
        if ("1".equals(request.getParameter("assistantFlow"))) {
            responderJson(response, HttpServletResponse.SC_BAD_REQUEST, mensaje);
            return;
        }
        request.setAttribute("guestError", mensaje);
        request.getRequestDispatcher("/index.jsp").forward(request, response);
    }

    private boolean validarSolicitudAsistente(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        String expected = session == null ? null : (String) session.getAttribute("assistantCsrf");
        if (session == null || expected == null || !expected.equals(request.getParameter("csrf"))) {
            responderJson(response, HttpServletResponse.SC_FORBIDDEN, "La sesión del asistente venció. Recarga la página e inténtalo de nuevo.");
            return false;
        }
        if (session.getAttribute("rol") != null) {
            responderJson(response, HttpServletResponse.SC_FORBIDDEN, "Para una operación de invitado, usa el flujo de reserva de tu cuenta.");
            return false;
        }
        return true;
    }

    private void crearCuentaConversacional(HttpServletRequest request, HttpServletResponse response) throws IOException {
        if (!validarSolicitudAsistente(request, response)) return;
        String nombres = trim(request.getParameter("nombres"));
        String apellidos = trim(request.getParameter("apellidos"));
        String dni = trim(request.getParameter("dni"));
        String telefono = trim(request.getParameter("telefono"));
        String email = trim(request.getParameter("email"));
        String fullName = (nombres + " " + apellidos).trim().replaceAll("\\s+", " ");
        if (nombres.isEmpty() || apellidos.isEmpty() || fullName.length() > 100) {
            responderJson(response, 400, "Ingresa nombres y apellidos válidos (máximo 100 caracteres)."); return;
        }
        if (!DNI_RGX.matcher(dni).matches()) { responderJson(response, 400, "El DNI debe tener 8 dígitos."); return; }
        if (!TELEFONO_RGX.matcher(telefono).matches()) { responderJson(response, 400, "El teléfono debe tener 9 dígitos."); return; }
        if (!email.isEmpty() && (email.length() > 100 || !EMAIL_RGX.matcher(email).matches())) {
            responderJson(response, 400, "El correo ingresado no es válido."); return;
        }
        try (Connection con = new Conexion().conecta()) {
            if (con == null) throw new SQLException("No hay conexión a la base de datos");
            if (buscarIdPacientePorDni(con, dni) > 0) {
                responderJson(response, HttpServletResponse.SC_CONFLICT, "Ese DNI ya tiene una cuenta. Inicia sesión para acceder a ella."); return;
            }
            Paciente paciente = new Paciente();
            paciente.setNombre(fullName);
            paciente.setTelefono(telefono);
            String temporaryPassword = generarPasswordTemporal();
            int id = new PacienteDAO(con).insertar(paciente, email.isEmpty() ? null : email, temporaryPassword, dni);
            if (id <= 0) { responderJson(response, 500, "No se pudo crear la cuenta. Inténtalo nuevamente."); return; }
            String reply = "Tu cuenta de paciente quedó creada. Usuario: tu DNI. Cambia la clave temporal después de iniciar sesión.";
            response.setCharacterEncoding("UTF-8");
            response.setContentType("application/json;charset=UTF-8");
            response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
            response.getWriter().write("{\"ok\":true,\"reply\":\"" + jsonEscape(reply)
                    + "\",\"temporaryPassword\":\"" + jsonEscape(temporaryPassword) + "\"}");
        } catch (SQLException ex) {
            if (esDuplicado(ex)) responderJson(response, HttpServletResponse.SC_CONFLICT, "El correo ya está asociado a otra cuenta. Revisa el dato o inicia sesión.");
            else responderJson(response, 500, "No se pudo crear la cuenta por un error del servicio. Inténtalo más tarde.");
        }
    }

    private void responderJson(HttpServletResponse response, int status, String mensaje) throws IOException {
        response.setStatus(status);
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
        response.getWriter().write("{\"ok\":false,\"reply\":\"" + jsonEscape(mensaje) + "\"}");
    }

    private String jsonEscape(String text) {
        if (text == null) return "";
        StringBuilder result = new StringBuilder();
        for (int i = 0; i < text.length(); i++) {
            char ch = text.charAt(i);
            switch (ch) {
                case '"' -> result.append("\\\"");
                case '\\' -> result.append("\\\\");
                case '\n' -> result.append("\\n");
                case '\r' -> result.append("\\r");
                case '\t' -> result.append("\\t");
                default -> { if (ch < 0x20) result.append(String.format("\\u%04x", (int) ch)); else result.append(ch); }
            }
        }
        return result.toString();
    }

    private boolean existeDoctorActivo(Connection con, int idPersonalMedico) throws SQLException {
        String sql = "SELECT 1 FROM personalmedico m "
                   + "JOIN doctor d ON d.idPersonalMedico = m.idPersonalMedico "
                   + "WHERE m.idPersonalMedico = ? AND m.activo = 1";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPersonalMedico);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    private int buscarIdPacientePorDni(Connection con, String dni) throws SQLException {
        String sql = "SELECT p.idPaciente FROM paciente p "
                   + "JOIN usuario u ON p.idUsuario = u.idUsuario "
                   + "WHERE u.dni = ? LIMIT 1";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, dni);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt("idPaciente") : 0;
            }
        }
    }

    private String obtenerNombreMedico(Connection con, int idPersonalMedico) throws SQLException {
        String sql = "SELECT u.nombre AS nombre, e.especialidad AS especialidad "
                   + "FROM personalmedico m "
                   + "JOIN usuario u ON m.idUsuario = u.idUsuario "
                   + "LEFT JOIN especialidad e ON m.idEspecialidad = e.idEspecialidad "
                   + "WHERE m.idPersonalMedico = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPersonalMedico);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String especialidad = rs.getString("especialidad");
                    return rs.getString("nombre") + (especialidad != null ? " — " + especialidad : "");
                }
            }
        }
        return "Médico de Clínica UPN";
    }

    private boolean esDuplicado(SQLException ex) {
        String estado = ex.getSQLState();
        return "23000".equals(estado) || (ex.getMessage() != null && ex.getMessage().toLowerCase().contains("duplicate"));
    }

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }

    private String generarPasswordTemporal() {
        byte[] bytes = new byte[18];
        RANDOM.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }
}
