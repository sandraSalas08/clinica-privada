package pe.edu.filter;

import jakarta.servlet.http.HttpServletRequest;
import java.lang.reflect.Proxy;
import pe.edu.util.Html;
import pe.edu.util.JsonEscaper;

/** Dependency-free regression checks for core output/origin security helpers. */
public final class SecurityRegressionChecks {
    private SecurityRegressionChecks() {}

    public static void main(String[] args) {
        check("&lt;script&gt;alert(&#39;x&#39;)&lt;/script&gt;&amp;&quot;",
                Html.escape("<script>alert('x')</script>&\""),
                "HTML text escaping");
        check(true, sameOrigin("http://localhost:8080"), "same origin accepted");
        check(false, sameOrigin("http://localhost.evil:8080"), "lookalike host rejected");
        check(false, sameOrigin("http://localhost:8081"), "different port rejected");
        check(false, sameOrigin("javascript:alert(1)"), "non-HTTP origin rejected");
        check(false, CsrfOriginFilter.permiteOrigen("cross-site", "http://localhost:8080", mockRequest()),
                "cross-site mutation rejected");
        check(false, CsrfOriginFilter.permiteOrigen(null, null, mockRequest()),
                "mutation without browser origin metadata rejected");
        check(true, CsrfOriginFilter.permiteOrigen("same-origin", null, mockRequest()),
                "same-origin fetch metadata accepted");
        check("a\\n\\t\\\"\\\\", JsonEscaper.escape("a\n\t\"\\"), "JSON control-character escaping");
        System.out.println("PASS: 9 security regression checks");
    }

    private static boolean sameOrigin(String origin) {
        return CsrfOriginFilter.mismoOrigen(origin, mockRequest());
    }

    private static HttpServletRequest mockRequest() {
        return (HttpServletRequest) Proxy.newProxyInstance(
                HttpServletRequest.class.getClassLoader(), new Class<?>[]{HttpServletRequest.class},
                (proxy, method, args) -> switch (method.getName()) {
                    case "getScheme" -> "http";
                    case "getServerName" -> "localhost";
                    case "getServerPort" -> 8080;
                    default -> defaultValue(method.getReturnType());
                });
    }

    private static Object defaultValue(Class<?> type) {
        if (!type.isPrimitive()) return null;
        if (type == boolean.class) return false;
        if (type == char.class) return '\0';
        if (type == byte.class) return (byte) 0;
        if (type == short.class) return (short) 0;
        if (type == int.class) return 0;
        if (type == long.class) return 0L;
        if (type == float.class) return 0f;
        if (type == double.class) return 0d;
        return null;
    }

    private static void check(Object expected, Object actual, String description) {
        if (!expected.equals(actual)) {
            throw new AssertionError(description + ": expected=" + expected + ", actual=" + actual);
        }
    }
}
