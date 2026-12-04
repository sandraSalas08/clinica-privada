package pe.edu.servlet.Enfermero;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.AplicacionEnfermeria;
import pe.edu.clases.Triaje;
import pe.edu.conexion.Conexion;
import pe.edu.dao.AplicacionEnfermeriaDAO;
import pe.edu.dao.TriajeDAO;

/** Formulario de atencion de enfermeria para una cita puntual: registra el
 *  triaje (signos vitales) y, opcionalmente, los procedimientos/medicamentos
 *  administrados. Ambos quedan asociados a la misma cita. */
@WebServlet(name = "EnfermeriaAtencionServlet", urlPatterns = {"/enfermero/atender"})
public class EnfermeriaAtencionServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String rol = session != null ? (String) session.getAttribute("rol") : null;
        if (session == null || !("ENFERMERO".equals(rol) || "ADMIN".equals(rol))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        int idCita;
        try {
            idCita = Integer.parseInt(request.getParameter("idCita"));
        } catch (NumberFormatException ex) {
            response.sendRedirect(request.getContextPath() + "/enfermero/triaje");
            return;
        }

        try (Connection con = new Conexion().conecta()) {

            String sql = "SELECT c.idCita, c.idPaciente, c.fecha, c.hora, c.tipoCita, c.estado, "
                       + "u.nombre AS nombrePaciente, u.dni AS dniPaciente "
                       + "FROM cita c JOIN paciente p ON c.idPaciente = p.idPaciente "
                       + "JOIN usuario u ON p.idUsuario = u.idUsuario WHERE c.idCita = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, idCita);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        response.sendRedirect(request.getContextPath() + "/enfermero/triaje");
                        return;
                    }
                    request.setAttribute("idCita", rs.getInt("idCita"));
                    request.setAttribute("idPaciente", rs.getInt("idPaciente"));
                    request.setAttribute("fecha", rs.getString("fecha"));
                    request.setAttribute("hora", rs.getString("hora"));
                    request.setAttribute("tipoCita", rs.getString("tipoCita"));
                    request.setAttribute("nombrePaciente", rs.getString("nombrePaciente"));
                    request.setAttribute("dniPaciente", rs.getString("dniPaciente"));
                }
            }

            Triaje triajeExistente = new TriajeDAO(con).obtenerPorCita(idCita);
            request.setAttribute("triajeExistente", triajeExistente);

            List<AplicacionEnfermeria> aplicaciones = new AplicacionEnfermeriaDAO(con).listarPorCita(idCita);
            request.setAttribute("aplicaciones", aplicaciones);

            // Mismo bloqueo duro que en Registrar Atencion del medico: si el
            // pago en efectivo de esta cita todavia no fue confirmado por
            // Recepcion, enfermeria tampoco puede registrar triaje ni
            // aplicaciones.
            request.setAttribute("pagoPendiente", pagoPendiente(con, idCita));

            request.getRequestDispatcher("/enfermero/atenderPaciente.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/enfermero/triaje");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String rol = session != null ? (String) session.getAttribute("rol") : null;
        if (session == null || !("ENFERMERO".equals(rol) || "ADMIN".equals(rol))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        int idCita = Integer.parseInt(request.getParameter("idCita"));
        int idEnfermero = (Integer) session.getAttribute("idUsuario");
        String accion = request.getParameter("accion");

        try (Connection con = new Conexion().conecta()) {

            if (pagoPendiente(con, idCita)) {
                response.sendRedirect(request.getContextPath() + "/enfermero/atender?idCita=" + idCita + "&msg=pagoPendiente");
                return;
            }

            if ("aplicacion".equals(accion)) {
                String descripcion = request.getParameter("descripcion");
                String observacionesAplicacion = request.getParameter("observacionesAplicacion");
                if (descripcion != null && !descripcion.isBlank()) {
                    new AplicacionEnfermeriaDAO(con).registrar(idCita, idEnfermero, descripcion, observacionesAplicacion);
                }
            } else {
                Triaje actual = new TriajeDAO(con).obtenerPorCita(idCita);
                Double peso = request.getParameter("peso") == null && actual != null ? actual.getPeso() : parseDouble(request.getParameter("peso"));
                Double talla = request.getParameter("talla") == null && actual != null ? actual.getTalla() : parseDouble(request.getParameter("talla"));
                String presion = pe.edu.util.EditForm.parameter(request, "presionArterial", actual != null ? actual.getPresionArterial() : null);
                Double temperatura = request.getParameter("temperatura") == null && actual != null ? actual.getTemperatura() : parseDouble(request.getParameter("temperatura"));
                Integer fc = request.getParameter("frecuenciaCardiaca") == null && actual != null ? actual.getFrecuenciaCardiaca() : parseInt(request.getParameter("frecuenciaCardiaca"));
                Integer fr = request.getParameter("frecuenciaRespiratoria") == null && actual != null ? actual.getFrecuenciaRespiratoria() : parseInt(request.getParameter("frecuenciaRespiratoria"));
                Integer satO2 = request.getParameter("saturacionOxigeno") == null && actual != null ? actual.getSaturacionOxigeno() : parseInt(request.getParameter("saturacionOxigeno"));
                String observaciones = pe.edu.util.EditForm.parameter(request, "observaciones", actual != null ? actual.getObservaciones() : null);

                new TriajeDAO(con).registrar(idCita, idEnfermero, peso, talla, presion,
                        temperatura, fc, fr, satO2, observaciones);
            }

            response.sendRedirect(request.getContextPath() + "/enfermero/atender?idCita=" + idCita + "&msg=ok");

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("editError", "No se pudo guardar. Revisa los datos e intenta nuevamente.");
            doGet(request, response);
        }
    }

    private Double parseDouble(String v) {
        try {
            if (v == null || v.isBlank()) return null;
            double value = Double.parseDouble(v);
            if (!Double.isFinite(value)) throw new NumberFormatException();
            return value;
        }
        catch (NumberFormatException ex) { throw new IllegalArgumentException("Número inválido", ex); }
    }

    private Integer parseInt(String v) {
        try { return (v == null || v.isBlank()) ? null : Integer.valueOf(v); }
        catch (NumberFormatException ex) { throw new IllegalArgumentException("Número inválido", ex); }
    }

    /** true si esta cita tiene un pago registrado en estado "Pendiente"
     *  (efectivo elegido en la pasarela, pero Recepcion todavia no lo cobro). */
    private boolean pagoPendiente(Connection con, int idCita) throws java.sql.SQLException {
        String sql = "SELECT estado FROM pago WHERE idCita = ? ORDER BY idPago DESC LIMIT 1";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idCita);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && "Pendiente".equalsIgnoreCase(rs.getString("estado"));
            }
        }
    }
}
