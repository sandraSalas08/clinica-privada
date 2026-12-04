package pe.edu.servlet;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.conexion.Conexion;
import pe.edu.dao.CitaDAO;
import pe.edu.clases.Cita;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.text.Normalizer;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Agente contextual; toda identidad y autorización proceden de la sesión del servidor. */
@WebServlet(name = "AsistenteServlet", urlPatterns = {"/asistente/mensaje", "/asistente/contexto"})
public class AsistenteServlet extends HttpServlet {
    private static final int MAX_MENSAJE = 500;
    private static final int MAX_SLOTS = 4;
    private static final ZoneId ZONA_CLINICA = ZoneId.of("America/Lima");
    private static final DateTimeFormatter HORA = DateTimeFormatter.ofPattern("HH:mm");
    private static final Pattern FECHA_ISO = Pattern.compile("\\b(20\\d{2}-\\d{2}-\\d{2})\\b");
    private static final Pattern FECHA_LOCAL = Pattern.compile("\\b([0-3]?\\d/[01]?\\d/20\\d{2})\\b");
    private static final Set<String> ROLES = Set.of("ADMIN", "PACIENTE", "MEDICO", "PRACTICANTE", "RECEPCIONISTA", "FARMACEUTICO", "ENFERMERO");
    private static final Map<String, String> SECCIONES = Map.ofEntries(
            Map.entry("inicio-publico", "Página principal"), Map.entry("login", "Inicio de sesión"),
            Map.entry("paciente-inicio", "Panel del paciente"), Map.entry("paciente-agendar", "Agendar cita"),
            Map.entry("paciente-mis-citas", "Mis citas"), Map.entry("paciente-perfil", "Perfil del paciente"),
            Map.entry("paciente-resultados", "Mis resultados"), Map.entry("paciente-teleconsulta", "Teleconsulta"),
            Map.entry("admin-dashboard", "Dashboard administrativo"), Map.entry("admin-citas", "Gestión de citas"),
            Map.entry("admin-pacientes", "Gestión de pacientes"), Map.entry("admin-medicos", "Gestión de médicos"),
            Map.entry("admin-especialidades", "Especialidades y profesionales"), Map.entry("admin-general", "Administración"),
            Map.entry("medico-agenda", "Agenda médica"), Map.entry("medico-notas", "Notas médicas"),
            Map.entry("medico-teleconsulta", "Videoconferencia médica"), Map.entry("medico-general", "Portal médico"),
            Map.entry("recepcionista-citas", "Citas de recepción"), Map.entry("recepcionista-pacientes", "Pacientes de recepción"),
            Map.entry("recepcionista-general", "Portal de recepción"), Map.entry("farmaceutico-medicamentos", "Medicamentos"),
            Map.entry("farmaceutico-ventas", "Ventas de farmacia"), Map.entry("farmaceutico-general", "Portal de farmacia"),
            Map.entry("enfermero-triaje", "Triaje de enfermería"), Map.entry("enfermero-historial", "Historial de enfermería"),
            Map.entry("enfermero-general", "Portal de enfermería"), Map.entry("general", "Sistema de clínica"));

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        if (!request.getServletPath().endsWith("/contexto")) {
            response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
            return;
        }
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        HttpSession session = request.getSession(false);
        boolean authenticated = sesionAutenticada(session);
        String role = authenticated ? (String) session.getAttribute("rol") : null;
        String section = resolverSeccion(request.getParameter("seccion"), role);
        String userJson = "null";
        if (authenticated) {
            Number id = (Number) session.getAttribute("idUsuario");
            String name = session.getAttribute("nombreUsuario") instanceof String n ? n : "Usuario";
            userJson = "{\"id\":" + id.longValue() + ",\"displayName\":\"" + jsonEscape(name)
                    + "\",\"role\":\"" + role + "\"}";
        }
        response.getWriter().write("{\"authenticated\":" + authenticated + ",\"user\":" + userJson
                + ",\"permissions\":" + permisosJson(role) + ",\"section\":\"" + section
                + "\",\"sectionLabel\":\"" + jsonEscape(SECCIONES.get(section)) + "\"}");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        if (!request.getServletPath().endsWith("/mensaje")) {
            response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
            return;
        }
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");

        String mensaje = request.getParameter("mensaje");
        if (mensaje == null || mensaje.isBlank() || mensaje.length() > MAX_MENSAJE) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"reply\":\"Escribe una consulta breve (m\\u00e1ximo 500 caracteres).\",\"action\":\"none\",\"slots\":[]}");
            return;
        }

        String consulta = normalizarSolicitud(mensaje);
        String reply;
        String action = "none";
        List<Slot> slots = List.of();
        Slot selectedSlot = null;
        HttpSession session = request.getSession(true);
        String specialtyContext = (String) session.getAttribute("assistant.specialty");
        String role = sesionAutenticada(session) ? (String) session.getAttribute("rol") : null;
        String section = resolverSeccion(request.getParameter("seccion"), role);

        if (Boolean.TRUE.equals(session.getAttribute("assistant.awaitingHumanSupport"))) {
            if (esUrgencia(consulta)) { session.removeAttribute("assistant.awaitingHumanSupport"); response.getWriter().write(respuestaJson("Si hay peligro inmediato o síntomas graves, acude a emergencias o llama al número local de emergencias. Este chat no sustituye atención urgente.", "none", List.of(), null)); return; }
            if (Set.of("si", "si contactar", "si por favor", "confirmo", "confirmo contactar", "de acuerdo", "acepto", "claro", "dale", "adelante", "si quiero hablar con alguien").contains(consulta)) {
                session.removeAttribute("assistant.awaitingHumanSupport");
                if (!"PACIENTE".equals(role) || !(session.getAttribute("idPaciente") instanceof Number patientId)) {
                    response.getWriter().write(respuestaJson("Para abrir una solicitud de atención humana debes iniciar sesión como paciente.", "login", List.of(), null));
                    return;
                }
                try {
                    pe.edu.dao.SoporteDAO.Ticket ticket = new pe.edu.dao.SoporteDAO().crearPendiente(patientId.longValue());
                    response.getWriter().write("{\"reply\":\"Solicitud #" + ticket.id() + " creada. Te avisaré aquí cuando un administrador la acepte.\",\"action\":\"supportCreated\",\"ticketId\":" + ticket.id() + ",\"state\":\"" + ticket.estado() + "\",\"slots\":[],\"selectedSlot\":null}");
                } catch (SQLException e) {
                    getServletContext().log("No se pudo crear el ticket de soporte humano", e);
                    response.setStatus(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
                    response.getWriter().write(respuestaJson("No pude registrar la solicitud ahora. Inténtalo nuevamente más tarde.", "none", List.of(), null));
                }
                return;
            }
            if (Set.of("no", "no por ahora", "no cancelar", "mejor no", "cancelar").contains(consulta) || consulta.startsWith("no ") || consulta.startsWith("no,")) {
                session.removeAttribute("assistant.awaitingHumanSupport");
                response.getWriter().write(respuestaJson("De acuerdo, no enviaré la solicitud. Si cambias de opinión, dímelo.", "none", List.of(), null));
                return;
            }
            response.getWriter().write(respuestaJson("Para continuar, confirma con «Sí, contactar» o responde «No».", "confirmHumanSupport", List.of(), null));
            return;
        }

        if (!esUrgencia(consulta) && esSolicitudHumana(consulta)) {
            if (!"PACIENTE".equals(role) || !(session.getAttribute("idPaciente") instanceof Number)) {
                reply = role == null ? "Puedo solicitar atención humana cuando hayas iniciado sesión como paciente. ¿Quieres ingresar a tu cuenta?"
                        : "La atención humana desde este canal está disponible para pacientes. Para asistencia administrativa, usa el canal interno correspondiente.";
                response.getWriter().write(respuestaJson(reply, role == null ? "login" : "none", List.of(), null));
                return;
            }
            session.setAttribute("assistant.awaitingHumanSupport", Boolean.TRUE);
            response.getWriter().write(respuestaJson("Puedo crear una solicitud para que un administrador te atienda por chat. ¿Te refieres a hablar con una persona del equipo? Confirma con «Sí, contactar» para solicitar atención humana.", "confirmHumanSupport", List.of(), null));
            return;
        }
        if (contiene(consulta, "reiniciar conversacion", "empezar de nuevo", "borrar contexto")) {
            session.removeAttribute("assistant.specialty");
            session.removeAttribute("assistant.slots");
            session.removeAttribute("assistant.selectedSlot");
            session.removeAttribute("assistant.awaitingSpecialty");
            session.removeAttribute("assistant.awaitingHumanSupport");
            session.removeAttribute("assistant.topic");
            response.getWriter().write(respuestaJson("Listo. Empezamos de nuevo; ¿qué necesitas?", "none", slots, null));
            return;
        }

        if ((consulta.equals("si") || consulta.startsWith("si ") || consulta.equals("confirmo") || consulta.startsWith("confirmo ") || consulta.equals("confirmar") || consulta.equals("de acuerdo"))
                && session.getAttribute("assistant.selectedSlot") instanceof Slot pending) {
            try {
                Availability checked = cargarDisponibilidad(pending.specialty + " " + pending.date, pending.id);
                boolean stillFree = checked.slots.stream().anyMatch(s -> s.id == pending.id
                        && s.date.equals(pending.date) && s.time.equals(pending.time));
                if (stillFree) {
                    selectedSlot = pending;
                    reply = "El horario sigue disponible. Continúa con el formulario para completar y confirmar la reserva.";
                    action = "continueBooking";
                } else {
                    session.removeAttribute("assistant.selectedSlot");
                    slots = checked.slots.stream().filter(s -> s.date.equals(pending.date)).limit(MAX_SLOTS).toList();
                    session.setAttribute("assistant.slots", new ArrayList<>(slots));
                    reply = slots.isEmpty() ? "Lo siento, ese horario acaba de ocuparse y no quedan otras opciones ese día. Prueba con otra fecha."
                            : "Lo siento, ese horario acaba de ocuparse. Estas son otras opciones: " + describir(slots) + ".";
                }
            } catch (SQLException e) {
                getServletContext().log("No se pudo confirmar la disponibilidad seleccionada", e);
                reply = "No pude verificar el horario. No se ha reservado; vuelve a intentarlo.";
            }
            response.getWriter().write(respuestaJson(reply, action, slots, selectedSlot));
            return;
        }

        int chosenIndex = indiceSeleccion(consulta);
        Slot rejectedSlot = session.getAttribute("assistant.selectedSlot") instanceof Slot previous
                && contiene(consulta, "no", "otro", "cancelar") ? previous : null;
        if (session.getAttribute("assistant.selectedSlot") != null) session.removeAttribute("assistant.selectedSlot");
        Object previousSlots = session.getAttribute("assistant.slots");
        if (chosenIndex >= 0 && previousSlots instanceof List<?> options && chosenIndex < options.size()
                && options.get(chosenIndex) instanceof Slot candidate) {
            try {
                Availability checked = cargarDisponibilidad(candidate.specialty + " " + candidate.date, candidate.id);
                boolean stillFree = checked.slots.stream().anyMatch(s -> s.id == candidate.id
                        && s.date.equals(candidate.date) && s.time.equals(candidate.time));
                if (stillFree) {
                    session.setAttribute("assistant.selectedSlot", candidate);
                    selectedSlot = candidate;
                    reply = "Elegiste a " + candidate.name + " el " + candidate.date + " a las " + candidate.time
                            + ". ¿Confirmas que quieres continuar con esta selección?";
                    action = "confirmSelection";
                } else {
                    slots = checked.slots.stream().filter(s -> s.date.equals(candidate.date)).limit(MAX_SLOTS).toList();
                    session.setAttribute("assistant.slots", new ArrayList<>(slots));
                    reply = slots.isEmpty() ? "Ese horario ya no está disponible y no quedan otras opciones ese día. Prueba con otra fecha."
                            : "Ese horario ya no está disponible. Estas son otras opciones para ese día: " + describir(slots) + ".";
                }
            } catch (SQLException e) {
                getServletContext().log("No se pudo revalidar el horario elegido", e);
                reply = "No pude verificar ese horario ahora. No se ha reservado; vuelve a intentarlo.";
            }
            response.getWriter().write(respuestaJson(reply, action, slots, selectedSlot));
            return;
        }

        if (esUrgencia(consulta)) {
            reply = "Si t\\u00fa u otra persona est\\u00e1 en peligro inmediato o presenta s\\u00edntomas graves, acude a emergencias o llama al n\\u00famero local de emergencias. Este asistente no eval\\u00faa urgencias ni sustituye la atenci\\u00f3n m\\u00e9dica.";
        } else if (role == null && contiene(consulta, "crear cuenta", "abrir cuenta", "registrarme", "registrar cuenta", "crear usuario", "darme de alta", "hacerme una cuenta", "quiero una cuenta", "no tengo cuenta")) {
            reply = "Puedo guiarte para crear una cuenta de paciente aquí en el chat. No escribas una contraseña: se generará una clave temporal después de que confirmes tus datos.";
            action = "createAccount";
        } else if (contiene(consulta, "quien soy", "sabes quien soy", "que sabes de mi")) {
            if (role == null) {
                reply = "Todavía no has iniciado sesión. Puedo orientarte sobre los servicios públicos de la clínica o ayudarte a encontrar el acceso a tu cuenta.";
                action = "login";
            } else {
                String name = session.getAttribute("nombreUsuario") instanceof String n ? n : "";
                reply = "".equals(name) ? "Tu sesión corresponde al rol " + rolLegible(role) + "."
                        : "Hola, " + name + ". Tu sesión corresponde al rol " + rolLegible(role) + ". Puedo ayudarte con las opciones de tu portal.";
            }
        } else if (contiene(consulta, "que puedo hacer aqui", "que hago aqui", "que hago despues", "que sigue", "no entiendo como seguir", "ayudame aqui")) {
            reply = guiaSeccion(section, role);
        } else if (esRespuestaSeguimiento(consulta) && session.getAttribute("assistant.topic") instanceof String topic) {
            session.removeAttribute("assistant.topic");
            String suggested = specialtyContext == null ? (topic.equals("piel") ? "Dermatología" : "Medicina General") : specialtyContext;
            reply = "Gracias por contarme. No puedo determinar la causa por chat; " + suggested
                    + " podría ser un punto de partida para una evaluación profesional. ¿Quieres que consulte las opciones reales de atención?";
            action = "appointment";
        } else if (contiene(consulta, "piel", "granitos", "sarpullido", "manchas", "espalda", "cabeza", "garganta", "fiebre", "estomago", "dolor")) {
            try {
                List<String> available = listarEspecialidadesActivas();
                boolean skinConcern = contiene(consulta, "piel", "granitos", "sarpullido", "manchas");
                String clue = skinConcern ? "dermat" : "medicina general";
                String recommendation = available.stream().filter(s -> normalizar(s).contains(clue)).findFirst().orElse(null);
                if (recommendation == null) {
                    reply = "No puedo determinar la causa por chat ni diagnosticar. No encuentro una especialidad orientativa registrada; consulta el directorio o contacta a la clínica. Si es intenso o empeora, busca atención médica.";
                } else {
                    session.setAttribute("assistant.specialty", recommendation);
                    session.setAttribute("assistant.topic", skinConcern ? "piel" : "dolor");
                    reply = skinConcern
                            ? "No puedo diagnosticar por chat. ¿Desde cuándo notas el cambio en la piel? Si hay hinchazón rápida, dolor intenso o te sientes muy mal, busca atención médica urgente."
                            : "No puedo diagnosticar por chat. ¿Desde cuándo empezó y hubo una caída o lesión? Si tienes debilidad importante en las piernas, pérdida de control de esfínteres o adormecimiento en la zona genital, busca atención de emergencia.";
                }
            } catch (SQLException e) {
                getServletContext().log("No se pudo consultar el catálogo para orientar", e);
                reply = "No puedo consultar las especialidades en este momento. Si los síntomas son intensos o empeoran, contacta a un profesional de salud.";
            }
        } else if (consulta.contains("mis citas") && sesionAutenticada(session) && "PACIENTE".equals(role)
                && session.getAttribute("idPaciente") instanceof Number patientId) {
            try (Connection con = new Conexion().conecta()) {
                if (con == null) throw new SQLException("No hay conexión a la base de datos");
                List<Cita> citas = new CitaDAO(con).listarPorPaciente(patientId.intValue());
                if (citas.isEmpty()) reply = "No aparecen citas asociadas a tu cuenta.";
                else {
                    reply = "Estas son algunas citas de tu cuenta: " + String.join("; ", citas.stream().limit(5)
                            .map(c -> c.getFecha() + " " + c.getHora() + " con " + c.getNombreMedico() + " (" + c.getEstado() + ")").toList())
                            + ". Para ver el detalle o gestionar una cita, abre Mis citas.";
                }
                action = "appointments";
            } catch (SQLException e) {
                getServletContext().log("No se pudieron consultar las citas del paciente autenticado", e);
                reply = "No puedo consultar tus citas en este momento. No se modificó ninguna reserva.";
                action = "appointments";
            }
        } else if (contiene(consulta, "cancelar", "cancelacion", "reprogramar", "cambiar cita", "mis citas", "anular", "mover mi cita", "posponer", "cambiar la fecha")) {
            if (sesionAutenticada(session) && "PACIENTE".equals(role)) {
                reply = "Puedes revisar si la cita permite cancelación o cambio desde Mis citas.";
                action = "appointments";
            } else {
                reply = "Para revisar, cancelar o cambiar una cita existente, inicia sesión y abre Mis citas.";
                action = "login";
            }
        } else if (contiene(consulta, "resultado", "resultados", "historia clinica", "historial", "receta")) {
            if (sesionAutenticada(session) && "PACIENTE".equals(role)) {
                reply = "Por privacidad no muestro resultados ni datos clínicos en el chat. Puedes abrir el módulo de resultados de tu cuenta; para otra información clínica, contacta a la clínica.";
                action = "results";
            } else {
                reply = "Por privacidad, los resultados e información clínica se consultan desde una cuenta autenticada. Inicia sesión o contacta a la clínica.";
                action = "login";
            }
        } else if (contiene(consulta, "cita", "agendar", "reservar", "programar", "sacar cita", "disponibilidad", "disponible", "horario", "horarios", "hora libre", "manana", "tarde", "despues", "otro dia", "quiero el segundo", "muestrame", "claro") || consulta.equals("si") || consulta.startsWith("si ")) {
            action = "appointment";
            session.removeAttribute("assistant.topic");
            try {
                List<String> intentSpecialties = listarEspecialidadesActivas();
                String explicitSpecialty = buscarEspecialidad(intentSpecialties, consulta);
                Object previousSlotOptions = session.getAttribute("assistant.slots");
                Slot previousLastSlot = ultimoSlot(previousSlotOptions);
                if (explicitSpecialty == null && specialtyContext == null && previousLastSlot == null) {
                    session.setAttribute("assistant.awaitingSpecialty", Boolean.TRUE);
                    session.removeAttribute("assistant.slots");
                    session.removeAttribute("assistant.selectedSlot");
                    reply = intentSpecialties.isEmpty()
                            ? "Para buscar horarios primero necesito saber qué atención necesitas. No encuentro especialidades con profesionales activos registradas; consulta el directorio o contacta a recepción."
                            : "Claro, te ayudo a buscar un horario. Primero dime qué especialidad necesitas. Si no lo sabes, cuéntame brevemente qué tipo de atención buscas y te ayudo a orientarte. No necesito datos personales.";
                    response.getWriter().write(respuestaJson(reply, "none", List.of(), null));
                    return;
                }
                String query = consulta;
                String effectiveSpecialty = explicitSpecialty != null ? explicitSpecialty
                        : specialtyContext != null ? specialtyContext
                        : previousLastSlot != null ? previousLastSlot.specialty : null;
                if (effectiveSpecialty != null && !query.contains(normalizar(effectiveSpecialty))) query += " " + effectiveSpecialty;
                Availability availability;
                Object priorOptions = session.getAttribute("assistant.slots");
                Slot priorLast = ultimoSlot(priorOptions);
                if (priorLast != null && contiene(consulta, "mas tarde", "despues")) {
                    Availability sameDay = cargarDisponibilidad(priorLast.specialty + " " + priorLast.date, priorLast.id);
                    slots = sameDay.slots.stream().filter(s -> s.date.equals(priorLast.date) && s.time.isAfter(priorLast.time))
                            .limit(MAX_SLOTS).toList();
                    availability = new Availability(sameDay.specialties, priorLast.specialty, slots);
                } else {
                    if (priorLast != null && contiene(consulta, "otro dia", "mejor otro dia")) {
                        query += " " + priorLast.date.plusDays(1);
                    }
                    availability = cargarDisponibilidad(query);
                }
                if (rejectedSlot != null) {
                    slots = availability.slots.stream().filter(s -> !(s.id == rejectedSlot.id
                                    && s.date.equals(rejectedSlot.date) && s.time.equals(rejectedSlot.time)))
                            .limit(MAX_SLOTS).toList();
                    availability = new Availability(availability.specialties, availability.specialty, slots);
                }
                slots = availability.slots;
                if (availability.specialty != null) {
                    session.setAttribute("assistant.specialty", availability.specialty);
                    session.removeAttribute("assistant.awaitingSpecialty");
                }
                session.setAttribute("assistant.slots", new ArrayList<>(slots));
                if (availability.specialty == null) {
                    session.setAttribute("assistant.awaitingSpecialty", Boolean.TRUE);
                    reply = "Puedo guiarte para reservar. Especialidades con profesionales activos: "
                            + (availability.specialties.isEmpty() ? "consulta el directorio de la p\\u00e1gina" : String.join(", ", availability.specialties))
                            + ".";
                    if (!slots.isEmpty()) reply += " Estos son algunos horarios pr\\u00f3ximos: " + describir(slots) + ". Dime una especialidad para filtrar, o elige un horario y contin\\u00faa en el formulario.";
                    else reply += " Dime qu\\u00e9 especialidad buscas y te ayudo a revisar opciones; tambi\\u00e9n puedes abrir el formulario de cita.";
                } else if (slots.isEmpty()) {
                    reply = "No encontr\\u00e9 horarios libres pr\\u00f3ximos para " + availability.specialty + ". Puedes consultar otra fecha, elegir otro profesional o contactar a recepci\\u00f3n.";
                } else {
                    reply = "Encontr\\u00e9 estas opciones para " + availability.specialty + ": " + describir(slots)
                            + ". Elige una para continuar; el sistema volver\\u00e1 a comprobarla antes de confirmar la cita.";
                }
            } catch (SQLException e) {
                getServletContext().log("No se pudo consultar la disponibilidad para el asistente", e);
                reply = "Ahora no puedo consultar la disponibilidad. Puedes ver las especialidades y horarios en el formulario de reserva o intentarlo nuevamente.";
            }
        } else if (contiene(consulta, "especialidad", "especialidades", "servicio", "servicios")) {
            try {
                List<String> specialties = listarEspecialidadesActivas();
                reply = specialties.isEmpty() ? "No hay especialidades con profesionales activos para mostrar en este momento."
                        : "Especialidades con profesionales activos: " + String.join(", ", specialties) + ". Si me dices cuál buscas, reviso sus horarios.";
            } catch (SQLException e) {
                getServletContext().log("No se pudo consultar el cat\u00e1logo p\u00fablico", e);
                reply = "No puedo consultar ahora el cat\u00e1logo. Revisa la secci\u00f3n Especialidades de la p\u00e1gina.";
            }
            action = "specialties";
        } else if (Boolean.TRUE.equals(session.getAttribute("assistant.awaitingSpecialty"))) {
            try {
                List<String> available = listarEspecialidadesActivas();
                String chosenSpecialty = buscarEspecialidad(available, consulta);
                if (chosenSpecialty == null) {
                    reply = "Dime el nombre de una especialidad de la lista o cuéntame brevemente qué tipo de atención buscas. No necesito datos personales.";
                } else {
                    session.setAttribute("assistant.specialty", chosenSpecialty);
                    session.removeAttribute("assistant.awaitingSpecialty");
                    Availability availability = cargarDisponibilidad(chosenSpecialty);
                    slots = availability.slots;
                    session.setAttribute("assistant.slots", new ArrayList<>(slots));
                    reply = slots.isEmpty() ? "No encontré horarios próximos para " + chosenSpecialty + ". Puedes intentar con otra fecha o especialidad."
                            : "Encontré estas opciones reales para " + chosenSpecialty + ": " + describir(slots)
                            + ". Elige una diciendo «el segundo», por ejemplo.";
                    action = "appointment";
                }
            } catch (SQLException e) {
                getServletContext().log("No se pudo resolver la especialidad indicada", e);
                reply = "No puedo consultar especialidades ahora. Inténtalo de nuevo en un momento.";
            }
        } else if (contiene(consulta, "telemedicina", "virtual", "videollamada", "remota", "en linea")) {
            reply = "La cl\u00ednica brinda teleconsultas seg\u00fan disponibilidad. Consulta la secci\u00f3n Telemedicina y confirma modalidad y condiciones al reservar.";
            action = "telemedicine";
        } else if (contiene(consulta, "precio", "precios", "costo", "costos", "cuanto cuesta", "pagar", "pago", "tarifa")) {
            reply = "El precio vigente y los medios de pago se muestran en el formulario antes de confirmar la reserva.";
            action = "appointment";
        } else if (contiene(consulta, "medico", "medicos", "doctor", "doctores", "especialista", "profesional")) {
            if (specialtyContext != null) {
                try {
                    Availability availability = cargarDisponibilidad(specialtyContext);
                    slots = availability.slots;
                    session.setAttribute("assistant.slots", new ArrayList<>(slots));
                    reply = slots.isEmpty() ? "No encontré profesionales con horarios próximos para " + specialtyContext + "."
                            : "Estos profesionales tienen disponibilidad próxima para " + specialtyContext + ": " + describir(slots)
                            + ". Elige una opción diciendo, por ejemplo, «el segundo».";
                    action = "appointment";
                } catch (SQLException e) {
                    getServletContext().log("No se pudieron consultar profesionales", e);
                    reply = "No puedo consultar los profesionales ahora. Inténtalo nuevamente.";
                }
            } else {
                reply = "El directorio muestra profesionales activos y sus especialidades. Dime qué especialidad buscas y consultaré opciones reales.";
                action = "team";
            }
        } else if (contiene(consulta, "contacto", "telefono", "direccion", "ubicacion", "donde estan", "como llegar")) {
            reply = "Los datos de contacto est\u00e1n en la secci\u00f3n Contacto de esta p\u00e1gina.";
            action = "contact";
        } else if (contiene(consulta, "perfil", "mis datos", "actualizar mis datos", "cambiar mi telefono", "cambiar mi correo", "editar mis datos")) {
            reply = "Puedes revisar o actualizar tus datos desde la sección Perfil de tu cuenta.";
            action = "profile";
        } else if (contiene(consulta, "como estas", "que tal")) {
            reply = "¡Hola! Estoy listo para ayudarte con citas, especialidades y servicios de la clínica. ¿Qué necesitas?";
        } else if (contiene(consulta, "gracias", "muchas gracias")) {
            reply = "¡Con gusto! Si necesitas otra cosa sobre tus citas o los servicios de la clínica, aquí estoy.";
        } else if (contiene(consulta, "hola", "buenos dias", "buenas tardes", "buenas noches", "ayuda", "que puedes hacer")) {
            reply = "Hola. Te ayudo a encontrar especialidades, profesionales y horarios disponibles, y te gu\u00edo al formulario para solicitar una cita. Tambi\u00e9n puedo orientarte sobre telemedicina, pagos y acceso a tus citas.";
        } else {
            reply = "Puedo consultar especialidades activas y horarios de cita, y orientarte sobre telemedicina, pagos o acceso a tus citas. Si buscas reservar, dime la especialidad (por ejemplo: \u00abQuiero cita en Dermatolog\u00eda\u00bb).";
        }

        response.getWriter().write(respuestaJson(reply, action, slots, selectedSlot));
    }

    private Availability cargarDisponibilidad(String consulta) throws SQLException { return cargarDisponibilidad(consulta, null); }

    private Availability cargarDisponibilidad(String consulta, Integer soloMedico) throws SQLException {
        LocalDate hoy = LocalDate.now(ZONA_CLINICA);
        LocalDate fechaSolicitada = extraerFecha(consulta);
        LocalDate desde = fechaSolicitada == null ? hoy.plusDays(1) : fechaSolicitada;
        LocalDate hasta = fechaSolicitada == null ? hoy.plusDays(30) : fechaSolicitada;
        if (desde.isBefore(hoy.plusDays(1)) || desde.isAfter(hoy.plusDays(90))) {
            return new Availability(listarEspecialidadesActivas(), null, List.of());
        }

        try (Connection con = new Conexion().conecta()) {
            if (con == null) throw new SQLException("No hay conexi\u00f3n a la base de datos");
            List<String> specialties = listarEspecialidadesActivas(con);
            String specialty = specialties.stream().filter(s -> consulta.contains(normalizar(s))).findFirst().orElse(null);
            List<Schedule> schedules = new ArrayList<>();
            String sql = "SELECT m.idPersonalMedico, u.nombre, e.especialidad, dmv.diaSemana, "
                    + "TIME_FORMAT(dmv.horaInicio,'%H:%i') hi, TIME_FORMAT(dmv.horaFin,'%H:%i') hf "
                    + "FROM personalmedico m JOIN usuario u ON u.idUsuario=m.idUsuario "
                    + "JOIN doctor d ON d.idPersonalMedico=m.idPersonalMedico "
                    + "JOIN especialidad e ON e.idEspecialidad=m.idEspecialidad "
                    + "JOIN disponibilidadmedico dmv ON dmv.idPersonalMedico=m.idPersonalMedico AND dmv.activo=1 "
                    + "WHERE m.activo=1 ORDER BY e.especialidad,u.nombre,dmv.diaSemana,dmv.horaInicio";
            try (PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Schedule s = new Schedule(rs.getInt("idPersonalMedico"), rs.getString("nombre"),
                            rs.getString("especialidad"), rs.getInt("diaSemana"),
                            LocalTime.parse(rs.getString("hi"), HORA), LocalTime.parse(rs.getString("hf"), HORA));
                    if ((specialty == null || normalizar(s.specialty).equals(normalizar(specialty)))
                            && (soloMedico == null || s.id == soloMedico)) schedules.add(s);
                }
            }
            if (schedules.isEmpty()) return new Availability(specialties, specialty, List.of());

            Set<Integer> ids = new HashSet<>();
            schedules.forEach(s -> ids.add(s.id));
            String marks = String.join(",", ids.stream().map(id -> "?").toList());
            Map<String, List<LocalTime>> booked = new HashMap<>();
            String citas = "SELECT idPersonalMedico,fecha,hora FROM cita WHERE fecha BETWEEN ? AND ? "
                    + "AND estado <> 'Cancelada' AND idPersonalMedico IN (" + marks + ")";
            try (PreparedStatement ps = con.prepareStatement(citas)) {
                ps.setDate(1, java.sql.Date.valueOf(desde)); ps.setDate(2, java.sql.Date.valueOf(hasta));
                int p = 3; for (int id : ids) ps.setInt(p++, id);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) booked.computeIfAbsent(key(rs.getInt(1), rs.getDate(2).toLocalDate()), k -> new ArrayList<>())
                            .add(rs.getTime(3).toLocalTime());
                }
            }
            Map<String, List<Range>> blocked = new HashMap<>();
            String blockSql = "SELECT idPersonalMedico,fecha,horaInicio,horaFin FROM horariobloqueado WHERE fecha BETWEEN ? AND ? AND idPersonalMedico IN (" + marks + ")";
            try (PreparedStatement ps = con.prepareStatement(blockSql)) {
                ps.setDate(1, java.sql.Date.valueOf(desde)); ps.setDate(2, java.sql.Date.valueOf(hasta));
                int p = 3; for (int id : ids) ps.setInt(p++, id);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) blocked.computeIfAbsent(key(rs.getInt(1), rs.getDate(2).toLocalDate()), k -> new ArrayList<>())
                            .add(new Range(rs.getTime(3).toLocalTime(), rs.getTime(4).toLocalTime()));
                }
            }

            List<Slot> result = new ArrayList<>();
            for (LocalDate date = desde; !date.isAfter(hasta); date = date.plusDays(1)) {
                int day = date.getDayOfWeek().getValue();
                for (Schedule schedule : schedules) {
                    if (schedule.day != day) continue;
                    String key = key(schedule.id, date);
                    for (LocalTime time = schedule.start; !time.plusHours(1).isAfter(schedule.end); time = time.plusMinutes(30)) {
                        final LocalTime candidate = time;
                        boolean occupied = booked.getOrDefault(key, List.of()).stream().anyMatch(b -> Math.abs(java.time.Duration.between(b, candidate).toMinutes()) < 60);
                        LocalTime end = time.plusHours(1);
                        boolean isBlocked = blocked.getOrDefault(key, List.of()).stream().anyMatch(b -> candidate.isBefore(b.end) && end.isAfter(b.start));
                        if (!occupied && !isBlocked) result.add(new Slot(schedule.id, schedule.name, schedule.specialty, date, time));
                    }
                }
            }
            result.sort(Comparator.comparing((Slot s) -> s.date).thenComparing(s -> s.time));
            return new Availability(specialties, specialty, result.stream().limit(soloMedico == null ? MAX_SLOTS : 200).toList());
        }
    }

    private List<String> listarEspecialidadesActivas() throws SQLException {
        try (Connection con = new Conexion().conecta()) {
            if (con == null) throw new SQLException("No hay conexi\u00f3n a la base de datos");
            return listarEspecialidadesActivas(con);
        }
    }

    private List<String> listarEspecialidadesActivas(Connection con) throws SQLException {
        List<String> names = new ArrayList<>();
        String sql = "SELECT DISTINCT e.especialidad FROM especialidad e JOIN personalmedico m ON m.idEspecialidad=e.idEspecialidad "
                + "JOIN doctor d ON d.idPersonalMedico=m.idPersonalMedico WHERE m.activo=1 ORDER BY e.especialidad";
        try (PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) names.add(rs.getString(1));
        }
        return names;
    }

    private static boolean sesionAutenticada(HttpSession session) {
        if (session == null || !(session.getAttribute("rol") instanceof String role)
                || !ROLES.contains(role) || !(session.getAttribute("idUsuario") instanceof Number id)
                || id.longValue() <= 0) return false;
        if ("PACIENTE".equals(role)) return session.getAttribute("idPaciente") instanceof Number patient && patient.intValue() > 0;
        if ("MEDICO".equals(role) || "PRACTICANTE".equals(role))
            return session.getAttribute("idPersonalMedico") instanceof Number staff && staff.intValue() > 0;
        return true;
    }

    private static String permisosJson(String role) {
        List<String> scopes = switch (role == null ? "" : role) {
            case "ADMIN" -> List.of("module:admin", "module:recepcionista", "module:farmaceutico", "module:enfermero");
            case "PACIENTE" -> List.of("module:paciente");
            case "MEDICO", "PRACTICANTE" -> List.of("module:personalMedico");
            case "RECEPCIONISTA" -> List.of("module:recepcionista");
            case "FARMACEUTICO" -> List.of("module:farmaceutico");
            case "ENFERMERO" -> List.of("module:enfermero");
            default -> List.of();
        };
        return "[" + String.join(",", scopes.stream().map(s -> "\"" + jsonEscape(s) + "\"").toList()) + "]";
    }

    private static String resolverSeccion(String requested, String role) {
        if (requested == null || !SECCIONES.containsKey(requested)) return "general";
        if ("inicio-publico".equals(requested)) return requested;
        if ("login".equals(requested)) return role == null ? requested : "general";
        if ("ADMIN".equals(role) && (requested.startsWith("admin-") || requested.startsWith("recepcionista-")
                || requested.startsWith("farmaceutico-") || requested.startsWith("enfermero-"))) return requested;
        String prefix = switch (role == null ? "" : role) {
            case "PACIENTE" -> "paciente-";
            case "ADMIN" -> "admin-";
            case "MEDICO", "PRACTICANTE" -> "medico-";
            case "RECEPCIONISTA" -> "recepcionista-";
            case "FARMACEUTICO" -> "farmaceutico-";
            case "ENFERMERO" -> "enfermero-";
            default -> "";
        };
        return !prefix.isEmpty() && requested.startsWith(prefix) ? requested : "general";
    }

    private static String rolLegible(String role) {
        return switch (role) {
            case "ADMIN" -> "administrador";
            case "PACIENTE" -> "paciente";
            case "MEDICO" -> "médico";
            case "PRACTICANTE" -> "practicante";
            case "RECEPCIONISTA" -> "recepcionista";
            case "FARMACEUTICO" -> "farmacéutico";
            case "ENFERMERO" -> "enfermero";
            default -> "visitante";
        };
    }

    private static String guiaSeccion(String section, String role) {
        return switch (section) {
            case "inicio-publico" -> "En la página principal puedes revisar la información pública de la clínica, sus especialidades y el acceso a la cuenta.";
            case "login" -> "En esta página puedes iniciar sesión. Elige el tipo de acceso correspondiente a tu cuenta y no compartas tu contraseña en el chat.";
            case "paciente-inicio", "paciente-agendar" -> "Estás en el flujo de citas. Selecciona el tipo de atención, una especialidad o médico, y después fecha y horario. El sistema vuelve a validar la disponibilidad al procesar la reserva.";
            case "paciente-mis-citas" -> "Aquí puedes consultar las citas asociadas a tu cuenta y sus estados. Las opciones para cancelar o gestionar una cita dependen de las reglas que aplique el sistema.";
            case "paciente-perfil" -> "En Perfil puedes revisar o actualizar los datos que el sistema permita. Para cambiar la contraseña usa la opción específica y no la envíes al asistente.";
            case "paciente-resultados" -> "Este módulo muestra los resultados disponibles para tu cuenta. El asistente no consulta ni expone resultados clínicos en el chat.";
            case "paciente-teleconsulta" -> "Aquí puedes revisar las teleconsultas vinculadas a tu cuenta y seguir las opciones disponibles para ingresar.";
            case "admin-dashboard" -> "Estás en el dashboard administrativo. Los valores deben consultarse en sus tarjetas; dime el nombre del indicador y puedo orientarte sobre su significado, sin inventar cifras.";
            case "admin-citas" -> "Esta sección corresponde a la gestión administrativa de citas. Usa los filtros y acciones visibles; cada operación se valida en el backend.";
            case "admin-pacientes" -> "Esta sección permite gestionar pacientes según los permisos de tu cuenta. Evita compartir datos identificables en el chat.";
            case "admin-medicos", "admin-especialidades" -> "Aquí puedes revisar la gestión de profesionales y sus especialidades. Las acciones disponibles dependen de los controles del módulo.";
            case "admin-general" -> "Estás en un módulo administrativo. Puedo orientarte sobre navegación y funciones visibles, pero no ejecutaré cambios administrativos por una instrucción del chat.";
            case "medico-agenda" -> "Aquí puedes revisar tu agenda médica. La información de pacientes se consulta dentro de las pantallas autorizadas del sistema, no en el chat.";
            case "medico-notas" -> "Esta sección corresponde a notas o calificaciones disponibles para tu rol. Edita y guarda desde el formulario autorizado; el asistente no altera esos registros.";
            case "medico-teleconsulta" -> "Estás en teleconsulta. Revisa la cita y los controles de videoconferencia disponibles; los permisos del navegador pueden ser necesarios para cámara y micrófono.";
            case "medico-general" -> "Estás en el portal del personal médico. Puedes usar las opciones de agenda, horarios y atención que habilite tu cuenta.";
            case "recepcionista-citas" -> "Esta sección permite revisar la operación de citas de recepción conforme a las acciones habilitadas para tu rol.";
            case "recepcionista-pacientes" -> "Aquí puedes localizar pacientes desde el módulo de recepción. No compartas información personal en el chat.";
            case "recepcionista-general" -> "Estás en el portal de recepción. Puedo ayudarte a ubicar sus secciones, pero las operaciones se realizan en sus formularios autorizados.";
            case "farmaceutico-medicamentos" -> "Estás en el módulo de medicamentos. Consulta o registra información únicamente mediante las acciones habilitadas para tu rol.";
            case "farmaceutico-ventas" -> "Esta sección corresponde a ventas de farmacia. Las operaciones deben completarse en los formularios del sistema.";
            case "farmaceutico-general" -> "Estás en el portal de farmacia; puedes elegir medicamentos, comprobantes o ventas según las opciones habilitadas.";
            case "enfermero-triaje" -> "Estás en el módulo de triaje. La información clínica se gestiona en sus pantallas autorizadas y no se reproduce en el chat.";
            case "enfermero-historial" -> "Esta sección corresponde al historial de enfermería. Consulta únicamente pacientes y atenciones para los que el sistema valide acceso.";
            case "enfermero-general" -> "Estás en el portal de enfermería y puedes usar las opciones de agenda y atención habilitadas.";
            default -> role == null ? "Puedo orientarte sobre la información pública de la clínica. Inicia sesión para acceder a las funciones de tu cuenta." : "Puedo ayudarte a ubicar las opciones de tu portal. Dime qué tarea quieres realizar.";
        };
    }

    private static String buscarEspecialidad(List<String> disponibles, String consulta) {
        String exact = disponibles.stream().filter(s -> consulta.equals(normalizar(s)) || consulta.contains(normalizar(s)))
                .findFirst().orElse(null);
        if (exact != null) return exact;
        String pista = null;
        if (contiene(consulta, "piel", "derma")) pista = "dermat";
        else if (contiene(consulta, "corazon", "cardio")) pista = "cardio";
        else if (contiene(consulta, "nino", "ninos", "bebe", "pediatr")) pista = "pediatr";
        else if (contiene(consulta, "mujer", "embarazo", "gineco")) pista = "gineco";
        else if (contiene(consulta, "ojos", "vista", "oftalmo")) pista = "oftal";
        if (pista == null) return null;
        String finalPista = pista;
        return disponibles.stream().filter(s -> normalizar(s).contains(finalPista)).findFirst().orElse(null);
    }

    private static LocalDate extraerFecha(String consulta) {
        Matcher iso = FECHA_ISO.matcher(consulta);
        Matcher local = FECHA_LOCAL.matcher(consulta);
        try {
            if (iso.find()) return LocalDate.parse(iso.group(1));
            if (local.find()) return LocalDate.parse(local.group(1), DateTimeFormatter.ofPattern("d/M/yyyy"));
            if (consulta.matches(".*\\bmanana\\b.*")) return LocalDate.now(ZONA_CLINICA).plusDays(1);
        } catch (DateTimeParseException ignored) { }
        return null;
    }

    private static String describir(List<Slot> slots) {
        return String.join("; ", slots.stream().map(s -> s.date.format(DateTimeFormatter.ofPattern("dd/MM")) + " a las "
                + s.time.format(HORA) + " con " + s.name + " (" + s.specialty + ")").toList());
    }

    private static String slotsJson(List<Slot> slots) {
        List<String> json = new ArrayList<>();
        for (Slot s : slots) json.add("{\"id\":" + s.id + ",\"name\":\"" + jsonEscape(s.name)
                + "\",\"specialty\":\"" + jsonEscape(s.specialty) + "\",\"date\":\"" + s.date
                + "\",\"time\":\"" + s.time.format(HORA) + "\"}");
        return "[" + String.join(",", json) + "]";
    }

    private static String respuestaJson(String reply, String action, List<Slot> slots, Slot selected) {
        String selectedJson = selected == null ? "null" : "{\"id\":" + selected.id + ",\"name\":\""
                + jsonEscape(selected.name) + "\",\"specialty\":\"" + jsonEscape(selected.specialty)
                + "\",\"date\":\"" + selected.date + "\",\"time\":\"" + selected.time.format(HORA) + "\"}";
        return "{\"reply\":\"" + jsonEscape(reply) + "\",\"action\":\"" + action + "\",\"slots\":"
                + slotsJson(slots) + ",\"selectedSlot\":" + selectedJson + "}";
    }

    private static int indiceSeleccion(String consulta) {
        if (contiene(consulta, "primer", "la primera", "el primero")) return 0;
        if (contiene(consulta, "segundo", "la segunda", "el segundo")) return 1;
        if (contiene(consulta, "tercer", "la tercera", "el tercero")) return 2;
        if (contiene(consulta, "cuarto", "la cuarta", "el cuarto")) return 3;
        return -1;
    }

    private static Slot ultimoSlot(Object value) {
        if (!(value instanceof List<?> options)) return null;
        return options.stream().filter(Slot.class::isInstance).map(Slot.class::cast)
                .max(Comparator.comparing((Slot s) -> s.date).thenComparing(s -> s.time)).orElse(null);
    }

    private static String key(int id, LocalDate date) { return id + "|" + date; }

    private static boolean esUrgencia(String text) {
        return contiene(text, "no respira", "no puedo respirar", "dolor en el pecho", "dolor de pecho", "desmayo",
                "inconsciente", "sangrado abundante", "accidente grave", "emergencia", "urgencia",
                "intento de suicidio", "quiero suicidarme", "piernas debiles", "perdi el control de esfinteres",
                "adormecimiento zona genital", "no siento la zona genital");
    }

    private static boolean esRespuestaSeguimiento(String text) {
        return contiene(text, "hace", "desde", "ayer", "semana", "dias", "dia", "me cai", "no me cai", "lesion", "golpe")
                || text.matches(".*\\b\\d+\\b.*");
    }

    private static boolean contiene(String text, String... terms) {
        for (String term : terms) if (text.contains(term)) return true;
        return false;
    }

    // Variaciones controladas: solo para interpretar el mensaje, nunca para identidad o permisos.
    private static String normalizarSolicitud(String mensaje) {
        String text = normalizar(mensaje);
        String[][] aliases = {
            {"abla", "habla"}, {"ablar", "hablar"}, {"alguen", "alguien"},
            {"algien", "alguien"}, {"kiero", "quiero"}, {"qiero", "quiero"},
            {"nesecito", "necesito"}, {"nesesito", "necesito"},
            {"administrdor", "administrador"}, {"admin", "administrador"},
            {"horaios", "horarios"}, {"horaros", "horarios"},
            {"ajendar", "agendar"}, {"agendarme", "agendar"},
            {"turno", "cita"}, {"turnos", "citas"},
            {"registrase", "registrarme"}, {"registrarce", "registrarme"}
        };
        for (String[] alias : aliases) {
            text = text.replaceAll("\\b" + alias[0] + "\\b", alias[1]);
        }
        return text;
    }

    private static boolean esSolicitudHumana(String text) {
        // Una negación no debe convertirse en una solicitud por mencionar "persona".
        if (text.matches(".*\\b(?:no quiero|no necesito|no deseo|no me pases|no contactar)\\b.*") && !contiene(text, "no quiero un bot", "no quiero hablar con un robot", "no quiero hablar con un bot")) return false;
        if (contiene(text, "quiero algo real", "necesito algo real", "no quiero un bot",
                "no quiero hablar con un robot", "no quiero hablar con un bot", "atencion humana",
                "soporte humano", "persona real", "alguien real", "agente humano", "asesor humano")) return true;
        boolean persona = text.matches(".*\\b(?:persona|alguien|humano|humana|administrador|administradora|asesor|asesora|operador|operadora)\\b.*");
        boolean contacto = text.matches(".*\\b(?:hablar|hablo|conversar|chatear|contactar|contacto|comunicarme|comunicar|pasame|conectame|atienda|atiende|atenderme|quiero|necesito|busco)\\b.*");
        return persona && contacto || Set.of("humano", "asesor", "operador", "administrador").contains(text);
    }
    private static String normalizar(String text) {
        return Normalizer.normalize(text, Normalizer.Form.NFD).replaceAll("\\p{M}+", "")
                .toLowerCase(Locale.ROOT).replaceAll("[^a-z0-9 ]", " ").replaceAll("\\s+", " ").trim();
    }

    private static String jsonEscape(String text) {
        StringBuilder b = new StringBuilder();
        for (int i = 0; i < text.length(); i++) {
            char c = text.charAt(i);
            switch (c) {
                case '"' -> b.append("\\\""); case '\\' -> b.append("\\\\"); case '\n' -> b.append("\\n");
                case '\r' -> b.append("\\r"); case '\t' -> b.append("\\t");
                default -> { if (c < 0x20) b.append(String.format("\\u%04x", (int) c)); else b.append(c); }
            }
        }
        return b.toString();
    }

    private record Schedule(int id, String name, String specialty, int day, LocalTime start, LocalTime end) { }
    private record Range(LocalTime start, LocalTime end) { }
    private record Slot(int id, String name, String specialty, LocalDate date, LocalTime time) implements java.io.Serializable { }
    private record Availability(List<String> specialties, String specialty, List<Slot> slots) { }
}



