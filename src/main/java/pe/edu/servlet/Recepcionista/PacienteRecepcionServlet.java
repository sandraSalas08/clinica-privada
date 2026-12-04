package pe.edu.servlet.Recepcionista;

import java.io.IOException;
import java.sql.Connection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.Paciente;
import pe.edu.conexion.Conexion;
import pe.edu.dao.PacienteDAO;

/**
 * Alta rapida de pacientes nuevos que llegan a la clinica sin cuenta.
 * Reutiliza PacienteDAO.insertar (el mismo que usa el admin en
 * pacienteAddEditAdmin.jsp / sp_InsertarPaciente) — el login del paciente
 * queda igual al DNI porque asi lo hace el propio SP, y la contrasena por
 * defecto es "123456" (mismo patron de alta rapida usado en el resto del
 * proyecto, ej. GenerarDatosPruebaServlet).
 */
@WebServlet(name = "PacienteRecepcionServlet", urlPatterns = {"/recepcionista/pacientes"})
public class PacienteRecepcionServlet extends HttpServlet {

    private static final String PASSWORD_DEFAULT = "123456";

    private boolean sinAcceso(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("rol") == null) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return true;
        }
        String rol = (String) session.getAttribute("rol");
        if (!"RECEPCIONISTA".equals(rol) && !"ADMIN".equals(rol)) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return true;
        }
        return false;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (sinAcceso(request, response)) return;
        request.getRequestDispatcher("/recepcionista/pacienteRecepcion.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (sinAcceso(request, response)) return;

        String nombre   = request.getParameter("nombre");
        String dni      = request.getParameter("dni");
        String telefono = request.getParameter("telefono");
        String direccion = request.getParameter("direccion");
        String fechaNacimiento = request.getParameter("fechaNacimiento");
        String sexo      = request.getParameter("sexo");
        String email      = request.getParameter("email");

        if (nombre == null || nombre.isBlank()
                || dni == null || !dni.matches("\\d{8}")
                || fechaNacimiento == null || fechaNacimiento.isBlank()
                || sexo == null || sexo.isBlank()) {
            response.sendRedirect(request.getContextPath() + "/recepcionista/pacientes?msg=error");
            return;
        }

        // Un paciente que llega caminando muchas veces no trae un email a
        // mano: si no lo da, se genera uno de contacto interno unico basado
        // en su DNI para no bloquear el registro (email es NOT NULL/UNIQUE
        // en usuario).
        if (email == null || email.isBlank()) {
            email = "paciente" + dni + "@clinicaupn.pe";
        }

        try (Connection con = new Conexion().conecta()) {
            PacienteDAO dao = new PacienteDAO(con);

            if (dao.existeDni(dni)) {
                response.sendRedirect(request.getContextPath() + "/recepcionista/pacientes?msg=dniduplicado");
                return;
            }
            if (dao.existeEmail(email)) {
                response.sendRedirect(request.getContextPath() + "/recepcionista/pacientes?msg=emailduplicado");
                return;
            }

            Paciente p = new Paciente();
            p.setNombre(nombre);
            p.setFechaNacimiento(java.sql.Date.valueOf(fechaNacimiento));
            p.setSexo(sexo);
            p.setTelefono(telefono);
            p.setDireccion(direccion);

            int idPaciente = dao.insertar(p, email, PASSWORD_DEFAULT, dni);

            if (idPaciente > 0) {
                response.sendRedirect(request.getContextPath()
                        + "/recepcionista/pacientes?msg=ok&dni=" + dni);
            } else {
                response.sendRedirect(request.getContextPath() + "/recepcionista/pacientes?msg=error");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/recepcionista/pacientes?msg=error");
        }
    }
}
