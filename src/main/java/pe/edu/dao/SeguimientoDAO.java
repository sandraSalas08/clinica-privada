package pe.edu.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class SeguimientoDAO {

    private final Connection con;

    public SeguimientoDAO(Connection con) {
        this.con = con;
    }

    /**
     * Registra una nueva evaluación de practicante.
     * @return true si se insertó correctamente.
     */
    public boolean registrar(int idPracticante, int idDoctorSupervisor,
                             String observaciones, int calificacion) {
        String sql = """
            INSERT INTO seguimientopracticante
                (idPracticante, idDoctorSupervisor, observaciones, calificacion, fecha)
            VALUES (?, ?, ?, ?, CURDATE())
            """;
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt   (1, idPracticante);
            ps.setInt   (2, idDoctorSupervisor);
            ps.setString(3, observaciones);
            ps.setInt   (4, calificacion);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Lista todas las evaluaciones con nombres de practicante y supervisor.
     * Cada Map contiene: idSeguimiento, nombrePracticante, especialidadPracticante,
     * nombreSupervisor, calificacion, observaciones, fecha.
     */
    public List<Map<String, Object>> listarTodos() {
        List<Map<String, Object>> lista = new ArrayList<>();
        String sql = """
            SELECT s.idSeguimiento,
                   up.nombre  AS nombrePracticante,
                   e1.especialidad AS especialidadPracticante,
                   ud.nombre  AS nombreSupervisor,
                   s.calificacion,
                   s.observaciones,
                   s.fecha
            FROM   seguimientopracticante s
            JOIN   personalmedico prac ON s.idPracticante      = prac.idPersonalMedico
            JOIN   usuario        up   ON prac.idUsuario        = up.idUsuario
            LEFT JOIN especialidad e1  ON prac.idEspecialidad   = e1.idEspecialidad
            JOIN   personalmedico sup  ON s.idDoctorSupervisor  = sup.idPersonalMedico
            JOIN   usuario        ud   ON sup.idUsuario         = ud.idUsuario
            ORDER  BY s.fecha DESC, s.idSeguimiento DESC
            """;
        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("idSeguimiento",          rs.getInt   ("idSeguimiento"));
                row.put("nombrePracticante",       rs.getString("nombrePracticante"));
                row.put("especialidadPracticante", rs.getString("especialidadPracticante"));
                row.put("nombreSupervisor",        rs.getString("nombreSupervisor"));
                row.put("calificacion",            rs.getInt   ("calificacion"));
                row.put("observaciones",           rs.getString("observaciones"));
                row.put("fecha",                   rs.getString("fecha"));
                lista.add(row);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    /**
     * Evaluaciones recibidas por un practicante especifico (su "libreta de
     * notas"), con el nombre del supervisor que las registro.
     */
    public List<Map<String, Object>> listarPorPracticante(int idPracticante) {
        List<Map<String, Object>> lista = new ArrayList<>();
        String sql = """
            SELECT s.idSeguimiento,
                   ud.nombre AS nombreSupervisor,
                   s.calificacion,
                   s.observaciones,
                   s.fecha
            FROM   seguimientopracticante s
            JOIN   personalmedico sup ON s.idDoctorSupervisor = sup.idPersonalMedico
            JOIN   usuario        ud  ON sup.idUsuario        = ud.idUsuario
            WHERE  s.idPracticante = ?
            ORDER  BY s.fecha DESC
            """;
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPracticante);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("idSeguimiento",   rs.getInt   ("idSeguimiento"));
                    row.put("nombreSupervisor", rs.getString("nombreSupervisor"));
                    row.put("calificacion",    rs.getInt   ("calificacion"));
                    row.put("observaciones",   rs.getString("observaciones"));
                    row.put("fecha",           rs.getString("fecha"));
                    lista.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    /**
     * Evaluaciones registradas por un médico supervisor específico.
     */
    public List<Map<String, Object>> listarPorSupervisor(int idSupervisor) {
        List<Map<String, Object>> lista = new ArrayList<>();
        String sql = """
            SELECT s.idSeguimiento,
                   up.nombre  AS nombrePracticante,
                   e1.especialidad AS especialidadPracticante,
                   s.calificacion,
                   s.observaciones,
                   s.fecha
            FROM   seguimientopracticante s
            JOIN   personalmedico prac ON s.idPracticante    = prac.idPersonalMedico
            JOIN   usuario        up   ON prac.idUsuario      = up.idUsuario
            LEFT JOIN especialidad e1  ON prac.idEspecialidad = e1.idEspecialidad
            WHERE  s.idDoctorSupervisor = ?
            ORDER  BY s.fecha DESC
            """;
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idSupervisor);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("idSeguimiento",          rs.getInt   ("idSeguimiento"));
                    row.put("nombrePracticante",       rs.getString("nombrePracticante"));
                    row.put("especialidadPracticante", rs.getString("especialidadPracticante"));
                    row.put("calificacion",            rs.getInt   ("calificacion"));
                    row.put("observaciones",           rs.getString("observaciones"));
                    row.put("fecha",                   rs.getString("fecha"));
                    lista.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }
}
