package pe.edu.clases;

import java.util.Date;

public class LoteMedicamento {
    private int idLote;
    private int idMedicamento;
    private String numeroLote;
    private int cantidad;
    private Date fechaVencimiento;
    private Date fechaIngreso;

    public LoteMedicamento() {}

    public int getIdLote() {return idLote;}
    public int getIdMedicamento() {return idMedicamento;}
    public String getNumeroLote() {return numeroLote;}
    public int getCantidad() {return cantidad;}
    public Date getFechaVencimiento() {return fechaVencimiento;}
    public Date getFechaIngreso() {return fechaIngreso;}
    public void setIdLote(int idLote) {this.idLote = idLote;}
    public void setIdMedicamento(int idMedicamento) {this.idMedicamento = idMedicamento;}
    public void setNumeroLote(String numeroLote) {this.numeroLote = numeroLote;}
    public void setCantidad(int cantidad) {this.cantidad = cantidad;}
    public void setFechaVencimiento(Date fechaVencimiento) {this.fechaVencimiento = fechaVencimiento;}
    public void setFechaIngreso(Date fechaIngreso) {this.fechaIngreso = fechaIngreso;}
}
