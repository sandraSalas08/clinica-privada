
package pe.edu.conexion;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public final class Conexion {

        private static final String URL =
            "jdbc:mysql://hayabusa.proxy.rlwy.net:49345/clinicaupn"
            + "?useUnicode=true"
            + "&characterEncoding=UTF-8"
            + "&serverTimezone=UTC"
            + "&connectTimeout=15000"
            + "&socketTimeout=20000"
            + "&useSSL=false"
            + "&allowPublicKeyRetrieval=true";
        
         private static final String USER = "root";
         private static final String PASSWORD = "EPfdUbNNuUYMjseRywxnrSQxufWEVobn";


    public Connection conecta() {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");

            Connection conexion =
                    DriverManager.getConnection(URL, USER, PASSWORD);

            System.out.println(
                    "Conexion exitosa con la base de datos clinicaupn.");

            return conexion;

        } catch (ClassNotFoundException e) {
            System.err.println(
                    "ERROR: No se encuentra MySQL Connector/J.");
            e.printStackTrace();

        } catch (SQLException e) {
            System.err.println("ERROR AL CONECTAR CON MYSQL.");
            System.err.println("SQLState: " + e.getSQLState());
            System.err.println("Codigo: " + e.getErrorCode());
            System.err.println("Mensaje: " + e.getMessage());
            e.printStackTrace();
        }

        return null;
    }

    public boolean pruebaConexion() {
        try (Connection conexion = conecta()) {
            return conexion != null && conexion.isValid(3);

        } catch (SQLException e) {
            System.err.println(
                    "Error en la prueba de conexion: " + e.getMessage());
            return false;
        }
    }
}
