package pe.edu.servlet.Paciente;

import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import pe.edu.clases.Paciente;
import pe.edu.clases.Usuario;
import pe.edu.conexion.Conexion;
import pe.edu.dao.PacienteDAO;

@WebServlet(name = "PerfilPacienteServlet", urlPatterns = {"/paciente/perfil"})
public class PerfilPacienteServlet extends HttpServlet {

    // ── GET: mostrar perfil o cargar form de edición ──────────────────────
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"PACIENTE".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        int idPaciente = (int) session.getAttribute("idPaciente");

        try (Connection con = new Conexion().conecta()) {

            Paciente p = new PacienteDAO(con).buscarPorId(idPaciente);

            if (p == null) { response.sendError(404, "El paciente no existe."); return; }
            if (p != null) {
                String nombre  = p.getNombre() != null ? p.getNombre() : "";
                String inicial = nombre.isEmpty() ? "?"
                        : String.valueOf(nombre.charAt(0)).toUpperCase();

                request.setAttribute("nombre",          nombre);
                request.setAttribute("inicial",         inicial);
                request.setAttribute("email",           nvl(p.getEmail()));
                request.setAttribute("dni",             nvl(p.getDni()));
                request.setAttribute("telefono",        nvl(p.getTelefono()));
                request.setAttribute("direccion",       nvl(p.getDireccion()));
                request.setAttribute("sexo",            nvl(p.getSexo()));
                request.setAttribute("fechaNacimiento", p.getFechaNacimiento());
                request.setAttribute("idPaciente",      p.getIdPaciente());
                request.setAttribute("idUsuario",       p.getIdUsuario());
                request.setAttribute("peso",             p.getPeso());
                request.setAttribute("talla",            p.getTalla());
                request.setAttribute("tipoSangre",       nvl(p.getTipoSangre()));
                request.setAttribute("alergias",         nvl(p.getAlergias()));
            }

            if ("editar".equals(request.getParameter("action"))) {
                request.getRequestDispatcher("/paciente/editarPerfil.jsp").forward(request, response);
                return;
            }
            // Obtener las ultimas 5 atenciones medicas del paciente
            List<Map<String, String>> ultimasAtenciones = new ArrayList<>();
            String sqlAtenciones = "SELECT a.diagnostico, a.tratamiento, a.observaciones, a.fecha, "
                    + "u.nombre AS nombreMedico "
                    + "FROM AtencionMedica a "
                    + "JOIN cita c ON a.idCita = c.idCita "
                    + "JOIN personalmedico pm ON c.idPersonalMedico = pm.idPersonalMedico "
                    + "JOIN usuario u ON pm.idUsuario = u.idUsuario "
                    + "WHERE c.idPaciente = ? "
                    + "ORDER BY a.fecha DESC LIMIT 5";
            try (PreparedStatement psAt = con.prepareStatement(sqlAtenciones)) {
                psAt.setInt(1, idPaciente);
                try (ResultSet rsAt = psAt.executeQuery()) {
                    while (rsAt.next()) {
                        Map<String, String> atencion = new HashMap<>();
                        atencion.put("diagnostico", rsAt.getString("diagnostico"));
                        atencion.put("tratamiento", rsAt.getString("tratamiento"));
                        atencion.put("observaciones", rsAt.getString("observaciones"));
                        atencion.put("fecha", rsAt.getString("fecha"));
                        atencion.put("nombreMedico", rsAt.getString("nombreMedico"));
                        ultimasAtenciones.add(atencion);
                    }
                }
            }
            request.setAttribute("ultimasAtenciones", ultimasAtenciones);

        } catch (Exception e) {
            log("No se pudo cargar el perfil", e);
            response.sendError(503, "No se pudo cargar el perfil. Intenta nuevamente.");
            return;
        }

        String action = request.getParameter("action");
        if ("editar".equals(action)) {
            request.getRequestDispatcher("/paciente/editarPerfil.jsp").forward(request, response);
        } else {
            request.getRequestDispatcher("/paciente/perfilPaciente.jsp").forward(request, response);
        }
    }

    // ── POST: guardar cambios usando sp_ActualizarPaciente ────────────────
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"PACIENTE".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        if ("eliminarCuenta".equals(request.getParameter("action"))) {
            eliminarCuenta(request, response, session);
            return;
        }

        int idPaciente = (int) session.getAttribute("idPaciente");

        try (Connection con = new Conexion().conecta()) {

            PacienteDAO dao = new PacienteDAO(con);

            // 1. Cargar datos actuales del paciente desde la BD
            Paciente actual = dao.buscarPorId(idPaciente);
            if (actual == null) {
                response.sendRedirect(request.getContextPath() + "/paciente/perfil?msg=error");
                return;
            }

            // 2. Leer parámetros del formulario
            String nombre    = param(request, "nombre",    actual.getNombre());
            String email     = param(request, "email",     actual.getEmail());
            String dni       = param(request, "dni",       actual.getDni());
            String telefono  = param(request, "telefono",  actual.getTelefono());
            String direccion = param(request, "direccion", actual.getDireccion());
            String sexo      = param(request, "sexo",      actual.getSexo());
            String fechaStr  = request.getParameter("fechaNacimiento");
            String pwNueva   = request.getParameter("password");

            // 3. Contraseña: si viene vacía se deja tal cual (null/"") — NO
            // se debe resolver aqui al hash actual, porque PacienteDAO.actualizar()
            // ya re-hashea cualquier valor no vacio que reciba. Si aqui se
            // pasaba el hash ya existente, quedaba hasheado dos veces y el
            // login con la contraseña original dejaba de funcionar.
            String password = (pwNueva == null || pwNueva.trim().isEmpty()) ? null : pwNueva.trim();

            // 4. Fecha de nacimiento: parsear o conservar la actual
            Date fechaNacimiento;
            if (fechaStr != null && !fechaStr.isEmpty()) {
                try {
                    fechaNacimiento = Date.valueOf(fechaStr); // yyyy-MM-dd
                } catch (IllegalArgumentException ex) {
                    throw new IllegalArgumentException("Fecha inválida", ex);
                }
            } else {
                fechaNacimiento = toSqlDate(actual.getFechaNacimiento());
            }

            // 6b. Datos médicos básicos (peso, talla, tipo de sangre, alergias):
            // van aparte, no forman parte de sp_ActualizarPaciente.
            Double peso = request.getParameter("peso") == null ? actual.getPeso() : parseDoubleOrNull(request.getParameter("peso"));
            Double talla = request.getParameter("talla") == null ? actual.getTalla() : parseDoubleOrNull(request.getParameter("talla"));
            String tipoSangre = pe.edu.util.EditForm.parameter(request, "tipoSangre", actual.getTipoSangre());
            String alergias = pe.edu.util.EditForm.parameter(request, "alergias", actual.getAlergias());


            if (nombre == null || nombre.isBlank() || !email.matches("[^\\s@]+@[^\\s@]+\\.[^\\s@]+")
                    || !dni.matches("\\d{8}") || (peso != null && (!Double.isFinite(peso) || peso < 0 || peso > 400))
                    || (talla != null && (!Double.isFinite(talla) || talla < 0 || talla > 250))) {
                doGet(pe.edu.util.EditForm.retry(request, null, "Revisa los datos ingresados."), response); return;
            }
            // 5. Construir objeto Paciente con datos nuevos
            Paciente p = new Paciente();
            p.setIdPaciente     (actual.getIdPaciente());
            p.setIdUsuario      (actual.getIdUsuario());
            p.setNombre         (nombre);
            p.setTelefono       (telefono);
            p.setDireccion      (direccion);
            p.setSexo           (sexo);
            p.setFechaNacimiento(fechaNacimiento);

            // 6. Llamar a sp_ActualizarPaciente (11 parámetros)
            boolean ok = dao.actualizar(p, email, password, dni);
            if (!ok) {
                doGet(pe.edu.util.EditForm.retry(request, null, "No se pudo guardar. Revisa correo y DNI."), response); return;
            }
            dao.actualizarDatosMedicos(idPaciente, peso, talla, tipoSangre, alergias);

            // 7. Actualizar datos en sesión si todo fue bien
            if (ok) {
                Usuario u = (Usuario) session.getAttribute("usuario");
                if (u != null) {
                    u.setEmail(email);
                    session.setAttribute("usuario",       u);
                    session.setAttribute("nombreUsuario", nombre);
                }
            }

            response.sendRedirect(request.getContextPath()
                    + "/paciente/perfil?msg=" + (ok ? "actualizado" : "error"));

        } catch (Exception e) {
            e.printStackTrace();
            doGet(pe.edu.util.EditForm.retry(request, null, "No se pudo completar el guardado. Revisa los datos e intenta nuevamente."), response);
        }
    }

    // ── Borrar cuenta (borrado suave: usuario.activo = 0) ──────────────────
    private void eliminarCuenta(HttpServletRequest request, HttpServletResponse response, HttpSession session)
            throws IOException {
        int idUsuario = (int) session.getAttribute("idUsuario");
        try (Connection con = new Conexion().conecta();
             PreparedStatement ps = con.prepareStatement("UPDATE usuario SET activo = 0 WHERE idUsuario = ?")) {
            ps.setInt(1, idUsuario);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
        session.invalidate();
        response.sendRedirect(request.getContextPath() + "/index.jsp?cuentaEliminada=1");
    }

    // ── Helpers privados ──────────────────────────────────────────────────

    /** Devuelve el valor del parámetro si no es vacío, si no el fallback. */
    private String param(HttpServletRequest req, String name, String fallback) {
        String v = req.getParameter(name);
        return (v != null && !v.trim().isEmpty()) ? v.trim() : (fallback != null ? fallback : "");
    }

    /** Evita valores null en los setAttribute. */
    private String nvl(String s) { return s != null ? s : ""; }

    private Double parseDoubleOrNull(String s) {
        if (s == null || s.isBlank()) return null;
        try {
            return Double.valueOf(s.trim());
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Medida inválida", e);
        }
    }

    /** Convierte java.util.Date a java.sql.Date de forma segura. */
    private Date toSqlDate(java.util.Date d) {
        if (d == null) return null;
        if (d instanceof Date) return (Date) d;
        return new Date(d.getTime());
    }

}
