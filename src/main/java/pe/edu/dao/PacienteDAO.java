/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package pe.edu.dao;
import pe.edu.util.PasswordUtil;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import pe.edu.clases.Paciente;
/**
 *
 * @author xyw
 */
public class PacienteDAO {
    
    private  Connection con;

    public PacienteDAO(Connection con) {
        this.con = con;
    }

    // LISTAR TODOS LOS PACIENTES //
    public List<Paciente> listarPacientes() throws SQLException {

        List<Paciente> lista = new ArrayList<>();

        String call = "{CALL sp_ListarPacientes()}";

        try (CallableStatement cs = con.prepareCall(call);
             ResultSet rs = cs.executeQuery()) {
            while (rs.next()) {
                lista.add(mapRow(rs));
            }
        }
        return lista;
    }
    
    // BUSCA POR ID //
    public Paciente buscarPorId(int idPaciente) throws SQLException {
        String call = "{CALL sp_BuscarPacientePorId(?)}";
 
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idPaciente);
            try (ResultSet rs = cs.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        }
        return null;

    }
    // INSERTAR-- Returna el IdPaciente si se inserta correctamente //
    public int insertar(Paciente p, String email, String password, String dni) throws SQLException {

        String call = "{CALL sp_InsertarPaciente(?,?,?,?,?,?,?,?,?,?)}";
 
        try (CallableStatement cs = con.prepareCall(call)) {
 
            cs.setString(1, p.getNombre());
            cs.setString(2, email);
            cs.setString(3, PasswordUtil.hash(password));
            cs.setString(4, dni);
            cs.setDate  (5, (Date) p.getFechaNacimiento());
            cs.setString(6, p.getSexo());
            cs.setString(7, p.getTelefono());
            cs.setString(8, p.getDireccion());
 
            // OUT params
            cs.registerOutParameter(9,  Types.INTEGER); // p_idPaciente
            cs.registerOutParameter(10, Types.VARCHAR); // p_resultado
 
            cs.execute();
 
            String resultado = cs.getString(10);
            if (!"OK".equals(resultado)) {
                System.err.println("sp_InsertarPaciente: " + resultado);
                return 0;
            }
            return cs.getInt(9);
        }

    }
    // INSERTAR-- Returna true si se actualizó correctamente //
    public boolean actualizar(Paciente p, String email, String password, String dni) throws SQLException {

                String call = "{CALL sp_ActualizarPaciente(?,?,?,?,?,?,?,?,?,?,?)}";
 
        try (CallableStatement cs = con.prepareCall(call)) {
 
            cs.setInt   (1,  p.getIdPaciente());
            cs.setInt   (2,  p.getIdUsuario());
            cs.setString(3,  p.getNombre());
            cs.setString(4,  email);
            // Si el campo viene vacio (el admin no quiso cambiar la
            // contrasena), se pasa tal cual: sp_ActualizarPaciente conserva
            // el hash actual cuando p_password es NULL o ''. Si trae un
            // valor nuevo, se hashea aqui antes de enviarlo.
            cs.setString(5,  (password != null && !password.isBlank())
                                ? PasswordUtil.hash(password) : password);
            cs.setString(6,  dni);
            cs.setDate  (7,  (Date) p.getFechaNacimiento());
            cs.setString(8,  p.getSexo());
            cs.setString(9,  p.getTelefono());
            cs.setString(10, p.getDireccion());
 
            cs.registerOutParameter(11, Types.VARCHAR); // p_resultado
 
            cs.execute();
 
            String resultado = cs.getString(11);
            if (!"OK".equals(resultado)) {
                System.err.println("sp_ActualizarPaciente: " + resultado);
                return false;
            }
            return true;
        }
    }
    // ELIMINAR -- Returna true si se eliminó correctamente //
    public boolean eliminar(int idPaciente) throws SQLException {
        String call = "{CALL sp_EliminarPaciente(?,?)}";
 
        try (CallableStatement cs = con.prepareCall(call)) {
 
            cs.setInt(1, idPaciente);
            cs.registerOutParameter(2, Types.VARCHAR); // p_resultado
 
            cs.execute();
 
            String resultado = cs.getString(2);
            if (!"OK".equals(resultado)) {
                System.err.println("sp_EliminarPaciente: " + resultado);
                return false;
            }
            return true;
        }

    }

    public boolean tieneHistorialClinico(int idPaciente) throws SQLException {
        String sql = "SELECT 1 FROM cita WHERE idPaciente = ? "
                   + "UNION SELECT 1 FROM venta WHERE idPaciente = ? LIMIT 1";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPaciente);
            ps.setInt(2, idPaciente);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public boolean desactivar(int idPaciente) throws SQLException {
        String sql = "UPDATE usuario u JOIN paciente p ON p.idUsuario = u.idUsuario "
                   + "SET u.activo = 0 WHERE p.idPaciente = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPaciente);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean reactivar(int idPaciente) throws SQLException {
        String sql = "UPDATE usuario u JOIN paciente p ON p.idUsuario = u.idUsuario "
                   + "SET u.activo = 1 WHERE p.idPaciente = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPaciente);
            return ps.executeUpdate() > 0;
        }
    }

    // BUSCA POR DNI -- usado por Recepcion para encontrar un paciente ya
    // registrado sin tener que recorrer el listado completo. SQL directo
    // (no hay SP para esto todavia), mismo join que sp_BuscarPacientePorId.
    public Paciente buscarPorDni(String dni) throws SQLException {
        String sql = """
            SELECT p.idPaciente, p.idUsuario,
                   u.nombre, u.email, u.dni,
                   p.fechaNacimiento, p.sexo, p.telefono, p.direccion
            FROM   paciente p
            JOIN   usuario  u ON p.idUsuario = u.idUsuario
            WHERE  u.dni = ?
            """;
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, dni);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        }
        return null;
    }

    // Chequeo de duplicados antes de insertar (mismo patron "existeEnUsuario"
    // que usa GenerarDatosPruebaServlet para no repetir un DNI/email ya
    // usado por cualquier usuario del sistema, sea paciente o staff).
    public boolean existeDni(String dni) throws SQLException {
        return existeEnUsuario("dni", dni);
    }

    public boolean existeEmail(String email) throws SQLException {
        return existeEnUsuario("email", email);
    }

    private boolean existeEnUsuario(String columna, String valor) throws SQLException {
        // columna viene fija desde este mismo archivo (no es input del usuario), por eso es seguro concatenarla
        String sql = "SELECT 1 FROM usuario WHERE " + columna + " = ? LIMIT 1";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, valor);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    private Paciente mapRow(ResultSet rs) throws SQLException {
        Paciente p = new Paciente();
        p.setIdPaciente     (rs.getInt   ("idPaciente"));
        p.setIdUsuario      (rs.getInt   ("idUsuario"));
        p.setNombre         (rs.getString("nombre"));
        p.setEmail          (rs.getString("email"));
        p.setDni            (rs.getString("dni"));
        p.setFechaNacimiento(rs.getDate  ("fechaNacimiento"));
        p.setSexo           (rs.getString("sexo"));
        p.setTelefono       (rs.getString("telefono"));
        p.setDireccion      (rs.getString("direccion"));
        // Datos medicos: solo sp_BuscarPacientePorId trae estas columnas por ahora
        if (tieneColumna(rs, "peso")) {
            double peso = rs.getDouble("peso");
            if (!rs.wasNull()) p.setPeso(peso);
            double talla = rs.getDouble("talla");
            if (!rs.wasNull()) p.setTalla(talla);
            p.setTipoSangre(rs.getString("tipoSangre"));
            p.setAlergias(rs.getString("alergias"));
        }
        // activo/tieneHistorial: solo sp_ListarPacientes trae estas columnas
        if (tieneColumna(rs, "activo")) {
            p.setActivo(rs.getBoolean("activo"));
        }
        if (tieneColumna(rs, "tieneHistorial")) {
            p.setTieneHistorial(rs.getBoolean("tieneHistorial"));
        }
        return p;
    }

    private boolean tieneColumna(ResultSet rs, String nombreColumna) throws SQLException {
        var meta = rs.getMetaData();
        for (int i = 1; i <= meta.getColumnCount(); i++) {
            if (nombreColumna.equalsIgnoreCase(meta.getColumnLabel(i))) return true;
        }
        return false;
    }

    /** Datos médicos básicos, separados de sp_ActualizarPaciente para no tocar su firma. */
    public void actualizarDatosMedicos(int idPaciente, Double peso, Double talla, String tipoSangre, String alergias) throws SQLException {
        String sql = "UPDATE paciente SET peso = ?, talla = ?, tipoSangre = ?, alergias = ? WHERE idPaciente = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            if (peso != null) ps.setDouble(1, peso); else ps.setNull(1, Types.DOUBLE);
            if (talla != null) ps.setDouble(2, talla); else ps.setNull(2, Types.DOUBLE);
            ps.setString(3, tipoSangre);
            ps.setString(4, alergias);
            ps.setInt(5, idPaciente);
            ps.executeUpdate();
        }
    }
}
