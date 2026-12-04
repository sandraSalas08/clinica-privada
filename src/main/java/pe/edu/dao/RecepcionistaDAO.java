package pe.edu.dao;

import pe.edu.util.PasswordUtil;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import pe.edu.clases.Recepcionista;

public class RecepcionistaDAO {

    private final Connection con;

    public RecepcionistaDAO(Connection con) {
        this.con = con;
    }

    public List<Recepcionista> listar() throws SQLException {
        List<Recepcionista> lista = new ArrayList<>();
        // SQL directo (sin procedimiento) para poder mostrar tambien el login autogenerado.
        String sql = "SELECT r.idUsuario, u.nombre, u.email, u.dni, u.login, u.activo "
                   + "FROM recepcionista r JOIN usuario u ON r.idUsuario = u.idUsuario "
                   + "ORDER BY u.nombre";
        try (java.sql.PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Recepcionista r = new Recepcionista();
                r.setIdUsuario(rs.getInt("idUsuario"));
                r.setNombre(rs.getString("nombre"));
                r.setEmail(rs.getString("email"));
                r.setDni(rs.getString("dni"));
                r.setLogin(rs.getString("login"));
                r.setActivo(rs.getBoolean("activo"));
                lista.add(r);
            }
        }
        return lista;
    }

    public boolean desactivar(int idUsuario) throws SQLException {
        try (java.sql.PreparedStatement ps = con.prepareStatement("UPDATE usuario SET activo = 0 WHERE idUsuario = ?")) {
            ps.setInt(1, idUsuario);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean reactivar(int idUsuario) throws SQLException {
        try (java.sql.PreparedStatement ps = con.prepareStatement("UPDATE usuario SET activo = 1 WHERE idUsuario = ?")) {
            ps.setInt(1, idUsuario);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean insertar(String nombre, String email, String password, String dni) throws SQLException {
        String call = "{CALL sp_InsertarRecepcionista(?,?,?,?,?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setString(1, nombre);
            cs.setString(2, email);
            cs.setString(3, PasswordUtil.hash(password));
            cs.setString(4, dni);
            cs.registerOutParameter(5, Types.INTEGER);
            cs.registerOutParameter(6, Types.VARCHAR);
            cs.execute();
            return "OK".equals(cs.getString(6));
        }
    }

    public boolean eliminar(int idUsuario) throws SQLException {
        String call = "{CALL sp_EliminarRecepcionista(?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idUsuario);
            cs.registerOutParameter(2, Types.VARCHAR);
            cs.execute();
            return "OK".equals(cs.getString(2));
        }
    }
}
