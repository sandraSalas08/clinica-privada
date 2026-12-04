package pe.edu.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.LinkedHashMap;
import java.util.Map;

public class EstadisticasDAO {

    private final Connection con;

    public EstadisticasDAO(Connection con) {
        this.con = con;
    }

    /**
     * Total de pacientes registrados
     */
    public int contarPacientes() {
        return contarUno("SELECT COUNT(*) FROM paciente");
    }

    /**
     * Total de personal médico (doctores + practicantes)
     */
    public int contarMedicos() {
        return contarUno("SELECT COUNT(*) FROM personalmedico");
    }

    /**
     * Citas filtradas por estado (null = todas)
     */
    public int contarCitas(String estado) {
        if (estado == null) {
            return contarUno("SELECT COUNT(*) FROM cita");
        }
        try (PreparedStatement ps = con.prepareStatement(
                "SELECT COUNT(*) FROM cita WHERE estado = ?")) {
            ps.setString(1, estado);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    /**
     * Citas programadas para el día de hoy
     */
    public int contarCitasHoy() {
        return contarUno("SELECT COUNT(*) FROM cita WHERE fecha = CURDATE()");
    }

    /**
     * Citas agrupadas por especialidad
     */
    public Map<String, Integer> citasPorEspecialidad() {
        Map<String, Integer> mapa = new LinkedHashMap<>();
        String sql = """
            SELECT e.especialidad, COUNT(c.idCita) AS total
            FROM   especialidad e
            LEFT JOIN personalmedico pm ON pm.idEspecialidad = e.idEspecialidad
            LEFT JOIN cita c            ON c.idPersonalMedico = pm.idPersonalMedico
            GROUP BY e.idEspecialidad, e.especialidad
            ORDER BY total DESC
            """;
        try (PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                mapa.put(rs.getString("especialidad"), rs.getInt("total"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return mapa;
    }

    /**
     * Citas agrupadas por mes (últimos 6 meses). Clave: "Ene 2026", valor:
     * cantidad.
     */
    public Map<String, Integer> citasPorMes() {
        Map<String, Integer> mapa = new LinkedHashMap<>();
        String sql = """
            SELECT DATE_FORMAT(MIN(fecha), '%b %Y') AS mes,
                   COUNT(*) AS total
            FROM   cita
            WHERE  fecha >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
            GROUP BY DATE_FORMAT(fecha, '%Y-%m')
            ORDER BY MIN(fecha)
            """;
        try (PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                mapa.put(rs.getString("mes"), rs.getInt("total"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return mapa;
    }

    /**
     * Top médicos con más citas atendidas (para el Dashboard, no para
     * Estadísticas)
     */
    public java.util.Map<String, Integer> topMedicosPorAtenciones(int limite) {
        java.util.Map<String, Integer> mapa = new LinkedHashMap<>();
        String sql = """
            SELECT u.nombre AS medico, COUNT(*) AS total
            FROM   cita c
            JOIN   personalmedico pm ON c.idPersonalMedico = pm.idPersonalMedico
            JOIN   usuario u         ON pm.idUsuario = u.idUsuario
            WHERE  c.estado IN ('Atendida', 'Finalizada')
            GROUP BY pm.idPersonalMedico, u.nombre
            ORDER BY total DESC
            LIMIT ?
            """;
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, limite);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    mapa.put(rs.getString("medico"), rs.getInt("total"));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return mapa;
    }

    /**
     * Citas ya atendidas/finalizadas que no tienen diagnóstico registrado
     * (alerta de calidad de datos)
     */
    public int contarCitasSinDiagnostico() {
        String sql = """
            SELECT COUNT(*)
            FROM   Cita c
            LEFT JOIN AtencionMedica a ON c.idCita = a.idCita
            WHERE  c.estado IN ('Atendida', 'Finalizada')
              AND  (a.idCita IS NULL OR a.diagnostico IS NULL OR a.diagnostico = '')
            """;
        return contarUno(sql);
    }

    /**
     * % de citas canceladas sobre el total
     */
    public double tasaCancelacion() {
        String sql = """
            SELECT ROUND(100.0 * SUM(CASE WHEN estado='Cancelada' THEN 1 ELSE 0 END) / COUNT(*), 1)
            FROM   Cita
            """;
        try (PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getDouble(1) : 0.0;
        } catch (Exception e) {
            e.printStackTrace();
            return 0.0;
        }
    }

    /**
     * Practicantes con mejor calificación promedio (tabla
     * seguimientopracticante)
     */
    public Map<String, Double> topPracticantesPorCalificacion(int limite) {
        Map<String, Double> mapa = new LinkedHashMap<>();
        String sql = """
            SELECT up.nombre AS practicante, ROUND(AVG(s.calificacion), 1) AS promedio
            FROM   seguimientopracticante s
            JOIN   personalmedico prac ON s.idPracticante = prac.idPersonalMedico
            JOIN   usuario up           ON prac.idUsuario  = up.idUsuario
            GROUP BY prac.idPersonalMedico, up.nombre
            ORDER BY promedio DESC
            LIMIT ?
            """;
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, limite);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    mapa.put(rs.getString("practicante"), rs.getDouble("promedio"));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return mapa;
    }

    /**
     * Teleconsultas que están activas o en curso justo ahora
     */
    public java.util.List<Map<String, Object>> teleconsultasActivas(int limite) {
        java.util.List<Map<String, Object>> lista = new java.util.ArrayList<>();
        String sql = """
            SELECT u.nombre AS paciente, ud.nombre AS medico, t.plataforma
            FROM   Teleconsulta t
            JOIN   Cita c           ON t.idCita          = c.idCita
            JOIN   Paciente p       ON c.idPaciente      = p.idPaciente
            JOIN   Usuario u        ON p.idUsuario       = u.idUsuario
            JOIN   PersonalMedico pm ON c.idPersonalMedico = pm.idPersonalMedico
            JOIN   Usuario ud       ON pm.idUsuario      = ud.idUsuario
            WHERE  t.estado IN ('ACTIVA', 'EN CURSO')
            ORDER BY t.idConsulta DESC
            LIMIT ?
            """;
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, limite);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("paciente", rs.getString("paciente"));
                    row.put("medico", rs.getString("medico"));
                    row.put("plataforma", rs.getString("plataforma"));
                    lista.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    /**
     * Últimas citas registradas en el sistema, sin importar estado (feed de
     * actividad)
     */
    public java.util.List<Map<String, Object>> actividadReciente(int limite) {
        java.util.List<Map<String, Object>> lista = new java.util.ArrayList<>();
        String sql = """
            SELECT u.nombre AS paciente, ud.nombre AS medico, c.fecha, c.hora, c.estado
            FROM   Cita c
            JOIN   Paciente p       ON c.idPaciente      = p.idPaciente
            JOIN   Usuario u        ON p.idUsuario       = u.idUsuario
            JOIN   PersonalMedico pm ON c.idPersonalMedico = pm.idPersonalMedico
            JOIN   Usuario ud       ON pm.idUsuario      = ud.idUsuario
            ORDER BY c.idCita DESC
            LIMIT ?
            """;
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, limite);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("paciente", rs.getString("paciente"));
                    row.put("medico", rs.getString("medico"));
                    row.put("fecha", rs.getString("fecha"));
                    row.put("hora", rs.getString("hora"));
                    row.put("estado", rs.getString("estado"));
                    lista.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    /**
     * Cuántas teleconsultas se han creado por cada plataforma (histórico, no
     * solo activas)
     */
    public Map<String, Integer> teleconsultasPorPlataforma() {
        Map<String, Integer> mapa = new LinkedHashMap<>();
        String sql = "SELECT plataforma, COUNT(*) AS total FROM Teleconsulta GROUP BY plataforma";
        try (PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                mapa.put(rs.getString("plataforma"), rs.getInt("total"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return mapa;
    }

    public int contarReportesClinicos() {
        return contarUno("SELECT COUNT(*) FROM reporteclinico");
    }

    public int contarMedicamentos() {
        return contarUno("SELECT COUNT(*) FROM medicamento WHERE activo = 1");
    }

    public int contarVentas() {
        return contarUno("SELECT COUNT(*) FROM venta");
    }

    public int contarRecetasPendientes() {
        return contarUno("SELECT COUNT(*) FROM receta WHERE estado = 'PENDIENTE'");
    }

    // ── helper ────────────────────────────────────────────────────────────
    private int contarUno(String sql) {
        try (PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }
}
