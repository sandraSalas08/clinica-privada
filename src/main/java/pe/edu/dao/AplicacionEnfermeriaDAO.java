package pe.edu.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import pe.edu.clases.AplicacionEnfermeria;

public class AplicacionEnfermeriaDAO {

    private final Connection con;

    public AplicacionEnfermeriaDAO(Connection con) {
        this.con = con;
    }

    public boolean registrar(int idCita, int idEnfermero, String descripcion, String observaciones) throws SQLException {
        String sql = "INSERT INTO aplicacion_enfermeria (idCita, idEnfermero, descripcion, observaciones) VALUES (?,?,?,?)";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idCita);
            ps.setInt(2, idEnfermero);
            ps.setString(3, descripcion);
            ps.setString(4, observaciones);
            return ps.executeUpdate() > 0;
        }
    }

    public List<AplicacionEnfermeria> listarPorCita(int idCita) throws SQLException {
        List<AplicacionEnfermeria> lista = new ArrayList<>();
        String sql = "SELECT a.*, u.nombre AS nombreEnfermero FROM aplicacion_enfermeria a "
                   + "JOIN usuario u ON a.idEnfermero = u.idUsuario "
                   + "WHERE a.idCita = ? ORDER BY a.fechaHora DESC";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idCita);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) lista.add(mapRow(rs));
            }
        }
        return lista;
    }

    public List<AplicacionEnfermeria> historialPorPaciente(int idPaciente) throws SQLException {
        List<AplicacionEnfermeria> lista = new ArrayList<>();
        String sql = "SELECT a.*, u.nombre AS nombreEnfermero FROM aplicacion_enfermeria a "
                   + "JOIN usuario u ON a.idEnfermero = u.idUsuario "
                   + "JOIN cita c ON a.idCita = c.idCita "
                   + "WHERE c.idPaciente = ? ORDER BY a.fechaHora DESC";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPaciente);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) lista.add(mapRow(rs));
            }
        }
        return lista;
    }

    private AplicacionEnfermeria mapRow(ResultSet rs) throws SQLException {
        AplicacionEnfermeria a = new AplicacionEnfermeria();
        a.setIdAplicacion(rs.getInt("idAplicacion"));
        a.setIdCita(rs.getInt("idCita"));
        a.setIdEnfermero(rs.getInt("idEnfermero"));
        a.setNombreEnfermero(rs.getString("nombreEnfermero"));
        a.setDescripcion(rs.getString("descripcion"));
        a.setObservaciones(rs.getString("observaciones"));
        a.setFechaHora(rs.getString("fechaHora"));
        return a;
    }
}
