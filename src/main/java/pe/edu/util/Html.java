package pe.edu.util;

/**
 * Escape de HTML minimo para usar directamente en scriptlets JSP
 * (<%= Html.escape(valor) %>) sin depender de la libreria JSTL.
 *
 * El proyecto no escapaba en ningun lado la salida de datos que vienen del
 * usuario (diagnostico, tratamiento, observaciones, nombre, etc.), lo cual
 * permite XSS almacenado: si alguien guarda un valor con HTML/JavaScript,
 * ese contenido se ejecuta tal cual cuando otro usuario ve esa pantalla.
 *
 * Esta clase no resuelve el problema en todo el proyecto (haria falta
 * revisar mas de 50 JSPs), pero permite ir aplicando el escape de forma
 * incremental en los puntos de mayor riesgo (datos clinicos) sin agregar
 * ninguna dependencia nueva.
 */
public final class Html {

    private Html() {
    }

    public static String escape(String valor) {
        if (valor == null) {
            return "";
        }
        StringBuilder sb = new StringBuilder(valor.length());
        for (int i = 0; i < valor.length(); i++) {
            char c = valor.charAt(i);
            switch (c) {
                case '&':  sb.append("&amp;");  break;
                case '<':  sb.append("&lt;");   break;
                case '>':  sb.append("&gt;");   break;
                case '"':  sb.append("&quot;"); break;
                case '\'': sb.append("&#39;");  break;
                default:   sb.append(c);
            }
        }
        return sb.toString();
    }
}
