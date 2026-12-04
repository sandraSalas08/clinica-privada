package pe.edu.servlet.PersonalMedico;

import java.io.IOException;
import java.sql.Connection;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.Medicamento;
import pe.edu.conexion.Conexion;
import pe.edu.dao.MedicamentoDAO;
import pe.edu.dao.RecetaDAO;

@WebServlet(name = "RecetaServlet", urlPatterns = {"/personalMedico/receta"})
public class RecetaServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String rolSesion = session != null ? (String) session.getAttribute("rol") : null;
        if (session == null || !("MEDICO".equals(rolSesion) || "PRACTICANTE".equals(rolSesion))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        String idAtencionStr = request.getParameter("idAtencion");
        String idPacienteStr = request.getParameter("idPaciente");
        int idPersonalMedico = idProfesional(session);
        if (idPersonalMedico <= 0) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return;
        }

        // Antes, si idAtencion/idPaciente no venian en la URL, se
        // redirigia a la agenda sin explicar nada — y la UNICA forma de
        // llegar aqui con esos parametros era un boton "Crear Receta" que
        // aparecia una sola vez, justo despues de guardar la atencion. Si
        // el medico lo perdia, no habia manera de volver a encontrar la
        // pantalla de receta. Ahora, sin esos parametros, se muestra un
        // selector con las atenciones propias que aun no tienen receta.
        if (idAtencionStr == null || idPacienteStr == null) {
            try (Connection con = new Conexion().conecta()) {
                request.setAttribute("atencionesSinReceta",
                        new RecetaDAO(con).listarAtencionesSinReceta(idPersonalMedico));
                request.setAttribute("misRecetas",
                        new RecetaDAO(con).listarPorMedico(idPersonalMedico));
            } catch (Exception e) {
                e.printStackTrace();
            }
            request.getRequestDispatcher("/personalMedico/recetaMedica.jsp").forward(request, response);
            return;
        }

        int idAtencion;
        int idPaciente;
        try {
            idAtencion = Integer.parseInt(idAtencionStr);
            idPaciente = Integer.parseInt(idPacienteStr);
            if (idAtencion <= 0 || idPaciente <= 0) throw new NumberFormatException();
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/personalMedico/receta?msg=error");
            return;
        }
        request.setAttribute("idAtencion", idAtencion);
        request.setAttribute("idPaciente", idPaciente);

        try (Connection con = new Conexion().conecta()) {
            MedicamentoDAO medDAO = new MedicamentoDAO(con);
            List<Medicamento> medicamentos = medDAO.listarMedicamentos();
            request.setAttribute("listaMedicamentos", medicamentos);

            RecetaDAO recetaDAO = new RecetaDAO(con);

            // Nombre del paciente y diagnostico de la atencion (antes se
            // esperaban por parametro de URL, que nunca se enviaba, y
            // siempre aparecia "No especificado").
            java.util.Map<String, Object> info = recetaDAO.obtenerInfoAtencion(
                    idAtencion, idPersonalMedico);
            if (info != null) {
                if (!new pe.edu.dao.CitaDAO(con).pertenecePacienteAAtencion(idAtencion, idPaciente, idPersonalMedico)) {
                    response.sendRedirect(request.getContextPath() + "/personalMedico/receta?msg=no_autorizado");
                    return;
                }
                request.setAttribute("pacienteNombre", info.get("nombrePaciente"));
                request.setAttribute("diagnosticoAtencion", info.get("diagnostico"));
            } else {
                response.sendRedirect(request.getContextPath() + "/personalMedico/receta?msg=no_autorizado");
                return;
            }

            request.setAttribute("misRecetas", recetaDAO.listarPorMedico(idPersonalMedico));

        } catch (Exception e) {
            e.printStackTrace();
        }

        request.getRequestDispatcher("/personalMedico/recetaMedica.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String rolSesion = session != null ? (String) session.getAttribute("rol") : null;
        if (session == null || !("MEDICO".equals(rolSesion) || "PRACTICANTE".equals(rolSesion))) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        int idPersonalMedico = idProfesional(session);
        if (idPersonalMedico <= 0) {
            response.sendRedirect(request.getContextPath() + "/accesoDenegado.jsp");
            return;
        }

        try (Connection con = new Conexion().conecta()) {
            RecetaDAO recetaDAO = new RecetaDAO(con);

            int idAtencion = Integer.parseInt(request.getParameter("idAtencion"));
            int idPaciente = Integer.parseInt(request.getParameter("idPaciente"));
            String[] medicamentos = request.getParameterValues("idMedicamento");
            String[] cantidades = request.getParameterValues("cantidad");
            String[] indicaciones = request.getParameterValues("indicaciones");
            if (idAtencion <= 0 || idPaciente <= 0
                    || !new pe.edu.dao.CitaDAO(con).pertenecePacienteAAtencion(idAtencion, idPaciente, idPersonalMedico)
                    || (medicamentos != null && (cantidades == null || indicaciones == null
                    || medicamentos.length != cantidades.length || medicamentos.length != indicaciones.length
                    || medicamentos.length > 50))) {
                response.sendRedirect(request.getContextPath() + "/personalMedico/receta?msg=no_autorizado");
                return;
            }

            int[] idsMedicamento = new int[medicamentos == null ? 0 : medicamentos.length];
            int[] cantidadesValidadas = new int[idsMedicamento.length];
            for (int i = 0; i < idsMedicamento.length; i++) {
                idsMedicamento[i] = Integer.parseInt(medicamentos[i]);
                cantidadesValidadas[i] = Integer.parseInt(cantidades[i]);
                if (idsMedicamento[i] <= 0 || cantidadesValidadas[i] <= 0
                        || indicaciones[i] == null || indicaciones[i].length() > 1000) {
                    response.sendRedirect(request.getContextPath() + "/personalMedico/receta?msg=error");
                    return;
                }
            }

            int idReceta = recetaDAO.crearReceta(idAtencion, idPaciente, idPersonalMedico);

            if (idReceta > 0) {
                for (int i = 0; i < idsMedicamento.length; i++) {
                    if (!recetaDAO.agregarDetalle(idReceta, idsMedicamento[i], cantidadesValidadas[i],
                            indicaciones[i], idPersonalMedico)) {
                        throw new IllegalArgumentException("Detalle de receta inválido");
                    }
                }
            }

            response.sendRedirect(request.getContextPath()
                + "/personalMedico/receta?idAtencion=" + idAtencion
                + "&idPaciente=" + idPaciente + "&msg=ok");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/personalMedico/receta?msg=error");
        }
    }

    private static int idProfesional(HttpSession session) {
        Object value = session.getAttribute("idPersonalMedico");
        return value instanceof Number number ? number.intValue() : -1;
    }
}
