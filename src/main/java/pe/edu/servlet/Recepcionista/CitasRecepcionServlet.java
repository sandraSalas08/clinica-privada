package pe.edu.servlet.Recepcionista;

import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.Cita;
import pe.edu.clases.Paciente;
import pe.edu.clases.PersonalMedico;
import pe.edu.conexion.Conexion;
import pe.edu.dao.CitaDAO;
import pe.edu.dao.ConfiguracionDAO;
import pe.edu.dao.PacienteDAO;
import pe.edu.dao.PersonalMedicoDAO;

/**
 * Gestion de citas presenciales (walk-in) desde Recepcion: lista las citas
 * de los proximos dias y permite agendar una nueva para un paciente ya
 * registrado. Reutiliza integramente CitaDAO (el mismo usado por el flujo
 * de agendamiento del paciente, incluido el SP sp_AgendarCita que ya valida
 * duplicados, horarios bloqueados y disponibilidad del medico) y PacienteDAO
 * (el mismo del alta de pacientes del admin).
 */
@WebServlet(name = "CitasRecepcionServlet", urlPatterns = {"/recepcionista/citas"})
public class CitasRecepcionServlet extends HttpServlet {

    private boolean sinAcceso(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("rol") == null) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return true;
        }
        String rol = (String) session.getAttribute("rol");
        if (!"RECEPCIONISTA".equals(rol) && !"ADMIN".equals(rol)) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return true;
        }
        return false;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (sinAcceso(request, response)) return;

        String fechaDesde = request.getParameter("fechaDesde");
        String fechaHasta = request.getParameter("fechaHasta");
        if (fechaDesde == null || fechaDesde.isBlank()) fechaDesde = LocalDate.now().toString();
        if (fechaHasta == null || fechaHasta.isBlank()) fechaHasta = LocalDate.now().plusDays(7).toString();

        try (Connection con = new Conexion().conecta()) {
            CitaDAO citaDao = new CitaDAO(con);
            // Antes usaba listarTodas(), que no trae informacion de pago —
            // asi que no habia forma de ver ni cobrar el efectivo pendiente
            // desde aqui, solo desde "Citas de Hoy" en el Panel Principal
            // (limitado al dia de hoy).
            List<java.util.Map<String, Object>> listaCitas = citaDao.listarConPago(fechaDesde, fechaHasta);

            PersonalMedicoDAO medDao = new PersonalMedicoDAO(con);
            List<PersonalMedico> listaMedicos = medDao.listarDoctoresCombo();
            List<Paciente> listaPacientes = new PacienteDAO(con).listarPacientes();

            request.setAttribute("listaCitas", listaCitas);
            request.setAttribute("listaMedicos", listaMedicos);
            // Para restringir fecha/hora al horario real del medico elegido,
            // igual que ya se hace al agendar desde el panel del paciente —
            // antes eran un <input type="date">/<input type="time"> libres,
            // sin ninguna relacion con el horario real.
            request.setAttribute("diasAtencion", medDao.obtenerDiasAtencionPorMedico());
            request.setAttribute("horariosMedico", medDao.obtenerHorariosPorMedico());
            request.setAttribute("listaPacientes", listaPacientes);
            request.setAttribute("fechaDesde", fechaDesde);
            request.setAttribute("fechaHasta", fechaHasta);

            request.getRequestDispatcher("/recepcionista/citasRecepcion.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/error.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (sinAcceso(request, response)) return;

        String action = request.getParameter("action");

        try (Connection con = new Conexion().conecta()) {
            CitaDAO citaDao = new CitaDAO(con);

            if ("cancelar".equals(action)) {
                int idCita = Integer.parseInt(request.getParameter("idCita"));
                int idPaciente = Integer.parseInt(request.getParameter("idPaciente"));
                boolean ok = citaDao.cancelarCita(idCita, idPaciente);
                response.sendRedirect(request.getContextPath() + "/recepcionista/citas?msg=" + (ok ? "cancelada" : "error"));
                return;
            }

            // action == "agendar" (default): nueva cita presencial
            int idPaciente = parseIntSeguro(request.getParameter("idPaciente"));

            if (idPaciente <= 0) {
                // Fallback: el campo visible trae "DNI - Nombre" (o solo el
                // DNI si el usuario escribio directo); nos quedamos con la
                // parte numerica inicial para buscar por DNI.
                String textoBusqueda = request.getParameter("dniBusqueda");
                String dni = textoBusqueda != null ? textoBusqueda.trim().split("\\s*-\\s*")[0].trim() : null;
                Paciente p = (dni != null && !dni.isBlank())
                        ? new PacienteDAO(con).buscarPorDni(dni) : null;
                if (p == null) {
                    response.sendRedirect(request.getContextPath() + "/recepcionista/citas?msg=nopaciente");
                    return;
                }
                idPaciente = p.getIdPaciente();
            }

            int idPersonalMedico = Integer.parseInt(request.getParameter("idPersonalMedico"));
            String fecha = request.getParameter("fecha");
            String hora = request.getParameter("hora");
            String metodoPago = request.getParameter("metodoPago");

            if (fecha == null || fecha.isBlank() || hora == null || hora.isBlank()) {
                response.sendRedirect(request.getContextPath() + "/recepcionista/citas?msg=error");
                return;
            }
            if (metodoPago == null || !java.util.Set.of("Efectivo", "Tarjeta", "Yape/Plin").contains(metodoPago)) {
                response.sendRedirect(request.getContextPath() + "/recepcionista/citas?msg=sinMetodoPago");
                return;
            }

            // Chequeo previo de horario ocupado (el SP tambien lo valida,
            // pero asi devolvemos un mensaje mas claro sin depender del stderr).
            if (citaDao.existeCita(idPersonalMedico, fecha, hora)) {
                response.sendRedirect(request.getContextPath() + "/recepcionista/citas?msg=ocupado");
                return;
            }

            if (con == null) throw new SQLException("No hay conexión a la base de datos");
            con.setTransactionIsolation(Connection.TRANSACTION_READ_COMMITTED);
            con.setAutoCommit(false);

            Cita c = new Cita();
            c.setIdPaciente(idPaciente);
            c.setIdPersonalMedico(idPersonalMedico);
            c.setFecha(fecha);
            c.setHora(hora);
            c.setEstado("Pendiente");

            String resultadoAgendar = citaDao.agendarCita(c);

            if ("OK".equals(resultadoAgendar)) {
                int idCita = c.getIdCita();
                double montoPresencial = Double.parseDouble(
                        new ConfiguracionDAO(con).obtener("montoConsultaPresencial", "50.00"));
                citaDao.actualizarExtras(idCita, "Presencial", null, montoPresencial);
                // A diferencia del autoservicio del paciente (donde "Efectivo"
                // significa "pagara despues, al llegar a caja"), aqui la
                // recepcionista ES la caja: el paciente esta pagando en ese
                // mismo momento sin importar el metodo, asi que se confirma
                // el pago de una vez — antes siempre quedaba "Efectivo
                // pendiente" sin importar como pagara realmente, y habia que
                // ir a cobrarlo aparte despues en la tabla de abajo.
                if (!citaDao.confirmarPago(idCita, metodoPago)) {
                    con.rollback();
                    response.sendRedirect(request.getContextPath() + "/recepcionista/citas?msg=error");
                    return;
                }
                con.commit();
                response.sendRedirect(request.getContextPath() + "/recepcionista/citas?msg=ok");
            } else if (resultadoAgendar != null && resultadoAgendar.contains("bloqueado")) {
                con.rollback();
                response.sendRedirect(request.getContextPath() + "/recepcionista/citas?msg=bloqueado");
            } else if (resultadoAgendar != null && resultadoAgendar.contains("disponibilidad")) {
                con.rollback();
                response.sendRedirect(request.getContextPath() + "/recepcionista/citas?msg=fueraHorario");
            } else if (resultadoAgendar != null && resultadoAgendar.contains("ocupado")) {
                con.rollback();
                response.sendRedirect(request.getContextPath() + "/recepcionista/citas?msg=ocupado");
            } else {
                con.rollback();
                response.sendRedirect(request.getContextPath() + "/recepcionista/citas?msg=error");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/recepcionista/citas?msg=error");
        }
    }

    private int parseIntSeguro(String valor) {
        try {
            return Integer.parseInt(valor);
        } catch (Exception e) {
            return 0;
        }
    }
}
