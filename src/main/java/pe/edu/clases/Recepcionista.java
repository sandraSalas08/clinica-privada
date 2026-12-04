package pe.edu.clases;

public class Recepcionista {
    private int idUsuario;
    private String nombre;
    private String email;
    private String dni;
    private String login;
    private boolean activo;

    public Recepcionista() {
    }

    public int getIdUsuario() { return idUsuario; }
    public String getNombre() { return nombre; }
    public String getEmail() { return email; }
    public String getDni() { return dni; }
    public String getLogin() { return login; }
    public boolean isActivo() { return activo; }

    public void setIdUsuario(int idUsuario) { this.idUsuario = idUsuario; }
    public void setNombre(String nombre) { this.nombre = nombre; }
    public void setEmail(String email) { this.email = email; }
    public void setDni(String dni) { this.dni = dni; }
    public void setLogin(String login) { this.login = login; }
    public void setActivo(boolean activo) { this.activo = activo; }
}
