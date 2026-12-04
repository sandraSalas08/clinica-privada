/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package pe.edu.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import pe.edu.clases.Cita;
import pe.edu.conexion.Conexion;
import pe.edu.dao.CitaDAO;
import java.sql.Connection;
import java.sql.Statement;

/**
 *
 * @author xyw
 */
public class AtencionDAO {
    private Connection con;

    public AtencionDAO(Connection con) {
        this.con = con;
    }

    public int registrarAtencion(int idCita, String diagnostico,
           String tratamiento, String observaciones) {

       String sql = "INSERT INTO AtencionMedica (idCita, diagnostico, tratamiento, observaciones, fecha) VALUES (?, ?, ?, ?, CURDATE())";

       try (PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

           ps.setInt(1, idCita);
           ps.setString(2, diagnostico);
           ps.setString(3, tratamiento);
           ps.setString(4, observaciones);

           int filas = ps.executeUpdate();

           if (filas == 0) {
               throw new Exception("No se insertó la atención");
           }

           ResultSet rs = ps.getGeneratedKeys();
           if (rs.next()) {
               return rs.getInt(1);
           } else {
               throw new Exception("No se generó ID de atención");
           }

       } catch (Exception e) {
           e.printStackTrace();
       }

       return 0;
   }
}
