<%-- Asistente virtual pÃºblico de ClÃ­nica UPN --%>
<%
    String assistantCsrf = (String) session.getAttribute("assistantCsrf");
    if (assistantCsrf == null) {
        assistantCsrf = java.util.UUID.randomUUID().toString();
        session.setAttribute("assistantCsrf", assistantCsrf);
    }
%>
<section class="assistant-widget" id="assistantWidget" data-endpoint="${pageContext.request.contextPath}/asistente/mensaje"
         data-context-endpoint="${pageContext.request.contextPath}/asistente/contexto"
         data-context="${pageContext.request.contextPath}" data-support-endpoint="${pageContext.request.contextPath}/soporte/api" data-csrf="<%=assistantCsrf%>" data-private="${not empty sessionScope.idPaciente}">
    <div class="assistant-panel" id="assistantPanel" hidden aria-label="Asistente virtual">
        <header class="assistant-header">
            <div class="assistant-avatar" aria-hidden="true"><i class="bi bi-heart-pulse-fill"></i></div>
            <div class="assistant-heading">
                <strong>Asistente Cl&iacute;nica UPN</strong>
                <span><span class="assistant-status-dot"></span> <span id="assistantStatus">Disponible para orientarte</span></span>
            </div>
            <button class="assistant-icon-button" id="assistantClose" type="button" aria-label="Cerrar asistente">
                <i class="bi bi-x-lg" aria-hidden="true"></i>
            </button>
        </header>
        <div class="assistant-messages" id="assistantMessages" role="log" aria-live="polite" aria-relevant="additions text">
            <div class="assistant-message assistant-message-bot">
                Hola, soy el asistente virtual de Cl&iacute;nica UPN. Puedo orientarte sobre citas, especialidades, profesionales, telemedicina y servicios.
            </div>
        </div>
        <div class="assistant-quick-actions" id="assistantQuickActions" aria-label="Consultas frecuentes">
            <button type="button" data-message="Quiero agendar una cita">Agendar cita</button>
            <button type="button" data-message="&iquest;Qu&eacute; especialidades ofrecen?">Especialidades</button>
            <button type="button" data-message="&iquest;C&oacute;mo funciona la telemedicina?">Telemedicina</button>
            <button type="button" data-reset="true">Reiniciar</button>
            <% if (session.getAttribute("idPaciente") != null) { %>
                <button type="button" data-message="Quiero ver mis citas">Mis citas</button>
            <% } %>
        </div>
        <form class="assistant-composer" id="assistantForm">
            <label class="visually-hidden" for="assistantInput">Escribe tu consulta</label>
            <input id="assistantInput" name="mensaje" type="text" maxlength="500" autocomplete="off"
                   placeholder="Escribe tu consulta..." required>
            <button type="submit" id="assistantSend" aria-label="Enviar consulta">
                <i class="bi bi-arrow-up" aria-hidden="true"></i>
            </button>
        </form>
        <p class="assistant-disclaimer">Orientaci&oacute;n administrativa. No brinda diagn&oacute;sticos ni sustituye atenci&oacute;n m&eacute;dica. No compartas datos personales o cl&iacute;nicos.</p>
    </div>
    <button class="assistant-launcher" id="assistantLauncher" type="button" aria-expanded="false"
            aria-controls="assistantPanel" aria-label="Abrir asistente virtual">
        <span class="assistant-thought" aria-hidden="true">&iquest;Te ayudo?<small>Hablemos de tu cita</small></span>
        <svg class="assistant-mascot" viewBox="0 0 100 112" aria-hidden="true" focusable="false">
            <ellipse class="assistant-mascot-shadow" cx="50" cy="105" rx="27" ry="5" fill="#0d1f3c" opacity=".15"/>
            <g class="assistant-mascot-body" stroke="#0d1f3c" stroke-width="3" stroke-linecap="round" stroke-linejoin="round">
                <path d="M38 91v9m24-9v9"/>
                <path d="M31 101h13m12 0h13"/>
                <path d="M29 68l-9 15" stroke-width="9"/>
                <g class="assistant-mascot-hand">
                    <path d="M72 68l13-12 1-12" fill="none" stroke="#f0a830" stroke-width="9"/>
                    <path d="M81 43l1-7m5 7 3-7m-1 11 6-3"/>
                </g>
                <rect x="29" y="62" width="43" height="31" rx="12" fill="#fff"/>
                <path d="M48 71h7v5h5v7h-5v5h-7v-5h-5v-7h5z" fill="#f0a830" stroke="none"/>
                <path d="M50 18v-8"/>
                <circle cx="50" cy="8" r="4" fill="#f0a830"/>
                <rect x="15" y="33" width="8" height="17" rx="4" fill="#f0a830"/>
                <rect x="77" y="33" width="8" height="17" rx="4" fill="#f0a830"/>
                <rect x="21" y="20" width="58" height="44" rx="18" fill="#fff"/>
                <rect x="29" y="29" width="42" height="26" rx="11" fill="#0d1f3c" stroke="none"/>
                <g class="assistant-mascot-eyes" fill="#f0a830" stroke="none">
                    <ellipse cx="40" cy="39" rx="3" ry="4"/>
                    <ellipse cx="60" cy="39" rx="3" ry="4"/>
                </g>
                <path d="M44 47q6 5 12 0" fill="none" stroke="#fff" stroke-width="2"/>
            </g>
        </svg>
    </button>
</section>
<script src="${pageContext.request.contextPath}/js/asistente.js?v=10" defer></script>


