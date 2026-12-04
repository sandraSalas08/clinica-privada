package pe.edu.dao;

import pe.edu.util.PasswordUtil;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import pe.edu.clases.Enfermero;

/** CRUD de enfermeros. Sigue el mismo patron de tabla-hijo que
 *  RecepcionistaDAO/FarmaceuticoDAO, pero via transaccion manual en Java
 *  en vez de un procedimiento nuevo (asi lo pidio el usuario). */
public class EnfermeroDAO {

    private final Connection con;

    public EnfermeroDAO(Connection con) {
        this.con = con;
    }

    public List<Enfermero> listar() throws SQLException {
        List<Enfermero> lista = new ArrayList<>();
        String sql = "SELECT e.idUsuario, u.nombre, u.email, u.dni, u.login, u.activo, "
                   + "EXISTS(SELECT 1 FROM triaje t WHERE t.idEnfermero = e.idUsuario "
                   + "UNION SELECT 1 FROM aplicacion_enfermeria a WHERE a.idEnfermero = e.idUsuario) AS tieneHistorial "
                   + "FROM enfermero e JOIN usuario u ON e.idUsuario = u.idUsuario "
                   + "ORDER BY e.idUsuario DESC";
        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Enfermero e = new Enfermero();
                e.setIdUsuario(rs.getInt("idUsuario"));
                e.setNombre(rs.getString("nombre"));
                e.setEmail(rs.getString("email"));
                e.setDni(rs.getString("dni"));
                e.setLogin(rs.getString("login"));
                e.setActivo(rs.getBoolean("activo"));
                e.setTieneHistorial(rs.getBoolean("tieneHistorial"));
                lista.add(e);
            }
        }
        return lista;
    }

    public boolean insertar(String nombre, String email, String password, String dni) throws SQLException {
        String primerNombre = nombre.trim().split(" ")[0].toLowerCase();
        String[] partes = nombre.trim().split(" ");
        String segundoTerm = partes.length > 1 ? partes[Math.min(1, partes.length - 1)].toLowerCase() : primerNombre;
        String login = primerNombre + "." + segundoTerm + "@clinica.upn.pe";

        boolean autoCommitOriginal = con.getAutoCommit();
        try {
            con.setAutoCommit(false);

            int idUsuario;
            String sqlUsuario = "INSERT INTO usuario (nombre, email, login, password, dni) VALUES (?,?,?,?,?)";
            try (PreparedStatement ps = con.prepareStatement(sqlUsuario, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, nombre);
                ps.setString(2, email);
                ps.setString(3, login);
                ps.setString(4, PasswordUtil.hash(password));
                ps.setString(5, dni);
                ps.executeUpdate();
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (!keys.next()) throw new SQLException("No se pudo obtener el idUsuario generado.");
                    idUsuario = keys.getInt(1);
                }
            }

            try (PreparedStatement ps = con.prepareStatement("INSERT INTO enfermero (idUsuario) VALUES (?)")) {
                ps.setInt(1, idUsuario);
                ps.executeUpdate();
            }

            con.commit();
            return true;
        } catch (SQLException ex) {
            con.rollback();
            return false;
        } finally {
            con.setAutoCommit(autoCommitOriginal);
        }
    }

    public boolean eliminar(int idUsuario) throws SQLException {
        boolean autoCommitOriginal = con.getAutoCommit();
        try {
            con.setAutoCommit(false);
            // triaje y aplicacion_enfermeria referencian idEnfermero — hay
            // que borrarlos antes, si no la FK rechaza el DELETE de abajo
            // y la enfermera queda "atascada" sin poder eliminarse.
            try (PreparedStatement ps = con.prepareStatement("DELETE FROM triaje WHERE idEnfermero = ?")) {
                ps.setInt(1, idUsuario);
                ps.executeUpdate();
            }
            try (PreparedStatement ps = con.prepareStatement("DELETE FROM aplicacion_enfermeria WHERE idEnfermero = ?")) {
                ps.setInt(1, idUsuario);
                ps.executeUpdate();
            }
            try (PreparedStatement ps = con.prepareStatement("DELETE FROM enfermero WHERE idUsuario = ?")) {
                ps.setInt(1, idUsuario);
                ps.executeUpdate();
            }
            try (PreparedStatement ps = con.prepareStatement("DELETE FROM usuario WHERE idUsuario = ?")) {
                ps.setInt(1, idUsuario);
                ps.executeUpdate();
            }
            con.commit();
            return true;
        } catch (SQLException ex) {
            con.rollback();
            return false;
        } finally {
            con.setAutoCommit(autoCommitOriginal);
        }
    }

    public boolean tieneHistorialClinico(int idUsuario) throws SQLException {
        String sql = "SELECT 1 FROM triaje WHERE idEnfermero = ? "
                   + "UNION SELECT 1 FROM aplicacion_enfermeria WHERE idEnfermero = ? LIMIT 1";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ps.setInt(2, idUsuario);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public boolean desactivar(int idUsuario) throws SQLException {
        try (PreparedStatement ps = con.prepareStatement("UPDATE usuario SET activo = 0 WHERE idUsuario = ?")) {
            ps.setInt(1, idUsuario);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean reactivar(int idUsuario) throws SQLException {
        try (PreparedStatement ps = con.prepareStatement("UPDATE usuario SET activo = 1 WHERE idUsuario = ?")) {
            ps.setInt(1, idUsuario);
            return ps.executeUpdate() > 0;
        }
    }
}
