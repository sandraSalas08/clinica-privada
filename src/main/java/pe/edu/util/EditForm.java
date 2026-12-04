package pe.edu.util;

import jakarta.servlet.http.HttpServletRequest;

/** Values are escaped at the HTML boundary; omitted parameters preserve stored values. */
public final class EditForm {
    private EditForm() { }
    public static String parameter(HttpServletRequest request, String name, String original) {
        String value = request.getParameter(name);
        return value == null ? original : value.trim();
    }
    public static String value(HttpServletRequest request, String name, Object original) {
        Object value = request.getAttribute("editError") != null && request.getParameter(name) != null
                ? request.getParameter(name) : original;
        return Html.escape(value == null ? "" : value.toString());
    }

    public static HttpServletRequest retry(HttpServletRequest request, String id, String message) {
        request.setAttribute("editError", message);
        return new jakarta.servlet.http.HttpServletRequestWrapper(request) {
            @Override public String getParameter(String name) {
                if ("action".equals(name)) return "editar";
                if ("id".equals(name) && id != null) return id;
                return super.getParameter(name);
            }
        };
    }
}
