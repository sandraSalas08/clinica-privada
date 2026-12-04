package pe.edu.util;

import org.mindrot.jbcrypt.BCrypt;

/**
 * Utilidad centralizada para el manejo seguro de contrasenas.
 *
 * Antes de esta clase, las contrasenas se guardaban y comparaban en texto
 * plano (columna usuario.password con valores como "123456"). La libreria
 * jbcrypt:0.4 ya estaba declarada en el pom.xml pero nunca se usaba.
 *
 * Notas de compatibilidad importantes:
 *   - jbcrypt 0.4 (org.mindrot.jbcrypt.BCrypt) SOLO acepta hashes con
 *     revision "$2a$" o "$2$". Lanza IllegalArgumentException con
 *     cualquier otro prefijo (p.ej. "$2b$", que es el que generan por
 *     defecto versiones modernas de bcrypt en otros lenguajes). Por eso,
 *     si se generan hashes fuera de Java (scripts de migracion, etc.) hay
 *     que forzar el prefijo "$2a$".
 */
public final class PasswordUtil {

    private static final int COSTO = 12;

    private PasswordUtil() {
    }

    /** Genera un hash BCrypt nuevo para una contrasena en texto plano. */
    public static String hash(String passwordPlano) {
        return BCrypt.hashpw(passwordPlano, BCrypt.gensalt(COSTO));
    }

    /**
     * Verifica una contrasena en texto plano contra el valor almacenado.
     * Si el valor almacenado todavia no es un hash BCrypt (cuentas que no
     * hayan pasado por la migracion), compara como texto plano para no
     * dejar a nadie fuera del sistema; toda cuenta nueva o editada ya
     * queda siempre con hash gracias a {@link #hash}.
     */
    public static boolean verificar(String passwordPlano, String valorAlmacenado) {
        if (passwordPlano == null || valorAlmacenado == null) {
            return false;
        }
        if (!esHashBCrypt(valorAlmacenado)) {
            return valorAlmacenado.equals(passwordPlano);
        }
        try {
            return BCrypt.checkpw(passwordPlano, valorAlmacenado);
        } catch (IllegalArgumentException e) {
            return false;
        }
    }

    /** True si el valor ya tiene forma de hash BCrypt (no texto plano). */
    public static boolean esHashBCrypt(String valor) {
        return valor != null && (valor.startsWith("$2a$") || valor.startsWith("$2$"));
    }
}
