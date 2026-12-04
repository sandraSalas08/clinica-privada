/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package pe.edu.servlet.Admin;

import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.conexion.Conexion;
import pe.edu.dao.AdminDAO;
import java.sql.Connection;

/**
 *
 * @author xyw
 */
@WebServlet(name = "AdminServlet", urlPatterns = {"/admin/homeAdmin"})
public class AdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        //Doble verificación de seguridad (complementa SessionFilter) ─────
        HttpSession session = request.getSession(false);
 
        if (session == null || session.getAttribute("rol") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
 
        if (!"ADMIN".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return;
        }
 
        //Cargar datos del dashboard
        try (Connection con = new Conexion().conecta()) {
 
            AdminDAO dao = new AdminDAO(con);
 
            // Estadísticas principales
            int totalPacientes      = dao.contarPacientes();
            int totalMedicos        = dao.contarMedicos();
            int totalAdministradores = dao.contarAdministradores();
            int citasPendientes     = dao.contarCitasPendientes();
            int citasHoy            = dao.contarCitasHoy();
            int doctores            = dao.contarDoctores();
            int practicantes        = dao.contarPracticantes();
            int farmaceuticos       = dao.contarFarmaceuticos();
            int recepcionistas      = dao.contarRecepcionistas();

            // Poner atributos en request para el JSP
            double ingresosDelMes = dao.ingresosDelMes();
            String citasChart     = dao.citasPorMesJson();
            String ingresosChart  = dao.ingresosPorMesJson();

            String[] citasParts    = citasChart.split("\\|", 2);
            String[] ingresosParts = ingresosChart.split("\\|", 2);

            request.setAttribute("pacientes",           totalPacientes);
            request.setAttribute("medicos",             totalMedicos);
            request.setAttribute("admins",              totalAdministradores);
            request.setAttribute("citasPendientes",     citasPendientes);
            request.setAttribute("citasHoy",            citasHoy);
            request.setAttribute("doctores",            doctores);
            request.setAttribute("practicantes",        practicantes);
            request.setAttribute("farmaceuticos",       farmaceuticos);
            request.setAttribute("recepcionistas",      recepcionistas);
            request.setAttribute("enfermeros", dao.contarEnfermeros());
            request.setAttribute("ingresosDelMes",      String.format("%.2f", ingresosDelMes));
            request.setAttribute("citasLabels",         citasParts.length>0 ? citasParts[0] : "[]");
            request.setAttribute("citasData",           citasParts.length>1 ? citasParts[1] : "[]");
            request.setAttribute("ingresosLabels",      ingresosParts.length>0 ? ingresosParts[0] : "[]");
            request.setAttribute("ingresosData",        ingresosParts.length>1 ? ingresosParts[1] : "[]");
 
            // Nombre del admin en sesión
            String nombreAdmin = (String) session.getAttribute("nombreUsuario");
            request.setAttribute("nombreAdmin", nombreAdmin != null ? nombreAdmin : "Administrador");
 
            request.getRequestDispatcher("/admin/homeAdmin.jsp").forward(request, response);
 
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorDashboard", "No se pudieron cargar las estadísticas. Intenta actualizar la página.");
            request.getRequestDispatcher("/admin/homeAdmin.jsp").forward(request, response);
        }

    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
