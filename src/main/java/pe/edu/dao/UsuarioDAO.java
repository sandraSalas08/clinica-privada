/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package pe.edu.dao;
import pe.edu.clases.Usuario;
import pe.edu.util.PasswordUtil;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
/**
 *
 * @author xyw
 */
public class UsuarioDAO {
    private final Connection con;
    
    public UsuarioDAO(Connection con){
        this.con = con;
    }
    
    //LOGIN
    public Usuario login(String loginValue, String password) throws SQLException{

        // sp_LoginUsuario busca por usuario.login (DNI / codigo n00000000 /
        // correo institucional segun el rol, ver migracion_login.sql), no
        // por usuario.email -- ese campo se reserva para notificaciones
        // reales. La verificacion del password se hace aqui mismo con
        // BCrypt (ver pe.edu.util.PasswordUtil) porque el hash es salteado
        // y no se puede comparar con "=" dentro del SQL.
        String call = "{CALL sp_LoginUsuario(?)}";

        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setString(1, loginValue);

            try (ResultSet rs = cs.executeQuery()) {
                if (rs.next()) {
                    String hashAlmacenado = rs.getString("password");
                    if (!PasswordUtil.verificar(password, hashAlmacenado)) {
                        return null;
                    }
                    Usuario u = new Usuario();
                    u.setIdUsuario(rs.getInt   ("idUsuario"));
                    u.setNombre   (rs.getString("nombre"));
                    u.setEmail    (rs.getString("email"));
                    return u;
                }
            }
        }
        return null;

    }
    
    /** El DNI es compartido por TODOS los roles (misma tabla usuario), pero
     *  antes cada alta/edicion validaba unicidad solo dentro de su propio
     *  rol (o ni siquiera eso) — un paciente y un recepcionista podian
     *  terminar con el mismo DNI sin que nadie se enterara. Devuelve null
     *  si el DNI esta libre, o "Nombre (Rol)" del dueño actual si ya esta
     *  en uso por OTRO usuario (idUsuarioExcluir = 0 para altas nuevas, o
     *  el propio idUsuario cuando se esta editando a esa misma persona). */
    public String verificarDniDisponible(String dni, int idUsuarioExcluir) throws SQLException {
        String sql = "SELECT idUsuario, nombre FROM usuario WHERE dni = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, dni);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    int idUsuarioEncontrado = rs.getInt("idUsuario");
                    if (idUsuarioEncontrado == idUsuarioExcluir) return null;
                    String nombre = rs.getString("nombre");
                    return nombre + " (" + rolLegible(obtenerRol(idUsuarioEncontrado)) + ")";
                }
            }
        }
        return null;
    }

    private String rolLegible(String rol) {
        return switch (rol) {
            case "ADMIN" -> "Administrador";
            case "PACIENTE" -> "Paciente";
            case "MEDICO" -> "Médico";
            case "PRACTICANTE" -> "Practicante";
            case "RECEPCIONISTA" -> "Recepcionista";
            case "FARMACEUTICO" -> "Farmacéutico";
            case "ENFERMERO" -> "Enfermero";
            default -> rol;
        };
    }

    //Determina el rol del usuario
    public String obtenerRol(int idUsuario) throws SQLException {

        if (existeEnTabla("administrador",  "idUsuario", idUsuario)) return "ADMIN";
        if (existeEnTabla("paciente",       "idUsuario", idUsuario)) return "PACIENTE";
        if (existeEnTabla("recepcionista",  "idUsuario", idUsuario)) return "RECEPCIONISTA";
        if (existeEnTabla("farmaceutico",   "idUsuario", idUsuario)) return "FARMACEUTICO";
        if (existeEnTabla("enfermero",      "idUsuario", idUsuario)) return "ENFERMERO";

        // Separación MEDICO / PRACTICANTE por tablas independientes
        if (esMedico(idUsuario))       return "MEDICO";
        if (esPracticante(idUsuario))  return "PRACTICANTE";

        return "DESCONOCIDO";
    }

    private boolean esMedico(int idUsuario) throws SQLException {
        String sql = "SELECT 1 FROM personalmedico pm JOIN doctor m ON pm.idPersonalMedico=m.idPersonalMedico WHERE pm.idUsuario=?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            try (ResultSet rs = ps.executeQuery()) { return rs.next(); }
        }
    }

    private boolean esPracticante(int idUsuario) throws SQLException {
        String sql = "SELECT 1 FROM personalmedico pm JOIN practicante p ON pm.idPersonalMedico=p.idPersonalMedico WHERE pm.idUsuario=?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            try (ResultSet rs = ps.executeQuery()) { return rs.next(); }
        }
    }
        
    public int obtenerIdPacientePorUsuario(int idUsuario) throws SQLException {

        return obtenerIdEspecifico(
                "SELECT idPaciente FROM paciente WHERE idUsuario = ?", idUsuario);
    }
    
    public int obtenerIdPersonalMedicoPorUsuario(int idUsuario) throws SQLException {
        return obtenerIdEspecifico(
                "SELECT idPersonalMedico FROM personalmedico WHERE idUsuario = ?", idUsuario);
    }

    //ACTUALIZAR CREDENCIALES
    public boolean actualizarSoloCredenciales(int idUsuario, String email, String password) throws SQLException {

        String sql = "UPDATE usuario SET email = ?, password = ? WHERE idUsuario = ?";
 
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setString(2, PasswordUtil.hash(password));
            ps.setInt   (3, idUsuario);
            return ps.executeUpdate() > 0;
        }

    }
    // Helpers privados
    private boolean existeEnTabla(String tabla, String columna, int valor) throws SQLException {
        String sql = "SELECT 1 FROM " + tabla + " WHERE " + columna + " = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, valor);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }
 
    private int obtenerIdEspecifico(String sql, int idUsuario) throws SQLException {
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        return 0;
    }
    public boolean verificarPassword(int idUsuario, String passwordPlano) {
        String sql = "SELECT password FROM usuario WHERE idUsuario = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String stored = rs.getString("password");
                    return PasswordUtil.verificar(passwordPlano, stored);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
    public boolean actualizarPassword(int idUsuario, String nuevaPassword) {
        String sql = "UPDATE usuario SET password = ? WHERE idUsuario = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, PasswordUtil.hash(nuevaPassword));
            ps.setInt   (2, idUsuario);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    public String obtenerPasswordActual(int idUsuario) {
        String sql = "SELECT password FROM usuario WHERE idUsuario = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getString("password");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return "";
    }
}
