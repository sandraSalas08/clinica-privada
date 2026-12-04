package pe.edu.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.util.Random;

/**
 * Genera datos de prueba realistas (nombres peruanos, DNI, email, telefono,
 * direccion) para llenar formularios rapido durante una demo. DNI y email se
 * verifican contra la tabla usuario para que nunca choquen con un registro
 * que ya exista.
 *
 * SOLO PARA DEMO/PRUEBAS — no usar como generador de datos en produccion.
 */
@WebServlet(name = "GenerarDatosPruebaServlet", urlPatterns = {"/generarDatosPrueba"})
public class GenerarDatosPruebaServlet extends HttpServlet {

    private static final String[] NOMBRES_M = {
        "Carlos", "Luis", "Jose", "Juan", "Miguel", "Jorge", "Pedro", "Manuel",
        "Cesar", "Diego", "Andres", "Fernando", "Ricardo", "Eduardo", "Mario",
        "Victor", "Alberto", "Gonzalo", "Renzo", "Martin"
    };
    private static final String[] NOMBRES_F = {
        "Maria", "Rosa", "Carmen", "Ana", "Luz", "Patricia", "Claudia", "Karina",
        "Vanessa", "Milagros", "Yesenia", "Pilar", "Gabriela", "Daniela",
        "Fiorella", "Lucia", "Andrea", "Sofia", "Camila", "Brenda"
    };
    private static final String[] APELLIDOS = {
        "Quispe", "Mamani", "Huaman", "Flores", "Rojas", "Torres", "Vargas",
        "Castillo", "Gonzales", "Rodriguez", "Ramos", "Chavez", "Cruz",
        "Salazar", "Paredes", "Medina", "Reyes", "Vega", "Aguilar", "Cardenas",
        "Espinoza", "Carrasco", "Zegarra", "Palacios"
    };
    private static final String[] VIAS = {"Av.", "Jr.", "Calle"};
    private static final String[] CALLES = {
        "Javier Prado", "Arequipa", "Brasil", "La Marina", "Salaverry",
        "Angamos", "Benavides", "Larco", "Petit Thouars", "Los Pinos",
        "Las Flores", "Los Olivos"
    };
    private static final String[] DISTRITOS = {
        "San Isidro", "Miraflores", "Surco", "La Molina", "San Borja",
        "Jesus Maria", "Lince", "Pueblo Libre", "San Miguel", "Barranco"
    };
    private static final String[] DOMINIOS_EMAIL = {"gmail.com", "hotmail.com", "outlook.com"};
    // {nombre, descripcion} — igual de coherentes que la data real de la clínica
    private static final String[][] MEDICAMENTOS = {
        {"Paracetamol 500mg", "Analgésico y antipirético"},
        {"Ibuprofeno 400mg", "Antiinflamatorio no esteroideo"},
        {"Amoxicilina 500mg", "Antibiótico penicilínico"},
        {"Omeprazol 20mg", "Inhibidor de bomba de protones"},
        {"Loratadina 10mg", "Antihistamínico"},
        {"Metformina 850mg", "Antidiabético oral"},
        {"Losartán 50mg", "Antihipertensivo"},
        {"Atorvastatina 20mg", "Hipolipemiante (estatina)"},
        {"Diclofenaco gel 1%", "Antiinflamatorio tópico"},
        {"Azitromicina 500mg", "Antibiótico macrólido"},
        {"Sulfato Ferroso 300mg", "Suplemento de hierro"},
        {"Melatonina 3mg", "Regulador del sueño"}
    };

    private final Random rnd = new Random();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("rol") == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        String tipo = request.getParameter("tipo"); // paciente | medico | administrador | medicamento

        if ("medicamento".equals(tipo)) {
            String[] elegido = MEDICAMENTOS[rnd.nextInt(MEDICAMENTOS.length)];
            String nombreMed = elegido[0] + " x" + (10 + rnd.nextInt(90));
            String descripcion = elegido[1];
            double precio = Math.round((5 + rnd.nextInt(46) + rnd.nextDouble()) * 100) / 100.0;
            int stock = 20 + rnd.nextInt(180);
            LocalDate vencimiento = LocalDate.now().plusMonths(6 + rnd.nextInt(18));

            String json = "{"
                    + "\"nombre\":\"" + esc(nombreMed) + "\","
                    + "\"descripcion\":\"" + esc(descripcion) + "\","
                    + "\"precio\":" + String.format("%.2f", precio) + ","
                    + "\"stock\":" + stock + ","
                    + "\"fechaVencimiento\":\"" + vencimiento + "\""
                    + "}";
            response.setContentType("application/json;charset=UTF-8");
            try (PrintWriter out = response.getWriter()) {
                out.print(json);
            }
            return;
        }

        boolean esMujer = rnd.nextBoolean();
        String nombre = (esMujer ? NOMBRES_F[rnd.nextInt(NOMBRES_F.length)] : NOMBRES_M[rnd.nextInt(NOMBRES_M.length)])
                + " " + APELLIDOS[rnd.nextInt(APELLIDOS.length)]
                + " " + APELLIDOS[rnd.nextInt(APELLIDOS.length)];

        String dni = null, email = null;

        try (Connection con = new pe.edu.conexion.Conexion().conecta()) {

            // Reintenta hasta encontrar un DNI y un email que no existan ya
            // en la tabla usuario (la unica con UNIQUE real es email, pero
            // chequeamos los dos para que tampoco se repita el DNI).
            for (int intento = 0; intento < 20; intento++) {
                String dniCandidato = String.valueOf(10_000_000 + rnd.nextInt(89_999_999));
                String emailCandidato = (nombre.split(" ")[0] + "." + nombre.split(" ")[1]
                        + (100 + rnd.nextInt(900))
                        + "@" + DOMINIOS_EMAIL[rnd.nextInt(DOMINIOS_EMAIL.length)]).toLowerCase();

                if (!existeEnUsuario(con, "dni", dniCandidato) && !existeEnUsuario(con, "email", emailCandidato)) {
                    dni = dniCandidato;
                    email = emailCandidato;
                    break;
                }
            }
            if (dni == null) {
                // Caso extremadamente improbable: no se encontro combinacion libre en 20 intentos
                response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                        "No se pudo generar un DNI/email único. Intenta de nuevo.");
                return;
            }

            String telefono = "9" + String.format("%08d", rnd.nextInt(100_000_000));
            String direccion = VIAS[rnd.nextInt(VIAS.length)] + " " + CALLES[rnd.nextInt(CALLES.length)]
                    + " " + (100 + rnd.nextInt(1900)) + ", " + DISTRITOS[rnd.nextInt(DISTRITOS.length)];

            StringBuilder json = new StringBuilder();
            json.append("{");
            json.append("\"nombre\":\"").append(esc(nombre)).append("\",");
            json.append("\"dni\":\"").append(dni).append("\",");
            json.append("\"email\":\"").append(email).append("\",");
            json.append("\"telefono\":\"").append(telefono).append("\",");
            json.append("\"password\":\"123456\"");

            if ("paciente".equals(tipo)) {
                LocalDate nacimiento = LocalDate.of(1960 + rnd.nextInt(45), 1 + rnd.nextInt(12), 1 + rnd.nextInt(28));
                json.append(",\"direccion\":\"").append(esc(direccion)).append("\"");
                json.append(",\"sexo\":\"").append(esMujer ? "F" : "M").append("\"");
                json.append(",\"fechaNacimiento\":\"").append(nacimiento).append("\"");
            } else if ("medico".equals(tipo)) {
                String tipoMed = rnd.nextBoolean() ? "DOCTOR" : "PRACTICANTE";
                String codigo = "UPN" + (100000 + rnd.nextInt(900000));
                int idEspecialidad = obtenerEspecialidadAleatoria(con);
                json.append(",\"tipo\":\"").append(tipoMed).append("\"");
                json.append(",\"codigoUniversitario\":\"").append(codigo).append("\"");
                json.append(",\"idEspecialidad\":").append(idEspecialidad);
            }

            json.append("}");

            response.setContentType("application/json;charset=UTF-8");
            try (PrintWriter out = response.getWriter()) {
                out.print(json);
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private boolean existeEnUsuario(Connection con, String columna, String valor) throws Exception {
        // columna viene fija desde este mismo metodo (no es input del usuario), por eso es seguro concatenarla
        String sql = "SELECT 1 FROM usuario WHERE " + columna + " = ? LIMIT 1";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, valor);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    private int obtenerEspecialidadAleatoria(Connection con) throws Exception {
        String sql = "SELECT idEspecialidad FROM especialidad ORDER BY RAND() LIMIT 1";
        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 1;
        }
    }

    private String esc(String s) {
        return s.replace("\"", "");
    }
}