package pe.edu.clases;

public class AplicacionEnfermeria {
    private int idAplicacion;
    private int idCita;
    private int idEnfermero;
    private String nombreEnfermero;
    private String descripcion;
    private String observaciones;
    private String fechaHora;

    public int getIdAplicacion() { return idAplicacion; }
    public int getIdCita() { return idCita; }
    public int getIdEnfermero() { return idEnfermero; }
    public String getNombreEnfermero() { return nombreEnfermero; }
    public String getDescripcion() { return descripcion; }
    public String getObservaciones() { return observaciones; }
    public String getFechaHora() { return fechaHora; }

    public void setIdAplicacion(int idAplicacion) { this.idAplicacion = idAplicacion; }
    public void setIdCita(int idCita) { this.idCita = idCita; }
    public void setIdEnfermero(int idEnfermero) { this.idEnfermero = idEnfermero; }
    public void setNombreEnfermero(String nombreEnfermero) { this.nombreEnfermero = nombreEnfermero; }
    public void setDescripcion(String descripcion) { this.descripcion = descripcion; }
    public void setObservaciones(String observaciones) { this.observaciones = observaciones; }
    public void setFechaHora(String fechaHora) { this.fechaHora = fechaHora; }
}
