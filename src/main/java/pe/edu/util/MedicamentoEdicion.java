package pe.edu.util;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import pe.edu.clases.Medicamento;
import pe.edu.conexion.Conexion;
import pe.edu.dao.MedicamentoDAO;

/** Called only after the existing servlet has authorized the current role. */
public final class MedicamentoEdicion {
    private MedicamentoEdicion() { }

    public static void cargar(HttpServletRequest req, HttpServletResponse res) throws IOException {
        res.setContentType("application/json;charset=UTF-8");
        res.setHeader("Cache-Control", "no-store");
        try (Connection con = new Conexion().conecta()) {
            if (con == null) throw new java.sql.SQLException("Database unavailable");
            int id = Integer.parseInt(req.getParameter("idMedicamento"));
            if (id <= 0) throw new NumberFormatException();
            Medicamento m = new MedicamentoDAO(con).buscarPorId(id);
            if (m == null || !m.isActivo()) { error(res, 404, "El medicamento ya no está disponible."); return; }
            res.getWriter().print("{\"id\":" + id + ",\"nombre\":\"" + JsonEscaper.escape(m.getNombre())
                    + "\",\"descripcion\":\"" + JsonEscaper.escape(m.getDescripcion())
                    + "\",\"precio\":" + m.getPrecio() + ",\"version\":\"" + version(m) + "\"}");
        } catch (NumberFormatException e) {
            error(res, 400, "Identificador inválido.");
        } catch (Exception e) {
            error(res, 503, "No se pudieron cargar los datos. Intenta nuevamente.");
        }
    }

    public static void guardar(HttpServletRequest req, HttpServletResponse res) throws IOException {
        res.setContentType("application/json;charset=UTF-8");
        res.setHeader("Cache-Control", "no-store");
        try (Connection con = new Conexion().conecta()) {
            if (con == null) throw new java.sql.SQLException("Database unavailable");
            int id = Integer.parseInt(req.getParameter("idMedicamento"));
            MedicamentoDAO dao = new MedicamentoDAO(con);
            Medicamento actual = dao.buscarPorId(id);
            if (actual == null || !actual.isActivo()) { error(res, 404, "El medicamento ya no está disponible."); return; }
            if (!version(actual).equals(req.getParameter("version"))) {
                error(res, 409, "Otro usuario modificó el medicamento. Conserva tus cambios y vuelve a abrir el registro."); return;
            }
            String nombre = req.getParameter("nombre");
            String descripcion = req.getParameter("descripcion");
            String precioTexto = req.getParameter("precio");
            nombre = nombre == null ? actual.getNombre() : nombre.trim();
            descripcion = descripcion == null ? actual.getDescripcion() : descripcion;
            double precio = precioTexto == null ? actual.getPrecio() : Double.parseDouble(precioTexto);
            if (nombre == null || nombre.isBlank() || !Double.isFinite(precio) || precio < 0) {
                error(res, 400, "Indica un nombre y un precio válido."); return;
            }
            if (java.util.Objects.equals(nombre, actual.getNombre())
                    && java.util.Objects.equals(descripcion, actual.getDescripcion())
                    && Double.compare(precio, actual.getPrecio()) == 0) {
                res.getWriter().print("{\"ok\":true}"); return;
            }
            if (!dao.actualizarSiNoCambio(actual, nombre, descripcion, precio)) {
                error(res, 409, "No se pudo actualizar el registro. Recarga sus datos."); return;
            }
            res.getWriter().print("{\"ok\":true}");
        } catch (NumberFormatException e) {
            error(res, 400, "Identificador o precio inválido.");
        } catch (Exception e) {
            error(res, 503, "No se pudo guardar. Tus cambios permanecen en el formulario.");
        }
    }

    private static void error(HttpServletResponse res, int status, String mensaje) throws IOException {
        res.setStatus(status);
        res.getWriter().print("{\"error\":\"" + JsonEscaper.escape(mensaje) + "\"}");
    }

    public static String version(Medicamento m) {
        String values = m.getIdMedicamento() + ":" + component(m.getNombre())
                + component(m.getDescripcion()) + m.getPrecio();
        try {
            byte[] hash = java.security.MessageDigest.getInstance("SHA-256")
                    .digest(values.getBytes(java.nio.charset.StandardCharsets.UTF_8));
            return java.util.HexFormat.of().formatHex(hash);
        } catch (java.security.NoSuchAlgorithmException e) { throw new IllegalStateException(e); }
    }
    private static String component(String value) { return value == null ? "-1:" : value.length() + ":" + value; }
}
