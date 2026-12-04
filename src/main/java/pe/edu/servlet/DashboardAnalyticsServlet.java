package pe.edu.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.Map;
import pe.edu.conexion.Conexion;
import pe.edu.dao.DashboardAnalyticsDAO;
import pe.edu.util.JsonEscaper;

/** Datos agregados del panel BI, disponibles exclusivamente para administradores. */
@WebServlet(name="DashboardAnalyticsServlet",urlPatterns="/admin/dashboardAnalytics")
public class DashboardAnalyticsServlet extends HttpServlet {
    @Override protected void doGet(HttpServletRequest req,HttpServletResponse resp)throws ServletException,IOException{
        HttpSession session=req.getSession(false);
        if(session==null||!"ADMIN".equals(session.getAttribute("rol"))){resp.sendError(HttpServletResponse.SC_FORBIDDEN);return;}
        LocalDate hoy=LocalDate.now(), desde, hasta; Integer especialidad=null;
        try{
            String d=req.getParameter("desde"),h=req.getParameter("hasta"),e=req.getParameter("especialidad");
            desde=(d==null||d.isBlank())?hoy.minusDays(29):LocalDate.parse(d);
            hasta=(h==null||h.isBlank())?hoy:LocalDate.parse(h);
            if(desde.isAfter(hasta)||ChronoUnit.DAYS.between(desde,hasta)>366)throw new IllegalArgumentException("Rango de fechas inválido (máximo 367 días).");
            if(e!=null&&!e.isBlank()){especialidad=Integer.valueOf(e);if(especialidad<1)throw new IllegalArgumentException("Especialidad inválida.");}
        }catch(RuntimeException ex){resp.sendError(HttpServletResponse.SC_BAD_REQUEST,"Filtros inválidos.");return;}
        resp.setCharacterEncoding("UTF-8");resp.setContentType("application/json;charset=UTF-8");
        try(Connection con=new Conexion().conecta()){
            if(con==null){resp.sendError(HttpServletResponse.SC_SERVICE_UNAVAILABLE,"Base de datos no disponible.");return;}
            DashboardAnalyticsDAO dao=new DashboardAnalyticsDAO(con);
            StringBuilder json=new StringBuilder(2048).append('{');
            Map<String,Object> rango=dao.rangoDatos(especialidad);
            json.append("\"rangoDatos\":{");
            field(json,"desde",rango.get("desde")==null?"":rango.get("desde").toString()).append(',');
            field(json,"hasta",rango.get("hasta")==null?"":rango.get("hasta").toString()).append(',');
            json.append("\"total\":").append(rango.get("total")).append("},");
            field(json,"desde",desde.toString()).append(',');field(json,"hasta",hasta.toString()).append(',');
            json.append("\"kpis\":");object(json,dao.kpis(desde,hasta,especialidad));json.append(',');
            json.append("\"evolucion\":");rows(json,dao.evolucion(desde,hasta,especialidad));json.append(',');
            json.append("\"estados\":");rows(json,dao.estados(desde,hasta,especialidad));json.append(',');
            json.append("\"especialidades\":");rows(json,dao.especialidades(desde,hasta,especialidad));json.append(',');
            json.append("\"medicos\":");rows(json,dao.medicos(desde,hasta,especialidad));json.append(',');
            json.append("\"demandaHora\":");rows(json,dao.demandaPorHora(desde,hasta,especialidad));json.append(',');
            json.append("\"catalogoEspecialidades\":[");List<Map<String,Object>> cat=dao.catalogoEspecialidades();
            for(int i=0;i<cat.size();i++){if(i>0)json.append(',');Map<String,Object> m=cat.get(i);json.append("{\"id\":").append(m.get("id")).append(',');field(json,"nombre",String.valueOf(m.get("nombre"))).append('}');}
            json.append("]}");resp.getWriter().write(json.toString());
        }catch(Exception ex){getServletContext().log("Error al generar analíticas del dashboard",ex);if(!resp.isCommitted())resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,"No se pudieron cargar las métricas.");}
    }
    private static StringBuilder field(StringBuilder b,String k,String v){return b.append('"').append(k).append("\":\"").append(JsonEscaper.escape(v)).append('"');}
    private static void object(StringBuilder b,Map<String,Object> map){b.append('{');int i=0;for(Map.Entry<String,Object> e:map.entrySet()){if(i++>0)b.append(',');b.append('"').append(e.getKey()).append("\":").append(e.getValue());}b.append('}');}
    private static void rows(StringBuilder b,List<Map<String,Object>> rows){b.append('[');for(int i=0;i<rows.size();i++){if(i>0)b.append(',');Map<String,Object> row=rows.get(i);b.append('{');field(b,"etiqueta",String.valueOf(row.get("etiqueta"))).append(',').append("\"valor\":").append(row.get("valor")).append('}');}b.append(']');}
}
