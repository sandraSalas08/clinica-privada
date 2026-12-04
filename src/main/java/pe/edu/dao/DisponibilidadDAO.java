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

public class DisponibilidadDAO {

    private final Connection con;

    public DisponibilidadDAO(Connection con) {
        this.con = con;
    }

    public String guardar(int idPersonalMedico, int dia,
                          String horaInicio, String horaFin) throws SQLException {
        String call = "{CALL sp_GuardarDisponibilidad(?,?,?,?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idPersonalMedico);
            cs.setInt(2, dia);
            cs.setString(3, horaInicio);
            cs.setString(4, horaFin);
            cs.registerOutParameter(5, Types.VARCHAR);
            cs.execute();
            return cs.getString(5);
        }
    }

    /** El procedimiento y la columna real se llaman distinto a lo que este
     *  metodo llamaba antes (sp_ListarDisponibilidadPorMedico / "dia" no
     *  existen) — siempre fallaba en silencio y devolvia lista vacia. */
    public List<Map<String, Object>> listarPorMedico(int idPersonalMedico) {
        try { return listarPorMedicoParaEdicion(idPersonalMedico); }
        catch (SQLException e) { throw new IllegalStateException("No se pudo cargar la disponibilidad", e); }
    }

    public List<Map<String, Object>> listarPorMedicoParaEdicion(int idPersonalMedico) throws SQLException {
        List<Map<String, Object>> lista = new ArrayList<>();
        String call = "{CALL sp_ListarDisponibilidad(?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idPersonalMedico);
            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("idDisponibilidad", rs.getInt("idDisponibilidad"));
                    row.put("dia",              rs.getInt("diaSemana"));
                    row.put("horaInicio",       rs.getString("horaInicio"));
                    row.put("horaFin",          rs.getString("horaFin"));
                    lista.add(row);
                }
            }
        }
        return lista;
    }

    /** Borra toda la disponibilidad de un medico (SQL directo, sin procedimiento)
     *  para poder cargar de cero un horario dia por dia recien elegido. */
    public void eliminarTodasPorMedico(int idPersonalMedico) throws SQLException {
        String sql = "DELETE FROM disponibilidadmedico WHERE idPersonalMedico = ?";
        try (java.sql.PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPersonalMedico);
            ps.executeUpdate();
        }
    }

    public boolean eliminar(int idDisponibilidad) throws SQLException {
        String call = "{CALL sp_EliminarDisponibilidad(?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idDisponibilidad);
            cs.registerOutParameter(2, Types.VARCHAR);
            cs.execute();
            return "OK".equals(cs.getString(2));
        }
    }
}
