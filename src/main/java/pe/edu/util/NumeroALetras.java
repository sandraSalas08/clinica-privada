package pe.edu.util;

import java.math.BigDecimal;
import java.math.RoundingMode;

/** Convierte un monto en soles a su representacion en letras, tal como
 *  exige SUNAT en el campo de "Nota" del comprobante electronico
 *  (ej: "CUARENTA CON 00/100 SOLES"). */
public class NumeroALetras {

    private static final String[] UNIDADES = {
        "", "UNO", "DOS", "TRES", "CUATRO", "CINCO", "SEIS", "SIETE", "OCHO", "NUEVE",
        "DIEZ", "ONCE", "DOCE", "TRECE", "CATORCE", "QUINCE", "DIECISEIS", "DIECISIETE",
        "DIECIOCHO", "DIECINUEVE", "VEINTE"
    };
    private static final String[] DECENAS = {
        "", "", "VEINTI", "TREINTA", "CUARENTA", "CINCUENTA", "SESENTA", "SETENTA", "OCHENTA", "NOVENTA"
    };
    private static final String[] CENTENAS = {
        "", "CIENTO", "DOSCIENTOS", "TRESCIENTOS", "CUATROCIENTOS", "QUINIENTOS",
        "SEISCIENTOS", "SETECIENTOS", "OCHOCIENTOS", "NOVECIENTOS"
    };

    private NumeroALetras() {
    }

    public static String convertir(BigDecimal monto) {
        BigDecimal valor = monto.setScale(2, RoundingMode.HALF_UP);
        long entero = valor.longValue();
        int centavos = valor.subtract(BigDecimal.valueOf(entero)).movePointRight(2).intValue();

        String letras = (entero == 0) ? "CERO" : convertirEntero(entero);
        return letras + " CON " + String.format("%02d", centavos) + "/100 SOLES";
    }

    private static String convertirEntero(long n) {
        if (n == 100) return "CIEN";
        if (n < 1_000_000) return convertirMiles(n);
        if (n < 1_000_000_000L) {
            long millones = n / 1_000_000;
            long resto = n % 1_000_000;
            String prefijo = (millones == 1) ? "UN MILLON" : convertirMiles(millones) + " MILLONES";
            return resto == 0 ? prefijo : prefijo + " " + convertirMiles(resto);
        }
        return String.valueOf(n);
    }

    private static String convertirMiles(long n) {
        if (n < 1000) return convertirCentenas(n);
        long miles = n / 1000;
        long resto = n % 1000;
        String prefijo = (miles == 1) ? "MIL" : convertirCentenas(miles) + " MIL";
        return resto == 0 ? prefijo : prefijo + " " + convertirCentenas(resto);
    }

    private static String convertirCentenas(long n) {
        if (n == 0) return "";
        if (n == 100) return "CIEN";
        if (n < 21) return UNIDADES[(int) n];
        if (n < 100) {
            long d = n / 10, u = n % 10;
            if (d == 2) return u == 0 ? "VEINTE" : DECENAS[2] + UNIDADES[(int) u];
            return u == 0 ? DECENAS[(int) d] : DECENAS[(int) d] + " Y " + UNIDADES[(int) u];
        }
        long c = n / 100, resto = n % 100;
        return resto == 0 ? CENTENAS[(int) c] : CENTENAS[(int) c] + " " + convertirCentenas(resto);
    }
}
