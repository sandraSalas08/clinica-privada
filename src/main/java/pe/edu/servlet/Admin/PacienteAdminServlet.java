package pe.edu.servlet.Admin;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import pe.edu.conexion.Conexion;
import pe.edu.dao.PacienteDAO;
import java.sql.Connection;
import java.util.List;
import pe.edu.clases.Paciente;

/**
 *
 * @author xyw
 */
@WebServlet(name = "PacienteAdminServlet", urlPatterns = {"/admin/gestionPacientes"})
public class PacienteAdminServlet extends HttpServlet {

    /**
     * Handles the HTTP <code>GET</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");

        // La conexion antes se abria sin try-with-resources y nunca se
        // cerraba (ni siquiera en un finally): cada visita a "Gestionar
        // Pacientes" dejaba una conexion abierta en el pool de MySQL. Con
        // varios usuarios usando el sistema en simultaneo esto agota el
        // pool de conexiones bastante rapido.
        try (Connection con = new Conexion().conecta()) {
            PacienteDAO dao = new PacienteDAO(con);

            if (action == null) {
                // El listado independiente (gestionarPacientes.jsp) quedo
                // reemplazado por la pestaña "Pacientes" del panel unificado.
                response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=paciente");
            }

            else if (action.equals("nuevo")) {
                request.getRequestDispatcher("/admin/pacienteAddEditAdmin.jsp").forward(request, response);
            }

            else if (action.equals("editar")) {
                int id = Integer.parseInt(request.getParameter("id"));
                Paciente p = dao.buscarPorId(id);

                if (p == null) { response.sendError(404, "El paciente no existe."); return; }
                request.setAttribute("paciente", p);
                request.getRequestDispatcher("/admin/pacienteAddEditAdmin.jsp").forward(request, response);
            }

        } catch (Exception e) {
            log("No se pudo cargar el paciente", e);
            response.sendError(503, "No se pudo cargar el paciente.");
        }
    }

    /**
     * Handles the HTTP <code>POST</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");

        try (Connection con = new Conexion().conecta()) {
            PacienteDAO dao = new PacienteDAO(con);

            if ("insertar".equals(action)) {

                Paciente p = new Paciente();
                p.setNombre(request.getParameter("nombre"));
                p.setFechaNacimiento(java.sql.Date.valueOf(request.getParameter("fechaNacimiento")));
                p.setSexo(request.getParameter("sexo"));
                p.setTelefono(request.getParameter("telefono"));
                p.setDireccion(request.getParameter("direccion"));

                String email = request.getParameter("email");
                String password = request.getParameter("password");
                String dni = request.getParameter("dni");

                String dniOwner = new pe.edu.dao.UsuarioDAO(con).verificarDniDisponible(dni, 0);
                if (dniOwner != null) {
                    response.sendRedirect(request.getContextPath() + "/admin/gestionPacientes?action=nuevo&msg=dni_duplicado&dniOwner="
                            + java.net.URLEncoder.encode(dniOwner, "UTF-8"));
                    return;
                }

                dao.insertar(p, email, password, dni);
            }

            else if ("actualizar".equals(action)) {

                int idPaciente = Integer.parseInt(request.getParameter("idPaciente"));
                Paciente p = dao.buscarPorId(idPaciente);
                if (p == null) { response.sendError(404, "El paciente no existe."); return; }
                // Derive the related user from the database, never from a hidden input.
                p.setNombre(pe.edu.util.EditForm.parameter(request, "nombre", p.getNombre()));
                String fecha = request.getParameter("fechaNacimiento");
                if (fecha != null) p.setFechaNacimiento(java.sql.Date.valueOf(fecha));
                p.setSexo(pe.edu.util.EditForm.parameter(request, "sexo", p.getSexo()));
                p.setTelefono(pe.edu.util.EditForm.parameter(request, "telefono", p.getTelefono()));
                p.setDireccion(pe.edu.util.EditForm.parameter(request, "direccion", p.getDireccion()));
                String email = pe.edu.util.EditForm.parameter(request, "email", p.getEmail());
                String password = request.getParameter("password");
                String dni = pe.edu.util.EditForm.parameter(request, "dni", p.getDni());
                if (p.getNombre() == null || p.getNombre().isBlank() || email == null ||
                        !email.matches("[^\\s@]+@[^\\s@]+\\.[^\\s@]+") || dni == null || !dni.matches("\\d{8}")) {
                    mostrarError(request, response, p, "Revisa nombre, correo y DNI."); return;
                }
                String dniOwner = new pe.edu.dao.UsuarioDAO(con).verificarDniDisponible(dni, p.getIdUsuario());
                if (dniOwner != null) {
                    mostrarError(request, response, p, "El DNI ya está registrado. Revisa los datos."); return;
                }
                if (!dao.actualizar(p, email, password, dni)) {
                    mostrarError(request, response, p, "No se pudo guardar. Revisa los datos e intenta nuevamente."); return;
                }
            }
            String msg = "ok";
            if ("actualizar".equals(action)) {
                msg = "actualizado";
            } else if ("eliminar".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                // Un paciente con historial clinico real (citas, compras)
                // no se borra fisicamente — se desactiva, igual que los
                // medicos, para no perder el rastro de sus atenciones.
                if (dao.tieneHistorialClinico(id)) {
                    dao.desactivar(id);
                    msg = "desactivado";
                } else {
                    dao.eliminar(id);
                    msg = "eliminado";
                }
            } else if ("reactivar".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                dao.reactivar(id);
                msg = "reactivado";
            }

            response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=paciente&msg=" + msg);

        } catch (Exception e) {
            e.printStackTrace();
            if ("actualizar".equals(action)) {
                doGet(pe.edu.util.EditForm.retry(request, request.getParameter("idPaciente"), "No se pudo guardar. Revisa los datos."), response);
            } else response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=paciente&msg=error");
        }
    }
    private void mostrarError(HttpServletRequest request, HttpServletResponse response,
                              Paciente paciente, String mensaje) throws ServletException, IOException {
        request.setAttribute("paciente", paciente);
        request.setAttribute("editError", mensaje);
        response.setStatus(422);
        request.getRequestDispatcher("/admin/pacienteAddEditAdmin.jsp").forward(request, response);
    }}
