/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package pe.edu.clases;

/**
 *
 * @author xyw
 */
public class Cita {
    private int idCita;
    private int idConsulta;
    private int idPaciente;
    private int idPersonalMedico;
    private String nombreMedico;
    private String nombrePaciente;

    private String fecha;
    private String hora;
    private String estado;
    private String diagnostico;
    private String tratamiento;
    private String observaciones;
    private String dniPaciente;
    private String tipoCita;
    private String direccionAtencion;
    private String metodoPago;
    private String pagoEstado;
    private double montoCita;
    private boolean tieneTriaje;

    public Cita() {
    }

    public String getTipoCita() { return tipoCita; }
    public void setTipoCita(String tipoCita) { this.tipoCita = tipoCita; }
    public String getDireccionAtencion() { return direccionAtencion; }
    public void setDireccionAtencion(String direccionAtencion) { this.direccionAtencion = direccionAtencion; }
    public String getMetodoPago() { return metodoPago; }
    public void setMetodoPago(String metodoPago) { this.metodoPago = metodoPago; }
    public String getPagoEstado() { return pagoEstado; }
    public void setPagoEstado(String pagoEstado) { this.pagoEstado = pagoEstado; }
    public double getMontoCita() { return montoCita; }
    public void setMontoCita(double montoCita) { this.montoCita = montoCita; }
    public boolean isTieneTriaje() { return tieneTriaje; }
    public void setTieneTriaje(boolean tieneTriaje) { this.tieneTriaje = tieneTriaje; }

    public String getDiagnostico() {
        return diagnostico;
    }

    public String getTratamiento() {
        return tratamiento;
    }

    public String getObservaciones() {
        return observaciones;
    }
    public int getIdCita() {
        return idCita;
    }

    public int getIdConsulta() {
        return idConsulta;
    }

    public void setIdConsulta(int idConsulta) {
        this.idConsulta = idConsulta;
    }

    public int getIdPaciente() {
        return idPaciente;
    }

    public int getIdPersonalMedico() {
        return idPersonalMedico;
    }

    public String getFecha() {
        return fecha;
    }

    public String getHora() {
        return hora;
    }

    public String getEstado() {
        return estado;
    }
    
    public String getNombreMedico() {
        return nombreMedico;
    }
    
    public String getNombrePaciente() {
        return nombrePaciente;
    }

    public void setDiagnostico(String diagnostico) {
        this.diagnostico = diagnostico;
    }

    public void setTratamiento(String tratamiento) {
        this.tratamiento = tratamiento;
    }

    public void setObservaciones(String observaciones) {
        this.observaciones = observaciones;
    }
    
    public void setNombrePaciente(String nombrePaciente) {
        this.nombrePaciente = nombrePaciente;
    }
    
    public void setNombreMedico(String nombreMedico) {
        this.nombreMedico = nombreMedico;
    }

    public void setIdCita(int idCita) {
        this.idCita = idCita;
    }

    public void setIdPaciente(int idPaciente) {
        this.idPaciente = idPaciente;
    }

    public void setIdPersonalMedico(int idPersonalMedico) {
        this.idPersonalMedico = idPersonalMedico;
    }

    public void setFecha(String fecha) {
        this.fecha = fecha;
    }

    public void setHora(String hora) {
        this.hora = hora;
    }

    public void setEstado(String estado) {
        this.estado = estado;
    }

    public String getDniPaciente() {
        return dniPaciente;
    }

    public void setDniPaciente(String dniPaciente) {
        this.dniPaciente = dniPaciente;
    }
}
