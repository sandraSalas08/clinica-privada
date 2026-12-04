package pe.edu.clases;

import java.util.Date;

public class Medicamento {
    private int idMedicamento;
    private String nombre;
    private String descripcion;
    private double precio;
    private int stock;
    private Date fechaVencimiento;
    private boolean activo;

    public Medicamento() {}

    public int getIdMedicamento() {return idMedicamento;}
    public String getNombre() {return nombre;}
    public String getDescripcion() {return descripcion;}
    public double getPrecio() {return precio;}
    public int getStock() {return stock;}
    public Date getFechaVencimiento() {return fechaVencimiento;}
    public boolean isActivo() {return activo;}
    public void setIdMedicamento(int idMedicamento) {this.idMedicamento = idMedicamento;}
    public void setNombre(String nombre) {this.nombre = nombre;}
    public void setDescripcion(String descripcion) {this.descripcion = descripcion;}
    public void setPrecio(double precio) {this.precio = precio;}
    public void setStock(int stock) {this.stock = stock;}
    public void setFechaVencimiento(Date fechaVencimiento) {this.fechaVencimiento = fechaVencimiento;}
    public void setActivo(boolean activo) {this.activo = activo;}
}
