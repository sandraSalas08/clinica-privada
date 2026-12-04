package pe.edu.dao;

import pe.edu.conexion.Conexion;
import java.sql.*;
import java.util.*;

/** Persistencia de tickets; las comprobaciones de identidad se realizan en el servlet. */
public final class SoporteDAO {
    private final Conexion conexion = new Conexion();
    public record Ticket(long id, long pacienteId, Long administradorId, String estado, Timestamp creado, Timestamp actualizado) {}
    public record Mensaje(long id, long ticketId, long usuarioId, String rol, String texto, Timestamp creado) {}

    public Ticket crearPendiente(long pacienteId) throws SQLException {
        try (Connection c = abrir()) {
            try (PreparedStatement p = c.prepareStatement("INSERT INTO soporte_ticket (id_paciente, estado) VALUES (?, 'PENDIENTE')", Statement.RETURN_GENERATED_KEYS)) {
                p.setLong(1, pacienteId);
                try { p.executeUpdate(); }
                catch (SQLIntegrityConstraintViolationException duplicate) {
                    Ticket actual = activoPaciente(c, pacienteId);
                    if (actual != null) return actual;
                    throw duplicate;
                }
                try (ResultSet keys = p.getGeneratedKeys()) {
                    if (!keys.next()) throw new SQLException("No se obtuvo el identificador del ticket.");
                    return obtener(c, keys.getLong(1));
                }
            }
        }
    }
    public Ticket activoPaciente(long patientId) throws SQLException {
        try (Connection c = abrir()) { return activoPaciente(c, patientId); }
    }
    private Ticket activoPaciente(Connection c, long patientId) throws SQLException {
        try (PreparedStatement p = c.prepareStatement("SELECT id_ticket,id_paciente,id_administrador,estado,creado_en,actualizado_en FROM soporte_ticket WHERE id_paciente=? AND estado IN ('PENDIENTE','EN_ATENCION') ORDER BY id_ticket DESC LIMIT 1")) {
            p.setLong(1, patientId); try (ResultSet r=p.executeQuery()) { return r.next()?ticket(r):null; }
        }
    }
    public int contarPendientes() throws SQLException { try (Connection c=abrir(); PreparedStatement p=c.prepareStatement("SELECT COUNT(*) FROM soporte_ticket WHERE estado=?")) { p.setString(1,"PENDIENTE"); try(ResultSet r=p.executeQuery()){r.next();return r.getInt(1);} } }
    public List<Ticket> listar(String estado) throws SQLException {
        String sql = "SELECT id_ticket,id_paciente,id_administrador,estado,creado_en,actualizado_en FROM soporte_ticket" + (estado == null ? "" : " WHERE estado=?") + " ORDER BY CASE estado WHEN 'PENDIENTE' THEN 0 WHEN 'EN_ATENCION' THEN 1 ELSE 2 END, actualizado_en DESC, id_ticket DESC LIMIT 200";
        try (Connection c=abrir(); PreparedStatement p=c.prepareStatement(sql)) {
            if (estado!=null) p.setString(1,estado);
            try(ResultSet r=p.executeQuery()){List<Ticket> out=new ArrayList<>();while(r.next())out.add(ticket(r));return out;}
        }
    }
    public boolean aceptar(long id,long adminId) throws SQLException {
        try(Connection c=abrir();PreparedStatement p=c.prepareStatement("UPDATE soporte_ticket SET estado='EN_ATENCION',id_administrador=?,aceptado_en=CURRENT_TIMESTAMP,actualizado_en=CURRENT_TIMESTAMP WHERE id_ticket=? AND estado='PENDIENTE' AND id_administrador IS NULL")) {p.setLong(1,adminId);p.setLong(2,id);return p.executeUpdate()==1;}
    }
    public boolean cancelar(long id,long patientId) throws SQLException {
        try(Connection c=abrir();PreparedStatement p=c.prepareStatement("UPDATE soporte_ticket SET estado='CANCELADO',cancelado_en=CURRENT_TIMESTAMP,actualizado_en=CURRENT_TIMESTAMP WHERE id_ticket=? AND id_paciente=? AND estado='PENDIENTE'")){p.setLong(1,id);p.setLong(2,patientId);return p.executeUpdate()==1;}
    }
    /** Finaliza todas las conversaciones del paciente al salir de su sesión o del inicio público. */
    public int finalizarPaciente(long patientId) throws SQLException {
        String sql = "UPDATE soporte_ticket SET "
                + "cancelado_en=IF(estado='PENDIENTE',CURRENT_TIMESTAMP,cancelado_en), "
                + "cerrado_en=IF(estado='EN_ATENCION',CURRENT_TIMESTAMP,cerrado_en), "
                + "estado=CASE estado WHEN 'PENDIENTE' THEN 'CANCELADO' WHEN 'EN_ATENCION' THEN 'CERRADO' END, "
                + "actualizado_en=CURRENT_TIMESTAMP "
                + "WHERE id_paciente=? AND estado IN ('PENDIENTE','EN_ATENCION')";
        try (Connection c=abrir();PreparedStatement p=c.prepareStatement(sql)) {
            p.setLong(1,patientId);
            return p.executeUpdate();
        }
    }
    public boolean cerrar(long id,long adminId) throws SQLException {
        try(Connection c=abrir();PreparedStatement p=c.prepareStatement("UPDATE soporte_ticket SET estado='CERRADO',cerrado_en=CURRENT_TIMESTAMP,actualizado_en=CURRENT_TIMESTAMP WHERE id_ticket=? AND id_administrador=? AND estado='EN_ATENCION'")){p.setLong(1,id);p.setLong(2,adminId);return p.executeUpdate()==1;}
    }
    public Ticket obtener(long id) throws SQLException {try(Connection c=abrir()){return obtener(c,id);}}
    private Ticket obtener(Connection c,long id)throws SQLException{try(PreparedStatement p=c.prepareStatement("SELECT id_ticket,id_paciente,id_administrador,estado,creado_en,actualizado_en FROM soporte_ticket WHERE id_ticket=?")){p.setLong(1,id);try(ResultSet r=p.executeQuery()){return r.next()?ticket(r):null;}}}
    public List<Mensaje> mensajes(long ticket,long despues) throws SQLException {
        try(Connection c=abrir();PreparedStatement p=c.prepareStatement("SELECT id_mensaje,id_ticket,id_usuario,rol,contenido,creado_en FROM soporte_mensaje WHERE id_ticket=? AND id_mensaje>? ORDER BY id_mensaje ASC LIMIT 200")){p.setLong(1,ticket);p.setLong(2,despues);try(ResultSet r=p.executeQuery()){List<Mensaje> out=new ArrayList<>();while(r.next())out.add(new Mensaje(r.getLong(1),r.getLong(2),r.getLong(3),r.getString(4),r.getString(5),r.getTimestamp(6)));return out;}}
    }
    public void agregarMensaje(long ticket,long userId,String role,String texto) throws SQLException {
        try(Connection c=abrir()){
            c.setAutoCommit(false);
            try(PreparedStatement lock=c.prepareStatement("SELECT estado FROM soporte_ticket WHERE id_ticket=? FOR UPDATE")){
                lock.setLong(1,ticket);String estado;try(ResultSet r=lock.executeQuery()){if(!r.next())throw new SQLException("TICKET_NOT_FOUND");estado=r.getString(1);}
                if(!"EN_ATENCION".equals(estado))throw new SQLException("TICKET_NOT_ACTIVE");
                try(PreparedStatement p=c.prepareStatement("INSERT INTO soporte_mensaje(id_ticket,id_usuario,rol,contenido) VALUES(?,?,?,?)")){p.setLong(1,ticket);p.setLong(2,userId);p.setString(3,role);p.setString(4,texto);p.executeUpdate();}
                try(PreparedStatement p=c.prepareStatement("UPDATE soporte_ticket SET actualizado_en=CURRENT_TIMESTAMP WHERE id_ticket=?")){p.setLong(1,ticket);p.executeUpdate();}
                c.commit();
            }catch(SQLException e){c.rollback();throw e;}
        }
    }
    private Connection abrir() throws SQLException { Connection c=conexion.conecta(); if(c==null)throw new SQLException("DATABASE_UNAVAILABLE");return c; }
    private static Ticket ticket(ResultSet r)throws SQLException{long admin=r.getLong(3);Long a=r.wasNull()?null:admin;return new Ticket(r.getLong(1),r.getLong(2),a,r.getString(4),r.getTimestamp(5),r.getTimestamp(6));}
}
