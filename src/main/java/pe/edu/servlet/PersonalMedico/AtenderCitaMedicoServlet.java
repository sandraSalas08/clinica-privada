/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package pe.edu.servlet.PersonalMedico;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import pe.edu.conexion.Conexion;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.Paciente;
import pe.edu.clases.Triaje;
import pe.edu.dao.PacienteDAO;
import pe.edu.dao.TriajeDAO;
import pe.edu.service.TransaccionService;
import pe.edu.service.TransaccionService.ResultadoTransaccion;

/**
 *
 * @author xyw
 */
@WebServlet(name = "AtenderCitaMedicoServlet", urlPatterns = {"/personalMedico/atenderCita"})
public class AtenderCitaMedicoServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (!esmedico(session)) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return;
        }
 
        // 1. Capturamos los parámetros que vienen en la URL
        String idCita = request.getParameter("idCita");
        String idPaciente = request.getParameter("idPaciente");

        // 2. Los guardamos como atributos para que el JSP pueda leerlos
        request.setAttribute("idCita", idCita);
        request.setAttribute("idPaciente", idPaciente);

        // 3. Datos médicos ya registrados del paciente (peso, talla, tipo de
        // sangre, alergias) para que el médico los vea/complete durante la atención.
        if (idPaciente != null) {
            try (Connection con = new Conexion().conecta()) {
                Paciente p = new PacienteDAO(con).buscarPorId(Integer.parseInt(idPaciente));
                if (p != null) {
                    request.setAttribute("pesoPaciente", p.getPeso());
                    request.setAttribute("tallaPaciente", p.getTalla());
                    request.setAttribute("tipoSangrePaciente", p.getTipoSangre());
                    request.setAttribute("alergiasPaciente", p.getAlergias());
                }

                // Si enfermeria ya registro el triaje de esta cita, el medico
                // lo ve aqui mismo (de solo lectura) en vez de volver a
                // escribirlo el mismo — evita el dato duplicado/inconsistente.
                if (idCita != null) {
                    Triaje triaje = new TriajeDAO(con).obtenerPorCita(Integer.parseInt(idCita));
                    request.setAttribute("triajeEnfermeria", triaje);

                    // Bloqueo duro: si el paciente eligio pagar en efectivo y
                    // Recepcion todavia no confirmo el cobro, no se deja
                    // registrar la atencion. Antes no habia ningun control:
                    // se podia atender y cerrar la cita sin que nunca se
                    // hubiera cobrado.
                    request.setAttribute("pagoPendiente", pagoPendiente(con, Integer.parseInt(idCita)));
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        request.getRequestDispatcher("/personalMedico/atenderCita.jsp").forward(request, response);

    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (!esmedico(session)) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return;
        }
 
        // Parámetros del formulario
        int    idCita        = Integer.parseInt(request.getParameter("idCita"));
        int    idPaciente    = Integer.parseInt(request.getParameter("idPaciente"));
        String diagnostico   = request.getParameter("diagnostico");
        String tratamiento   = request.getParameter("tratamiento");
        String rawObs        = request.getParameter("observaciones");
        String peso          = request.getParameter("peso");
        String presion       = request.getParameter("presion");
        String temperatura   = request.getParameter("temperatura");
        String talla         = request.getParameter("talla");
        String tipoSangre    = request.getParameter("tipoSangre");
        String alergias      = request.getParameter("alergias");
        String resultadoInforme = request.getParameter("resultado");

        StringBuilder triaje = new StringBuilder();
        if (peso != null && !peso.isBlank()) triaje.append("Peso: ").append(peso).append(" kg | ");
        if (presion != null && !presion.isBlank()) triaje.append("PA: ").append(presion).append(" | ");
        if (temperatura != null && !temperatura.isBlank()) triaje.append("Temp: ").append(temperatura).append("°C | ");
        String observaciones = triaje.length() > 0
            ? "[Triaje] " + triaje.toString().replaceAll(" \\| $","") + " — " + (rawObs != null ? rawObs : "")
            : rawObs;
 
        try (Connection con = new Conexion().conecta()) {

            // Bloqueo duro tambien aqui — el aviso en el formulario es solo
            // visual, esto es lo que realmente impide guardar si alguien
            // manda el POST directo saltandose la pantalla.
            if (pagoPendiente(con, idCita)) {
                request.setAttribute("pagoPendiente", true);
                request.setAttribute("idCita",     idCita);
                request.setAttribute("idPaciente", idPaciente);
                request.setAttribute("error", "No se puede registrar la atención: el pago en efectivo de esta cita todavía no fue confirmado por Recepción.");
                request.getRequestDispatcher("/personalMedico/atenderCita.jsp").forward(request, response);
                return;
            }

            TransaccionService servicio = new TransaccionService(con);

            // ── Operación transaccional vía Stored Procedure ─────────────
            ResultadoTransaccion resultado = servicio.registrarAtencionCompleta(
                    idCita, idPaciente, diagnostico, tratamiento, observaciones);

            // Actualiza los datos médicos del perfil del paciente (peso de este
            // control, talla, tipo de sangre, alergias) — el médico los ve y
            // completa aquí mismo durante la atención.
            try {
                Double pesoNum = (peso != null && !peso.isBlank()) ? Double.valueOf(peso) : null;
                Double tallaNum = (talla != null && !talla.isBlank()) ? Double.valueOf(talla) : null;
                new PacienteDAO(con).actualizarDatosMedicos(idPaciente, pesoNum, tallaNum, tipoSangre, alergias);
            } catch (Exception exDatos) {
                exDatos.printStackTrace();
            }

            if (resultado.isExito()) {
                // Redirigir a agenda con mensaje de éxito e info para crear receta
                int idAtencion = resultado.getIdGenerado();

                // "Mis Resultados" del paciente lee de reporteclinico, pero
                // nada en todo el sistema insertaba ahi — quedaba siempre
                // vacio. Ahora, si el medico completa este campo opcional,
                // se guarda y aparece en el panel del paciente.
                if (resultadoInforme != null && !resultadoInforme.isBlank()) {
                    try {
                        String sqlReporte = "INSERT INTO reporteclinico (idAtencion, idPaciente, descripcion, fecha) "
                                           + "VALUES (?, ?, ?, CURDATE())";
                        try (java.sql.PreparedStatement ps = con.prepareStatement(sqlReporte)) {
                            ps.setInt(1, idAtencion);
                            ps.setInt(2, idPaciente);
                            ps.setString(3, resultadoInforme);
                            ps.executeUpdate();
                        }
                    } catch (Exception exReporte) {
                        exReporte.printStackTrace();
                    }
                }

                // Si esta cita es una teleconsulta, registrar la atencion
                // aqui (mismo formulario completo que una cita presencial)
                // tambien la da por finalizada — antes el panel de
                // Teleconsulta tenia su propio modal simplificado (solo 3
                // campos) con su propio flujo separado, que quedaba
                // desincronizado de este.
                try {
                    String sqlTele = "UPDATE teleconsulta SET estado = 'FINALIZADO' WHERE idCita = ?";
                    try (java.sql.PreparedStatement ps = con.prepareStatement(sqlTele)) {
                        ps.setInt(1, idCita);
                        ps.executeUpdate();
                    }
                } catch (Exception exTele) {
                    exTele.printStackTrace();
                }

                // Antes volvia a la agenda con un banner y un boton "Crear
                // Receta" que habia que apretar aparte. Ahora entra directo
                // a la pantalla de receta con la atencion ya seleccionada,
                // para que el medico la escriba al toque, sin un paso extra.
                response.sendRedirect(request.getContextPath()
                    + "/personalMedico/receta?msg=atendido&idAtencion=" + idAtencion
                    + "&idPaciente=" + idPaciente);
            } else {
                // Volver al formulario con mensaje de error
                request.setAttribute("error", resultado.getMensaje());
                request.setAttribute("idCita",     idCita);
                request.setAttribute("idPaciente", idPaciente);
                request.getRequestDispatcher("/personalMedico/atenderCita.jsp")
                        .forward(request, response);
            }
 
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error interno al registrar la atención.");
            request.getRequestDispatcher("/personalMedico/atenderCita.jsp").forward(request, response);
        }
    }

    private boolean esmedico(HttpSession session) {
        if (session == null) return false;
        String rol = (String) session.getAttribute("rol");
        return "MEDICO".equals(rol) || "PRACTICANTE".equals(rol);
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
