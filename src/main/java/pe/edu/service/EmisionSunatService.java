package pe.edu.service;

import java.math.BigDecimal;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import pe.edu.util.NumeroALetras;

/** Emite boletas/facturas electronicas ante SUNAT via APISUNAT
 *  (back.apisunat.com/personas/v1/sendBill), en base al JSON de ejemplo
 *  real generado desde el propio panel de la cuenta del cliente
 *  (Configuracion de Empresa -> Generador JSON).
 *
 *  El body que exige APISUNAT es un arbol UBL 2.1 bastante anidado y de
 *  forma variable (cantidad de items), asi que se arma con un pequeno
 *  serializador JSON propio en vez de traer una libreria completa solo
 *  para esto. */
public class EmisionSunatService {

    private static final String ENDPOINT = "https://back.apisunat.com/personas/v1/sendBill";
    private static final String ENDPOINT_PDF = "https://back.apisunat.com/documents/";
    private static final DateTimeFormatter FECHA_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd");
    private static final DateTimeFormatter HORA_FMT = DateTimeFormatter.ofPattern("HH:mm:ss");

    public static class DatosEmisor {
        public String ruc, razonSocial, direccion;
    }

    public static class ItemComprobante {
        public String descripcion;
        public BigDecimal cantidad;
        public BigDecimal precioUnitarioSinIgv;
        public BigDecimal precioUnitarioConIgv;
        public BigDecimal valorVenta;
        public BigDecimal igvItem;
    }

    public static class DatosComprobante {
        public String tipoComprobante; // "BOLETA" o "FACTURA"
        public String serie;
        public int numero;
        public String rucDniCliente;
        public String razonSocialCliente;
        public String direccionCliente;
        public BigDecimal subtotal;
        public BigDecimal igv;
        public BigDecimal total;
        public BigDecimal igvPorcentaje;
        public String descripcionItem;
    }

    public static class ResultadoEmision {
        public final boolean ok;
        public final String estado;
        public final String documentId;
        public final String mensaje;

        private ResultadoEmision(boolean ok, String estado, String documentId, String mensaje) {
            this.ok = ok;
            this.estado = estado;
            this.documentId = documentId;
            this.mensaje = mensaje;
        }

        static ResultadoEmision exito(String estado, String documentId) {
            return new ResultadoEmision(true, estado, documentId, null);
        }

        static ResultadoEmision error(String mensaje) {
            return new ResultadoEmision(false, "ERROR", null, mensaje);
        }
    }

    public ResultadoEmision emitir(DatosEmisor emisor, DatosComprobante comp, String personaId, String personaToken) {
        if (personaId == null || personaId.isBlank() || personaToken == null || personaToken.isBlank()) {
            return ResultadoEmision.error("No hay credenciales de APISUNAT configuradas (Configuración → Emisión de Comprobantes).");
        }

        try {
            boolean esFactura = "FACTURA".equalsIgnoreCase(comp.tipoComprobante);
            String tipoCode = esFactura ? "01" : "03";
            String numeroFmt = String.format("%08d", comp.numero);
            String correlativo = comp.serie + "-" + numeroFmt;
            String fileName = emisor.ruc + "-" + tipoCode + "-" + correlativo;

            LocalDateTime ahora = LocalDateTime.now();

            Map<String, Object> body = new LinkedHashMap<>();
            body.put("cbc:UBLVersionID", texto("2.1"));
            body.put("cbc:CustomizationID", texto("2.0"));
            body.put("cbc:ID", texto(correlativo));
            body.put("cbc:IssueDate", texto(ahora.format(FECHA_FMT)));
            body.put("cbc:IssueTime", texto(ahora.format(HORA_FMT)));
            body.put("cbc:InvoiceTypeCode", textoConAtributo(tipoCode, "listID", "0101"));

            Map<String, Object> nota = new LinkedHashMap<>();
            nota.put("_text", NumeroALetras.convertir(comp.total));
            nota.put("_attributes", mapa("languageLocaleID", "1000"));
            List<Object> notas = new ArrayList<>();
            notas.add(nota);
            body.put("cbc:Note", notas);

            body.put("cbc:DocumentCurrencyCode", texto("PEN"));
            body.put("cac:AccountingSupplierParty", partyEmisor(emisor));
            body.put("cac:AccountingCustomerParty", partyCliente(comp.rucDniCliente, comp.razonSocialCliente, comp.direccionCliente));
            body.put("cac:TaxTotal", taxTotal(comp.subtotal, comp.igv));
            body.put("cac:LegalMonetaryTotal", legalMonetaryTotal(comp.subtotal, comp.total));

            Map<String, Object> pago = new LinkedHashMap<>();
            pago.put("cbc:ID", texto("FormaPago"));
            pago.put("cbc:PaymentMeansID", texto("Contado"));
            List<Object> pagos = new ArrayList<>();
            pagos.add(pago);
            body.put("cac:PaymentTerms", pagos);

            List<Object> lineas = new ArrayList<>();
            lineas.add(invoiceLine(comp));
            body.put("cac:InvoiceLine", lineas);

            Map<String, Object> raiz = new LinkedHashMap<>();
            raiz.put("personaId", personaId);
            raiz.put("personaToken", personaToken);
            raiz.put("fileName", fileName);
            raiz.put("documentBody", body);

            String json = aJson(raiz);

            HttpClient client = HttpClient.newBuilder()
                    .connectTimeout(Duration.ofSeconds(8))
                    .build();
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(ENDPOINT))
                    .timeout(Duration.ofSeconds(15))
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(json))
                    .build();

            HttpResponse<String> response = client.send(request, HttpResponse.BodyHandlers.ofString());
            String respBody = response.body();

            if (response.statusCode() != 200) {
                String msg = extraerCampo(respBody, "message");
                if (msg == null) msg = extraerCampo(respBody, "mensaje");
                return ResultadoEmision.error(msg != null ? msg : "APISUNAT respondió con error (HTTP " + response.statusCode() + ").");
            }

            String estado = extraerCampo(respBody, "status");
            String documentId = extraerCampo(respBody, "documentId");
            if (estado == null) {
                return ResultadoEmision.error("APISUNAT no devolvió el estado del documento.");
            }
            return ResultadoEmision.exito(estado, documentId);

        } catch (java.net.http.HttpTimeoutException ex) {
            return ResultadoEmision.error("APISUNAT no respondió a tiempo. Intenta de nuevo.");
        } catch (Exception ex) {
            ex.printStackTrace();
            return ResultadoEmision.error("No se pudo conectar con APISUNAT.");
        }
    }

    /** Descarga la representacion impresa (PDF) oficial del comprobante ya
     *  emitido, generada por la propia APISUNAT — es un documento distinto
     *  al PDF que arma esta aplicacion con iTextPDF. Devuelve null si el
     *  documento aun no esta listo o si hubo algun error. */
    public byte[] obtenerPdf(String documentId, String fileName, String formato) {
        try {
            String url = ENDPOINT_PDF + documentId + "/getPDF/" + formato + "/" + fileName + ".pdf";
            HttpClient client = HttpClient.newBuilder()
                    .connectTimeout(Duration.ofSeconds(8))
                    .followRedirects(HttpClient.Redirect.NORMAL)
                    .build();
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(url))
                    .timeout(Duration.ofSeconds(15))
                    .GET()
                    .build();
            HttpResponse<byte[]> response = client.send(request, HttpResponse.BodyHandlers.ofByteArray());
            String contentType = response.headers().firstValue("Content-Type").orElse("");
            if (response.statusCode() != 200 || !contentType.toLowerCase().contains("pdf")) {
                return null;
            }
            return response.body();
        } catch (Exception ex) {
            ex.printStackTrace();
            return null;
        }
    }

    private Map<String, Object> partyEmisor(DatosEmisor emisor) {
        Map<String, Object> partyIdent = new LinkedHashMap<>();
        partyIdent.put("cbc:ID", textoConAtributo(emisor.ruc, "schemeID", "6"));

        Map<String, Object> direccionLinea = new LinkedHashMap<>();
        direccionLinea.put("cbc:Line", texto(emisor.direccion != null ? emisor.direccion : "-"));

        Map<String, Object> direccion = new LinkedHashMap<>();
        direccion.put("cbc:AddressTypeCode", texto("0000"));
        direccion.put("cac:AddressLine", direccionLinea);

        Map<String, Object> legal = new LinkedHashMap<>();
        legal.put("cbc:RegistrationName", texto(emisor.razonSocial));
        legal.put("cac:RegistrationAddress", direccion);

        Map<String, Object> party = new LinkedHashMap<>();
        party.put("cac:PartyIdentification", partyIdent);
        party.put("cac:PartyLegalEntity", legal);

        Map<String, Object> wrap = new LinkedHashMap<>();
        wrap.put("cac:Party", party);
        return wrap;
    }

    private Map<String, Object> partyCliente(String rucDni, String razonSocial, String direccion) {
        String schemeID = "6";
        String documento = rucDni != null ? rucDni : "";
        if (documento.length() == 8) {
            schemeID = "1";
        } else if (documento.length() != 11) {
            schemeID = "0";
        }

        Map<String, Object> partyIdent = new LinkedHashMap<>();
        partyIdent.put("cbc:ID", textoConAtributo(documento, "schemeID", schemeID));

        Map<String, Object> direccionLinea = new LinkedHashMap<>();
        direccionLinea.put("cbc:Line", texto(direccion != null && !direccion.isBlank() ? direccion : "-"));

        Map<String, Object> registrationAddress = new LinkedHashMap<>();
        registrationAddress.put("cac:AddressLine", direccionLinea);

        Map<String, Object> legal = new LinkedHashMap<>();
        legal.put("cbc:RegistrationName", texto(razonSocial != null && !razonSocial.isBlank() ? razonSocial : "Cliente Varios"));
        legal.put("cac:RegistrationAddress", registrationAddress);

        Map<String, Object> party = new LinkedHashMap<>();
        party.put("cac:PartyIdentification", partyIdent);
        party.put("cac:PartyLegalEntity", legal);

        Map<String, Object> wrap = new LinkedHashMap<>();
        wrap.put("cac:Party", party);
        return wrap;
    }

    private Map<String, Object> categoriaIgv(BigDecimal igvPorcentaje, boolean conPorcentaje) {
        Map<String, Object> scheme = new LinkedHashMap<>();
        scheme.put("cbc:ID", texto("1000"));
        scheme.put("cbc:Name", texto("IGV"));
        scheme.put("cbc:TaxTypeCode", texto("VAT"));

        Map<String, Object> categoria = new LinkedHashMap<>();
        if (conPorcentaje) {
            categoria.put("cbc:Percent", texto(igvPorcentaje));
            categoria.put("cbc:TaxExemptionReasonCode", texto("10"));
        }
        categoria.put("cac:TaxScheme", scheme);
        return categoria;
    }

    private Map<String, Object> taxTotal(BigDecimal subtotal, BigDecimal igv) {
        Map<String, Object> subCategoria = new LinkedHashMap<>();
        subCategoria.put("cbc:TaxableAmount", monto(subtotal));
        subCategoria.put("cbc:TaxAmount", monto(igv));
        subCategoria.put("cac:TaxCategory", categoriaIgv(null, false));

        List<Object> subs = new ArrayList<>();
        subs.add(subCategoria);

        Map<String, Object> total = new LinkedHashMap<>();
        total.put("cbc:TaxAmount", monto(igv));
        total.put("cac:TaxSubtotal", subs);
        return total;
    }

    private Map<String, Object> legalMonetaryTotal(BigDecimal subtotal, BigDecimal total) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("cbc:LineExtensionAmount", monto(subtotal));
        m.put("cbc:TaxInclusiveAmount", monto(total));
        m.put("cbc:PayableAmount", monto(total));
        return m;
    }

    private Map<String, Object> invoiceLine(DatosComprobante comp) {
        Map<String, Object> subCategoria = new LinkedHashMap<>();
        subCategoria.put("cbc:TaxableAmount", monto(comp.subtotal));
        subCategoria.put("cbc:TaxAmount", monto(comp.igv));
        subCategoria.put("cac:TaxCategory", categoriaIgv(comp.igvPorcentaje, true));

        List<Object> subs = new ArrayList<>();
        subs.add(subCategoria);

        Map<String, Object> taxTotal = new LinkedHashMap<>();
        taxTotal.put("cbc:TaxAmount", monto(comp.igv));
        taxTotal.put("cac:TaxSubtotal", subs);

        Map<String, Object> precioAlt = new LinkedHashMap<>();
        precioAlt.put("cbc:PriceAmount", monto(comp.total));
        precioAlt.put("cbc:PriceTypeCode", texto("01"));
        Map<String, Object> pricingRef = new LinkedHashMap<>();
        pricingRef.put("cac:AlternativeConditionPrice", precioAlt);

        Map<String, Object> item = new LinkedHashMap<>();
        item.put("cbc:Description", texto(comp.descripcionItem != null ? comp.descripcionItem : "Servicio"));

        Map<String, Object> precio = new LinkedHashMap<>();
        precio.put("cbc:PriceAmount", monto(comp.subtotal));

        boolean esProducto = comp.descripcionItem != null && comp.descripcionItem.startsWith("Venta");
        String unitCode = esProducto ? "NIU" : "ZZ";

        Map<String, Object> linea = new LinkedHashMap<>();
        linea.put("cbc:ID", texto(1));
        linea.put("cbc:InvoicedQuantity", textoConAtributo(1, "unitCode", unitCode));
        linea.put("cbc:LineExtensionAmount", monto(comp.subtotal));
        linea.put("cac:PricingReference", pricingRef);
        linea.put("cac:TaxTotal", taxTotal);
        linea.put("cac:Item", item);
        linea.put("cac:Price", precio);
        return linea;
    }

    private Map<String, Object> texto(Object valor) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("_text", valor);
        return m;
    }

    private Map<String, Object> textoConAtributo(Object valor, String atributo, String atributoValor) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("_attributes", mapa(atributo, atributoValor));
        m.put("_text", valor);
        return m;
    }

    private Map<String, Object> monto(BigDecimal valor) {
        return textoConAtributo(valor, "currencyID", "PEN");
    }

    private Map<String, Object> mapa(String clave, String valor) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put(clave, valor);
        return m;
    }

    /** Serializador JSON minimo (String/Number/Boolean/Map/List), suficiente
     *  para el arbol UBL de este servicio sin depender de Jackson/Gson. */
    @SuppressWarnings("unchecked")
    private String aJson(Object valor) {
        StringBuilder sb = new StringBuilder();
        escribirValor(valor, sb);
        return sb.toString();
    }

    @SuppressWarnings("unchecked")
    private void escribirValor(Object valor, StringBuilder sb) {
        if (valor == null) {
            sb.append("null");
        } else if (valor instanceof Map) {
            sb.append("{");
            boolean primero = true;
            for (Map.Entry<String, Object> e : ((Map<String, Object>) valor).entrySet()) {
                if (!primero) sb.append(",");
                primero = false;
                sb.append("\"").append(escapar(e.getKey())).append("\":");
                escribirValor(e.getValue(), sb);
            }
            sb.append("}");
        } else if (valor instanceof List) {
            sb.append("[");
            boolean primero = true;
            for (Object item : (List<Object>) valor) {
                if (!primero) sb.append(",");
                primero = false;
                escribirValor(item, sb);
            }
            sb.append("]");
        } else if (valor instanceof Number || valor instanceof Boolean) {
            if (valor instanceof BigDecimal) {
                sb.append(((BigDecimal) valor).stripTrailingZeros().toPlainString());
            } else {
                sb.append(valor.toString());
            }
        } else {
            sb.append("\"").append(escapar(valor.toString())).append("\"");
        }
    }

    private String escapar(String s) {
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }

    private String extraerCampo(String json, String campo) {
        if (json == null) return null;
        Matcher m = Pattern.compile("\"" + campo + "\"\\s*:\\s*\"([^\"]*)\"").matcher(json);
        if (m.find()) return m.group(1);
        return null;
    }
}
