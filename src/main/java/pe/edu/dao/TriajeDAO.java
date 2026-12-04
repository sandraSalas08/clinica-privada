package pe.edu.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import pe.edu.clases.Cita;
import pe.edu.clases.Triaje;

public class TriajeDAO {

    private final Connection con;

    public TriajeDAO(Connection con) {
        this.con = con;
    }

    /** Agenda del dia para la enfermera: citas presenciales/domicilio de hoy,
     *  con estado activo, marcando si ya se les registro triaje. */
    public List<Cita> listarAgendaDelDia() throws SQLException {
        List<Cita> lista = new ArrayList<>();
        String sql = "SELECT c.idCita, c.idPaciente, c.fecha, c.hora, c.estado, c.tipoCita, "
                   + "u.nombre AS nombrePaciente, u.dni AS dniPaciente, "
                   + "(t.idTriaje IS NOT NULL) AS tieneTriaje "
                   + "FROM cita c "
                   + "JOIN paciente p ON c.idPaciente = p.idPaciente "
                   + "JOIN usuario u ON p.idUsuario = u.idUsuario "
                   + "LEFT JOIN triaje t ON t.idCita = c.idCita "
                   + "WHERE c.fecha = CURDATE() AND c.tipoCita IN ('Presencial','Domicilio') "
                   + "AND c.estado IN ('Pendiente','Confirmada','En Espera','En Atencion') "
                   + "ORDER BY tieneTriaje ASC, c.hora ASC";
        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Cita c = new Cita();
                c.setIdCita(rs.getInt("idCita"));
                c.setIdPaciente(rs.getInt("idPaciente"));
                c.setFecha(rs.getString("fecha"));
                c.setHora(rs.getString("hora"));
                c.setEstado(rs.getString("estado"));
                c.setTipoCita(rs.getString("tipoCita"));
                c.setNombrePaciente(rs.getString("nombrePaciente"));
                c.setDniPaciente(rs.getString("dniPaciente"));
                c.setTieneTriaje(rs.getBoolean("tieneTriaje"));
                lista.add(c);
            }
        }
        return lista;
    }

    /** Igual que listarAgendaDelDia(), pero para una fecha cualquiera que
     *  elija la enfermera — antes solo se podia ver la agenda de hoy. */
    public List<Cita> listarAgendaPorFecha(String fecha) throws SQLException {
        List<Cita> lista = new ArrayList<>();
        String sql = "SELECT c.idCita, c.idPaciente, c.fecha, c.hora, c.estado, c.tipoCita, "
                   + "u.nombre AS nombrePaciente, u.dni AS dniPaciente, "
                   + "(t.idTriaje IS NOT NULL) AS tieneTriaje "
                   + "FROM cita c "
                   + "JOIN paciente p ON c.idPaciente = p.idPaciente "
                   + "JOIN usuario u ON p.idUsuario = u.idUsuario "
                   + "LEFT JOIN triaje t ON t.idCita = c.idCita "
                   + "WHERE c.fecha = ? AND c.tipoCita IN ('Presencial','Domicilio') "
                   + "AND c.estado IN ('Pendiente','Confirmada','En Espera','En Atencion','Atendida') "
                   + "ORDER BY tieneTriaje ASC, c.hora ASC";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, fecha);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Cita c = new Cita();
                    c.setIdCita(rs.getInt("idCita"));
                    c.setIdPaciente(rs.getInt("idPaciente"));
                    c.setFecha(rs.getString("fecha"));
                    c.setHora(rs.getString("hora"));
                    c.setEstado(rs.getString("estado"));
                    c.setTipoCita(rs.getString("tipoCita"));
                    c.setNombrePaciente(rs.getString("nombrePaciente"));
                    c.setDniPaciente(rs.getString("dniPaciente"));
                    c.setTieneTriaje(rs.getBoolean("tieneTriaje"));
                    lista.add(c);
                }
            }
        }
        return lista;
    }

    public boolean citaTieneTriaje(int idCita) throws SQLException {
        try (PreparedStatement ps = con.prepareStatement("SELECT 1 FROM triaje WHERE idCita = ?")) {
            ps.setInt(1, idCita);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /** Registra el triaje de una cita. Si ya existia (una cita solo tiene un
     *  triaje), lo actualiza en vez de duplicarlo. */
    public boolean registrar(int idCita, int idEnfermero, Double peso, Double talla,
                              String presionArterial, Double temperatura,
                              Integer frecuenciaCardiaca, Integer frecuenciaRespiratoria,
                              Integer saturacionOxigeno, String observaciones) throws SQLException {

        Double imc = null;
        if (peso != null && talla != null && talla > 0) {
            double tallaMetros = talla / 100.0;
            imc = Math.round((peso / (tallaMetros * tallaMetros)) * 100.0) / 100.0;
        }

        String sql = "INSERT INTO triaje (idCita, idEnfermero, peso, talla, imc, presionArterial, "
                   + "temperatura, frecuenciaCardiaca, frecuenciaRespiratoria, saturacionOxigeno, observaciones) "
                   + "VALUES (?,?,?,?,?,?,?,?,?,?,?) "
                   + "ON DUPLICATE KEY UPDATE idEnfermero=VALUES(idEnfermero), peso=VALUES(peso), "
                   + "talla=VALUES(talla), imc=VALUES(imc), presionArterial=VALUES(presionArterial), "
                   + "temperatura=VALUES(temperatura), frecuenciaCardiaca=VALUES(frecuenciaCardiaca), "
                   + "frecuenciaRespiratoria=VALUES(frecuenciaRespiratoria), saturacionOxigeno=VALUES(saturacionOxigeno), "
                   + "observaciones=VALUES(observaciones), fechaHora=CURRENT_TIMESTAMP";

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idCita);
            ps.setInt(2, idEnfermero);
            setNullableDouble(ps, 3, peso);
            setNullableDouble(ps, 4, talla);
            setNullableDouble(ps, 5, imc);
            ps.setString(6, presionArterial);
            setNullableDouble(ps, 7, temperatura);
            setNullableInt(ps, 8, frecuenciaCardiaca);
            setNullableInt(ps, 9, frecuenciaRespiratoria);
            setNullableInt(ps, 10, saturacionOxigeno);
            ps.setString(11, observaciones);
            return ps.executeUpdate() > 0;
        }
    }

    public Triaje obtenerPorCita(int idCita) throws SQLException {
        String sql = "SELECT t.*, u.nombre AS nombreEnfermero FROM triaje t "
                   + "JOIN usuario u ON t.idEnfermero = u.idUsuario WHERE t.idCita = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idCita);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        }
        return null;
    }

    public List<Triaje> historialPorPaciente(int idPaciente) throws SQLException {
        List<Triaje> lista = new ArrayList<>();
        String sql = "SELECT t.*, u.nombre AS nombreEnfermero FROM triaje t "
                   + "JOIN usuario u ON t.idEnfermero = u.idUsuario "
                   + "JOIN cita c ON t.idCita = c.idCita "
                   + "WHERE c.idPaciente = ? ORDER BY t.fechaHora DESC";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPaciente);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) lista.add(mapRow(rs));
            }
        }
        return lista;
    }

    private Triaje mapRow(ResultSet rs) throws SQLException {
        Triaje t = new Triaje();
        t.setIdTriaje(rs.getInt("idTriaje"));
        t.setIdCita(rs.getInt("idCita"));
        t.setIdEnfermero(rs.getInt("idEnfermero"));
        t.setNombreEnfermero(rs.getString("nombreEnfermero"));
        t.setPeso(getNullableDouble(rs, "peso"));
        t.setTalla(getNullableDouble(rs, "talla"));
        t.setImc(getNullableDouble(rs, "imc"));
        t.setPresionArterial(rs.getString("presionArterial"));
        t.setTemperatura(getNullableDouble(rs, "temperatura"));
        t.setFrecuenciaCardiaca(getNullableInt(rs, "frecuenciaCardiaca"));
        t.setFrecuenciaRespiratoria(getNullableInt(rs, "frecuenciaRespiratoria"));
        t.setSaturacionOxigeno(getNullableInt(rs, "saturacionOxigeno"));
        t.setObservaciones(rs.getString("observaciones"));
        t.setFechaHora(rs.getString("fechaHora"));
        return t;
    }

    private void setNullableDouble(PreparedStatement ps, int idx, Double valor) throws SQLException {
        if (valor == null) ps.setNull(idx, Types.DECIMAL); else ps.setDouble(idx, valor);
    }

    private void setNullableInt(PreparedStatement ps, int idx, Integer valor) throws SQLException {
        if (valor == null) ps.setNull(idx, Types.INTEGER); else ps.setInt(idx, valor);
    }

    private Double getNullableDouble(ResultSet rs, String columna) throws SQLException {
        double v = rs.getDouble(columna);
        return rs.wasNull() ? null : v;
    }

    private Integer getNullableInt(ResultSet rs, String columna) throws SQLException {
        int v = rs.getInt(columna);
        return rs.wasNull() ? null : v;
    }
}
