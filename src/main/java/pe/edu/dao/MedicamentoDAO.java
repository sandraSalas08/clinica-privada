package pe.edu.dao;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import pe.edu.clases.Medicamento;

public class MedicamentoDAO {

    private final Connection con;

    public MedicamentoDAO(Connection con) {
        this.con = con;
    }

    public List<Medicamento> listarMedicamentos() {
        List<Medicamento> lista = new ArrayList<>();
        String call = "{CALL sp_ListarMedicamentos()}";
        try (CallableStatement cs = con.prepareCall(call);
             ResultSet rs = cs.executeQuery()) {
            while (rs.next()) {
                Medicamento m = new Medicamento();
                m.setIdMedicamento(rs.getInt("idMedicamento"));
                m.setNombre(rs.getString("nombre"));
                m.setDescripcion(rs.getString("descripcion"));
                m.setPrecio(rs.getDouble("precio"));
                m.setStock(rs.getInt("stock"));
                m.setFechaVencimiento(rs.getDate("fechaVencimiento"));
                m.setActivo(rs.getBoolean("activo"));
                lista.add(m);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<Medicamento> buscarPorNombreParcial(String texto) throws SQLException {
        List<Medicamento> lista = new ArrayList<>();
        String sql = "SELECT idMedicamento, nombre, stock FROM medicamento "
                + "WHERE nombre LIKE ? AND activo = 1 ORDER BY nombre LIMIT 8";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, "%" + texto + "%");
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Medicamento m = new Medicamento();
                    m.setIdMedicamento(rs.getInt("idMedicamento"));
                    m.setNombre(rs.getString("nombre"));
                    m.setStock(rs.getInt("stock"));
                    lista.add(m);
                }
            }
        }
        return lista;
    }

    public boolean existeNombre(String nombre) throws SQLException {
        String sql = "SELECT 1 FROM medicamento WHERE nombre = ? AND activo = 1 LIMIT 1";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, nombre);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public int insertar(String nombre, String descripcion, double precio,
                        int stock, String fechaVencimiento) throws SQLException {
        String call = "{CALL sp_InsertarMedicamento(?,?,?,?,?,?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setString(1, nombre);
            cs.setString(2, descripcion);
            cs.setDouble(3, precio);
            cs.setInt(4, stock);
            cs.setString(5, fechaVencimiento);
            cs.registerOutParameter(6, Types.INTEGER);
            cs.registerOutParameter(7, Types.VARCHAR);
            cs.execute();
            return cs.getInt(6);
        }
    }

    public boolean actualizar(int id, String nombre, String descripcion, double precio) throws SQLException {
        // stock y vencimiento ya no se editan aqui: se gestionan por lote (ver LoteMedicamentoDAO)
        String sql = "UPDATE medicamento SET nombre = ?, descripcion = ?, precio = ? "
                + "WHERE idMedicamento = ? AND activo = 1";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, nombre);
            ps.setString(2, descripcion);
            ps.setDouble(3, precio);
            ps.setInt(4, id);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean eliminar(int id) throws SQLException {
        String call = "{CALL sp_EliminarMedicamento(?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, id);
            cs.registerOutParameter(2, Types.VARCHAR);
            cs.execute();
            return "OK".equals(cs.getString(2));
        }
    }

    /** Optimistic check on the editable fields, without adding schema columns. */
    public boolean actualizarSiNoCambio(Medicamento original, String nombre, String descripcion, double precio)
            throws SQLException {
        String sql = "UPDATE medicamento SET nombre=?, descripcion=?, precio=? WHERE idMedicamento=? "
                + "AND activo=1 AND nombre <=> ? AND descripcion <=> ? AND precio=?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, nombre);
            ps.setString(2, descripcion);
            ps.setDouble(3, precio);
            ps.setInt(4, original.getIdMedicamento());
            ps.setString(5, original.getNombre());
            ps.setString(6, original.getDescripcion());
            ps.setDouble(7, original.getPrecio());
            return ps.executeUpdate() > 0;
        }
    }

    public Medicamento buscarPorId(int id) throws SQLException {
        String call = "{CALL sp_BuscarMedicamentoPorId(?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, id);
            try (ResultSet rs = cs.executeQuery()) {
                if (rs.next()) {
                    Medicamento m = new Medicamento();
                    m.setIdMedicamento(rs.getInt("idMedicamento"));
                    m.setNombre(rs.getString("nombre"));
                    m.setDescripcion(rs.getString("descripcion"));
                    m.setPrecio(rs.getDouble("precio"));
                    m.setStock(rs.getInt("stock"));
                    m.setFechaVencimiento(rs.getDate("fechaVencimiento"));
                    m.setActivo(rs.getBoolean("activo"));
                    return m;
                }
            }
        }
        return null;
    }
}
