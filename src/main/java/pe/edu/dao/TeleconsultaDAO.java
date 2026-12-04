/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package pe.edu.dao;
import pe.edu.clases.Cita;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import java.sql.CallableStatement;
import java.sql.Types;
import java.sql.SQLException;

/**
 *
 * @author xyw
 */
public class TeleconsultaDAO {
    private Connection con;
    
    public TeleconsultaDAO(Connection con){
        this.con = con;
    }
    
    public List<Cita> listarTeleconsultasPorMedico(int idPersonalMedico) {
        List<Cita> lista = new ArrayList<>();

        String sql = "SELECT t.idConsulta, t.plataforma, t.estado, "
                   + "c.idCita AS citaReal, c.idPaciente, c.fecha, c.hora, "
                   + "u.nombre AS nombrePaciente "
                   + "FROM Teleconsulta t "
                   + "JOIN Cita c     ON t.idCita      = c.idCita "
                   + "JOIN Paciente p ON c.idPaciente  = p.idPaciente "
                   + "JOIN Usuario u  ON p.idUsuario   = u.idUsuario "
                   + "WHERE c.idPersonalMedico = ? "
                   + "ORDER BY c.fecha DESC, c.hora DESC";

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPersonalMedico);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Cita c = new Cita();
                    // Mantener separados el ID de la cita y el ID de la teleconsulta:
                    // la sala Jitsi usa la cita, mientras activarEstado usa idConsulta.
                    c.setIdConsulta    (rs.getInt   ("idConsulta"));
                    c.setIdCita        (rs.getInt   ("citaReal"));
                    c.setIdPaciente    (rs.getInt   ("idPaciente"));
                    c.setFecha         (rs.getString("fecha"));
                    c.setHora          (rs.getString("hora"));
                    c.setEstado        (rs.getString("estado"));
                    c.setNombrePaciente(rs.getString("nombrePaciente"));
                    // Guardamos plataforma en nombreMedico (reutilizamos el campo disponible)
                    c.setNombreMedico  (rs.getString("plataforma"));
                    lista.add(c);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }
    
    public void insertarTeleconsulta(int idCita, String plataforma, String estado)
            throws SQLException {
        String sql = "INSERT INTO Teleconsulta (idCita, plataforma, estado) VALUES (?, ?, ?)";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt   (1, idCita);
            ps.setString(2, plataforma);
            ps.setString(3, estado);
            ps.executeUpdate();
        }
    }
    
    public boolean actualizarEstado(int idConsulta, int idPersonalMedico, String estado) throws SQLException {
        if (idConsulta <= 0 || idPersonalMedico <= 0 || !"ACTIVA".equals(estado)) return false;
        String sql = "UPDATE Teleconsulta t JOIN Cita c ON c.idCita = t.idCita "
                   + "SET t.estado = ? WHERE t.idConsulta = ? AND c.idPersonalMedico = ? "
                   + "AND UPPER(t.estado) NOT IN ('FINALIZADO','CANCELADA','CANCELADO')";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, estado);
            ps.setInt   (2, idConsulta);
            ps.setInt   (3, idPersonalMedico);
            return ps.executeUpdate() == 1;
        }
    }

    public int registrarTeleconsultaTx(int idCita, String plataforma) throws SQLException {
        String call = "{CALL sp_RegistrarTeleconsultaTx(?,?,?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt   (1, idCita);
            cs.setString(2, plataforma);
            cs.registerOutParameter(3, Types.INTEGER);
            cs.registerOutParameter(4, Types.VARCHAR);
            cs.execute();
            String resultado = cs.getString(4);
            if (!"OK".equals(resultado)) {
                System.err.println("sp_RegistrarTeleconsultaTx: " + resultado);
                return 0;
            }
            return cs.getInt(3);
        }
    }

    public boolean finalizarTeleconsultaTx(int idConsulta, String diagnostico,
            String tratamiento, String observaciones) throws SQLException {
        String call = "{CALL sp_FinalizarTeleconsultaTx(?,?,?,?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt   (1, idConsulta);
            cs.setString(2, diagnostico);
            cs.setString(3, tratamiento);
            cs.setString(4, observaciones);
            cs.registerOutParameter(5, Types.VARCHAR);
            cs.execute();
            return "OK".equals(cs.getString(5));
        }
    }
}
