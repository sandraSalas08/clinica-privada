/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package pe.edu.dao;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import pe.edu.clases.Cita;
import java.sql.Statement;
import java.sql.SQLException;
import java.sql.Types;

/**
 *
 * @author xyw
 */
public class CitaDAO {
    private final  Connection con;

    public CitaDAO(Connection con) {
        this.con = con;
    }

    // AGENDAR -- Returna el IdCita si se inserta correctamente //
    /** Antes solo devolvia 0/idCita y se perdia el motivo real del rechazo
     *  (ocupado / bloqueado / fuera de disponibilidad), asi que el paciente
     *  siempre veia el mismo mensaje generico "ya tiene una cita" aunque la
     *  razon real fuera otra. Ahora devuelve el resultado tal cual lo da el
     *  procedimiento, y deja el idCita generado en el propio objeto Cita. */
    public String agendarCita(Cita c) throws SQLException {

        String call = "{CALL sp_AgendarCita(?,?,?,?,?,?)}";

        try (CallableStatement cs = con.prepareCall(call)) {

            cs.setInt   (1, c.getIdPaciente());
            cs.setInt   (2, c.getIdPersonalMedico());
            cs.setString(3, c.getFecha());
            cs.setString(4, c.getHora());

            cs.registerOutParameter(5, Types.INTEGER); // p_idCita
            cs.registerOutParameter(6, Types.VARCHAR); // p_resultado

            cs.execute();

            String resultado = cs.getString(6);
            if ("OK".equals(resultado)) {
                c.setIdCita(cs.getInt(5));
            } else {
                System.err.println("sp_AgendarCita: " + resultado);
            }
            return resultado;
        }
    }
    // CANCELAR -- Returna true si se cancela correctamente //
    public boolean cancelarCita(int idCita, int idPaciente) throws SQLException {
        String call = "{CALL sp_CancelarCita(?,?,?)}";
 
        try (CallableStatement cs = con.prepareCall(call)) {
 
            cs.setInt(1, idCita);
            cs.setInt(2, idPaciente);
            cs.registerOutParameter(3, Types.VARCHAR); // p_resultado
 
            cs.execute();
 
            String resultado = cs.getString(3);
            if (!"OK".equals(resultado)) {
                System.err.println("sp_CancelarCita: " + resultado);
                return false;
            }
            return true;
        }

    } 
    // LISTAR POR PACIENTE //
    public List<Cita> listarPorPaciente(int idPaciente) throws SQLException {
 
        List<Cita> lista = new ArrayList<>();
        String call = "{CALL sp_ListarCitasPorPaciente(?)}";

        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idPaciente);
            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) lista.add(mapRow(rs, false));
            }
        }
        return lista;

    }
    public List<Cita> listarTodas(String estado, String fechaDesde, String fechaHasta)
            throws SQLException {

        List<Cita> lista = new ArrayList<>();
        String call = "{CALL sp_ListarCitas(?,?,?)}";

        try (CallableStatement cs = con.prepareCall(call)) {
            if (estado != null && !estado.isBlank()) {
                cs.setString(1, estado);
            } else {
                cs.setNull(1, Types.VARCHAR);
            }
            if (fechaDesde != null && !fechaDesde.isBlank()) {
                cs.setString(2, fechaDesde);
            } else {
                cs.setNull(2, Types.VARCHAR);
            }
            if (fechaHasta != null && !fechaHasta.isBlank()) {
                cs.setString(3, fechaHasta);
            } else {
                cs.setNull(3, Types.VARCHAR);
            }

            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) {
                    Cita c = new Cita();
                    c.setIdCita(rs.getInt("idCita"));
                    c.setIdPaciente(rs.getInt("idPaciente"));
                    c.setIdPersonalMedico(rs.getInt("idPersonalMedico"));
                    c.setFecha(rs.getString("fecha"));
                    c.setHora(rs.getString("hora"));
                    c.setEstado(rs.getString("estado"));
                    c.setNombrePaciente(rs.getString("nombrePaciente"));
                    c.setNombreMedico(rs.getString("nombreMedico"));
                    lista.add(c);
                }
            }
        }
        return lista;
    }
    public String transferirCita(int idCita, int nuevoIdMedico) throws SQLException {
        String call = "{CALL sp_TransferirCita(?, ?, ?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idCita);
            cs.setInt(2, nuevoIdMedico);
            cs.registerOutParameter(3, Types.VARCHAR);
            cs.execute();
            return cs.getString(3);
        }
    }
    /** Horas ya ocupadas (cita no cancelada) de un medico en una fecha, para
     *  marcarlas en rojo en el selector de hora al agendar — antes el
     *  paciente recien se enteraba de que la hora estaba ocupada despues de
     *  intentar agendar. Cada cita reserva 1 hora completa (ver
     *  sp_AgendarCita), asi que aqui se devuelve tambien la media hora
     *  vecina para que el frontend la marque igual de ocupada. */
    public List<String> listarHorasOcupadas(int idPersonalMedico, String fecha) {
        List<String> horas = new ArrayList<>();
        String sql = "SELECT DATE_FORMAT(hora, '%H:%i') AS hora FROM cita "
                   + "WHERE idPersonalMedico = ? AND fecha = ? AND estado <> 'Cancelada'";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPersonalMedico);
            ps.setString(2, fecha);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) horas.add(rs.getString("hora"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return horas;
    }

    /** Bloqueos de horario (vacaciones, permisos, etc.) del medico en una
     *  fecha, como pares "horaInicio-horaFin", para marcarlos en rojo igual
     *  que una hora ocupada — sp_AgendarCita ya los rechaza igual, pero
     *  antes el paciente recien se enteraba despues de intentar agendar. */
    public List<String> listarBloqueosDelDia(int idPersonalMedico, String fecha) {
        List<String> bloqueos = new ArrayList<>();
        String sql = "SELECT DATE_FORMAT(horaInicio, '%H:%i') AS hi, DATE_FORMAT(horaFin, '%H:%i') AS hf "
                   + "FROM horariobloqueado WHERE idPersonalMedico = ? AND fecha = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPersonalMedico);
            ps.setString(2, fecha);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) bloqueos.add(rs.getString("hi") + "-" + rs.getString("hf"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return bloqueos;
    }

    //VALIDAR CITA OCUPADA
    public boolean existeCita(int idPersonalMedico, String fecha, String hora) {

        String sql = "SELECT 1 FROM Cita "
                   + "WHERE idPersonalMedico=? AND fecha=? AND hora=? "
                   + "AND estado <> 'CANCELADA'";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, idPersonalMedico);
            ps.setString(2, fecha);
            ps.setString(3, hora);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    // LISTAR POR MEDICO //
    /** El doctor delega una cita pendiente suya a uno de sus practicantes
     *  asignados (el paciente nunca elige practicante directamente al
     *  agendar). Solo aplica si la cita todavia no entro a atencion y le
     *  pertenece realmente al doctor que la delega — evita que un doctor
     *  mueva una cita que no es suya. Antes solo aceptaba estado='Pendiente'
     *  exacto, pero la agenda tambien ofrece "Delegar" en citas 'Confirmada'
     *  (mismo criterio que usa agendaMedico.jsp para el boton), asi que
     *  siempre fallaba con esas y mostraba "Error".
     */
    public boolean delegarAPracticante(int idCita, int idDoctor, int idPracticante) throws SQLException {
        String sql = "UPDATE cita SET idPersonalMedico = ? "
                   + "WHERE idCita = ? AND idPersonalMedico = ? "
                   + "AND estado IN ('Pendiente','Confirmada','Solicitada')";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPracticante);
            ps.setInt(2, idCita);
            ps.setInt(3, idDoctor);
            return ps.executeUpdate() > 0;
        }
    }

    public List<Cita> listarPorMedico(int idPersonalMedico) throws SQLException {
        
       List<Cita> lista = new ArrayList<>();
        String call = "{CALL sp_ListarCitasPorMedico(?)}";

        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idPersonalMedico);
            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) lista.add(mapRow(rs, true));
            }
        }
        return lista;

    }
    // OBTENER MEDICO POR idUsuario //
    public int obtenerIdPersonalMedico(int idUsuario) throws SQLException {
        
        String sql = "SELECT idPersonalMedico FROM personalmedico WHERE idUsuario = ?";
 
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt("idPersonalMedico");
            }
        }
        return -1;
    }
    // ¿Está ya atendida? //
    public boolean estaAtendida(int idCita) throws SQLException {
 
        String sql = "SELECT estado FROM cita WHERE idCita = ?";
 
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idCita);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return "Atendida".equalsIgnoreCase(rs.getString("estado"));
            }
        }
        return false;
    }

    /** Comprueba que la cita pertenece al paciente y profesional de la sesión. */
    public boolean perteneceAProfesional(int idCita, int idPaciente, int idPersonalMedico)
            throws SQLException {
        String sql = "SELECT 1 FROM cita WHERE idCita = ? AND idPaciente = ? AND idPersonalMedico = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idCita);
            ps.setInt(2, idPaciente);
            ps.setInt(3, idPersonalMedico);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /** Comprueba que una atención corresponda al paciente y profesional autenticados. */
    public boolean pertenecePacienteAAtencion(int idAtencion, int idPaciente, int idPersonalMedico)
            throws SQLException {
        String sql = "SELECT 1 FROM atencionmedica a "
                   + "JOIN cita c ON c.idCita = a.idCita "
                   + "WHERE a.idAtencion = ? AND c.idPaciente = ? AND c.idPersonalMedico = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idAtencion);
            ps.setInt(2, idPaciente);
            ps.setInt(3, idPersonalMedico);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public boolean eliminarCita(int idCita, int idPaciente) {
        String call = "{CALL sp_EliminarCita(?,?,?)}";

        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idCita);
            cs.setInt(2, idPaciente);
            cs.registerOutParameter(3, Types.VARCHAR); // p_resultado
            cs.execute();

            String resultado = cs.getString(3);
            if (!"OK".equals(resultado)) {
                System.err.println("sp_EliminarCita: " + resultado);
                return false;
            }
            return true;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
 
    public void marcarAtendida(int idCita) {
        String sql = "UPDATE Cita SET estado='Atendida' WHERE idCita=?";

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idCita);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public boolean actualizarEstadoCita(int idCita, String nuevoEstado) {
        if (idCita <= 0 || nuevoEstado == null
                || !java.util.Set.of("Confirmada", "En Espera", "En Atencion", "Cancelada")
                .contains(nuevoEstado)) {
            return false;
        }
        String call = "{CALL sp_ActualizarEstadoCita(?,?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idCita);
            cs.setString(2, nuevoEstado);
            cs.registerOutParameter(3, Types.VARCHAR);
            cs.execute();
            return "OK".equals(cs.getString(3));
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    /** Actualiza únicamente citas asignadas al profesional autenticado. */
    public boolean actualizarEstadoCitaDeMedico(int idCita, int idPersonalMedico, String nuevoEstado)
            throws SQLException {
        if (idCita <= 0 || idPersonalMedico <= 0 || !"En Atencion".equals(nuevoEstado)) {
            return false;
        }
        String sql = "UPDATE cita SET estado = ? WHERE idCita = ? AND idPersonalMedico = ? "
                + "AND estado IN ('Pendiente', 'Solicitada', 'Confirmada')";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, nuevoEstado);
            ps.setInt(2, idCita);
            ps.setInt(3, idPersonalMedico);
            return ps.executeUpdate() == 1;
        }
    }

    public boolean finalizarAtencionTx(int idCita, int idPaciente, String diagnostico, String tratamiento, String observaciones) {
        String call = "{CALL sp_FinalizarAtencionTx(?,?,?,?,?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idCita);
            cs.setInt(2, idPaciente);
            cs.setString(3, diagnostico);
            cs.setString(4, tratamiento);
            cs.setString(5, observaciones);
            cs.registerOutParameter(6, Types.VARCHAR);
            cs.execute();
            return "OK".equals(cs.getString(6));
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    public void agregarDetalle(int idHistoria, int idAtencion) {

        String sql = "INSERT INTO Detallehistoria (idHistoria, idAtencion) VALUES (?, ?)";

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idHistoria);
            ps.setInt(2, idAtencion);
            ps.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
    public int obtenerOCrearHistoria(int idPaciente) {
        String sql = "SELECT idHistoria FROM HistoriaClinica WHERE idPaciente = ?";

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPaciente);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getInt("idHistoria");
            }

            // si no existe, crear
            String insert = "INSERT INTO historiaClinica (idPaciente, fechaCreacion) VALUES (?, CURDATE())";
            PreparedStatement ps2 = con.prepareStatement(insert, Statement.RETURN_GENERATED_KEYS);
            ps2.setInt(1, idPaciente);
            ps2.executeUpdate();

            ResultSet rs2 = ps2.getGeneratedKeys();
            if (rs2.next()) {
                return rs2.getInt(1);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }
    private Cita mapRow(ResultSet rs, boolean esPorMedico) throws SQLException {
        Cita c = new Cita();
        c.setIdCita           (rs.getInt   ("idCita"));
        c.setIdPaciente       (rs.getInt   ("idPaciente"));
        c.setIdPersonalMedico (rs.getInt   ("idPersonalMedico"));
        c.setFecha            (rs.getString("fecha"));
        c.setHora             (rs.getString("hora"));
        c.setEstado           (rs.getString("estado"));

        if (esPorMedico) {
            c.setNombrePaciente(rs.getString("nombrePaciente"));
        } else {
            c.setNombreMedico(rs.getString("nombreMedico"));
        }
        // Antes solo se leia tipoCita cuando esPorMedico=true, asi que en
        // "Mis Citas" del paciente (esPorMedico=false) siempre quedaba null
        // y el JSP lo mostraba como "Presencial" por defecto sin importar
        // el tipo real.
        try {
            c.setTipoCita(rs.getString("tipoCita"));
        } catch (SQLException ignorada) {
            // columna nueva: si el resultset no la trae (otro SP), queda null
        }
        try {
            c.setPagoEstado(rs.getString("pagoEstado"));
        } catch (SQLException ignorada) {
            // idem: solo la trae sp_ListarCitasPorMedico por ahora
        }
        return c;
    }
    public List<Cita> listarHoyPorMedico(int idPersonalMedico) throws SQLException {

        List<Cita> lista = new ArrayList<>();

        String sql = """
            SELECT c.idCita,
                   c.idPaciente,
                   c.idPersonalMedico,
                   c.fecha,
                   c.hora,
                   c.estado,
                   u.nombre AS nombrePaciente
            FROM   cita c
            JOIN   paciente p ON c.idPaciente = p.idPaciente
            JOIN   usuario  u ON p.idUsuario  = u.idUsuario
            WHERE  c.idPersonalMedico = ?
              AND  c.fecha  = CURDATE()
              AND  c.estado = 'Pendiente'
            ORDER  BY c.hora ASC
            """;

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPersonalMedico);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Cita c = new Cita();
                    c.setIdCita          (rs.getInt   ("idCita"));
                    c.setIdPaciente      (rs.getInt   ("idPaciente"));
                    c.setIdPersonalMedico(rs.getInt   ("idPersonalMedico"));
                    c.setFecha           (rs.getString("fecha"));
                    c.setHora            (rs.getString("hora"));
                    c.setEstado          (rs.getString("estado"));
                    c.setNombrePaciente  (rs.getString("nombrePaciente"));
                    lista.add(c);
                }
            }
        }
        return lista;
    }
    public List<Cita> listarPendientesSinTeleconsulta(int idPersonalMedico)
            throws SQLException {

        List<Cita> lista = new ArrayList<>();

        String sql = """
            SELECT c.idCita,
                   c.idPaciente,
                   c.idPersonalMedico,
                   c.fecha,
                   c.hora,
                   c.estado,
                   u.nombre AS nombrePaciente
            FROM   cita c
            JOIN   paciente p ON c.idPaciente = p.idPaciente
            JOIN   usuario  u ON p.idUsuario  = u.idUsuario
            WHERE  c.idPersonalMedico = ?
              AND  c.estado = 'Pendiente'
              AND  c.idCita NOT IN (SELECT idCita FROM teleconsulta)
            ORDER  BY c.fecha ASC, c.hora ASC
            """;

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPersonalMedico);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Cita c = new Cita();
                    c.setIdCita          (rs.getInt   ("idCita"));
                    c.setIdPaciente      (rs.getInt   ("idPaciente"));
                    c.setIdPersonalMedico(rs.getInt   ("idPersonalMedico"));
                    c.setFecha           (rs.getString("fecha"));
                    c.setHora            (rs.getString("hora"));
                    c.setEstado          (rs.getString("estado"));
                    c.setNombrePaciente  (rs.getString("nombrePaciente"));
                    lista.add(c);
                }
            }
        }
        return lista;
    }
    public int reprogramarCita(int idCitaOriginal, String nuevaFecha, String nuevaHora, int nuevoIdMedico) {
        String call = "{CALL sp_ReprogramarCitaTx(?,?,?,?,?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt   (1, idCitaOriginal);
            cs.setString(2, nuevaFecha);
            cs.setString(3, nuevaHora);
            cs.setInt   (4, nuevoIdMedico);
            cs.registerOutParameter(5, Types.INTEGER);
            cs.registerOutParameter(6, Types.VARCHAR);
            cs.execute();
            String resultado = cs.getString(6);
            if (!"OK".equals(resultado)) {
                System.err.println("sp_ReprogramarCitaTx: " + resultado);
                return 0;
            }
            return cs.getInt(5);
        } catch (SQLException e) {
            e.printStackTrace();
            return 0;
        }
    }

    // Método transaccional para eliminar/cancelar la cita en cascada
    public boolean eliminarCitaTransaccional(int idCita, int idPaciente) {
        boolean exito = false;
        // Llamada al Stored Procedure que creaste en MySQL
        String sql = "{CALL sp_EliminarCita(?, ?, ?)}";

        try (CallableStatement cs = con.prepareCall(sql)) {

            // Pasamos los parámetros de entrada (IN)
            cs.setInt(1, idCita);
            cs.setInt(2, idPaciente);

            // Registramos el parámetro de salida (OUT)
            cs.registerOutParameter(3, java.sql.Types.VARCHAR);

            // Ejecutamos la transacción completa
            cs.execute();

            // Capturamos la respuesta de la base de datos
            String resultado = cs.getString(3);

            if ("OK".equals(resultado)) {
                exito = true;
            } else {
                System.out.println("Error en SP sp_EliminarCita: " + resultado);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return exito;
    }

    /** Eliminacion desde Admin: a diferencia de sp_EliminarCita (pensado para
     *  que el propio paciente borre su historial ya resuelto), este no exige
     *  que la cita este Cancelada/Atendida ni que pertenezca a un paciente
     *  puntual — el admin puede borrar cualquier cita en cualquier estado,
     *  junto con todo lo que dependa de ella (pago, teleconsulta, receta,
     *  historia clinica). */
    public String eliminarCitaAdmin(int idCita) {
        String call = "{CALL sp_EliminarCitaAdmin(?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idCita);
            cs.registerOutParameter(2, Types.VARCHAR);
            cs.execute();
            return cs.getString(2);
        } catch (SQLException e) {
            e.printStackTrace();
            return "ERROR: excepcion al eliminar";
        }
    }

    public void actualizarExtras(int idCita, String tipoCita, String direccion, double monto) throws SQLException {
        String sqlCita = "UPDATE cita SET tipoCita=?, direccionAtencion=? WHERE idCita=?";
        try (PreparedStatement ps = con.prepareStatement(sqlCita)) {
            ps.setString(1, tipoCita != null ? tipoCita : "Presencial");
            ps.setString(2, direccion);
            ps.setInt(3, idCita);
            ps.executeUpdate();
        }
        // El cobro de la cita ahora vive en su propia tabla (pago), separada
        // de cita, para poder soportar reintentos/anulaciones de pago sin
        // tocar la cita misma.
        // metodoPago es NOT NULL en la tabla; "Pendiente" indica que el paciente
        // aun no elige como pagara (lo hace despues en pagarCita).
        String sqlPago = "INSERT INTO pago (idCita, monto, metodoPago, estado) VALUES (?, ?, 'Pendiente', 'Pendiente')";
        try (PreparedStatement ps = con.prepareStatement(sqlPago)) {
            ps.setInt(1, idCita);
            ps.setDouble(2, monto);
            ps.executeUpdate();
        }
    }

    public boolean confirmarPago(int idCita, String metodo) throws SQLException {
        String call = "{CALL sp_ConfirmarPagoCita(?,?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idCita);
            cs.setString(2, metodo);
            cs.registerOutParameter(3, Types.VARCHAR);
            cs.execute();
            return "OK".equals(cs.getString(3));
        }
    }

    /** Igual que citasHoyRecepcion() pero para un rango de fechas, no solo
     *  hoy — para que "Gestion de Citas" tambien pueda ver y cobrar el
     *  efectivo pendiente de citas de otros dias, no solo desde "Citas de
     *  Hoy" en el Panel Principal. */
    public java.util.List<java.util.Map<String,Object>> listarConPago(String fechaDesde, String fechaHasta) {
        java.util.List<java.util.Map<String,Object>> lista = new java.util.ArrayList<>();
        String sql = "SELECT c.idCita, c.idPaciente, c.fecha, c.hora, c.tipoCita, "
                   + "COALESCE(pg.estado, 'Pendiente') AS pagoEstado, pg.metodoPago AS metodoPago, "
                   + "COALESCE(pg.monto, 50.00) AS montoCita, c.estado, "
                   + "up.nombre AS nombrePaciente, um.nombre AS nombreMedico "
                   + "FROM cita c "
                   + "JOIN paciente p ON c.idPaciente = p.idPaciente "
                   + "JOIN usuario up ON p.idUsuario = up.idUsuario "
                   + "JOIN personalmedico pm ON c.idPersonalMedico = pm.idPersonalMedico "
                   + "JOIN usuario um ON pm.idUsuario = um.idUsuario "
                   + "LEFT JOIN pago pg ON pg.idCita = c.idCita "
                   + "WHERE (? IS NULL OR c.fecha >= ?) AND (? IS NULL OR c.fecha <= ?) "
                   + "ORDER BY c.fecha DESC, c.hora DESC";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, fechaDesde);
            ps.setString(2, fechaDesde);
            ps.setString(3, fechaHasta);
            ps.setString(4, fechaHasta);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    java.util.Map<String,Object> row = new java.util.LinkedHashMap<>();
                    row.put("idCita",         rs.getInt("idCita"));
                    row.put("idPaciente",     rs.getInt("idPaciente"));
                    row.put("fecha",          rs.getString("fecha"));
                    row.put("hora",           rs.getString("hora"));
                    row.put("tipoCita",       rs.getString("tipoCita"));
                    row.put("pagoEstado",     rs.getString("pagoEstado"));
                    row.put("metodoPago",     rs.getString("metodoPago"));
                    row.put("montoCita",      rs.getDouble("montoCita"));
                    row.put("estado",         rs.getString("estado"));
                    row.put("nombrePaciente", rs.getString("nombrePaciente"));
                    row.put("nombreMedico",   rs.getString("nombreMedico"));
                    lista.add(row);
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return lista;
    }

    public java.util.List<java.util.Map<String,Object>> citasHoyRecepcion() throws SQLException {
        java.util.List<java.util.Map<String,Object>> lista = new java.util.ArrayList<>();
        String call = "{CALL sp_CitasHoyRecepcion()}";
        try (CallableStatement cs = con.prepareCall(call);
             ResultSet rs = cs.executeQuery()) {
            while (rs.next()) {
                java.util.Map<String,Object> row = new java.util.LinkedHashMap<>();
                row.put("idCita",            rs.getInt("idCita"));
                row.put("hora",              rs.getString("hora"));
                row.put("tipoCita",          rs.getString("tipoCita"));
                row.put("pagoEstado",        rs.getString("pagoEstado"));
                row.put("metodoPago",        rs.getString("metodoPago"));
                row.put("montoCita",         rs.getDouble("montoCita"));
                row.put("estado",            rs.getString("estado"));
                row.put("direccionAtencion", rs.getString("direccionAtencion"));
                row.put("nombrePaciente",    rs.getString("nombrePaciente"));
                row.put("nombreMedico",      rs.getString("nombreMedico"));
                lista.add(row);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return lista;
    }
}
