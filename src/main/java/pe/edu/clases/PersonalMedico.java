/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package pe.edu.clases;

/**
 *
 * @author xyw
 */
public class PersonalMedico {
    
    private int idPersonalMedico;
    private int idUsuario;
    private String nombre;
    private String email;
    private String dni;
    private String tipo;
    private int idEspecialidad;
    private String especialidad;
    private String codigoUniversitario;
    private String login;
    private boolean activo;
    private boolean tieneHistorial;

    public PersonalMedico() {
    }

    public int getIdPersonalMedico() {return idPersonalMedico;}
    public int getIdUsuario() {return idUsuario;}
    public String getEmail() {return email;}
    public String getDni() {return dni;}
    public String getTipo() {return tipo;}
    public int getIdEspecialidad() {return idEspecialidad;}
    public String getEspecialidad() {return especialidad;}
    public String getCodigoUniversitario() {return codigoUniversitario;}
    public String getLogin() {return login;}
    public boolean isActivo() {return activo;}
    public boolean isTieneHistorial() {return tieneHistorial;}

    public void setIdPersonalMedico(int idPersonalMedico) {this.idPersonalMedico = idPersonalMedico;}
    public void setIdUsuario(int idUsuario) {this.idUsuario = idUsuario;}
    public void setEmail(String email) {this.email = email;}
    public void setDni(String dni) {this.dni = dni;}
    public void setTipo(String tipo) {this.tipo = tipo;}
    public void setIdEspecialidad(int idEspecialidad) {this.idEspecialidad = idEspecialidad;}
    public void setEspecialidad(String especialidad) {this.especialidad = especialidad;}
    public void setCodigoUniversitario(String codigoUniversitario) {this.codigoUniversitario = codigoUniversitario;}
    public void setLogin(String login) {this.login = login;}
    public void setActivo(boolean activo) {this.activo = activo;}
    public void setTieneHistorial(boolean tieneHistorial) {this.tieneHistorial = tieneHistorial;}
    public String getNombre() {return nombre;}
    public void setNombre(String nombre) {this.nombre = nombre;}
}
