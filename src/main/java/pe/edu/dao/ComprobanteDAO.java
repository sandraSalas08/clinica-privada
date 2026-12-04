package pe.edu.dao;

import java.math.BigDecimal;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import pe.edu.service.EmisionSunatService;

public class ComprobanteDAO {

    private final Connection con;

    public ComprobanteDAO(Connection con) {
        this.con = con;
    }

    public int generar(int idVenta, String tipo,
                       String rucDni, String razonSocial) throws SQLException {
        return generar(idVenta, tipo, rucDni, razonSocial, null);
    }

    public int generar(int idVenta, String tipo,
                       String rucDni, String razonSocial, String direccionCliente) throws SQLException {
        String call = "{CALL sp_GenerarComprobante(?,?,?,?,?,?,?)}";
        int idComprobante;
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idVenta);
            cs.setString(2, tipo);
            cs.setString(3, rucDni);
            cs.setString(4, razonSocial);
            cs.setString(5, direccionCliente);
            cs.registerOutParameter(6, Types.INTEGER);
            cs.registerOutParameter(7, Types.VARCHAR);
            cs.execute();
            idComprobante = cs.getInt(6);
        }
        if (idComprobante > 0) {
            emitirAnteSunat(idComprobante, "Venta de productos farmacéuticos");
        }
        return idComprobante;
    }

    /** Comprobante para el pago de una cita (consulta), no una venta de
     *  farmacia — antes no existia ninguna forma de emitir boleta/factura
     *  al cobrar una cita en efectivo. */
    public int generarParaCita(int idCita, String tipo, String rucDni, String razonSocial) throws SQLException {
        return generarParaCita(idCita, tipo, rucDni, razonSocial, null);
    }

    public int generarParaCita(int idCita, String tipo, String rucDni, String razonSocial, String direccionCliente) throws SQLException {
        String call = "{CALL sp_GenerarComprobanteCita(?,?,?,?,?,?,?)}";
        int idComprobante;
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idCita);
            cs.setString(2, tipo);
            cs.setString(3, rucDni);
            cs.setString(4, razonSocial);
            cs.setString(5, direccionCliente);
            cs.registerOutParameter(6, Types.INTEGER);
            cs.registerOutParameter(7, Types.VARCHAR);
            cs.execute();
            idComprobante = cs.getInt(6);
        }
        if (idComprobante > 0) {
            emitirAnteSunat(idComprobante, "Consulta médica");
        }
        return idComprobante;
    }

    /** Emite el comprobante recien creado ante SUNAT via APISUNAT. No lanza
     *  excepcion ni revierte nada si falla (credenciales vacias, RUC/token
     *  invalido, SUNAT caida, etc) — la venta/cita ya quedo registrada
     *  localmente de todas formas; el resultado (o el motivo del error)
     *  queda guardado en el propio comprobante para que el usuario lo vea. */
    private void emitirAnteSunat(int idComprobante, String descripcionItem) {
        try {
            Map<String, Object> datos = obtenerParaEmision(idComprobante);
            if (datos == null) return;

            Map<String, String> config = new ConfiguracionDAO(con).obtenerTodas();
            String personaId = config.get("apiSunatPersonaId");
            String token = config.get("apiSunatToken");
            if (personaId == null || personaId.isBlank() || token == null || token.isBlank()) {
                return;
            }

            EmisionSunatService.DatosEmisor emisor = new EmisionSunatService.DatosEmisor();
            emisor.ruc = config.getOrDefault("rucClinica", "");
            emisor.razonSocial = config.getOrDefault("nombreClinica", "");
            emisor.direccion = config.getOrDefault("direccionClinica", "");

            BigDecimal igvPorcentaje;
            try {
                igvPorcentaje = new BigDecimal(config.getOrDefault("igvPorcentaje", "18"));
            } catch (NumberFormatException ex) {
                igvPorcentaje = new BigDecimal("18");
            }

            EmisionSunatService.DatosComprobante comp = new EmisionSunatService.DatosComprobante();
            comp.tipoComprobante = (String) datos.get("tipoComprobante");
            comp.serie = (String) datos.get("serie");
            comp.numero = (Integer) datos.get("numero");
            comp.rucDniCliente = (String) datos.get("rucDni");
            comp.razonSocialCliente = (String) datos.get("razonSocial");
            comp.direccionCliente = (String) datos.get("direccionCliente");
            comp.subtotal = (BigDecimal) datos.get("subtotal");
            comp.igv = (BigDecimal) datos.get("igv");
            comp.total = (BigDecimal) datos.get("total");
            comp.igvPorcentaje = igvPorcentaje;
            comp.descripcionItem = descripcionItem;

            EmisionSunatService.ResultadoEmision resultado = new EmisionSunatService().emitir(emisor, comp, personaId, token);
            actualizarEstadoSunat(idComprobante, resultado.estado, resultado.documentId, resultado.mensaje);
        } catch (Exception ex) {
            ex.printStackTrace();
        }
    }

    public List<Map<String, Object>> listarComprobantes(String fechaDesde, String fechaHasta) {
        List<Map<String, Object>> lista = new ArrayList<>();
        String call = "{CALL sp_ListarComprobantes(?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            if (fechaDesde != null && !fechaDesde.isBlank()) {
                cs.setString(1, fechaDesde);
            } else {
                cs.setNull(1, Types.VARCHAR);
            }
            if (fechaHasta != null && !fechaHasta.isBlank()) {
                cs.setString(2, fechaHasta);
            } else {
                cs.setNull(2, Types.VARCHAR);
            }
            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("idComprobante",     rs.getInt("idComprobante"));
                    row.put("tipoComprobante",   rs.getString("tipoComprobante"));
                    row.put("numeroComprobante", rs.getString("numeroComprobante"));
                    row.put("rucDni",            rs.getString("rucDni"));
                    row.put("razonSocial",       rs.getString("razonSocial"));
                    row.put("subtotal",          rs.getDouble("subtotal"));
                    row.put("igv",               rs.getDouble("igv"));
                    row.put("total",             rs.getDouble("total"));
                    row.put("fecha",             rs.getString("fecha"));
                    row.put("estado",            rs.getString("estado"));
                    row.put("sunatDocumentId",   rs.getString("sunatDocumentId"));
                    row.put("sunatEstado",       rs.getString("sunatEstado"));
                    row.put("metodoPago",        rs.getString("metodoPago"));
                    row.put("nombrePaciente",    rs.getString("nombrePaciente"));
                    lista.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public Map<String, Object> buscarPorId(int id) {
        String call = "{CALL sp_BuscarComprobantePorId(?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, id);
            try (ResultSet rs = cs.executeQuery()) {
                if (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("idComprobante",     rs.getInt("idComprobante"));
                    row.put("tipoComprobante",   rs.getString("tipoComprobante"));
                    row.put("numeroComprobante", rs.getString("numeroComprobante"));
                    row.put("rucDni",            rs.getString("rucDni"));
                    row.put("razonSocial",       rs.getString("razonSocial"));
                    row.put("subtotal",          rs.getDouble("subtotal"));
                    row.put("igv",               rs.getDouble("igv"));
                    row.put("total",             rs.getDouble("total"));
                    row.put("fecha",             rs.getString("fecha"));
                    row.put("estado",            rs.getString("estado"));
                    row.put("metodoPago",        rs.getString("metodoPago"));
                    row.put("nombrePaciente",    rs.getString("nombrePaciente"));
                    row.put("idVenta",           rs.getInt("idVenta"));
                    row.put("idCita",            rs.getInt("idCita"));
                    row.put("tipoCita",          rs.getString("tipoCita"));
                    row.put("nombreMedico",      rs.getString("nombreMedico"));
                    return row;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /** Datos planos del comprobante recien generado, para armar el
     *  documentBody de la emision electronica ante SUNAT (APISUNAT). */
    public Map<String, Object> obtenerParaEmision(int idComprobante) throws SQLException {
        String sql = "SELECT tipoComprobante, serie, numero, rucDni, razonSocial, direccionCliente, subtotal, igv, total, idVenta, idCita "
                + "FROM comprobante WHERE idComprobante = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idComprobante);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Map<String, Object> m = new LinkedHashMap<>();
                    m.put("tipoComprobante", rs.getString("tipoComprobante"));
                    m.put("serie", rs.getString("serie"));
                    m.put("numero", rs.getInt("numero"));
                    m.put("rucDni", rs.getString("rucDni"));
                    m.put("razonSocial", rs.getString("razonSocial"));
                    m.put("direccionCliente", rs.getString("direccionCliente"));
                    m.put("subtotal", rs.getBigDecimal("subtotal"));
                    m.put("igv", rs.getBigDecimal("igv"));
                    m.put("total", rs.getBigDecimal("total"));
                    Object idVenta = rs.getObject("idVenta");
                    Object idCita = rs.getObject("idCita");
                    m.put("idVenta", idVenta);
                    m.put("idCita", idCita);
                    return m;
                }
            }
        }
        return null;
    }

    /** Datos minimos para poder descargar el PDF oficial de APISUNAT (el
     *  "representacion impresa" que ellos generan, distinto al PDF propio
     *  que arma esta aplicacion con iTextPDF). */
    public Map<String, Object> obtenerDatosSunat(int idComprobante) throws SQLException {
        String sql = "SELECT tipoComprobante, serie, numero, sunatEstado, sunatDocumentId, sunatMensaje "
                + "FROM comprobante WHERE idComprobante = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idComprobante);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Map<String, Object> m = new LinkedHashMap<>();
                    m.put("tipoComprobante", rs.getString("tipoComprobante"));
                    m.put("serie", rs.getString("serie"));
                    m.put("numero", rs.getInt("numero"));
                    m.put("sunatEstado", rs.getString("sunatEstado"));
                    m.put("sunatDocumentId", rs.getString("sunatDocumentId"));
                    m.put("sunatMensaje", rs.getString("sunatMensaje"));
                    return m;
                }
            }
        }
        return null;
    }

    /** Guarda el resultado de la emision electronica ante SUNAT (APISUNAT)
     *  para este comprobante — no bloquea ni revierte la venta/cita si
     *  falla, solo queda registrado para que el usuario lo vea y reintente
     *  si hace falta. */
    public void actualizarEstadoSunat(int idComprobante, String estado, String documentId, String mensaje) throws SQLException {
        String sql = "UPDATE comprobante SET sunatEstado = ?, sunatDocumentId = ?, sunatMensaje = ? WHERE idComprobante = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, estado);
            ps.setString(2, documentId);
            ps.setString(3, mensaje);
            ps.setInt(4, idComprobante);
            ps.executeUpdate();
        }
    }
}
