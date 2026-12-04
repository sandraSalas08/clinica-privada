package pe.edu.dao;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class VentaDAO {

    private final Connection con;

    public VentaDAO(Connection con) {
        this.con = con;
    }

    public int registrarVenta(int idReceta, int idPaciente,
                              String metodoPago) throws SQLException {
        String call = "{CALL sp_RegistrarVentaTx(?,?,?,?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idReceta);
            cs.setInt(2, idPaciente);
            cs.setString(3, metodoPago);
            cs.registerOutParameter(4, Types.INTEGER);
            cs.registerOutParameter(5, Types.VARCHAR);
            cs.execute();
            return cs.getInt(4);
        }
    }

    /** Venta de mostrador (sin receta) — para medicamentos de venta libre
     *  que el farmaceutico despacha directo, buscando al paciente por DNI,
     *  sin que un doctor tenga que haberla prescrito antes. Transaccional a
     *  mano en Java (en vez de un SP nuevo): crea la venta, valida stock e
     *  inserta cada linea, y recien al final descuenta stock y confirma —
     *  si algo falla a mitad de camino, se revierte todo. */
    public int registrarVentaDirecta(int idPaciente, String metodoPago,
                                      List<Integer> idMedicamentos, List<Integer> cantidades) throws SQLException {
        boolean autoCommitOriginal = con.getAutoCommit();
        con.setAutoCommit(false);
        try {
            int idVenta;
            try (PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO venta (idReceta, idPaciente, total, metodoPago, estado) VALUES (NULL, ?, 0, ?, 'COMPLETADA')",
                    Statement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1, idPaciente);
                ps.setString(2, metodoPago);
                ps.executeUpdate();
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    rs.next();
                    idVenta = rs.getInt(1);
                }
            }

            double total = 0;
            for (int i = 0; i < idMedicamentos.size(); i++) {
                int idMed = idMedicamentos.get(i);
                int cant = cantidades.get(i);

                double precio;
                int stockActual;
                try (PreparedStatement ps = con.prepareStatement(
                        "SELECT precio, stock FROM medicamento WHERE idMedicamento = ? FOR UPDATE")) {
                    ps.setInt(1, idMed);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) throw new SQLException("Medicamento no encontrado");
                        precio = rs.getDouble("precio");
                        stockActual = rs.getInt("stock");
                    }
                }
                if (stockActual < cant) {
                    throw new SQLException("Stock insuficiente para el medicamento seleccionado (quedan " + stockActual + ")");
                }

                double subtotal = precio * cant;
                try (PreparedStatement ps = con.prepareStatement(
                        "INSERT INTO detalleventa (idVenta, idMedicamento, cantidad, precioUnitario, subtotal) VALUES (?,?,?,?,?)")) {
                    ps.setInt(1, idVenta);
                    ps.setInt(2, idMed);
                    ps.setInt(3, cant);
                    ps.setDouble(4, precio);
                    ps.setDouble(5, subtotal);
                    ps.executeUpdate();
                }
                try (PreparedStatement ps = con.prepareStatement(
                        "UPDATE medicamento SET stock = stock - ? WHERE idMedicamento = ?")) {
                    ps.setInt(1, cant);
                    ps.setInt(2, idMed);
                    ps.executeUpdate();
                }
                total += subtotal;
            }

            try (PreparedStatement ps = con.prepareStatement("UPDATE venta SET total = ? WHERE idVenta = ?")) {
                ps.setDouble(1, total);
                ps.setInt(2, idVenta);
                ps.executeUpdate();
            }

            con.commit();
            return idVenta;

        } catch (SQLException e) {
            con.rollback();
            throw e;
        } finally {
            con.setAutoCommit(autoCommitOriginal);
        }
    }

    public List<Map<String, Object>> listarVentas(String fechaDesde, String fechaHasta) {
        List<Map<String, Object>> lista = new ArrayList<>();
        String sql = "SELECT v.idVenta, v.idReceta, up.nombre AS nombrePaciente, "
                   + "v.metodoPago, v.total, v.fecha, v.estado "
                   + "FROM venta v "
                   + "JOIN paciente p ON v.idPaciente = p.idPaciente "
                   + "JOIN usuario up ON p.idUsuario = up.idUsuario "
                   + "WHERE (? IS NULL OR DATE(v.fecha) >= ?) "
                   + "AND (? IS NULL OR DATE(v.fecha) <= ?) "
                   + "ORDER BY v.fecha DESC, v.idVenta DESC";
        try (java.sql.PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, fechaDesde);
            ps.setString(2, fechaDesde);
            ps.setString(3, fechaHasta);
            ps.setString(4, fechaHasta);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("idVenta",        rs.getInt("idVenta"));
                    row.put("idReceta",       rs.getObject("idReceta"));
                    row.put("nombrePaciente", rs.getString("nombrePaciente"));
                    row.put("metodoPago",     rs.getString("metodoPago"));
                    row.put("total",          rs.getDouble("total"));
                    row.put("fecha",          rs.getString("fecha"));
                    lista.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }
}
