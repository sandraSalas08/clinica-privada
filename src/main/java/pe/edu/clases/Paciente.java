/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package pe.edu.clases;

import java.util.Date;

/**
 *
 * @author xyw
 */
public class Paciente {
    private int idPaciente;
    private int idUsuario;
    private String nombre;
    private String email;
    private String dni;
    private Date fechaNacimiento;
    private String sexo;
    private String telefono;
    private String direccion;
    private Double peso;
    private Double talla;
    private String tipoSangre;
    private String alergias;
    private boolean activo;
    private boolean tieneHistorial;

    public Paciente() {}

    public String getEmail() {return email;}
    public String getDni() {return dni;}
    public String getNombre() {return nombre;}
    public int getIdPaciente() {return idPaciente;}
    public int getIdUsuario() {return idUsuario;}
    public Date getFechaNacimiento() {return fechaNacimiento;}
    public String getSexo() {return sexo;}
    public String getTelefono() {return telefono;}
    public String getDireccion() {return direccion;}
    public Double getPeso() {return peso;}
    public Double getTalla() {return talla;}
    public String getTipoSangre() {return tipoSangre;}
    public String getAlergias() {return alergias;}
    public boolean isActivo() {return activo;}
    public boolean isTieneHistorial() {return tieneHistorial;}
    public void setNombre(String nombre) {this.nombre = nombre;}
    public void setEmail(String email) {this.email = email;}
    public void setDni(String dni) {this.dni = dni;}
    public void setIdPaciente(int idPaciente) {this.idPaciente = idPaciente;}
    public void setIdUsuario(int idUsuario) {this.idUsuario = idUsuario;}
    public void setFechaNacimiento(Date fechaNacimiento) {this.fechaNacimiento = fechaNacimiento;}
    public void setSexo(String sexo) {this.sexo = sexo;}
    public void setTelefono(String telefono) {this.telefono = telefono;}
    public void setDireccion(String direccion) {this.direccion = direccion;}
    public void setPeso(Double peso) {this.peso = peso;}
    public void setTalla(Double talla) {this.talla = talla;}
    public void setTipoSangre(String tipoSangre) {this.tipoSangre = tipoSangre;}
    public void setAlergias(String alergias) {this.alergias = alergias;}
    public void setActivo(boolean activo) {this.activo = activo;}
    public void setTieneHistorial(boolean tieneHistorial) {this.tieneHistorial = tieneHistorial;}
}
