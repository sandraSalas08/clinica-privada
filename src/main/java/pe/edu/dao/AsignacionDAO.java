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

public class AsignacionDAO {

    private final Connection con;

    public AsignacionDAO(Connection con) {
        this.con = con;
    }

    public String asignar(int idPracticante, int idDoctor,
                          String fechaInicio) throws SQLException {
        // Solo una fila por practicante: si ya tenia una asignacion, se borra
        // (no se guarda historial) antes de crear la nueva.
        String sqlBorrar = "DELETE FROM asignacionpracticante WHERE idPracticante = ?";
        try (java.sql.PreparedStatement ps = con.prepareStatement(sqlBorrar)) {
            ps.setInt(1, idPracticante);
            ps.executeUpdate();
        }

        String call = "{CALL sp_AsignarPracticante(?,?,?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idPracticante);
            cs.setInt(2, idDoctor);
            cs.setString(3, fechaInicio);
            cs.registerOutParameter(4, Types.VARCHAR);
            cs.execute();
            return cs.getString(4);
        }
    }

    /** idPersonalMedico del doctor que supervisa actualmente a este practicante, o 0 si no tiene. */
    public int obtenerIdSupervisorActivo(int idPracticante) {
        String sql = "SELECT idDoctorSupervisor FROM asignacionpracticante "
                   + "WHERE idPracticante = ? ORDER BY fechaInicio DESC LIMIT 1";
        try (java.sql.PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPracticante);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt("idDoctorSupervisor") : 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    public List<Map<String, Object>> listarTodas() {
        List<Map<String, Object>> lista = new ArrayList<>();
        String call = "{CALL sp_ListarAsignaciones()}";
        try (CallableStatement cs = con.prepareCall(call);
             ResultSet rs = cs.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("idAsignacion",       rs.getInt("idAsignacion"));
                row.put("nombrePracticante",  rs.getString("nombrePracticante"));
                row.put("nombreDoctor",       rs.getString("nombreDoctor"));
                row.put("fechaInicio",        rs.getString("fechaInicio"));
                lista.add(row);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    /** Practicantes actualmente supervisados por este doctor (para el registro de horas). */
    public List<pe.edu.clases.PersonalMedico> listarPracticantesPorDoctor(int idDoctor) {
        List<pe.edu.clases.PersonalMedico> lista = new ArrayList<>();
        String sql = """
            SELECT pm.idPersonalMedico, u.nombre, e.especialidad
            FROM asignacionpracticante a
            JOIN personalmedico pm ON a.idPracticante = pm.idPersonalMedico
            JOIN usuario u ON pm.idUsuario = u.idUsuario
            LEFT JOIN especialidad e ON pm.idEspecialidad = e.idEspecialidad
            WHERE a.idDoctorSupervisor = ?
            ORDER BY u.nombre
            """;
        try (java.sql.PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idDoctor);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    pe.edu.clases.PersonalMedico p = new pe.edu.clases.PersonalMedico();
                    p.setIdPersonalMedico(rs.getInt("idPersonalMedico"));
                    p.setNombre(rs.getString("nombre"));
                    p.setEspecialidad(rs.getString("especialidad"));
                    lista.add(p);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    /** idPracticante -> nombre del doctor que lo supervisa actualmente (una sola fila por practicante). */
    public Map<Integer, String> obtenerSupervisorActualPorPracticante() {
        Map<Integer, String> mapa = new LinkedHashMap<>();
        String sql = """
            SELECT a.idPracticante, ud.nombre AS nombreDoctor
            FROM asignacionpracticante a
            JOIN personalmedico pmd ON a.idDoctorSupervisor = pmd.idPersonalMedico
            JOIN usuario ud ON pmd.idUsuario = ud.idUsuario
            """;
        try (java.sql.PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                mapa.put(rs.getInt("idPracticante"), rs.getString("nombreDoctor"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return mapa;
    }

    /** Nombre del doctor que supervisa actualmente a este practicante, o null si no tiene.
     *  Usado para mostrarle al practicante de quien recibe sus citas delegadas. */
    public String obtenerNombreSupervisor(int idPracticante) {
        String sql = """
            SELECT ud.nombre AS nombreDoctor
            FROM asignacionpracticante a
            JOIN personalmedico pmd ON a.idDoctorSupervisor = pmd.idPersonalMedico
            JOIN usuario ud ON pmd.idUsuario = ud.idUsuario
            WHERE a.idPracticante = ?
            ORDER BY a.fechaInicio DESC LIMIT 1
            """;
        try (java.sql.PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPracticante);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getString("nombreDoctor") : null;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    /** Elimina la asignacion por completo (no se guarda historial). */
    public boolean eliminar(int idAsignacion) throws SQLException {
        String sql = "DELETE FROM asignacionpracticante WHERE idAsignacion = ?";
        try (java.sql.PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idAsignacion);
            return ps.executeUpdate() > 0;
        }
    }
}
