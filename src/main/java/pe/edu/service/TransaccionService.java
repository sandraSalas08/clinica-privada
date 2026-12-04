/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package pe.edu.service;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.SQLException;
import java.sql.Types;

/**
 *
 * @author xyw
 */
public class TransaccionService {
    private final Connection con;
 
    public TransaccionService(Connection con) {
        this.con = con;
    }
 
    /**
     * Registra la atención de una cita de forma completa.
     *
     * @param idCita        Cita que se va a atender.
     * @param idPaciente    Paciente al que pertenece la cita.
     * @param diagnostico   Diagnóstico emitido.
     * @param tratamiento   Tratamiento indicado.
     * @param observaciones Observaciones adicionales.
     * @return              ResultadoTransaccion con el idAtencion generado o mensaje de error.
     */
    public ResultadoTransaccion registrarAtencionCompleta(
            int idCita, int idPaciente,
            String diagnostico, String tratamiento, String observaciones)
            throws SQLException {
 
        String call = "{CALL sp_RegistrarAtencionCompleta(?,?,?,?,?,?,?)}";
 
        try (CallableStatement cs = con.prepareCall(call)) {
 
            cs.setInt   (1, idCita);
            cs.setInt   (2, idPaciente);
            cs.setString(3, diagnostico);
            cs.setString(4, tratamiento);
            cs.setString(5, observaciones);
 
            cs.registerOutParameter(6, Types.INTEGER); // p_idAtencion
            cs.registerOutParameter(7, Types.VARCHAR); // p_resultado
 
            cs.execute();
 
            int    idAtencion = cs.getInt   (6);
            String resultado  = cs.getString(7);
 
            return new ResultadoTransaccion("OK".equals(resultado), idAtencion, resultado);
        }
    }
 
    /**
     * Transfiere una cita pendiente a un médico diferente.
     *
     * @param idCita         Cita a transferir.
     * @param nuevoIdMedico  Médico destino.
     * @return               ResultadoTransaccion con éxito/fallo.
     */
    public ResultadoTransaccion transferirCita(int idCita, int nuevoIdMedico)
            throws SQLException {
 
        String call = "{CALL sp_TransferirCita(?,?,?)}";
 
        try (CallableStatement cs = con.prepareCall(call)) {
 
            cs.setInt(1, idCita);
            cs.setInt(2, nuevoIdMedico);
            cs.registerOutParameter(3, Types.VARCHAR); // p_resultado
 
            cs.execute();
 
            String resultado = cs.getString(3);
            return new ResultadoTransaccion("OK".equals(resultado), 0, resultado);
        }
    }
 
    /**
     * Elimina un paciente y toda su información de manera ordenada.
     *
     * @param idPaciente Paciente a eliminar.
     * @return           ResultadoTransaccion con éxito/fallo.
     */
    public ResultadoTransaccion eliminarPacienteCompleto(int idPaciente)
            throws SQLException {
 
        String call = "{CALL sp_EliminarPaciente(?,?)}";
 
        try (CallableStatement cs = con.prepareCall(call)) {
 
            cs.setInt(1, idPaciente);
            cs.registerOutParameter(2, Types.VARCHAR); // p_resultado
 
            cs.execute();
 
            String resultado = cs.getString(2);
            return new ResultadoTransaccion("OK".equals(resultado), 0, resultado);
        }
    }
 
    public ResultadoTransaccion reprogramarCita(int idCitaOriginal, String nuevaFecha,
            String nuevaHora, int nuevoIdMedico) throws SQLException {

        String call = "{CALL sp_ReprogramarCitaTx(?,?,?,?,?,?)}";

        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt   (1, idCitaOriginal);
            cs.setString(2, nuevaFecha);
            cs.setString(3, nuevaHora);
            cs.setInt   (4, nuevoIdMedico);

            cs.registerOutParameter(5, Types.INTEGER);
            cs.registerOutParameter(6, Types.VARCHAR);

            cs.execute();

            int    idNueva   = cs.getInt   (5);
            String resultado = cs.getString(6);
            return new ResultadoTransaccion("OK".equals(resultado), idNueva, resultado);
        }
    }

    public ResultadoTransaccion registrarTeleconsulta(int idCita, String plataforma)
            throws SQLException {

        String call = "{CALL sp_RegistrarTeleconsultaTx(?,?,?,?)}";

        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt   (1, idCita);
            cs.setString(2, plataforma);

            cs.registerOutParameter(3, Types.INTEGER);
            cs.registerOutParameter(4, Types.VARCHAR);

            cs.execute();

            int    idConsulta = cs.getInt   (3);
            String resultado  = cs.getString(4);
            return new ResultadoTransaccion("OK".equals(resultado), idConsulta, resultado);
        }
    }

    public ResultadoTransaccion finalizarTeleconsulta(int idConsulta,
            String diagnostico, String tratamiento, String observaciones)
            throws SQLException {

        String call = "{CALL sp_FinalizarTeleconsultaTx(?,?,?,?,?)}";

        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt   (1, idConsulta);
            cs.setString(2, diagnostico);
            cs.setString(3, tratamiento);
            cs.setString(4, observaciones);

            cs.registerOutParameter(5, Types.VARCHAR);

            cs.execute();

            String resultado = cs.getString(5);
            return new ResultadoTransaccion("OK".equals(resultado), 0, resultado);
        }
    }

    public ResultadoTransaccion eliminarPersonalMedicoCompleto(int idPM)
            throws SQLException {

        String call = "{CALL sp_EliminarPersonalMedico(?,?)}";

        try (CallableStatement cs = con.prepareCall(call)) {
            cs.setInt(1, idPM);
            cs.registerOutParameter(2, Types.VARCHAR);
            cs.execute();

            String resultado = cs.getString(2);
            return new ResultadoTransaccion("OK".equals(resultado), 0, resultado);
        }
    }

    //Clase interna de resultado
    public static class ResultadoTransaccion {
 
        private final boolean exito;
        private final int     idGenerado;
        private final String  mensaje;
 
        public ResultadoTransaccion(boolean exito, int idGenerado, String mensaje) {
            this.exito      = exito;
            this.idGenerado = idGenerado;
            this.mensaje    = mensaje;
        }
 
        public boolean isExito()      { return exito;      }
        public int     getIdGenerado(){ return idGenerado; }
        public String  getMensaje()   { return mensaje;    }
 
        @Override
        public String toString() {
            return "ResultadoTransaccion{exito=" + exito
                    + ", idGenerado=" + idGenerado
                    + ", mensaje='" + mensaje + "'}";
        }
    }

}
