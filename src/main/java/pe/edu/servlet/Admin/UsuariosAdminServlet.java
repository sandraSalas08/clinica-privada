package pe.edu.servlet.Admin;

import java.io.IOException;
import java.sql.Connection;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.PersonalMedico;
import pe.edu.conexion.Conexion;
import pe.edu.dao.AdminDAO;
import pe.edu.dao.AsignacionDAO;
import pe.edu.dao.EnfermeroDAO;
import pe.edu.dao.FarmaceuticoDAO;
import pe.edu.dao.PacienteDAO;
import pe.edu.dao.PersonalMedicoDAO;
import pe.edu.dao.RecepcionistaDAO;

/** Pantalla "Usuarios" unificada: antes cada rol (Paciente, Medico,
 *  Practicante, Administrador, Farmaceutico, Recepcionista, Enfermero) tenia
 *  su propio link en el sidebar, con 7 pantallas casi identicas. Ahora es
 *  una sola pantalla con pestanas que cambian que tabla se muestra.
 *
 *  Solo maneja el LISTADO (para no duplicar logica ya probada) — los
 *  botones "Nuevo"/"Editar"/"Eliminar" siguen apuntando a los servlets de
 *  siempre (gestionPacientes, gestionMedicos, gestionAdministradores, etc.),
 *  que no se tocaron. */
@WebServlet(name = "UsuariosAdminServlet", urlPatterns = {"/admin/usuarios"})
public class UsuariosAdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        String tipo = request.getParameter("tipo");
        if (tipo == null || tipo.isBlank()) tipo = "paciente";
        request.setAttribute("tipoActivo", tipo);

        try (Connection con = new Conexion().conecta()) {

            switch (tipo) {
                case "medico" -> {
                    List<PersonalMedico> soloDoctores = new PersonalMedicoDAO(con).listarMedicos().stream()
                            .filter(m -> "DOCTOR".equalsIgnoreCase(m.getTipo()))
                            .collect(Collectors.toList());
                    request.setAttribute("listaMedicos", soloDoctores);
                }
                case "practicante" -> {
                    List<PersonalMedico> soloPracticantes = new PersonalMedicoDAO(con).listarMedicos().stream()
                            .filter(m -> "PRACTICANTE".equalsIgnoreCase(m.getTipo()))
                            .collect(Collectors.toList());
                    request.setAttribute("listaPracticantes", soloPracticantes);
                    Map<Integer, String> supervisorPorPracticante =
                            new AsignacionDAO(con).obtenerSupervisorActualPorPracticante();
                    request.setAttribute("supervisorPorPracticante", supervisorPorPracticante);
                }
                case "administrador" -> request.setAttribute("listaAdmins", new AdminDAO(con).listarAdmins());
                case "farmaceutico" -> request.setAttribute("listaFarmaceuticos", new FarmaceuticoDAO(con).listar());
                case "recepcionista" -> request.setAttribute("listaRecepcionistas", new RecepcionistaDAO(con).listar());
                case "enfermero" -> request.setAttribute("listaEnfermeros", new EnfermeroDAO(con).listar());
                default -> {
                    tipo = "paciente";
                    request.setAttribute("tipoActivo", tipo);
                    request.setAttribute("listaPacientes", new PacienteDAO(con).listarPacientes());
                }
            }

            request.getRequestDispatcher("/admin/usuarios.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/error.jsp");
        }
    }
}
