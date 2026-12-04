package pe.edu.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import pe.edu.clases.LoteMedicamento;

public class LoteMedicamentoDAO {

    private final Connection con;

    public LoteMedicamentoDAO(Connection con) {
        this.con = con;
    }

    public List<LoteMedicamento> listarPorMedicamento(int idMedicamento) throws SQLException {
        List<LoteMedicamento> lista = new ArrayList<>();
        String sql = "SELECT idLote, idMedicamento, numeroLote, cantidad, fechaVencimiento, fechaIngreso "
                + "FROM lotemedicamento WHERE idMedicamento = ? ORDER BY fechaVencimiento ASC";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idMedicamento);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    LoteMedicamento l = new LoteMedicamento();
                    l.setIdLote(rs.getInt("idLote"));
                    l.setIdMedicamento(rs.getInt("idMedicamento"));
                    l.setNumeroLote(rs.getString("numeroLote"));
                    l.setCantidad(rs.getInt("cantidad"));
                    l.setFechaVencimiento(rs.getDate("fechaVencimiento"));
                    l.setFechaIngreso(rs.getDate("fechaIngreso"));
                    lista.add(l);
                }
            }
        }
        return lista;
    }

    public void agregarLote(int idMedicamento, int cantidad, String fechaVencimiento) throws SQLException {
        int numeroCorrelativo = contarLotes(idMedicamento) + 1;
        String numeroLote = "LOTE-" + idMedicamento + "-" + numeroCorrelativo;

        String sqlInsert = "INSERT INTO lotemedicamento (idMedicamento, numeroLote, cantidad, fechaVencimiento) "
                + "VALUES (?, ?, ?, ?)";
        try (PreparedStatement ps = con.prepareStatement(sqlInsert)) {
            ps.setInt(1, idMedicamento);
            ps.setString(2, numeroLote);
            ps.setInt(3, cantidad);
            ps.setString(4, fechaVencimiento);
            ps.executeUpdate();
        }

        recalcularStock(idMedicamento);
    }

    private int contarLotes(int idMedicamento) throws SQLException {
        String sql = "SELECT COUNT(*) FROM lotemedicamento WHERE idMedicamento = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idMedicamento);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    private void recalcularStock(int idMedicamento) throws SQLException {
        String sql = "UPDATE medicamento SET stock = "
                + "(SELECT COALESCE(SUM(cantidad), 0) FROM lotemedicamento WHERE idMedicamento = ?) "
                + "WHERE idMedicamento = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idMedicamento);
            ps.setInt(2, idMedicamento);
            ps.executeUpdate();
        }
    }
}
