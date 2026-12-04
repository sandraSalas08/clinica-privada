<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <%@ include file="/bootstrap.jsp" %>
        <title>Error — Clínica UPN</title>
    </head>
    <body style="background: linear-gradient(135deg, #0d1f3c 0%, #1a3a6b 100%); min-height: 100vh;">

        <div class="container d-flex align-items-center justify-content-center" style="min-height: 100vh;">
            <div class="text-center">

                <div style="width:100px; height:100px; border-radius:50%; background:rgba(196,136,10,.15); border:2px solid rgba(196,136,10,.3); display:inline-flex; align-items:center; justify-content:center; margin-bottom:2rem;">
                    <i class="bi bi-exclamation-triangle-fill" style="font-size:2.8rem; color:#f0a830;"></i>
                </div>

                <h1 class="mb-2" style="color:#fff; font-family:'DM Serif Display',serif; font-size:2.4rem;">Algo salió mal</h1>
                <p style="color:rgba(255,255,255,.6); max-width:420px; margin:0 auto 2rem;">
                    No pudimos completar la acción solicitada. Puedes volver a intentarlo o regresar al inicio.
                </p>

                <div class="d-flex gap-3 justify-content-center">
                    <a href="javascript:history.back()" class="btn btn-outline-light rounded-pill px-4">
                        <i class="bi bi-arrow-left me-1"></i>Volver
                    </a>
                    <a href="<%=request.getContextPath()%>/" class="btn btn-gold px-4">
                        <i class="bi bi-house-door me-1"></i>Ir al inicio
                    </a>
                </div>

                <div class="mt-5" style="color:rgba(255,255,255,.25);">
                    <small><i class="bi bi-hospital me-1"></i>Clínica UPN — Sistema de Gestión</small>
                </div>
            </div>
        </div>

    </body>
</html>
