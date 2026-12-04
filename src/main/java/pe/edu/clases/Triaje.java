package pe.edu.clases;

public class Triaje {
    private int idTriaje;
    private int idCita;
    private int idEnfermero;
    private String nombreEnfermero;
    private Double peso;
    private Double talla;
    private Double imc;
    private String presionArterial;
    private Double temperatura;
    private Integer frecuenciaCardiaca;
    private Integer frecuenciaRespiratoria;
    private Integer saturacionOxigeno;
    private String observaciones;
    private String fechaHora;

    public int getIdTriaje() { return idTriaje; }
    public int getIdCita() { return idCita; }
    public int getIdEnfermero() { return idEnfermero; }
    public String getNombreEnfermero() { return nombreEnfermero; }
    public Double getPeso() { return peso; }
    public Double getTalla() { return talla; }
    public Double getImc() { return imc; }
    public String getPresionArterial() { return presionArterial; }
    public Double getTemperatura() { return temperatura; }
    public Integer getFrecuenciaCardiaca() { return frecuenciaCardiaca; }
    public Integer getFrecuenciaRespiratoria() { return frecuenciaRespiratoria; }
    public Integer getSaturacionOxigeno() { return saturacionOxigeno; }
    public String getObservaciones() { return observaciones; }
    public String getFechaHora() { return fechaHora; }

    public void setIdTriaje(int idTriaje) { this.idTriaje = idTriaje; }
    public void setIdCita(int idCita) { this.idCita = idCita; }
    public void setIdEnfermero(int idEnfermero) { this.idEnfermero = idEnfermero; }
    public void setNombreEnfermero(String nombreEnfermero) { this.nombreEnfermero = nombreEnfermero; }
    public void setPeso(Double peso) { this.peso = peso; }
    public void setTalla(Double talla) { this.talla = talla; }
    public void setImc(Double imc) { this.imc = imc; }
    public void setPresionArterial(String presionArterial) { this.presionArterial = presionArterial; }
    public void setTemperatura(Double temperatura) { this.temperatura = temperatura; }
    public void setFrecuenciaCardiaca(Integer frecuenciaCardiaca) { this.frecuenciaCardiaca = frecuenciaCardiaca; }
    public void setFrecuenciaRespiratoria(Integer frecuenciaRespiratoria) { this.frecuenciaRespiratoria = frecuenciaRespiratoria; }
    public void setSaturacionOxigeno(Integer saturacionOxigeno) { this.saturacionOxigeno = saturacionOxigeno; }
    public void setObservaciones(String observaciones) { this.observaciones = observaciones; }
    public void setFechaHora(String fechaHora) { this.fechaHora = fechaHora; }
}
