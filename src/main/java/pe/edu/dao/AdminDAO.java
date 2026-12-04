/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package pe.edu.dao;

import pe.edu.util.PasswordUtil;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import pe.edu.clases.Administrador;
import pe.edu.conexion.Conexion;
/**
 *
 * @author xyw
 */
public class AdminDAO {

    private Connection con;

    public AdminDAO(Connection con) {
        this.con = con;
    }

    public int contarPacientes() throws Exception {
        return contarTabla("SELECT COUNT(*) FROM paciente");
    }
    
    public int contarAdministradores() throws Exception {
        return contarTabla("SELECT COUNT(*) FROM administrador");
    }
    
    public int contarMedicos() throws Exception {
        return contarTabla("SELECT COUNT(*) FROM personalmedico");
    }
    
    // Solo médicos tipo PRACTICANTE //
    public int contarPracticantes() throws SQLException {
        return contarTabla("SELECT COUNT(*) FROM practicante");
    }
    
    // Solo médicos tipo DOCTOR //
    public int contarDoctores() throws SQLException {
        return contarTabla("SELECT COUNT(*) FROM doctor");
    }

    public int contarFarmaceuticos() throws SQLException {
        return contarTabla("SELECT COUNT(*) FROM farmaceutico");
    }

    public int contarRecepcionistas() throws SQLException {
        return contarTabla("SELECT COUNT(*) FROM recepcionista");
    }

    public int contarEnfermeros() throws SQLException {
        return contarTabla("SELECT COUNT(*) FROM enfermero");
    }
    
    // Citas en estado 'Pendiente' //
    public int contarCitasPendientes() throws SQLException {
        return contarTabla("SELECT COUNT(*) FROM cita WHERE estado = 'Pendiente'");
    }

    // Citas cuya fecha es hoy //
    public int contarCitasHoy() throws SQLException {
        return contarTabla("SELECT COUNT(*) FROM cita WHERE fecha = CURDATE()");
    }

    public List<Administrador> listarAdmins() throws SQLException {

        List<Administrador> lista = new ArrayList<>();

        // SQL directo (sin procedimiento) para poder mostrar tambien el login
        // autogenerado, sin tener que tocar sp_ListarAdministradores.
        String sql = "SELECT a.idUsuario, u.nombre, u.email, u.dni, u.login, u.activo "
                   + "FROM administrador a JOIN usuario u ON a.idUsuario = u.idUsuario "
                   + "ORDER BY u.nombre";

        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Administrador a = new Administrador();
                a.setIdAdministrador(rs.getInt   ("idUsuario"));
                a.setIdUsuario      (rs.getInt   ("idUsuario"));
                a.setNombre         (rs.getString("nombre"));
                a.setEmail          (rs.getString("email"));
                a.setDni            (rs.getString("dni"));
                a.setLogin          (rs.getString("login"));
                a.setActivo         (rs.getBoolean("activo"));
                lista.add(a);
            }
        }
        return lista;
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

    // INSERTAR -- Returna true si se inserta correctamente //
    public boolean insertarAdmin(String nombre, String email, String password, String dni)
            throws SQLException {
 
        String call = "{CALL sp_InsertarAdministrador(?,?,?,?,?,?)}";
 
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setString(1, nombre);
            cs.setString(2, email);
            cs.setString(3, PasswordUtil.hash(password));
            cs.setString(4, dni);
            cs.registerOutParameter(5, Types.INTEGER); // p_idAdmin
            cs.registerOutParameter(6, Types.VARCHAR); // p_resultado
            cs.execute();
            
            String resultado = cs.getString(6);
            return "OK".equals(resultado);
        }
    }
    
    // ACTUALIZAR //
    public boolean actualizar(int idAdmin, int idUsuario, String nombre, String email, String password, String dni) throws SQLException {
        String call = "{CALL sp_ActualizarAdministrador(?,?,?,?,?,?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idAdmin);
            cs.setInt(2, idUsuario);
            cs.setString(3, nombre);
            cs.setString(4, email);
            cs.setString(5, (password != null && !password.isBlank())
                                ? PasswordUtil.hash(password) : password);
            cs.setString(6, dni);
            cs.registerOutParameter(7, Types.VARCHAR);
            cs.execute();
            String resultado = cs.getString(7);
            return "OK".equals(resultado);
        }
    }

    // ELIMINAR //
    public boolean eliminar(int idAdministrador) throws SQLException {
        String call = "{CALL sp_EliminarAdministrador(?,?)}";

        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idAdministrador);
            cs.registerOutParameter(2, Types.VARCHAR); // p_resultado
            cs.execute();

            String resultado = cs.getString(2);
            if (!"OK".equals(resultado)) {
                System.err.println("sp_EliminarAdministrador: " + resultado);
                return false;
            }
            return true;
        }
    }
    
    private int contarTabla(String sql) throws SQLException {
        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    public double ingresosDelMes() throws SQLException {
        String sql = "SELECT COALESCE(SUM(total),0) FROM venta WHERE MONTH(fecha)=MONTH(CURDATE()) AND YEAR(fecha)=YEAR(CURDATE())";
        try (PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getDouble(1) : 0;
        }
    }

    public String citasPorMesJson() throws SQLException {
        String sql = "SELECT DATE_FORMAT(fecha,'%b %Y') AS mes, COUNT(*) AS total FROM cita "
                   + "WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH) "
                   + "GROUP BY YEAR(fecha), MONTH(fecha), DATE_FORMAT(fecha,'%b %Y') "
                   + "ORDER BY YEAR(fecha), MONTH(fecha)";
        StringBuilder labels = new StringBuilder("[");
        StringBuilder data   = new StringBuilder("[");
        try (PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                labels.append("\"").append(rs.getString("mes")).append("\",");
                data.append(rs.getInt("total")).append(",");
            }
        }
        if (labels.length()>1) { labels.setLength(labels.length()-1); data.setLength(data.length()-1); }
        return labels.append("]").toString() + "|" + data.append("]").toString();
    }

    public String ingresosPorMesJson() throws SQLException {
        String sql = "SELECT DATE_FORMAT(fecha,'%b %Y') AS mes, ROUND(SUM(total),2) AS ingreso FROM venta "
                   + "WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH) "
                   + "GROUP BY YEAR(fecha), MONTH(fecha), DATE_FORMAT(fecha,'%b %Y') "
                   + "ORDER BY YEAR(fecha), MONTH(fecha)";
        StringBuilder labels = new StringBuilder("[");
        StringBuilder data   = new StringBuilder("[");
        try (PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                labels.append("\"").append(rs.getString("mes")).append("\",");
                data.append(rs.getDouble("ingreso")).append(",");
            }
        }
        if (labels.length()>1) { labels.setLength(labels.length()-1); data.setLength(data.length()-1); }
        return labels.append("]").toString() + "|" + data.append("]").toString();
    }
}
