package pe.edu.util;

import jakarta.servlet.http.HttpServletRequest;
import java.lang.reflect.Proxy;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.HashMap;
import java.util.Map;
import java.util.Objects;
import pe.edu.clases.Medicamento;
import pe.edu.dao.MedicamentoDAO;

/** No database writes: checks helpers and JDBC bindings using explicit doubles. */
public final class EditRegressionChecks {
    private static int checks;
    public static void main(String[] args) throws Exception {
        Map<String, String> parameters = new HashMap<>();
        Map<String, Object> attributes = new HashMap<>();
        HttpServletRequest request = (HttpServletRequest) Proxy.newProxyInstance(
                HttpServletRequest.class.getClassLoader(), new Class<?>[]{HttpServletRequest.class},
                (proxy, method, values) -> switch (method.getName()) {
                    case "getParameter" -> parameters.get(values[0]);
                    case "getAttribute" -> attributes.get(values[0]);
                    case "setAttribute" -> { attributes.put((String) values[0], values[1]); yield null; }
                    default -> null;
                });
        equal("original", EditForm.parameter(request, "nombre", "original"), "omitted field preserved");
        parameters.put("nombre", "  nuevo  ");
        equal("nuevo", EditForm.parameter(request, "nombre", "original"), "submitted field accepted");
        parameters.put("nombre", "");
        equal("", EditForm.parameter(request, "nombre", "original"), "explicit clearing preserved");
        equal("original", EditForm.value(request, "nombre", "original"), "GET uses persisted data");
        HttpServletRequest retry = EditForm.retry(request, "42", "Error");
        equal("editar", retry.getParameter("action"), "retry stays in edit mode");
        equal("42", retry.getParameter("id"), "retry stays on same record");
        equal("", EditForm.value(request, "nombre", "original"), "failed validation retains blank input");
        parameters.put("nombre", "\"><script>");
        equal("&quot;&gt;&lt;script&gt;", EditForm.value(request, "nombre", null), "retry HTML escaped");
        equal("", EditForm.value(request, "otro", null), "null renders empty");

        Medicamento original = new Medicamento();
        original.setIdMedicamento(42); original.setNombre("A"); original.setDescripcion(null); original.setPrecio(12.50);
        String version = MedicamentoEdicion.version(original);
        equal(version, MedicamentoEdicion.version(original), "stable version");
        original.setDescripcion("");
        equal(false, version.equals(MedicamentoEdicion.version(original)), "null distinct from empty in version");
        original.setDescripcion(null); original.setPrecio(13);
        equal(false, version.equals(MedicamentoEdicion.version(original)), "price conflict detected");
        original.setPrecio(12.50);
        Map<Integer, Object> bindings = new HashMap<>();
        String[] query = {null};
        PreparedStatement ps = (PreparedStatement) Proxy.newProxyInstance(PreparedStatement.class.getClassLoader(),
                new Class<?>[]{PreparedStatement.class}, (proxy, method, values) -> {
                    if (method.getName().startsWith("set")) { bindings.put((Integer) values[0], values[1]); return null; }
                    if (method.getName().equals("executeUpdate")) return 1;
                    return null;
                });
        Connection connection = (Connection) Proxy.newProxyInstance(Connection.class.getClassLoader(),
                new Class<?>[]{Connection.class}, (proxy, method, values) -> {
                    if (method.getName().equals("prepareStatement")) { query[0] = (String) values[0]; return ps; }
                    return null;
                });
        equal(true, new MedicamentoDAO(connection).actualizarSiNoCambio(original, "O'Reilly", "Texto", 14), "CAS update result");
        equal(42, bindings.get(4), "correct record binding");
        equal("O'Reilly", bindings.get(1), "value parameterized");
        equal(null, bindings.get(6), "nullable original binding");
        equal(true, query[0].contains("nombre <=> ? AND descripcion <=> ? AND precio=?"), "concurrency predicate");
        equal(false, query[0].contains("O'Reilly"), "no input concatenated into SQL");
        Connection failedConnection = (Connection) Proxy.newProxyInstance(Connection.class.getClassLoader(),
                new Class<?>[]{Connection.class}, (proxy, method, values) -> {
                    if (method.getName().equals("prepareCall")) throw new java.sql.SQLException("Controlled failure");
                    return null;
                });
        boolean failed = false;
        try { new pe.edu.dao.DisponibilidadDAO(failedConnection).listarPorMedicoParaEdicion(42); }
        catch (java.sql.SQLException expected) { failed = true; }
        equal(true, failed, "schedule read failure is not an empty schedule");
        java.util.List<String> operations = new java.util.ArrayList<>();
        boolean[] failBatch = {false};
        PreparedStatement batch = (PreparedStatement) Proxy.newProxyInstance(PreparedStatement.class.getClassLoader(),
                new Class<?>[]{PreparedStatement.class}, (proxy, method, values) -> {
                    if (method.getName().equals("executeBatch")) {
                        if (failBatch[0]) throw new java.sql.SQLException("Controlled failure");
                        return new int[]{1};
                    }
                    return null;
                });
        Connection configConnection = (Connection) Proxy.newProxyInstance(Connection.class.getClassLoader(),
                new Class<?>[]{Connection.class}, (proxy, method, values) -> {
                    operations.add(method.getName());
                    if (method.getName().equals("getAutoCommit")) return true;
                    if (method.getName().equals("prepareStatement")) return batch;
                    return null;
                });
        new pe.edu.dao.ConfiguracionDAO(configConnection).actualizar(Map.of("nombreClinica", "Nombre"));
        equal(true, operations.contains("commit"), "configuration successful batch commits");
        operations.clear(); failBatch[0] = true; failed = false;
        try { new pe.edu.dao.ConfiguracionDAO(configConnection).actualizar(Map.of("nombreClinica", "Nombre")); }
        catch (IllegalStateException expected) { failed = true; }
        equal(true, failed, "configuration failure reaches controller");
        equal(true, operations.contains("rollback"), "configuration failed batch rolls back");
        equal(false, operations.contains("commit"), "configuration failed batch never commits");
        System.out.println("PASS: " + checks + " edit regression checks (no live database)");
    }
    private static void equal(Object expected, Object actual, String name) {
        if (!Objects.equals(expected, actual)) throw new AssertionError(name + ": expected " + expected + ", got " + actual);
        checks++;
    }
}
