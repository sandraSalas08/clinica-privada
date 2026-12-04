package pe.edu.dao;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class HorarioDAO {

    private final Connection con;

    public HorarioDAO(Connection con) {
        this.con = con;
    }

    public String bloquear(int idPM, String fecha, String horaInicio, String horaFin, String motivo) throws SQLException {
        String call = "{CALL sp_BloquearHorario(?,?,?,?,?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idPM);
            cs.setString(2, fecha);
            cs.setString(3, horaInicio);
            cs.setString(4, horaFin);
            cs.setString(5, motivo);
            cs.registerOutParameter(6, Types.VARCHAR);
            cs.execute();
            return cs.getString(6);
        }
    }

    public List<Map<String, Object>> listarPorMedico(int idPM) throws SQLException {
        List<Map<String, Object>> lista = new ArrayList<>();
        String call = "{CALL sp_ListarBloqueosPorMedico(?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idPM);
            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("idBloqueo", rs.getInt("idBloqueo"));
                    row.put("fecha", rs.getString("fecha"));
                    row.put("horaInicio", rs.getString("horaInicio"));
                    row.put("horaFin", rs.getString("horaFin"));
                    row.put("motivo", rs.getString("motivo"));
                    lista.add(row);
                }
            }
        }
        return lista;
    }

    public String eliminar(int idBloqueo) throws SQLException {
        String call = "{CALL sp_EliminarBloqueo(?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idBloqueo);
            cs.registerOutParameter(2, Types.VARCHAR);
            cs.execute();
            return cs.getString(2);
        }
    }
}
