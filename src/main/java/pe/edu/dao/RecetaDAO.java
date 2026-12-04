package pe.edu.dao;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class RecetaDAO {

    private final Connection con;

    public RecetaDAO(Connection con) {
        this.con = con;
    }

    public int crearReceta(int idAtencion, int idPaciente, int idPersonalMedico) throws SQLException {
        if (!perteneceAtencion(idAtencion, idPaciente, idPersonalMedico)) return 0;
        // Conserva la firma existente del procedimiento. La propiedad se
        // valida antes de invocarlo para no romper instalaciones actuales.
        String call = "{CALL sp_CrearRecetaTx(?,?,?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idAtencion);
            cs.setInt(2, idPaciente);
            cs.registerOutParameter(3, Types.INTEGER);
            cs.registerOutParameter(4, Types.VARCHAR);
            cs.execute();
            return cs.getInt(3);
        }
    }

    public boolean agregarDetalle(int idReceta, int idMedicamento,
                                  int cantidad, String indicaciones, int idPersonalMedico) throws SQLException {
        if (idReceta <= 0 || idMedicamento <= 0 || cantidad <= 0
                || indicaciones == null || indicaciones.length() > 1000
                || !perteneceReceta(idReceta, idPersonalMedico)) return false;
        String call = "{CALL sp_AgregarDetalleReceta(?,?,?,?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idReceta);
            cs.setInt(2, idMedicamento);
            cs.setInt(3, cantidad);
            cs.setString(4, indicaciones);
            cs.registerOutParameter(5, Types.VARCHAR);
            cs.execute();
            return "OK".equals(cs.getString(5));
        }
    }

    private boolean perteneceAtencion(int idAtencion, int idPaciente, int idPersonalMedico)
            throws SQLException {
        String sql = "SELECT 1 FROM atencionmedica a JOIN cita c ON c.idCita = a.idCita "
                   + "WHERE a.idAtencion = ? AND c.idPaciente = ? AND c.idPersonalMedico = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idAtencion);
            ps.setInt(2, idPaciente);
            ps.setInt(3, idPersonalMedico);
            try (ResultSet rs = ps.executeQuery()) { return rs.next(); }
        }
    }

    private boolean perteneceReceta(int idReceta, int idPersonalMedico) throws SQLException {
        String sql = "SELECT 1 FROM receta r JOIN atencionmedica a ON a.idAtencion = r.idAtencion "
                   + "JOIN cita c ON c.idCita = a.idCita "
                   + "WHERE r.idReceta = ? AND c.idPersonalMedico = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idReceta);
            ps.setInt(2, idPersonalMedico);
            try (ResultSet rs = ps.executeQuery()) { return rs.next(); }
        }
    }

    public List<Map<String, Object>> listarPendientes() {
        List<Map<String, Object>> lista = new ArrayList<>();
        String call = "{CALL sp_ListarRecetasPendientes()}";
        try (CallableStatement cs = con.prepareCall(call);
             ResultSet rs = cs.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("idReceta",        rs.getInt("idReceta"));
                row.put("idPaciente",      rs.getInt("idPaciente"));
                row.put("nombrePaciente",  rs.getString("nombrePaciente"));
                row.put("fecha",           rs.getString("fecha"));
                row.put("estado",          rs.getString("estado"));
                row.put("detalle",         rs.getString("detalle"));
                lista.add(row);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    /**
     * Nombre del paciente y diagnostico de la atencion, para mostrarlos en
     * el formulario de receta (antes se esperaban como parametro de URL que
     * ningun caller enviaba, y siempre salia "No especificado"). Se limita
     * a atenciones del medico logueado, igual que el resto de consultas
     * del panel medico.
     */
    public Map<String, Object> obtenerInfoAtencion(int idAtencion, int idPersonalMedico) {
        String sql = "SELECT a.diagnostico, up.nombre AS nombrePaciente "
                   + "FROM atencionmedica a "
                   + "JOIN cita c ON a.idCita = c.idCita "
                   + "JOIN paciente p ON c.idPaciente = p.idPaciente "
                   + "JOIN usuario up ON p.idUsuario = up.idUsuario "
                   + "WHERE a.idAtencion = ? AND c.idPersonalMedico = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idAtencion);
            ps.setInt(2, idPersonalMedico);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("nombrePaciente", rs.getString("nombrePaciente"));
                    row.put("diagnostico", rs.getString("diagnostico"));
                    return row;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /** Recetas emitidas por el medico logueado, con sus medicamentos, para
     *  la seccion "Mis Recetas Emitidas" (antes no existia forma de volver
     *  a ver una receta una vez emitida). */
    public List<Map<String, Object>> listarPorMedico(int idPersonalMedico) {
        List<Map<String, Object>> lista = new ArrayList<>();
        String sql = "SELECT r.idReceta, r.fecha, r.estado, up.nombre AS nombrePaciente, "
                   + "GROUP_CONCAT(m.nombre SEPARATOR ', ') AS medicamentos "
                   + "FROM receta r "
                   + "JOIN atencionmedica a ON r.idAtencion = a.idAtencion "
                   + "JOIN cita c ON a.idCita = c.idCita "
                   + "JOIN paciente p ON c.idPaciente = p.idPaciente "
                   + "JOIN usuario up ON p.idUsuario = up.idUsuario "
                   + "LEFT JOIN detallereceta d ON d.idReceta = r.idReceta "
                   + "LEFT JOIN medicamento m ON d.idMedicamento = m.idMedicamento "
                   + "WHERE c.idPersonalMedico = ? "
                   + "GROUP BY r.idReceta, r.fecha, r.estado, up.nombre "
                   + "ORDER BY r.fecha DESC, r.idReceta DESC";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPersonalMedico);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("idReceta", rs.getInt("idReceta"));
                    row.put("fecha", rs.getString("fecha"));
                    row.put("estado", rs.getString("estado"));
                    row.put("nombrePaciente", rs.getString("nombrePaciente"));
                    row.put("medicamentos", rs.getString("medicamentos"));
                    lista.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    /** Atenciones ya registradas por el medico logueado que todavia NO
     *  tienen una receta emitida — antes la unica forma de llegar a la
     *  pantalla de receta era un boton efimero que aparecia una sola vez,
     *  justo despues de "Guardar Atencion"; si el medico lo perdia (recargaba
     *  la pagina, navegaba a otro lado) no habia forma de volver a
     *  encontrarla. Esta lista alimenta un selector persistente. */
    public List<Map<String, Object>> listarAtencionesSinReceta(int idPersonalMedico) {
        List<Map<String, Object>> lista = new ArrayList<>();
        String sql = "SELECT a.idAtencion, a.idCita, c.idPaciente, up.nombre AS nombrePaciente, "
                   + "a.diagnostico, a.fecha "
                   + "FROM atencionmedica a "
                   + "JOIN cita c ON a.idCita = c.idCita "
                   + "JOIN paciente p ON c.idPaciente = p.idPaciente "
                   + "JOIN usuario up ON p.idUsuario = up.idUsuario "
                   + "LEFT JOIN receta r ON r.idAtencion = a.idAtencion "
                   + "WHERE c.idPersonalMedico = ? AND r.idReceta IS NULL "
                   + "ORDER BY a.fecha DESC, a.idAtencion DESC "
                   + "LIMIT 30";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPersonalMedico);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("idAtencion", rs.getInt("idAtencion"));
                    row.put("idPaciente", rs.getInt("idPaciente"));
                    row.put("nombrePaciente", rs.getString("nombrePaciente"));
                    row.put("diagnostico", rs.getString("diagnostico"));
                    row.put("fecha", rs.getString("fecha"));
                    lista.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<Map<String, Object>> listarPorPaciente(int idPaciente) {
        List<Map<String, Object>> lista = new ArrayList<>();
        String call = "{CALL sp_ListarRecetasPorPaciente(?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idPaciente);
            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("idReceta",        rs.getInt("idReceta"));
                    row.put("fecha",           rs.getString("fecha"));
                    row.put("estado",          rs.getString("estado"));
                    row.put("medicamento",     rs.getString("medicamento"));
                    row.put("cantidad",        rs.getInt("cantidad"));
                    row.put("indicaciones",    rs.getString("indicaciones"));
                    lista.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }
}
