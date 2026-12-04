package pe.edu.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** Agregaciones del panel administrativo. Solo devuelve métricas y etiquetas, nunca datos clínicos. */
public final class DashboardAnalyticsDAO {
    private final Connection con;

    public DashboardAnalyticsDAO(Connection con) { this.con = con; }

    public Map<String, Object> kpis(LocalDate desde, LocalDate hasta, Integer especialidad) throws SQLException {
        String sql = "SELECT COUNT(*) total, "
                + "SUM(CASE WHEN c.estado='Pendiente' THEN 1 ELSE 0 END) pendientes, "
                + "SUM(CASE WHEN c.estado IN ('Atendida','Finalizada') THEN 1 ELSE 0 END) completadas, "
                + "SUM(CASE WHEN c.estado IN ('Atendida','Finalizada') AND TIMESTAMP(c.fecha,c.hora)<=NOW() THEN 1 ELSE 0 END) completadasVencidas, "
                + "SUM(CASE WHEN c.estado='Cancelada' THEN 1 ELSE 0 END) canceladas, "
                + "SUM(CASE WHEN c.estado<>'Cancelada' AND TIMESTAMP(c.fecha,c.hora)>NOW() THEN 1 ELSE 0 END) programadas, "
                + "SUM(CASE WHEN c.estado<>'Cancelada' AND TIMESTAMP(c.fecha,c.hora)<=NOW() THEN 1 ELSE 0 END) vencidas "
                + "FROM cita c JOIN personalmedico pm ON pm.idPersonalMedico=c.idPersonalMedico "
                + "WHERE c.fecha BETWEEN ? AND ? AND (? IS NULL OR pm.idEspecialidad=?)";
        Map<String, Object> row = new LinkedHashMap<>();
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setDate(1, java.sql.Date.valueOf(desde)); ps.setDate(2, java.sql.Date.valueOf(hasta));
            nullableInt(ps, 3, especialidad); nullableInt(ps, 4, especialidad);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    long total = rs.getLong("total"), completadas = rs.getLong("completadas");
                    long canceladas = rs.getLong("canceladas"), vencidas = rs.getLong("vencidas");
                    row.put("citas", total); row.put("pendientes", rs.getLong("pendientes"));
                    row.put("completadas", completadas); row.put("canceladas", canceladas);
                    row.put("programadas", rs.getLong("programadas"));
                    row.put("tasaCancelacion", percent(canceladas, total));
                    row.put("tasaCumplimiento", percent(rs.getLong("completadasVencidas"), vencidas));
                }
            }
        }
        row.put("pacientes", scalar("SELECT COUNT(*) FROM paciente"));
        row.put("medicos", scalar("SELECT COUNT(*) FROM personalmedico"));
        row.put("citasHoy", scalar("SELECT COUNT(*) FROM cita WHERE fecha=CURDATE()"));
        return row;
    }

    public List<Map<String, Object>> estados(LocalDate desde, LocalDate hasta, Integer esp) throws SQLException {
        return grouped("SELECT c.estado etiqueta,COUNT(*) valor FROM cita c JOIN personalmedico pm "
                + "ON pm.idPersonalMedico=c.idPersonalMedico WHERE c.fecha BETWEEN ? AND ? "
                + "AND (? IS NULL OR pm.idEspecialidad=?) GROUP BY c.estado ORDER BY valor DESC", desde,hasta,esp);
    }

    public List<Map<String, Object>> evolucion(LocalDate desde, LocalDate hasta, Integer esp) throws SQLException {
        return grouped("SELECT DATE_FORMAT(c.fecha,'%Y-%m-%d') etiqueta,COUNT(*) valor FROM cita c "
                + "JOIN personalmedico pm ON pm.idPersonalMedico=c.idPersonalMedico WHERE c.fecha BETWEEN ? AND ? "
                + "AND (? IS NULL OR pm.idEspecialidad=?) GROUP BY c.fecha ORDER BY c.fecha", desde,hasta,esp);
    }

    public List<Map<String, Object>> especialidades(LocalDate desde, LocalDate hasta, Integer esp) throws SQLException {
        String sql="SELECT e.especialidad etiqueta,COUNT(c.idCita) valor FROM especialidad e "
                +"LEFT JOIN personalmedico pm ON pm.idEspecialidad=e.idEspecialidad "
                +"LEFT JOIN cita c ON c.idPersonalMedico=pm.idPersonalMedico AND c.fecha BETWEEN ? AND ? "
                +"WHERE (? IS NULL OR e.idEspecialidad=?) GROUP BY e.idEspecialidad,e.especialidad ORDER BY valor DESC,e.especialidad";
        return grouped(sql,desde,hasta,esp);
    }

    public List<Map<String, Object>> medicos(LocalDate desde, LocalDate hasta, Integer esp) throws SQLException {
        return grouped("SELECT u.nombre etiqueta,COUNT(*) valor FROM cita c "
                +"JOIN personalmedico pm ON pm.idPersonalMedico=c.idPersonalMedico "
                +"JOIN usuario u ON u.idUsuario=pm.idUsuario WHERE c.fecha BETWEEN ? AND ? "
                +"AND c.estado IN ('Atendida','Finalizada') AND (? IS NULL OR pm.idEspecialidad=?) "
                +"GROUP BY pm.idPersonalMedico,u.nombre ORDER BY valor DESC LIMIT 10",desde,hasta,esp);
    }

    public List<Map<String, Object>> demandaPorHora(LocalDate desde, LocalDate hasta, Integer esp) throws SQLException {
        return grouped("SELECT CONCAT(LPAD(HOUR(c.hora),2,'0'),':00') etiqueta,COUNT(*) valor FROM cita c "
                +"JOIN personalmedico pm ON pm.idPersonalMedico=c.idPersonalMedico WHERE c.fecha BETWEEN ? AND ? "
                +"AND (? IS NULL OR pm.idEspecialidad=?) GROUP BY CONCAT(LPAD(HOUR(c.hora),2,'0'),':00') ORDER BY etiqueta",desde,hasta,esp);
    }

    public List<Map<String, Object>> catalogoEspecialidades() throws SQLException {
        List<Map<String,Object>> rows=new ArrayList<>();
        try(PreparedStatement ps=con.prepareStatement("SELECT idEspecialidad,especialidad FROM especialidad ORDER BY especialidad");ResultSet rs=ps.executeQuery()){
            while(rs.next()){Map<String,Object> m=new LinkedHashMap<>();m.put("id",rs.getInt(1));m.put("nombre",rs.getString(2));rows.add(m);}
        }
        return rows;
    }

    public Map<String, Object> rangoDatos(Integer especialidad) throws SQLException {
        String sql = "SELECT MIN(c.fecha),MAX(c.fecha),COUNT(*) FROM cita c "
                + "JOIN personalmedico pm ON pm.idPersonalMedico=c.idPersonalMedico "
                + "WHERE (? IS NULL OR pm.idEspecialidad=?)";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            nullableInt(ps,1,especialidad); nullableInt(ps,2,especialidad);
            try (ResultSet rs=ps.executeQuery()) {
                rs.next(); Map<String,Object> result=new LinkedHashMap<>();
                result.put("desde",rs.getString(1)); result.put("hasta",rs.getString(2));
                result.put("total",rs.getLong(3)); return result;
            }
        }
    }

    private List<Map<String,Object>> grouped(String sql,LocalDate desde,LocalDate hasta,Integer esp)throws SQLException{
        try(PreparedStatement ps=con.prepareStatement(sql)){
            ps.setDate(1,java.sql.Date.valueOf(desde));ps.setDate(2,java.sql.Date.valueOf(hasta));nullableInt(ps,3,esp);nullableInt(ps,4,esp);
            return readGroups(ps);
        }
    }
    private List<Map<String,Object>> groupedNoFilter(String sql,LocalDate desde,LocalDate hasta)throws SQLException{
        try(PreparedStatement ps=con.prepareStatement(sql)){ps.setDate(1,java.sql.Date.valueOf(desde));ps.setDate(2,java.sql.Date.valueOf(hasta));return readGroups(ps);}
    }
    private List<Map<String,Object>> readGroups(PreparedStatement ps)throws SQLException{
        List<Map<String,Object>> rows=new ArrayList<>();try(ResultSet rs=ps.executeQuery()){
            while(rs.next()){Map<String,Object> row=new LinkedHashMap<>();row.put("etiqueta",rs.getString("etiqueta"));row.put("valor",rs.getLong("valor"));rows.add(row);}
        }return rows;
    }
    private long scalar(String sql)throws SQLException{try(PreparedStatement ps=con.prepareStatement(sql);ResultSet rs=ps.executeQuery()){return rs.next()?rs.getLong(1):0;}}
    private static void nullableInt(PreparedStatement ps,int i,Integer v)throws SQLException{if(v==null)ps.setNull(i,java.sql.Types.INTEGER);else ps.setInt(i,v);}
    private static double percent(long n,long d){return d==0?0.0:Math.round(1000.0*n/d)/10.0;}
}
