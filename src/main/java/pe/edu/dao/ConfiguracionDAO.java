package pe.edu.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.LinkedHashMap;
import java.util.Map;

/** Parametros generales del sistema (nombre/RUC de la clinica, IGV, montos
 *  de consulta por defecto, horario general) — clave/valor simple, sin
 *  procedimiento (es solo un SELECT/UPDATE directo, no hay logica
 *  transaccional que justifique un SP nuevo). */
public class ConfiguracionDAO {

    private final Connection con;

    public ConfiguracionDAO(Connection con) {
        this.con = con;
    }

    public Map<String, String> obtenerTodas() {
        Map<String, String> mapa = new LinkedHashMap<>();
        String sql = "SELECT clave, valor FROM configuracion ORDER BY clave";
        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                mapa.put(rs.getString("clave"), rs.getString("valor"));
            }
        } catch (Exception e) {
            throw new IllegalStateException("No se pudo cargar la configuración", e);
        }
        return mapa;
    }

    public String obtener(String clave, String porDefecto) {
        String sql = "SELECT valor FROM configuracion WHERE clave = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, clave);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getString("valor");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return porDefecto;
    }

    public void actualizar(Map<String, String> valores) {
        String sql = "UPDATE configuracion SET valor = ? WHERE clave = ?";
        try {
            boolean ownTransaction = con.getAutoCommit();
            if (ownTransaction) con.setAutoCommit(false);
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                for (Map.Entry<String, String> e : valores.entrySet()) {
                    ps.setString(1, e.getValue());
                    ps.setString(2, e.getKey());
                    ps.addBatch();
                }
                ps.executeBatch();
                if (ownTransaction) con.commit();
            } catch (java.sql.SQLException e) {
                if (ownTransaction) {
                    try { con.rollback(); }
                    catch (java.sql.SQLException rollbackError) { e.addSuppressed(rollbackError); throw e; }
                    con.setAutoCommit(true);
                }
                throw e;
            }
            if (ownTransaction) con.setAutoCommit(true);
        } catch (Exception e) {
            throw new IllegalStateException("No se pudo guardar la configuración", e);
        }
    }
}
