package pe.edu.service;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Consulta RUC gratuita via decolecta.com (api.decolecta.com/v1/sunat/ruc),
 *  la migracion oficial de apis.net.pe. El token se guarda en Configuracion
 *  (clave "apiRucToken"), no en el codigo — cada instalacion usa el suyo
 *  propio (registro gratuito en https://decolecta.com/profile).
 *
 *  No se agrego ninguna libreria nueva de JSON solo para esto: la
 *  respuesta es plana y con forma fija, asi que se extraen los 2-3 campos
 *  que interesan con una regex simple en vez de traer Jackson/Gson por
 *  una sola llamada. */
public class ConsultaRucService {

    private static final String ENDPOINT = "https://api.decolecta.com/v1/sunat/ruc";
    private static final String ENDPOINT_DNI = "https://api.decolecta.com/v1/reniec/dni";
    private static final Pattern RUC_RGX = Pattern.compile("\\d{11}");
    private static final Pattern DNI_RGX = Pattern.compile("\\d{8}");

    public static class ResultadoRuc {
        public final boolean ok;
        public final String razonSocial;
        public final String estado;
        public final String direccion;
        public final String mensaje;

        private ResultadoRuc(boolean ok, String razonSocial, String estado, String direccion, String mensaje) {
            this.ok = ok;
            this.razonSocial = razonSocial;
            this.estado = estado;
            this.direccion = direccion;
            this.mensaje = mensaje;
        }

        static ResultadoRuc exito(String razonSocial, String estado, String direccion) {
            return new ResultadoRuc(true, razonSocial, estado, direccion, null);
        }

        static ResultadoRuc error(String mensaje) {
            return new ResultadoRuc(false, null, null, null, mensaje);
        }
    }

    /** Consulta un RUC de 11 digitos. No lanza excepcion: cualquier
     *  problema (token vacio, RUC invalido, error de red, RUC no
     *  encontrado) vuelve como ResultadoRuc.ok=false con un mensaje. */
    public ResultadoRuc consultar(String ruc, String token) {
        if (ruc == null || !RUC_RGX.matcher(ruc).matches()) {
            return ResultadoRuc.error("El RUC debe tener 11 dígitos numéricos.");
        }
        if (token == null || token.isBlank()) {
            return ResultadoRuc.error("No hay un token de decolecta.com configurado (Configuración → Consulta de RUC).");
        }

        try {
            HttpClient client = HttpClient.newBuilder()
                    .connectTimeout(Duration.ofSeconds(6))
                    .build();
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(ENDPOINT + "?numero=" + ruc))
                    .timeout(Duration.ofSeconds(8))
                    .header("Content-Type", "application/json")
                    .header("Authorization", "Bearer " + token.trim())
                    .GET()
                    .build();

            HttpResponse<String> response = client.send(request, HttpResponse.BodyHandlers.ofString());
            String body = response.body();

            if (response.statusCode() != 200) {
                String msg = extraerCampo(body, "message");
                return ResultadoRuc.error(msg != null ? msg : "decolecta.com respondió con error (HTTP " + response.statusCode() + ").");
            }

            String razonSocial = extraerCampo(body, "razon_social");
            if (razonSocial == null || razonSocial.isBlank()) {
                String msg = extraerCampo(body, "message");
                return ResultadoRuc.error(msg != null ? msg : "No se encontró el RUC en SUNAT.");
            }

            String estado = extraerCampo(body, "estado");
            String direccion = extraerCampo(body, "direccion");
            return ResultadoRuc.exito(razonSocial, estado, direccion);

        } catch (java.net.http.HttpTimeoutException ex) {
            return ResultadoRuc.error("decolecta.com no respondió a tiempo. Intenta de nuevo.");
        } catch (Exception ex) {
            ex.printStackTrace();
            return ResultadoRuc.error("No se pudo conectar con decolecta.com.");
        }
    }

    /** Consulta un DNI de 8 digitos en RENIEC. Reutiliza ResultadoRuc: aqui
     *  "razonSocial" guarda el nombre completo de la persona y "direccion"
     *  suele venir vacia (RENIEC no la expone por este medio), asi que el
     *  usuario la puede completar a mano si hace falta. */
    public ResultadoRuc consultarDni(String dni, String token) {
        if (dni == null || !DNI_RGX.matcher(dni).matches()) {
            return ResultadoRuc.error("El DNI debe tener 8 dígitos numéricos.");
        }
        if (token == null || token.isBlank()) {
            return ResultadoRuc.error("No hay un token de decolecta.com configurado (Configuración → Consulta de RUC).");
        }

        try {
            HttpClient client = HttpClient.newBuilder()
                    .connectTimeout(Duration.ofSeconds(6))
                    .build();
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(ENDPOINT_DNI + "?numero=" + dni))
                    .timeout(Duration.ofSeconds(8))
                    .header("Content-Type", "application/json")
                    .header("Authorization", "Bearer " + token.trim())
                    .GET()
                    .build();

            HttpResponse<String> response = client.send(request, HttpResponse.BodyHandlers.ofString());
            String body = response.body();

            if (response.statusCode() != 200) {
                String msg = extraerCampo(body, "message");
                return ResultadoRuc.error(msg != null ? msg : "decolecta.com respondió con error (HTTP " + response.statusCode() + ").");
            }

            String nombreCompleto = extraerCampo(body, "full_name");
            if (nombreCompleto == null || nombreCompleto.isBlank()) {
                String msg = extraerCampo(body, "message");
                return ResultadoRuc.error(msg != null ? msg : "No se encontró el DNI en RENIEC.");
            }

            return ResultadoRuc.exito(nombreCompleto, null, null);

        } catch (java.net.http.HttpTimeoutException ex) {
            return ResultadoRuc.error("decolecta.com no respondió a tiempo. Intenta de nuevo.");
        } catch (Exception ex) {
            ex.printStackTrace();
            return ResultadoRuc.error("No se pudo conectar con decolecta.com.");
        }
    }

    /** Extrae "campo":"valor" o "campo":valor (booleano/numero) de un JSON
     *  plano, sin necesidad de una libreria de parseo completa. */
    private String extraerCampo(String json, String campo) {
        if (json == null) return null;
        Matcher m = Pattern.compile("\"" + campo + "\"\\s*:\\s*\"([^\"]*)\"").matcher(json);
        if (m.find()) return m.group(1);
        m = Pattern.compile("\"" + campo + "\"\\s*:\\s*(true|false)").matcher(json);
        if (m.find()) return m.group(1);
        return null;
    }
}
