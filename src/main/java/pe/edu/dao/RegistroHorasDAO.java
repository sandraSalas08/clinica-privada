package pe.edu.dao;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class RegistroHorasDAO {

    private final Connection con;

    public RegistroHorasDAO(Connection con) {
        this.con = con;
    }

    /** Devuelve el resultado real del procedimiento (antes se ignoraba y
     *  siempre se mostraba "OK", incluso cuando ya habia una entrada
     *  abierta hoy sin registrar salida para ese practicante). */
    public String registrarEntrada(int idPracticante, int idDoctor,
                                String actividad) throws SQLException {
        String call = "{CALL sp_RegistrarEntrada(?,?,?,?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idPracticante);
            cs.setInt(2, idDoctor);
            cs.setString(3, actividad);
            cs.registerOutParameter(4, Types.INTEGER);
            cs.registerOutParameter(5, Types.VARCHAR);
            cs.execute();
            return cs.getString(5);
        }
    }

    public boolean registrarSalida(int idRegistro) throws SQLException {
        String call = "{CALL sp_RegistrarSalida(?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idRegistro);
            cs.registerOutParameter(2, Types.VARCHAR);
            cs.execute();
            return "OK".equals(cs.getString(2));
        }
    }

    public List<Map<String, Object>> listarPorPracticante(int idPracticante) {
        List<Map<String, Object>> lista = new ArrayList<>();
        String call = "{CALL sp_ListarHorasPorPracticante(?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idPracticante);
            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("idRegistro",     rs.getInt("idRegistro"));
                    row.put("nombreDoctor",   rs.getString("nombreDoctor"));
                    row.put("actividad",      rs.getString("actividad"));
                    row.put("horaEntrada",    rs.getString("horaEntrada"));
                    row.put("horaSalida",     rs.getString("horaSalida"));
                    row.put("fecha",          rs.getString("fecha"));
                    lista.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<Map<String, Object>> listarPorSupervisor(int idDoctor) {
        List<Map<String, Object>> lista = new ArrayList<>();
        String sql = "SELECT r.idRegistro, r.fecha, r.horaEntrada, r.horaSalida, r.totalHoras, r.actividad, "
                   + "up.nombre AS nombrePracticante "
                   + "FROM registrohoras r "
                   + "JOIN personalmedico pm ON r.idPracticante = pm.idPersonalMedico "
                   + "JOIN usuario up ON pm.idUsuario = up.idUsuario "
                   + "WHERE r.idDoctorSupervisor = ? "
                   + "ORDER BY r.fecha DESC, r.horaEntrada DESC";
        try (java.sql.PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idDoctor);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("idRegistro", rs.getInt("idRegistro"));
                    row.put("nombrePracticante", rs.getString("nombrePracticante"));
                    row.put("actividad", rs.getString("actividad"));
                    row.put("horaEntrada", rs.getString("horaEntrada"));
                    row.put("horaSalida", rs.getString("horaSalida"));
                    row.put("totalHoras", rs.getObject("totalHoras"));
                    row.put("fecha", rs.getString("fecha"));
                    lista.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<Map<String, Object>> resumenHoras() {
        List<Map<String, Object>> lista = new ArrayList<>();
        String call = "{CALL sp_ResumenHorasPracticantes()}";
        try (CallableStatement cs = con.prepareCall(call);
             ResultSet rs = cs.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("idPracticante",     rs.getInt("idPracticante"));
                row.put("nombrePracticante", rs.getString("nombrePracticante"));
                row.put("totalRegistros",    rs.getInt("totalRegistros"));
                row.put("totalHoras",        rs.getDouble("totalHorasAcumuladas"));
                row.put("primeraFecha",      rs.getString("primeraFecha"));
                row.put("ultimaFecha",       rs.getString("ultimaFecha"));
                lista.add(row);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }
}
