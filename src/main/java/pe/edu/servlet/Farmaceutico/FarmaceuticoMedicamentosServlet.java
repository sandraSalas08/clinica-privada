package pe.edu.servlet.Farmaceutico;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.clases.LoteMedicamento;
import pe.edu.clases.Medicamento;
import pe.edu.conexion.Conexion;
import pe.edu.dao.LoteMedicamentoDAO;
import pe.edu.dao.MedicamentoDAO;

/**
 * Gestion de medicamentos, propia del farmaceutico. Antes esta pantalla
 * vivia compartida en /admin/farmacia: el servlet de admin si dejaba
 * entrar a FARMACEUTICO, pero la vista incluia /admin/security.jsp, que
 * solo acepta ADMIN — asi que el farmaceutico siempre caia en "Acceso
 * denegado" al llegar. Ahora tiene su propia URL y su propia vista.
 */
@WebServlet(name = "FarmaceuticoMedicamentosServlet", urlPatterns = {"/farmaceutico/medicamentos"})
public class FarmaceuticoMedicamentosServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        Object rol = (session != null) ? session.getAttribute("rol") : null;
        if (session == null || !"FARMACEUTICO".equals(rol)) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        if ("lotes".equals(request.getParameter("action"))) {
            listarLotesJson(request, response);
            return;
        }

        if ("buscar".equals(request.getParameter("action"))) {
            buscarNombreJson(request, response);
            return;
        }

        try (Connection con = new Conexion().conecta()) {
            MedicamentoDAO dao = new MedicamentoDAO(con);
            List<Medicamento> lista = dao.listarMedicamentos();
            request.setAttribute("listaMedicamentos", lista);
            request.getRequestDispatcher("/farmaceutico/medicamentos.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private void listarLotesJson(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int idMedicamento = Integer.parseInt(request.getParameter("idMedicamento"));
        StringBuilder json = new StringBuilder("[");
        try (Connection con = new Conexion().conecta()) {
            List<LoteMedicamento> lotes = new LoteMedicamentoDAO(con).listarPorMedicamento(idMedicamento);
            for (int i = 0; i < lotes.size(); i++) {
                LoteMedicamento l = lotes.get(i);
                if (i > 0) json.append(",");
                json.append("{")
                    .append("\"numeroLote\":\"").append(l.getNumeroLote()).append("\",")
                    .append("\"cantidad\":").append(l.getCantidad()).append(",")
                    .append("\"fechaVencimiento\":\"").append(l.getFechaVencimiento()).append("\",")
                    .append("\"fechaIngreso\":\"").append(l.getFechaIngreso()).append("\"")
                    .append("}");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        json.append("]");
        response.setContentType("application/json;charset=UTF-8");
        try (PrintWriter out = response.getWriter()) {
            out.print(json);
        }
    }

    private void buscarNombreJson(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String texto = request.getParameter("q");
        StringBuilder json = new StringBuilder("[");
        if (texto != null && texto.trim().length() >= 2) {
            try (Connection con = new Conexion().conecta()) {
                List<Medicamento> coincidencias = new MedicamentoDAO(con).buscarPorNombreParcial(texto.trim());
                for (int i = 0; i < coincidencias.size(); i++) {
                    Medicamento m = coincidencias.get(i);
                    if (i > 0) json.append(",");
                    json.append("{\"nombre\":\"").append(m.getNombre().replace("\"", "")).append("\",")
                        .append("\"stock\":").append(m.getStock()).append("}");
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        json.append("]");
        response.setContentType("application/json;charset=UTF-8");
        try (PrintWriter out = response.getWriter()) {
            out.print(json);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        Object rol = (session != null) ? session.getAttribute("rol") : null;
        if (session == null || !"FARMACEUTICO".equals(rol)) {
            response.sendRedirect(request.getContextPath() + "/loginServlet");
            return;
        }

        String action = request.getParameter("action");

        try (Connection con = new Conexion().conecta()) {
            MedicamentoDAO dao = new MedicamentoDAO(con);

            if ("insertar".equals(action)) {
                String nombre = request.getParameter("nombre");
                if (dao.existeNombre(nombre)) {
                    response.sendRedirect(request.getContextPath() + "/farmaceutico/medicamentos?msg=duplicado");
                    return;
                }
                dao.insertar(
                    nombre,
                    request.getParameter("descripcion"),
                    Double.parseDouble(request.getParameter("precio")),
                    Integer.parseInt(request.getParameter("stock")),
                    request.getParameter("fechaVencimiento")
                );
            }

            else if ("actualizar".equals(action)) {
                dao.actualizar(
                    Integer.parseInt(request.getParameter("idMedicamento")),
                    request.getParameter("nombre"),
                    request.getParameter("descripcion"),
                    Double.parseDouble(request.getParameter("precio"))
                );
            }

            else if ("eliminar".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                dao.eliminar(id);
            }

            else if ("agregarLote".equals(action)) {
                new LoteMedicamentoDAO(con).agregarLote(
                    Integer.parseInt(request.getParameter("idMedicamento")),
                    Integer.parseInt(request.getParameter("cantidad")),
                    request.getParameter("fechaVencimiento")
                );
            }

            String msg = "ok";
            if ("actualizar".equals(action)) msg = "actualizado";
            else if ("eliminar".equals(action)) msg = "eliminado";
            else if ("agregarLote".equals(action)) msg = "lote_ok";

            response.sendRedirect(request.getContextPath() + "/farmaceutico/medicamentos?msg=" + msg);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/farmaceutico/medicamentos?msg=error");
        }
    }
}
