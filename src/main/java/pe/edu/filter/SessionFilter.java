package pe.edu.filter;

import java.io.IOException;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.util.Set;

@WebFilter(filterName = "SessionFilter", urlPatterns = {"/*"})
public class SessionFilter implements Filter {

    private static final Set<String> RUTAS_PUBLICAS = Set.of(
            "/",
            "/index.jsp",
            "/login.jsp",
            "/loginServlet",
            "/bootstrap.jsp",
            "/LogoutServlet",
            // El asistente institucional solo consulta información pública y
            // debe poder responder también a visitantes sin iniciar sesión.
            "/asistente/mensaje",
            "/asistente/contexto",
            // Consulta p\u00fablica de horarios ocupados usada por el formulario de reserva.
            "/horasOcupadas",
            // Agendar cita como invitado (sin sesion) y su pantalla de
            // confirmacion — antes NO estaban en esta lista, asi que el
            // filtro interceptaba el POST de un visitante real (sin sesion)
            // y lo mandaba a loginServlet antes de que PublicoServlet
            // llegara siquiera a ejecutarse. La cuenta nunca se creaba.
            "/publico/agendar",
            "/confirmacionCitaPublico.jsp",
            "/health/live",
            "/health/ready"
    );

    private static final Set<String> PREFIJOS_ESTATICOS = Set.of(
            "/css/", "/js/", "/assets/", "/fonts/", "/bootstrap/"
    );

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest  request  = (HttpServletRequest)  req;
        HttpServletResponse response = (HttpServletResponse) res;

        String contextPath  = request.getContextPath();
        String requestURI   = request.getRequestURI();
        String relativePath = requestURI.substring(contextPath.length());

        // ── Rutas públicas y estáticas → pasar directamente ──────────────
        if (esPublico(relativePath)) {
            chain.doFilter(request, response);
            return;
        }

        // Esto impide que el botón Atrás muestre páginas cacheadas tras el logout.
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma",        "no-cache");
        response.setDateHeader("Expires",   0);

        // ── Verificar sesión activa ───────────────────────────────────────
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("rol") == null) {
            response.sendRedirect(contextPath + "/loginServlet");
            return;
        }

        // ── Control de acceso por rol ─────────────────────────────────────
        String rol = (String) session.getAttribute("rol");

        // El farmaceutico ya no comparte pantallas bajo /admin/ (tiene las
        // suyas propias en /farmaceutico/) — este prefijo queda exclusivo
        // de Admin, sin excepciones.
        if (relativePath.startsWith("/admin/") && !"ADMIN".equals(rol)) {
            response.sendRedirect(contextPath + "/accesoDenegado.jsp");
            return;
        }

        if (relativePath.startsWith("/personalMedico/")
                && !"MEDICO".equals(rol) && !"PRACTICANTE".equals(rol)) {
            response.sendRedirect(contextPath + "/accesoDenegado.jsp");
            return;
        }

        if (relativePath.startsWith("/paciente/") && !"PACIENTE".equals(rol)) {
            response.sendRedirect(contextPath + "/accesoDenegado.jsp");
            return;
        }

        if (relativePath.startsWith("/recepcionista/")
                && !"RECEPCIONISTA".equals(rol) && !"ADMIN".equals(rol)) {
            response.sendRedirect(contextPath + "/accesoDenegado.jsp");
            return;
        }

        if (relativePath.startsWith("/farmaceutico/")
                && !"FARMACEUTICO".equals(rol) && !"ADMIN".equals(rol)) {
            response.sendRedirect(contextPath + "/accesoDenegado.jsp");
            return;
        }

        if (relativePath.startsWith("/enfermero/")
                && !"ENFERMERO".equals(rol) && !"ADMIN".equals(rol)) {
            response.sendRedirect(contextPath + "/accesoDenegado.jsp");
            return;
        }

        //
        chain.doFilter(request, response);
    }

    private boolean esPublico(String path) {
        if (RUTAS_PUBLICAS.contains(path)) return true;
        for (String prefijo : PREFIJOS_ESTATICOS) {
            if (path.startsWith(prefijo)) return true;
        }
        return false;
    }

    @Override public void init(FilterConfig cfg) {}
    @Override public void destroy() {}
}
