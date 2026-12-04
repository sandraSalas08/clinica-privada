package pe.edu.servlet.Admin;

import java.io.IOException;
import java.sql.Connection;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.PersonalMedico;
import pe.edu.conexion.Conexion;
import pe.edu.dao.ConfiguracionDAO;
import pe.edu.dao.PersonalMedicoDAO;

@WebServlet(name = "MedicoAdminServlet", urlPatterns = {"/admin/gestionMedicos"})
public class MedicoAdminServlet extends HttpServlet {

    // ── GET ───────────────────────────────────────────────────────────────
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        String action = request.getParameter("action");

        try (Connection con = new Conexion().conecta()) {
            PersonalMedicoDAO dao = new PersonalMedicoDAO(con);

            if ("nuevo".equals(action) || "editar".equals(action)) {
                // Cargar especialidades para el <select> del formulario
                request.setAttribute("listaEspecialidades", dao.listarEspecialidades());

                // El horario individual del medico no puede salirse del
                // horario general de la clinica (Configuracion) — antes ese
                // campo no se usaba para nada real.
                ConfiguracionDAO configDao = new ConfiguracionDAO(con);
                request.setAttribute("horarioClinicaInicio", configDao.obtener("horarioAtencionInicio", "07:00"));
                request.setAttribute("horarioClinicaFin", configDao.obtener("horarioAtencionFin", "20:00"));

                boolean esPracticante = "PRACTICANTE".equals(request.getParameter("tipoDefault"));

                if ("editar".equals(action)) {
                    int id = Integer.parseInt(request.getParameter("id"));
                    pe.edu.clases.PersonalMedico med = dao.buscarPorId(id);
                    if (med == null) { response.sendError(404, "El profesional no existe."); return; }
                    request.setAttribute("medico", med);
                    esPracticante = med != null && "PRACTICANTE".equals(med.getTipo());

                    // Horario actual, para que el admin lo vea y lo pueda corregir
                    // (antes solo se podia definir al crear al doctor; una vez
                    // creado quedaba invisible/inmutable desde este formulario).
                    request.setAttribute("disponibilidadActual",
                            new pe.edu.dao.DisponibilidadDAO(con).listarPorMedicoParaEdicion(id));
                }

                // Cada tipo tiene su propio formulario, no uno generico compartido.
                String jsp = esPracticante ? "/admin/practicanteAddEdit.jsp" : "/admin/medicoAddEdit.jsp";
                request.getRequestDispatcher(jsp).forward(request, response);
                return;
            }

            // El listado independiente (gestionarMedicos.jsp) quedo
            // reemplazado por la pestaña "Médicos" del panel unificado.
            response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=medico");
            return;

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(503, "No se pudieron cargar los datos de edición.");
        }
    }

    // ── POST ──────────────────────────────────────────────────────────────
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        String action = request.getParameter("action");

        try (Connection con = new Conexion().conecta()) {
            PersonalMedicoDAO dao = new PersonalMedicoDAO(con);

            // Rango general de la clinica (Configuracion): el horario de
            // cada medico/practicante no puede salirse de este rango.
            ConfiguracionDAO configDao = new ConfiguracionDAO(con);
            String horaClinicaInicio = configDao.obtener("horarioAtencionInicio", "07:00");
            String horaClinicaFin = configDao.obtener("horarioAtencionFin", "20:00");

            if ("eliminar".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                // Se consulta el tipo ANTES de borrar para saber a que panel regresar.
                pe.edu.clases.PersonalMedico existente = dao.buscarPorId(id);
                String tipoUrl = existente != null && "PRACTICANTE".equals(existente.getTipo())
                        ? "practicante" : "medico";

                // Un medico que ya atendio pacientes no se borra fisicamente
                // (se perderia el rastro de sus atenciones/recetas) — se
                // desactiva en su lugar. Solo se borra de verdad si nunca
                // tuvo historial clinico real (alta hecha por error, etc.).
                if (dao.tieneHistorialClinico(id)) {
                    dao.desactivar(id);
                    response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=" + tipoUrl + "&msg=desactivado");
                } else {
                    dao.eliminar(id);
                    response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=" + tipoUrl + "&msg=eliminado");
                }

            } else if ("reactivar".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                pe.edu.clases.PersonalMedico existente = dao.buscarPorId(id);
                String tipoUrl = existente != null && "PRACTICANTE".equals(existente.getTipo())
                        ? "practicante" : "medico";
                dao.reactivar(id);
                response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=" + tipoUrl + "&msg=reactivado");

            } else if ("insertar".equals(action)) {

                String nombre              = request.getParameter("nombre");
                String email               = request.getParameter("email");
                String password            = request.getParameter("password");
                String dni                 = request.getParameter("dni");
                String tipo                = request.getParameter("tipo");
                String codigoUniversitario = request.getParameter("codigoUniversitario");
                String idEspStr            = request.getParameter("idEspecialidad");

                String panel = "PRACTICANTE".equals(tipo) ? "/admin/gestionPracticantes" : "/admin/gestionMedicos";
                String tipoUrl = "PRACTICANTE".equals(tipo) ? "practicante" : "medico";

                String dniOwner = new pe.edu.dao.UsuarioDAO(con).verificarDniDisponible(dni, 0);
                if (dniOwner != null) {
                    response.sendRedirect(request.getContextPath() + panel + "?action=nuevo&msg=dni_duplicado&dniOwner="
                            + java.net.URLEncoder.encode(dniOwner, "UTF-8"));
                    return;
                }

                // ── Validar que idEspecialidad llegue como número ──────────
                // Si es null el JSP viejo está siendo usado (sin <select>)
                if (idEspStr == null || idEspStr.trim().isEmpty()) {
                    System.err.println("MedicoAdminServlet: idEspecialidad no recibido. " +
                                       "¿Está usando medicoAddEdit.jsp actualizado?");
                    response.sendRedirect(request.getContextPath()
                            + panel + "?action=nuevo&msg=sin_especialidad");
                    return;
                }

                int idEspecialidad = Integer.parseInt(idEspStr);

                // Alta transaccional (usuario + personalmedico + doctor/practicante);
                // la disponibilidad por defecto que crea el SP se reemplaza abajo
                // por el horario dia por dia que eligio el admin.
                int idNuevo = dao.insertarConDisponibilidad(nombre, email, password, dni,
                                           tipo, idEspecialidad, codigoUniversitario,
                                           "08:00", "17:00");

                if (idNuevo > 0) {
                    pe.edu.dao.DisponibilidadDAO dispDAO = new pe.edu.dao.DisponibilidadDAO(con);
                    dispDAO.eliminarTodasPorMedico(idNuevo);
                    String[] diasKey = {"lun", "mar", "mie", "jue", "vie", "sab"};
                    java.util.List<String> erroresHorario = new java.util.ArrayList<>();
                    for (int i = 0; i < diasKey.length; i++) {
                        if (request.getParameter("activo_" + diasKey[i]) == null) continue;

                        String horaInicio = request.getParameter("horaInicio_" + diasKey[i]);
                        String horaFin    = request.getParameter("horaFin_" + diasKey[i]);
                        if (horaInicio == null || horaFin == null
                                || horaInicio.compareTo(horaClinicaInicio) < 0 || horaFin.compareTo(horaClinicaFin) > 0
                                || horaFin.compareTo(horaInicio) <= 0) {
                            erroresHorario.add(diasKey[i] + ": horario fuera del rango de la clínica ("
                                    + horaClinicaInicio + "-" + horaClinicaFin + ")");
                            continue; // dia con horario invalido: se omite en vez de tumbar el alta completa
                        }
                        // Antes se ignoraba el resultado del procedimiento: si un dia
                        // fallaba (ej. turno de mas de 12 horas), no se guardaba nada
                        // y el admin nunca se enteraba (parecia guardado pero no).
                        String resultado = dispDAO.guardar(idNuevo, i + 1, horaInicio, horaFin);
                        if (!"OK".equals(resultado)) {
                            erroresHorario.add(diasKey[i] + ": " + resultado);
                        }
                    }
                    String aviso = erroresHorario.isEmpty() ? "" : "&avisoHorario="
                            + java.net.URLEncoder.encode(String.join(" | ", erroresHorario), "UTF-8");
                    response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=" + tipoUrl + "&msg=ok" + aviso);
                } else {
                    response.sendRedirect(request.getContextPath()
                            + panel + "?action=nuevo&msg=error");
                }

            } else if ("actualizar".equals(action)) {

                int idPersonalMedico       = Integer.parseInt(request.getParameter("idPersonalMedico"));
                PersonalMedico actual = dao.buscarPorId(idPersonalMedico);
                if (actual == null) { response.sendError(404, "El profesional no existe."); return; }
                int idUsuario = actual.getIdUsuario();
                String nombre              = pe.edu.util.EditForm.parameter(request, "nombre", actual.getNombre());
                String email               = pe.edu.util.EditForm.parameter(request, "email", actual.getEmail());
                String password            = request.getParameter("password");
                String dni                 = pe.edu.util.EditForm.parameter(request, "dni", actual.getDni());
                String tipo                = actual.getTipo();
                String codigoUniversitario = pe.edu.util.EditForm.parameter(request, "codigoUniversitario", actual.getCodigoUniversitario());
                String idEspStr            = pe.edu.util.EditForm.parameter(request, "idEspecialidad", String.valueOf(actual.getIdEspecialidad()));
                String panel = "PRACTICANTE".equals(tipo) ? "/admin/gestionPracticantes" : "/admin/gestionMedicos";
                String tipoUrl = "PRACTICANTE".equals(tipo) ? "practicante" : "medico";

                String dniOwner = new pe.edu.dao.UsuarioDAO(con).verificarDniDisponible(dni, idUsuario);
                if (dniOwner != null) {
                    doGet(pe.edu.util.EditForm.retry(request, String.valueOf(idPersonalMedico), "El DNI ya está registrado."), response);
                    return;
                }

                if (idEspStr == null || idEspStr.trim().isEmpty()) {
                    doGet(pe.edu.util.EditForm.retry(request, String.valueOf(idPersonalMedico), "No se pudo guardar. Revisa los datos."), response);
                    return;
                }

                int idEspecialidad = Integer.parseInt(idEspStr);

                if (nombre == null || nombre.isBlank() || email == null || !email.matches("[^\\s@]+@[^\\s@]+\\.[^\\s@]+")
                        || dni == null || !dni.matches("\\d{8}")) {
                    doGet(pe.edu.util.EditForm.retry(request, String.valueOf(idPersonalMedico), "Revisa nombre, correo y DNI."), response); return;
                }
                boolean cambioHorario = false;
                if ("1".equals(request.getParameter("horarioIncluido"))) {
                    java.util.Map<Integer, java.util.Map<String, Object>> horarios = new java.util.HashMap<>();
                    for (java.util.Map<String, Object> fila : new pe.edu.dao.DisponibilidadDAO(con).listarPorMedicoParaEdicion(idPersonalMedico)) {
                        horarios.put((Integer) fila.get("dia"), fila);
                    }
                    String[] dias = {"lun", "mar", "mie", "jue", "vie", "sab"};
                    for (int i = 0; i < dias.length; i++) {
                        boolean activo = request.getParameter("activo_" + dias[i]) != null;
                        java.util.Map<String, Object> guardado = horarios.get(i + 1);
                        if (activo != (guardado != null)) cambioHorario = true;
                        else if (activo && (!java.time.LocalTime.parse(String.valueOf(guardado.get("horaInicio"))).equals(java.time.LocalTime.parse(request.getParameter("horaInicio_" + dias[i])))
                                || !java.time.LocalTime.parse(String.valueOf(guardado.get("horaFin"))).equals(java.time.LocalTime.parse(request.getParameter("horaFin_" + dias[i]))))) cambioHorario = true;
                    }
                    for (String dia : new String[]{"lun", "mar", "mie", "jue", "vie", "sab"}) {
                        if (request.getParameter("activo_" + dia) == null) continue;
                        try {
                            java.time.LocalTime inicio = java.time.LocalTime.parse(request.getParameter("horaInicio_" + dia));
                            java.time.LocalTime fin = java.time.LocalTime.parse(request.getParameter("horaFin_" + dia));
                            if (!fin.isAfter(inicio) || inicio.isBefore(java.time.LocalTime.parse(horaClinicaInicio))
                                    || fin.isAfter(java.time.LocalTime.parse(horaClinicaFin))
                                    || java.time.Duration.between(inicio, fin).toMinutes() > 720) throw new IllegalArgumentException();
                        } catch (RuntimeException ex) {
                            doGet(pe.edu.util.EditForm.retry(request, String.valueOf(idPersonalMedico), "Horario inválido. No se guardaron cambios."), response); return;
                        }
                    }
                }
                boolean actualizado = dao.actualizar(idPersonalMedico, idUsuario, nombre, email,
                                                      password, dni, tipo, idEspecialidad, codigoUniversitario);

                if (actualizado) {
                    // El horario tambien se corrige aqui: se reemplaza por completo
                    // con lo que el admin dejo marcado (antes esta pantalla no
                    // tocaba la disponibilidad para nada al editar).
                    pe.edu.dao.DisponibilidadDAO dispDAO = new pe.edu.dao.DisponibilidadDAO(con);
                    java.util.List<String> erroresHorario = new java.util.ArrayList<>();
                    if (cambioHorario) {
                    dispDAO.eliminarTodasPorMedico(idPersonalMedico);
                    String[] diasKey = {"lun", "mar", "mie", "jue", "vie", "sab"};
                    
                    for (int i = 0; i < diasKey.length; i++) {
                        if (request.getParameter("activo_" + diasKey[i]) == null) continue;

                        String horaInicio = request.getParameter("horaInicio_" + diasKey[i]);
                        String horaFin    = request.getParameter("horaFin_" + diasKey[i]);
                        if (horaInicio == null || horaFin == null
                                || horaInicio.compareTo(horaClinicaInicio) < 0 || horaFin.compareTo(horaClinicaFin) > 0
                                || horaFin.compareTo(horaInicio) <= 0) {
                            erroresHorario.add(diasKey[i] + ": horario fuera del rango de la clínica ("
                                    + horaClinicaInicio + "-" + horaClinicaFin + ")");
                            continue;
                        }
                        String resultado = dispDAO.guardar(idPersonalMedico, i + 1, horaInicio, horaFin);
                        if (!"OK".equals(resultado)) {
                            erroresHorario.add(diasKey[i] + ": " + resultado);
                        }
                    }
                    }
                    String aviso = erroresHorario.isEmpty() ? "" : "&avisoHorario="
                            + java.net.URLEncoder.encode(String.join(" | ", erroresHorario), "UTF-8");
                    response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=" + tipoUrl + "&msg=actualizado" + aviso);
                } else {
                    doGet(pe.edu.util.EditForm.retry(request, String.valueOf(idPersonalMedico), "No se pudo guardar. Revisa los datos."), response);
                }

            } else {
                response.sendRedirect(request.getContextPath() + "/admin/usuarios?tipo=medico");
            }

        } catch (NumberFormatException e) {
            System.err.println("MedicoAdminServlet: parámetro numérico inválido → " + e.getMessage());
            if ("actualizar".equals(action)) {
                doGet(pe.edu.util.EditForm.retry(request, request.getParameter("idPersonalMedico"), "No se pudo guardar. Revisa los datos."), response);
            } else response.sendRedirect(request.getContextPath() + "/admin/gestionMedicos?action=nuevo&msg=error");
        } catch (Exception e) {
            e.printStackTrace();
            if ("actualizar".equals(action)) {
                doGet(pe.edu.util.EditForm.retry(request, request.getParameter("idPersonalMedico"), "No se pudo guardar. Revisa los datos."), response);
            } else response.sendRedirect(request.getContextPath() + "/admin/gestionMedicos?action=nuevo&msg=error");
        }
    }
}
