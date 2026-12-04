package pe.edu.servlet.Soporte;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.edu.dao.SoporteDAO;
import pe.edu.dao.SoporteDAO.Mensaje;
import pe.edu.dao.SoporteDAO.Ticket;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.Set;

@WebServlet(name = "SoporteApiServlet", urlPatterns = "/soporte/api/*")
public final class SoporteApiServlet extends HttpServlet {
    private final SoporteDAO dao = new SoporteDAO();

    @Override protected void doGet(HttpServletRequest q, HttpServletResponse p) throws IOException {
        HttpSession s = q.getSession(false);
        String role = role(s); long user = user(s), patient = patient(s); String path = q.getPathInfo();
        if ("/paciente/activo".equals(path)) {
            if (!"PACIENTE".equals(role) || patient < 1) { error(p,403,"Acceso no autorizado."); return; }
            try { json(p,200,"{\"ticket\":"+ticket(dao.activoPaciente(patient))+"}"); } catch(SQLException e){fail(p,e);} return;
        }
        if ("/admin/pendientes".equals(path)) {
            if (!"ADMIN".equals(role)) { error(p,403,"Acceso no autorizado."); return; }
            try { json(p,200,"{\"count\":"+dao.contarPendientes()+"}"); } catch(SQLException e){fail(p,e);} return;
        }
        if ("/admin/tickets".equals(path)) {
            if (!"ADMIN".equals(role)) { error(p,403,"Acceso no autorizado."); return; }
            String state=q.getParameter("estado");
            if(state!=null&&!Set.of("PENDIENTE","EN_ATENCION","CERRADO","CANCELADO").contains(state)){error(p,400,"Estado invalido.");return;}
            try { json(p,200,"{\"tickets\":["+String.join(",",dao.listar(state).stream().map(SoporteApiServlet::ticket).toList())+"]}"); } catch(SQLException e){fail(p,e);} return;
        }
        if(path!=null&&path.matches("/tickets/\\d+")){
            try { Ticket t=dao.obtener(id(path)); if(!participa(t,role,user,patient)){error(p,403,"Acceso al ticket denegado.");return;} json(p,200,ticket(t)); }
            catch(SQLException e){fail(p,e);} return;
        }
        if(path!=null&&path.matches("/tickets/\\d+/mensajes")){
            long tid=id(path);
            try { Ticket t=dao.obtener(tid); if(!participa(t,role,user,patient)){error(p,403,"Acceso a la conversacion denegado.");return;}
                long after=0; try{after=Math.max(0,Long.parseLong(q.getParameter("despues")));}catch(Exception ignored){}
                List<Mensaje> rows=dao.mensajes(tid,after);json(p,200,"{\"mensajes\":["+String.join(",",rows.stream().map(SoporteApiServlet::mensaje).toList())+"]}");
            }catch(SQLException e){fail(p,e);}return;
        }
        error(p,404,"Recurso no encontrado.");
    }

    @Override protected void doPost(HttpServletRequest q,HttpServletResponse p)throws IOException {
        q.setCharacterEncoding("UTF-8"); HttpSession s=q.getSession(false); String role=role(s);
        long user=user(s),patient=patient(s);String path=q.getPathInfo();
        try {
            if("/paciente/finalizar".equals(path)){
                if(!"PACIENTE".equals(role)||patient<1){error(p,403,"Acceso no autorizado.");return;}
                int finalizados=dao.finalizarPaciente(patient);
                json(p,200,"{\"ok\":true,\"finalizados\":"+finalizados+"}");return;
            }
            if("/tickets".equals(path)){
                if(!"PACIENTE".equals(role)||patient<1){error(p,403,"Inicia sesion como paciente para solicitar atencion humana.");return;}
                Ticket t=dao.crearPendiente(patient);json(p,200,"{\"ticket\":"+ticket(t)+"}");return;
            }
            if(path!=null&&path.matches("/tickets/\\d+/aceptar")){
                if(!"ADMIN".equals(role)){error(p,403,"Accion solo para administradores.");return;}
                if(!dao.aceptar(id(path),user)){error(p,409,"La solicitud ya fue atendida o no esta disponible.");return;}
                json(p,200,"{\"ok\":true,\"estado\":\"EN_ATENCION\"}");return;
            }
            if(path!=null&&path.matches("/tickets/\\d+/cancelar")){
                if(!"PACIENTE".equals(role)||patient<1){error(p,403,"Acceso no autorizado.");return;}
                if(!dao.cancelar(id(path),patient)){error(p,409,"La solicitud ya no esta pendiente o no te pertenece.");return;}
                json(p,200,"{\"ok\":true,\"estado\":\"CANCELADO\"}");return;
            }
            if(path!=null&&path.matches("/tickets/\\d+/cerrar")){
                if(!"ADMIN".equals(role)){error(p,403,"Accion solo para administradores.");return;}
                if(!dao.cerrar(id(path),user)){error(p,409,"Solo el administrador asignado puede cerrar una atencion activa.");return;}
                json(p,200,"{\"ok\":true,\"estado\":\"CERRADO\"}");return;
            }
            if(path!=null&&path.matches("/tickets/\\d+/mensajes")){
                long tid=id(path);Ticket t=dao.obtener(tid);
                if(!participa(t,role,user,patient)){error(p,403,"Acceso a la conversacion denegado.");return;}
                String text=q.getParameter("mensaje");
                if(text==null||text.isBlank()||text.length()>2000){error(p,400,"El mensaje debe tener entre 1 y 2000 caracteres.");return;}
                if(!Set.of("PACIENTE","ADMIN").contains(role)){error(p,403,"Acceso no autorizado.");return;}
                dao.agregarMensaje(tid,user,role,text.strip());json(p,201,"{\"ok\":true}");return;
            }
            error(p,404,"Recurso no encontrado.");
        }catch(SQLException e){
            if("DATABASE_UNAVAILABLE".equals(e.getMessage()))error(p,503,"Base de datos no disponible.");
            else if("TICKET_NOT_ACTIVE".equals(e.getMessage()))error(p,409,"El chat solo acepta mensajes durante la atencion.");
            else if("TICKET_NOT_FOUND".equals(e.getMessage()))error(p,404,"El ticket ya no existe.");
            else fail(p,e);
        }
    }
    private static boolean participa(Ticket t,String r,long u,long patient){return t!=null&&(("PACIENTE".equals(r)&&patient>0&&patient==t.pacienteId())||("ADMIN".equals(r)&&t.administradorId()!=null&&t.administradorId()==u));}
    private static String role(HttpSession s){return s!=null&&s.getAttribute("rol") instanceof String r?r:null;}
    private static long user(HttpSession s){return s!=null&&s.getAttribute("idUsuario") instanceof Number n?n.longValue():0;}
    private static long patient(HttpSession s){return s!=null&&s.getAttribute("idPaciente") instanceof Number n?n.longValue():0;}
    private static long id(String path){return Long.parseLong(path.split("/")[2]);}
    private static String ticket(Ticket t){return t==null?"null":"{\"id\":"+t.id()+",\"estado\":\""+t.estado()+"\",\"creado\":\""+t.creado()+"\",\"actualizado\":\""+t.actualizado()+"\"}";}
    private static String mensaje(Mensaje m){return "{\"id\":"+m.id()+",\"rol\":\""+m.rol()+"\",\"texto\":\""+esc(m.texto())+"\",\"creado\":\""+m.creado()+"\"}";}
    private static String esc(String s){if(s==null)return "";return s.replace("\\","\\\\").replace("\"","\\\"").replace("\r","\\r").replace("\n","\\n").replace("<","\\u003c").replace(">","\\u003e").replace("&","\\u0026");}
    private static void json(HttpServletResponse p,int status,String body)throws IOException{p.setStatus(status);p.setCharacterEncoding("UTF-8");p.setContentType("application/json;charset=UTF-8");p.setHeader("Cache-Control","no-store");p.getWriter().write(body);}
    private static void error(HttpServletResponse p,int status,String message)throws IOException{json(p,status,"{\"error\":\""+esc(message)+"\"}");}
    private void fail(HttpServletResponse p,SQLException e)throws IOException{getServletContext().log("Support operation failed",e);error(p,500,"No se pudo completar la operacion. Intentalo nuevamente.");}
}
