package pe.edu.servlet.Soporte;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
@WebServlet(name="SoporteAdminPageServlet",urlPatterns="/admin/atencion-en-vivo")
public final class SoporteAdminPageServlet extends HttpServlet {
 @Override protected void doGet(HttpServletRequest q,HttpServletResponse p)throws IOException,ServletException {
  HttpSession s=q.getSession(false);
  if(s==null||!"ADMIN".equals(s.getAttribute("rol"))||!(s.getAttribute("idUsuario") instanceof Number)){p.sendError(403);return;}
  q.getRequestDispatcher("/admin/atencionEnVivo.jsp").forward(q,p);
 }
}