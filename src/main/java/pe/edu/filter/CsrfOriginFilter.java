package pe.edu.filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URI;
import java.net.URISyntaxException;
import java.util.Locale;
import java.util.concurrent.ConcurrentHashMap;
import java.util.Set;

/** Defensa CSRF de compatibilidad para todos los endpoints mutables. */
@WebFilter(filterName = "CsrfOriginFilter", urlPatterns = {"/*"})
public final class CsrfOriginFilter implements Filter {

    private static final Set<String> SAFE_METHODS = Set.of("GET", "HEAD", "OPTIONS");
    private static final String PUBLIC_ORIGIN = System.getenv("CLINICA_PUBLIC_ORIGIN");
    private static final ConcurrentHashMap<String, RateWindow> RATE_WINDOWS = new ConcurrentHashMap<>();
    private static final long RATE_WINDOW_MS = 60_000L;

    private static final class RateWindow {
        long startedAt;
        int requests;
        RateWindow(long startedAt) { this.startedAt = startedAt; }
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        String method = httpRequest.getMethod().toUpperCase(Locale.ROOT);

        int limite = limitePorRuta(httpRequest.getRequestURI().substring(httpRequest.getContextPath().length()));
        if (limite > 0 && !permitir(httpRequest.getRemoteAddr(), limite)) {
            httpResponse.setStatus(429);
            httpResponse.setHeader("Retry-After", "60");
            httpResponse.setHeader("Cache-Control", "no-store");
            httpResponse.setContentType("text/plain;charset=UTF-8");
            httpResponse.getWriter().write("Demasiadas solicitudes. Intenta de nuevo en un minuto.");
            return;
        }

        if (SAFE_METHODS.contains(method)) {
            chain.doFilter(request, response);
            return;
        }

        String fetchSite = httpRequest.getHeader("Sec-Fetch-Site");
        String source = httpRequest.getHeader("Origin");
        if (source == null || source.isBlank()) {
            source = extraerOrigen(httpRequest.getHeader("Referer"));
        }
        if (!permiteOrigen(fetchSite, source, httpRequest)) {
            rechazar(httpResponse);
            return;
        }

        chain.doFilter(request, response);
    }

    static boolean permiteOrigen(String fetchSite, String source, HttpServletRequest request) {
        if ("cross-site".equalsIgnoreCase(fetchSite) || "same-site".equalsIgnoreCase(fetchSite)) return false;
        if (source == null || source.isBlank()) return "same-origin".equalsIgnoreCase(fetchSite);
        return mismoOrigen(source, request);
    }

    private static int limitePorRuta(String path) {
        if ("/asistente/mensaje".equals(path)) return 30;
        if (path.startsWith("/soporte/api/")) return 120;
        if ("/consultaRuc".equals(path) || "/consultaDni".equals(path)) return 10;
        return 0;
    }

    private static boolean permitir(String remoteAddress, int limite) {
        long now = System.currentTimeMillis();
        String key = remoteAddress == null ? "unknown" : remoteAddress;
        if (RATE_WINDOWS.size() >= 10000) {
            RATE_WINDOWS.entrySet().removeIf(entry -> now - entry.getValue().startedAt > RATE_WINDOW_MS);
        }
        if (RATE_WINDOWS.size() >= 20000 && !RATE_WINDOWS.containsKey(key)) return false;
        RateWindow window = RATE_WINDOWS.computeIfAbsent(key, ignored -> new RateWindow(now));
        synchronized (window) {
            if (now - window.startedAt >= RATE_WINDOW_MS) {
                window.startedAt = now;
                window.requests = 0;
            }
            return ++window.requests <= limite;
        }
    }

    static boolean mismoOrigen(String source, HttpServletRequest request) {
        try {
            URI sourceUri = new URI(source);
            URI expected = PUBLIC_ORIGIN == null || PUBLIC_ORIGIN.isBlank()
                    ? new URI(request.getScheme(), null, request.getServerName(),
                            request.getServerPort(), null, null, null)
                    : new URI(PUBLIC_ORIGIN);
            if (!sourceUri.isAbsolute() || sourceUri.getHost() == null || sourceUri.getUserInfo() != null
                    || expected.getHost() == null) {
                return false;
            }
            return sourceUri.getScheme().equalsIgnoreCase(expected.getScheme())
                    && sourceUri.getHost().equalsIgnoreCase(expected.getHost())
                    && puertoEfectivo(sourceUri) == puertoEfectivo(expected);
        } catch (URISyntaxException | IllegalArgumentException e) {
            return false;
        }
    }

    private static String extraerOrigen(String referer) {
        if (referer == null || referer.isBlank()) return null;
        try {
            URI uri = new URI(referer);
            if (!uri.isAbsolute() || uri.getHost() == null || uri.getUserInfo() != null) return referer;
            return new URI(uri.getScheme(), null, uri.getHost(), uri.getPort(), null, null, null).toString();
        } catch (URISyntaxException e) {
            return referer;
        }
    }

    private static int puertoEfectivo(URI uri) {
        if (uri.getPort() >= 0) return uri.getPort();
        return "https".equalsIgnoreCase(uri.getScheme()) ? 443 : 80;
    }

    private static void rechazar(HttpServletResponse response) throws IOException {
        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
        response.setContentType("text/plain;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");
        response.getWriter().write("Solicitud rechazada.");
    }

    @Override public void init(FilterConfig config) {}
    @Override public void destroy() {}
}
