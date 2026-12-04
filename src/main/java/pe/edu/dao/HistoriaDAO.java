/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package pe.edu.dao;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import pe.edu.clases.Cita;
/**
 *
 * @author xyw
 */
public class HistoriaDAO {
    private Connection con;

    public HistoriaDAO(Connection con) {
        this.con = con;
    }
    public List<Cita> buscarHistoria(String nombre, String dni) {

        List<Cita> lista = new ArrayList<>();
        String call = "{CALL sp_ListarHistorias(?,?)}";

        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setString(1, (nombre != null ? nombre : ""));
            cs.setString(2, (dni != null ? dni : ""));

            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) {
                    Cita c = new Cita();
                    c.setIdCita(rs.getInt("idCita"));
                    c.setFecha(rs.getString("fecha"));
                    c.setHora(rs.getString("hora"));
                    c.setEstado(rs.getString("estado"));
                    c.setNombreMedico(rs.getString("nombreMedico"));
                    c.setNombrePaciente(rs.getString("nombrePaciente"));
                    lista.add(c);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

    public int obtenerOCrearHistoria(int idPaciente) {
        String call = "{CALL sp_ObtenerOCrearHistoria(?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idPaciente);
            cs.registerOutParameter(2, Types.INTEGER);
            cs.execute();
            return cs.getInt(2);
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    public boolean agregarDetalle(int idHistoria, int idAtencion) {
        String call = "{CALL sp_AgregarDetalleHistoria(?,?,?)}";
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idHistoria);
            cs.setInt(2, idAtencion);
            cs.registerOutParameter(3, Types.VARCHAR);
            cs.execute();
            String res = cs.getString(3);
            return "OK".equals(res);
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<Cita> buscarHistoriaCompleta(String nombre, String dni) {
        List<Cita> lista = new ArrayList<>();
        String call = "{CALL sp_BuscarHistoriaCompleta(?,?)}";
        
        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setString(1, (nombre == null ? "" : nombre));
            cs.setString(2, (dni == null ? "" : dni));

            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) {
                    Cita c = new Cita();
                    c.setIdCita(rs.getInt("idCita"));
                    c.setNombreMedico(rs.getString("nombreMedico"));
                    c.setNombrePaciente(rs.getString("nombrePaciente"));
                    c.setFecha(rs.getString("fecha"));
                    c.setHora(rs.getString("hora"));
                    c.setEstado(rs.getString("estado"));
                    try { c.setDniPaciente(rs.getString("dniPaciente")); } catch (Exception ignored) {}
                    c.setDiagnostico(rs.getString("diagnostico"));
                    c.setTratamiento(rs.getString("tratamiento"));
                    c.setObservaciones(rs.getString("observaciones"));
                    lista.add(c);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }
    /**
     * Igual que buscarHistoriaCompleta(nombre, dni) pero restringido a las
     * atenciones del medico que busca — sp_BuscarHistoriaCompleta no filtraba
     * por medico, asi que cualquier doctor podia ver el diagnostico de
     * pacientes atendidos por otros doctores. SQL directo para no tocar el
     * procedimiento existente (que ahora queda reservado para el admin, que
     * si necesita ver el historial completo sin restriccion).
     */
    public List<Cita> buscarHistoriaCompletaPorMedico(String nombre, String dni, int idPersonalMedico) {
        List<Cita> lista = new ArrayList<>();
        String sql = "SELECT c.idCita, c.fecha, c.hora, c.estado, "
                   + "a.diagnostico, a.tratamiento, a.observaciones, "
                   + "up.nombre AS nombrePaciente, up.dni AS dniPaciente, um.nombre AS nombreMedico "
                   + "FROM historiaclinica h "
                   + "JOIN detallehistoria d ON h.idHistoria = d.idHistoria "
                   + "JOIN atencionmedica a ON d.idAtencion = a.idAtencion "
                   + "JOIN cita c ON a.idCita = c.idCita "
                   + "JOIN paciente p ON c.idPaciente = p.idPaciente "
                   + "JOIN usuario up ON p.idUsuario = up.idUsuario "
                   + "JOIN personalmedico pm ON c.idPersonalMedico = pm.idPersonalMedico "
                   + "JOIN usuario um ON pm.idUsuario = um.idUsuario "
                   + "WHERE c.idPersonalMedico = ? "
                   + "AND (? = '' OR up.dni LIKE CONCAT('%', ?, '%')) "
                   + "AND (? = '' OR up.nombre LIKE CONCAT('%', ?, '%')) "
                   + "ORDER BY c.fecha DESC, c.hora DESC";

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            String nombreVal = nombre == null ? "" : nombre;
            String dniVal = dni == null ? "" : dni;
            ps.setInt(1, idPersonalMedico);
            ps.setString(2, dniVal);
            ps.setString(3, dniVal);
            ps.setString(4, nombreVal);
            ps.setString(5, nombreVal);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Cita c = new Cita();
                    c.setIdCita(rs.getInt("idCita"));
                    c.setNombreMedico(rs.getString("nombreMedico"));
                    c.setNombrePaciente(rs.getString("nombrePaciente"));
                    c.setFecha(rs.getString("fecha"));
                    c.setHora(rs.getString("hora"));
                    c.setEstado(rs.getString("estado"));
                    c.setDniPaciente(rs.getString("dniPaciente"));
                    c.setDiagnostico(rs.getString("diagnostico"));
                    c.setTratamiento(rs.getString("tratamiento"));
                    c.setObservaciones(rs.getString("observaciones"));
                    lista.add(c);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return lista;
    }

   public List<Cita> reporteHistoriaCompleta(int idPersonalMedico) {

        List<Cita> lista = new ArrayList<>();

        // Antes esta consulta no filtraba por medico: devolvia el
        // diagnostico de TODOS los pacientes de la clinica a quien sea que
        // la llamara. La propia vista (reportesMedico.jsp) dice "todas las
        // atenciones registradas por ti", asi que el filtro por
        // idPersonalMedico es el comportamiento que la pantalla siempre
        // dijo tener.
        String sql = "SELECT u.nombre, c.fecha, c.hora, " +
                     "IFNULL(a.diagnostico, 'Sin diagnóstico') AS diagnostico, " +
                     "IFNULL(a.tratamiento, 'Sin tratamiento') AS tratamiento, " +
                     "IFNULL(a.observaciones, '-') AS observaciones " +
                     "FROM Cita c " +
                     "JOIN Paciente p ON c.idPaciente = p.idPaciente " +
                     "JOIN Usuario u ON p.idUsuario = u.idUsuario " +
                     "LEFT JOIN AtencionMedica a ON c.idCita = a.idCita " +
                     "WHERE c.idPersonalMedico = ? " +
                     "ORDER BY c.fecha DESC, c.hora DESC, u.nombre ASC";

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPersonalMedico);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Cita c = new Cita();

                    c.setNombrePaciente(rs.getString("nombre"));
                    c.setFecha(rs.getString("fecha"));
                    c.setHora(rs.getString("hora"));
                    c.setDiagnostico(rs.getString("diagnostico"));
                    c.setTratamiento(rs.getString("tratamiento"));
                    c.setObservaciones(rs.getString("observaciones"));

                    lista.add(c);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return lista;
    }
}
