/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package pe.edu.servlet;

import pe.edu.dao.UsuarioDAO;
import pe.edu.clases.Usuario;
import pe.edu.conexion.Conexion;

import java.sql.Connection;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.HexFormat;
import java.util.Locale;

/**
 *
 * @author xyw
 */
@WebServlet(name = "loginServlet", urlPatterns = {"/loginServlet", "/personal/login"})
public class LoginServlet extends HttpServlet {

    // Duración máxima de la sesión: 30 minutos de inactividad
    private static final int SESSION_TIMEOUT_SEGUNDOS = 30 * 60;

    // Bloqueo por intentos fallidos (anti fuerza bruta). En memoria: alcanza
    // para este proyecto y no requiere tabla nueva ni tocar procedimientos.
    private static final int MAX_INTENTOS = 5;
    private static final long BLOQUEO_MS = 5 * 60 * 1000; // 5 minutos
    private static final java.util.concurrent.ConcurrentHashMap<String, IntentoLogin> intentosFallidos
            = new java.util.concurrent.ConcurrentHashMap<>();

    private static class IntentoLogin {
        volatile int fallos = 0;
        volatile long bloqueadoHasta = 0;
        volatile long ultimoIntento = System.currentTimeMillis();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
 
        // Si ya tiene sesión activa, redirigir a su home correspondiente
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("rol") != null) {
            redirigirPorRol((String) session.getAttribute("rol"), request, response);
            return;
        }
 
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String login    = request.getParameter("login");
        String password = request.getParameter("password");

        // Validación básica de parámetros
        if (login == null || login.isBlank() || password == null || password.isBlank()) {
            request.setAttribute("error", "Por favor ingrese su usuario y contraseña.");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        // El formulario ya limita esto con maxlength (8 para Paciente/DNI,
        // 50 para Personal/correo o código), pero eso no evita un POST
        // directo con un valor gigante — se rechaza antes de tocar la BD.
        boolean esPersonalSel = "personal".equals(request.getParameter("tipoSeleccionado"));
        int maxLogin = esPersonalSel ? 50 : 8;
        if (login.length() > maxLogin || password.length() > 50) {
            request.setAttribute("error", "Usuario o contraseña incorrectos.");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }
 
        String loginKey = claveIntento(login);
        limpiarIntentosAntiguos();
        if (intentosFallidos.size() >= 20000 && !intentosFallidos.containsKey(loginKey)) {
            request.setAttribute("error", "Servicio de acceso temporalmente ocupado. Intenta más tarde.");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }
        IntentoLogin intento = intentosFallidos.get(loginKey);
        if (intento != null && intento.bloqueadoHasta > System.currentTimeMillis()) {
            long minutosRestantes = (intento.bloqueadoHasta - System.currentTimeMillis()) / 60000 + 1;
            request.setAttribute("error", "Demasiados intentos fallidos. Intenta de nuevo en " + minutosRestantes + " minuto(s).");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        try (Connection con = new Conexion().conecta()) {

            if (con == null) {
                request.setAttribute("error", "Error de conexión con la base de datos.");
                request.getRequestDispatcher("/login.jsp").forward(request, response);
                return;
            }

            UsuarioDAO dao = new UsuarioDAO(con);
            Usuario    u   = dao.login(login.trim(), password);

            if (u == null) {
                // Credenciales incorrectas: cuenta el intento fallido
                IntentoLogin i = intentosFallidos.computeIfAbsent(loginKey, k -> new IntentoLogin());
                synchronized (i) {
                    i.fallos++;
                    i.ultimoIntento = System.currentTimeMillis();
                    if (i.fallos >= MAX_INTENTOS) {
                        i.bloqueadoHasta = System.currentTimeMillis() + BLOQUEO_MS;
                        i.fallos = 0;
                    }
                }
                request.setAttribute("error", "Usuario o contraseña incorrectos.");
                request.getRequestDispatcher("/login.jsp").forward(request, response);
                return;
            }

            // Login correcto: limpiar contador de intentos fallidos
            intentosFallidos.remove(loginKey);

            String rol = dao.obtenerRol(u.getIdUsuario());
            if (rol == null || rol.isBlank()) {
                request.setAttribute("error", "Usuario o contraseña incorrectos.");
                request.getRequestDispatcher("/login.jsp").forward(request, response);
                return;
            }

            // La pestaña "Soy Paciente"/"Soy Personal" no es solo cosmética:
            // si el rol real no corresponde a lo seleccionado, se rechaza.
            String tipoSeleccionado = request.getParameter("tipoSeleccionado");
            boolean esPersonal = !"PACIENTE".equals(rol);
            if ("paciente".equals(tipoSeleccionado) && esPersonal) {
                request.setAttribute("error", "Esas credenciales son de Personal. Selecciona \"Soy Personal\" para ingresar.");
                request.getRequestDispatcher("/login.jsp").forward(request, response);
                return;
            }
            if ("personal".equals(tipoSeleccionado) && !esPersonal) {
                request.setAttribute("error", "Esas credenciales son de Paciente. Selecciona \"Soy Paciente\" para ingresar.");
                request.getRequestDispatcher("/login.jsp").forward(request, response);
                return;
            }

            // Confirmar que la cuenta tenga un perfil funcional antes de
            // crear sesión. Un rol válido sin su fila de paciente/profesional
            // debe fallar cerrado y no obtener acceso parcial.
            int idPaciente = "PACIENTE".equals(rol)
                    ? dao.obtenerIdPacientePorUsuario(u.getIdUsuario()) : 0;
            int idPersonalMedico = ("MEDICO".equals(rol) || "PRACTICANTE".equals(rol))
                    ? dao.obtenerIdPersonalMedicoPorUsuario(u.getIdUsuario()) : 0;
            if (("PACIENTE".equals(rol) && idPaciente <= 0)
                    || (("MEDICO".equals(rol) || "PRACTICANTE".equals(rol)) && idPersonalMedico <= 0)) {
                request.setAttribute("error", "La cuenta no tiene un perfil activo. Contacta con administración.");
                request.getRequestDispatcher("/login.jsp").forward(request, response);
                return;
            }

            // Solo se crea una nueva sesión después de validar credenciales y rol.
            // Así un intento con rol de pestaña incorrecto no deja una sesión
            // autenticada parcialmente y se evita reutilizar el ID anterior.
            HttpSession sesionAnterior = request.getSession(false);
            if (sesionAnterior != null) sesionAnterior.invalidate();
            HttpSession session = request.getSession(true);
            session.setMaxInactiveInterval(SESSION_TIMEOUT_SEGUNDOS);

            // Atributos comunes
            session.setAttribute("usuario",       u);
            session.setAttribute("rol",           rol);
            session.setAttribute("nombreUsuario", u.getNombre());
            session.setAttribute("emailPaciente", u.getEmail());
            session.setAttribute("idUsuario",     u.getIdUsuario());
 
            // Atributos específicos por rol
            if ("MEDICO".equals(rol) || "PRACTICANTE".equals(rol)) {
                // Antes esto se cargaba de forma perezosa (y de forma
                // inconsistente) en un par de servlets sueltos del panel
                // medico. Fijarlo aqui, una sola vez, evita que el orden en
                // que el medico navega afecte los chequeos de "solo doctor".
                session.setAttribute("tipoMedico", "MEDICO".equals(rol) ? "DOCTOR" : "PRACTICANTE");
            }

            session.setAttribute("idPaciente",       idPaciente);
            session.setAttribute("idPersonalMedico", idPersonalMedico);


            redirigirPorRol(rol, request, response);
 
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Ocurrió un error interno. Intente nuevamente.");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }

    private static String claveIntento(String login) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256")
                    .digest(login.trim().toLowerCase(Locale.ROOT).getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(digest);
        } catch (NoSuchAlgorithmException impossible) {
            throw new IllegalStateException("SHA-256 no disponible", impossible);
        }
    }

    private static void limpiarIntentosAntiguos() {
        if (intentosFallidos.size() < 10000) return;
        long ahora = System.currentTimeMillis();
        long limite = ahora - 15 * 60 * 1000L;
        intentosFallidos.entrySet().removeIf(entry -> entry.getValue().ultimoIntento < limite
                && entry.getValue().bloqueadoHasta < ahora);
    }
    //Helper de redirección
    private void redirigirPorRol(String rol,
                                  HttpServletRequest  request,
                                  HttpServletResponse response) throws IOException {
        String base = request.getContextPath();
        switch (rol) {
            case "ADMIN"         -> response.sendRedirect(base + "/admin/homeAdmin");
            case "PACIENTE"      -> response.sendRedirect(base + "/CitaPacienteServlet");
            case "MEDICO"        -> response.sendRedirect(base + "/personalMedico/home");
            case "PRACTICANTE"   -> response.sendRedirect(base + "/personalMedico/home");
            case "RECEPCIONISTA" -> response.sendRedirect(base + "/recepcionista/home");
            case "FARMACEUTICO"  -> response.sendRedirect(base + "/farmaceutico/home");
            case "ENFERMERO"     -> response.sendRedirect(base + "/enfermero/home");
            default              -> response.sendRedirect(base + "/index.jsp");
        }
    }

}
