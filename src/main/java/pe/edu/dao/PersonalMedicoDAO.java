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
import pe.edu.clases.PersonalMedico;
import pe.edu.conexion.Conexion;

/**
 *
 * @author xyw
 */
public class PersonalMedicoDAO {
    private Connection con;

    public PersonalMedicoDAO(Connection con) {
        this.con = con;
    }
    public int insertar(String nombre, String email, String password, String dni,
                        String tipo, int idEspecialidad, String codigoUniversitario)
            throws java.sql.SQLException {
        return insertarConDisponibilidad(nombre, email, password, dni, tipo, idEspecialidad,
                                        codigoUniversitario, "08:00", "17:00");
    }

    /** Operación transaccional: usuario + personalmedico + disponibilidadmedico (Lun–Sáb) */
    public int insertarConDisponibilidad(String nombre, String email, String password, String dni,
                                         String tipo, int idEspecialidad, String codigoUniversitario,
                                         String horaInicio, String horaFin)
            throws java.sql.SQLException {

        String call = "{CALL sp_AltaCompletaMedico(?,?,?,?,?,?,?,?,?,?,?)}";

        try (java.sql.CallableStatement cs = con.prepareCall(call)) {
            cs.setString(1, nombre);
            cs.setString(2, email);
            cs.setString(3, PasswordUtil.hash(password));
            cs.setString(4, dni);
            cs.setString(5, tipo);
            cs.setInt   (6, idEspecialidad);
            cs.setString(7, codigoUniversitario);
            cs.setString(8, horaInicio);
            cs.setString(9, horaFin);
            cs.registerOutParameter(10, java.sql.Types.INTEGER);
            cs.registerOutParameter(11, java.sql.Types.VARCHAR);
            cs.execute();

            String resultado = cs.getString(11);
            System.out.println("sp_AltaCompletaMedico → " + resultado);
            if (!"OK".equals(resultado)) {
                System.err.println("ERROR SP: " + resultado);
                return 0;
            }
            return cs.getInt(10);
        }
    }
    public List<PersonalMedico> listarMedicos() throws SQLException {

        List<PersonalMedico> lista = new ArrayList<>();

        // SQL directo (sin procedimiento) para poder mostrar tambien el login autogenerado.
        String sql = """
            SELECT m.idPersonalMedico, m.idUsuario, u.nombre, u.login, m.activo,
                   CASE WHEN d.idPersonalMedico IS NOT NULL THEN 'DOCTOR' ELSE 'PRACTICANTE' END AS tipo,
                   e.especialidad,
                   COALESCE(d.numeroColegiatura, p.codigoUniversitario) AS codigoUniversitario,
                   EXISTS(SELECT 1 FROM atencionmedica am JOIN cita c ON am.idCita = c.idCita
                          WHERE c.idPersonalMedico = m.idPersonalMedico) AS tieneHistorial
            FROM personalmedico m
            JOIN usuario u ON m.idUsuario = u.idUsuario
            LEFT JOIN especialidad e ON m.idEspecialidad = e.idEspecialidad
            LEFT JOIN doctor d ON d.idPersonalMedico = m.idPersonalMedico
            LEFT JOIN practicante p ON p.idPersonalMedico = m.idPersonalMedico
            """;

        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                PersonalMedico m = new PersonalMedico();

                m.setIdPersonalMedico(rs.getInt("idPersonalMedico"));
                m.setIdUsuario(rs.getInt("idUsuario"));
                m.setNombre(rs.getString("nombre"));
                m.setLogin(rs.getString("login"));
                m.setTipo(rs.getString("tipo"));
                m.setEspecialidad(rs.getString("especialidad"));
                m.setCodigoUniversitario(rs.getString("codigoUniversitario"));
                m.setActivo(rs.getBoolean("activo"));
                m.setTieneHistorial(rs.getBoolean("tieneHistorial"));
                lista.add(m);
            }
        }

        return lista;
    }

    /** true si este medico/practicante ya atendio al menos una cita (tiene
     *  historial clinico real) — determina si se puede borrar fisicamente
     *  o si solo se debe desactivar para no perder el rastro clinico. */
    public boolean tieneHistorialClinico(int idPersonalMedico) throws SQLException {
        String sql = "SELECT 1 FROM atencionmedica am JOIN cita c ON am.idCita = c.idCita "
                   + "WHERE c.idPersonalMedico = ? LIMIT 1";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPersonalMedico);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /** Apaga tanto personalmedico.activo (deja de ser agendable/listado en
     *  combos) como usuario.activo (no puede volver a iniciar sesion) —
     *  son dos banderas distintas y hay que apagar las dos, si no el
     *  medico "desactivado" igual podria loguearse. */
    public boolean desactivar(int idPersonalMedico) throws SQLException {
        try (PreparedStatement ps1 = con.prepareStatement(
                "UPDATE personalmedico SET activo = 0 WHERE idPersonalMedico = ?")) {
            ps1.setInt(1, idPersonalMedico);
            ps1.executeUpdate();
        }
        try (PreparedStatement ps2 = con.prepareStatement(
                "UPDATE usuario u JOIN personalmedico pm ON pm.idUsuario = u.idUsuario "
                + "SET u.activo = 0 WHERE pm.idPersonalMedico = ?")) {
            ps2.setInt(1, idPersonalMedico);
            return ps2.executeUpdate() > 0;
        }
    }

    public boolean reactivar(int idPersonalMedico) throws SQLException {
        try (PreparedStatement ps1 = con.prepareStatement(
                "UPDATE personalmedico SET activo = 1 WHERE idPersonalMedico = ?")) {
            ps1.setInt(1, idPersonalMedico);
            ps1.executeUpdate();
        }
        try (PreparedStatement ps2 = con.prepareStatement(
                "UPDATE usuario u JOIN personalmedico pm ON pm.idUsuario = u.idUsuario "
                + "SET u.activo = 1 WHERE pm.idPersonalMedico = ?")) {
            ps2.setInt(1, idPersonalMedico);
            return ps2.executeUpdate() > 0;
        }
    }

    public boolean actualizar(int idPM, int idUsuario, String nombre, String email, String password, String dni, String tipo, int idEspecialidad, String codigoUniv) throws SQLException {
        String call = "{CALL sp_ActualizarPersonalMedico(?,?,?,?,?,?,?,?,?,?)}";
        
        try (java.sql.CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idPM);
            cs.setInt(2, idUsuario);
            cs.setString(3, nombre);
            cs.setString(4, email);
            // Igual que en PacienteDAO: vacio = conservar el hash actual
            // (lo decide sp_ActualizarPersonalMedico); valor nuevo = hashear.
            cs.setString(5, (password != null && !password.isBlank())
                                ? PasswordUtil.hash(password) : password);
            cs.setString(6, dni);
            cs.setString(7, tipo);
            cs.setInt(8, idEspecialidad);
            cs.setString(9, codigoUniv);
            cs.registerOutParameter(10, java.sql.Types.VARCHAR);
            cs.execute();
            String resultado = cs.getString(10);
            return "OK".equals(resultado);
        }
    }

    public boolean eliminar(int idMedico) throws SQLException {

        String call = "{CALL sp_EliminarPersonalMedico(?,?)}";
        try (java.sql.CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idMedico);
            cs.registerOutParameter(2, java.sql.Types.VARCHAR);
            cs.execute();
            String resultado = cs.getString(2);
            return "OK".equals(resultado);
        }
    }

    /** Solo doctores: un practicante no deberia poder ser elegido
     *  directamente por el paciente al agendar (en una clinica real el
     *  interno atiende casos que le delega su medico supervisor, el
     *  paciente no lo elige a proposito). Usado en el formulario de
     *  agendar cita (paciente y recepcionista). */
    public List<PersonalMedico> listarDoctoresCombo() {

        List<PersonalMedico> lista = new ArrayList<>();

        String sql = """
                    SELECT m.idPersonalMedico, m.idUsuario, u.nombre,
                           'DOCTOR' AS tipo, e.especialidad
                    FROM personalmedico m
                    JOIN doctor d ON d.idPersonalMedico = m.idPersonalMedico
                    LEFT JOIN usuario u ON m.idUsuario = u.idUsuario
                    LEFT JOIN especialidad e ON m.idEspecialidad = e.idEspecialidad
                    WHERE m.activo = 1
        """;

        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                PersonalMedico m = new PersonalMedico();
                m.setIdPersonalMedico(rs.getInt("idPersonalMedico"));
                m.setNombre(rs.getString("nombre"));
                m.setTipo(rs.getString("tipo"));
                m.setEspecialidad(rs.getString("especialidad"));
                lista.add(m);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return lista;
    }

    public List<PersonalMedico> listarMedicosCombo() {

        List<PersonalMedico> lista = new ArrayList<>();

        // Antes no traia tipo/especialidad, asi que el filtro por
        // especialidad y el badge Dr./Pract. del formulario de citas
        // nunca tenian datos reales con los que trabajar.
        String sql = """
                    SELECT m.idPersonalMedico, m.idUsuario, u.nombre,
                           CASE WHEN d.idPersonalMedico IS NOT NULL THEN 'DOCTOR' ELSE 'PRACTICANTE' END AS tipo,
                           e.especialidad
                    FROM personalmedico m
                    LEFT JOIN usuario u ON m.idUsuario = u.idUsuario
                    LEFT JOIN especialidad e ON m.idEspecialidad = e.idEspecialidad
                    LEFT JOIN doctor d ON d.idPersonalMedico = m.idPersonalMedico
                    WHERE m.activo = 1
        """;

        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                PersonalMedico m = new PersonalMedico();
                m.setIdPersonalMedico(rs.getInt("idPersonalMedico"));
                m.setNombre(rs.getString("nombre"));
                m.setTipo(rs.getString("tipo"));
                m.setEspecialidad(rs.getString("especialidad"));
                lista.add(m);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return lista;
    }
    private PersonalMedico mapRow(ResultSet rs) throws SQLException {
        PersonalMedico pm = new PersonalMedico();
        pm.setIdPersonalMedico    (rs.getInt   ("idPersonalMedico"));
        pm.setIdUsuario           (rs.getInt   ("idUsuario"));
        pm.setNombre              (rs.getString("nombre"));
        pm.setTipo                (rs.getString("tipo"));
        pm.setIdEspecialidad      (rs.getInt   ("idEspecialidad"));
        pm.setCodigoUniversitario (rs.getString("codigoUniversitario"));
        return pm;
    }
    public List<PersonalMedico> listarPracticantesPorEspecialidad(int idEspecialidad)
            throws SQLException {

        String sql = """
            SELECT m.idPersonalMedico, m.idUsuario, u.nombre,
                   'PRACTICANTE' AS tipo, e.especialidad, p.codigoUniversitario,
                   m.idEspecialidad
            FROM   personalmedico m
            JOIN   usuario      u ON m.idUsuario      = u.idUsuario
            JOIN   especialidad e ON m.idEspecialidad  = e.idEspecialidad
            JOIN   practicante  p ON p.idPersonalMedico = m.idPersonalMedico
            WHERE  m.idEspecialidad = ?
            ORDER  BY u.nombre
            """;

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idEspecialidad);
            try (ResultSet rs = ps.executeQuery()) {
                List<PersonalMedico> lista = new ArrayList<>();
                while (rs.next()) {
                    PersonalMedico m = new PersonalMedico();
                    m.setIdPersonalMedico   (rs.getInt   ("idPersonalMedico"));
                    m.setIdUsuario          (rs.getInt   ("idUsuario"));
                    m.setNombre             (rs.getString("nombre"));
                    m.setTipo               (rs.getString("tipo"));
                    m.setIdEspecialidad     (rs.getInt   ("idEspecialidad"));
                    m.setEspecialidad       (rs.getString("especialidad"));
                    m.setCodigoUniversitario(rs.getString("codigoUniversitario"));
                    lista.add(m);
                }
                return lista;
            }
        }
    }
    /** idPersonalMedico -> "Lun, Mie, Vie" (dias con disponibilidad activa), para
     *  que el formulario de citas avise si la fecha elegida no coincide. */
    public java.util.Map<Integer, String> obtenerDiasAtencionPorMedico() {
        java.util.Map<Integer, String> mapa = new java.util.LinkedHashMap<>();
        String sql = """
            SELECT idPersonalMedico,
                   GROUP_CONCAT(diaSemana ORDER BY diaSemana SEPARATOR ',') AS dias
            FROM disponibilidadmedico
            WHERE activo = 1
            GROUP BY idPersonalMedico
            """;
        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                mapa.put(rs.getInt("idPersonalMedico"), rs.getString("dias"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return mapa;
    }

    /** idPersonalMedico -> "1:08:00-13:00,3:08:00-13:00,5:14:00-18:00" (dia:inicio-fin
     *  por cada bloque activo), para restringir la hora de la cita al horario real. */
    public java.util.Map<Integer, String> obtenerHorariosPorMedico() {
        java.util.Map<Integer, StringBuilder> mapa = new java.util.LinkedHashMap<>();
        String sql = """
            SELECT idPersonalMedico, diaSemana,
                   DATE_FORMAT(horaInicio, '%H:%i') AS hi,
                   DATE_FORMAT(horaFin, '%H:%i') AS hf
            FROM disponibilidadmedico
            WHERE activo = 1
            ORDER BY idPersonalMedico, diaSemana
            """;
        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                int id = rs.getInt("idPersonalMedico");
                String bloque = rs.getInt("diaSemana") + "|" + rs.getString("hi") + "-" + rs.getString("hf");
                mapa.computeIfAbsent(id, k -> new StringBuilder()).append(bloque).append(",");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        java.util.Map<Integer, String> resultado = new java.util.LinkedHashMap<>();
        for (var entry : mapa.entrySet()) resultado.put(entry.getKey(), entry.getValue().toString());
        return resultado;
    }

    public java.util.Map<Integer, String> listarEspecialidades() {

        java.util.Map<Integer, String> mapa = new java.util.LinkedHashMap<>();
        String sql = "SELECT idEspecialidad, especialidad FROM especialidad ORDER BY especialidad";

        try (java.sql.PreparedStatement ps = con.prepareStatement(sql);
             java.sql.ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                mapa.put(rs.getInt("idEspecialidad"), rs.getString("especialidad"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return mapa;
    }
    public PersonalMedico buscarPorId(int idPersonalMedico) throws SQLException {
        String call = "{CALL sp_BuscarPersonalMedicoPorId(?)}";

        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idPersonalMedico);
            try (ResultSet rs = cs.executeQuery()) {
                if (rs.next()) {
                    PersonalMedico pm = new PersonalMedico();
                    pm.setIdPersonalMedico   (rs.getInt   ("idPersonalMedico"));
                    pm.setIdUsuario          (rs.getInt   ("idUsuario"));
                    pm.setNombre             (rs.getString("nombre"));
                    pm.setEmail              (rs.getString("email"));
                    pm.setDni                (rs.getString("dni"));
                    pm.setTipo               (rs.getString("tipo"));
                    pm.setIdEspecialidad     (rs.getInt   ("idEspecialidad"));
                    pm.setEspecialidad       (rs.getString("especialidad"));
                    pm.setCodigoUniversitario(rs.getString("codigoUniversitario"));
                    return pm;
                }
            }
        }
        return null;
    }
} 
