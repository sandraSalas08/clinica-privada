(function () {
    'use strict';

    const widget = document.getElementById('assistantWidget');
    if (!widget) return;

    const panel = document.getElementById('assistantPanel');
    const launcher = document.getElementById('assistantLauncher');
    const close = document.getElementById('assistantClose');
    const messages = document.getElementById('assistantMessages');
    const form = document.getElementById('assistantForm');
    const input = document.getElementById('assistantInput');
    const send = document.getElementById('assistantSend');
    const quickActions = document.getElementById('assistantQuickActions');
    const status = document.getElementById('assistantStatus');
    let contextData = null;
    let contextRequest = null;
    let contextRequestSection = null;
    let contextGeneration = 0;
    let guidedFlow = null;
    let supportTicketId = null;
    let supportState = null;
    let supportLastMessage = 0;
    let supportPollBusy = false;

    function currentSection() {
        const path = window.location.pathname.slice(widget.dataset.context.length).toLowerCase();
        if (path === '' || path === '/' || path.endsWith('/index.jsp')) return 'inicio-publico';
        if (path.endsWith('/login.jsp') || path.endsWith('/loginservlet') || path.endsWith('/personal/login')) return 'login';
        if (path.endsWith('/citapacienteservlet') || path.endsWith('/paciente/homepaciente.jsp')) return 'paciente-agendar';
        if (path.endsWith('/paciente/miscitas') || path.endsWith('/paciente/miscitapaciente.jsp')) return 'paciente-mis-citas';
        if (path.endsWith('/paciente/perfil') || path.endsWith('/paciente/perfilpaciente.jsp') || path.endsWith('/paciente/editarperfil.jsp')) return 'paciente-perfil';
        if (path.endsWith('/paciente/misresultados') || path.endsWith('/paciente/misresultadospaciente.jsp')) return 'paciente-resultados';
        if (path.endsWith('/paciente/teleconsulta') || path.endsWith('/paciente/teleconsultapaciente.jsp')) return 'paciente-teleconsulta';
        if (path.startsWith('/paciente/')) return 'paciente-inicio';
        if (path.endsWith('/admin/dashboard') || path.endsWith('/admin/dashboardadmin.jsp') || path.endsWith('/admin/homeadmin')) return 'admin-dashboard';
        if (path.endsWith('/admin/citas') || path.endsWith('/admin/citasadmin.jsp')) return 'admin-citas';
        if (path.endsWith('/admin/gestionpacientes') || path.endsWith('/admin/pacienteaddeditadmin.jsp')) return 'admin-pacientes';
        if (path.endsWith('/admin/gestionmedicos') || path.endsWith('/admin/medicoaddedit.jsp')) return 'admin-medicos';
        if (path.startsWith('/admin/')) return 'admin-general';
        if (path.endsWith('/personalmedico/agenda') || path.endsWith('/personalmedico/agendamedico.jsp')) return 'medico-agenda';
        if (path.endsWith('/personalmedico/misnotas') || path.endsWith('/personalmedico/misnotas.jsp')) return 'medico-notas';
        if (path.endsWith('/personalmedico/teleconsulta') || path.endsWith('/personalmedico/telemedicinamedico.jsp')) return 'medico-teleconsulta';
        if (path.startsWith('/personalmedico/')) return 'medico-general';
        if (path.endsWith('/recepcionista/citas') || path.endsWith('/recepcionista/citasrecepcion.jsp')) return 'recepcionista-citas';
        if (path.endsWith('/recepcionista/pacientes') || path.endsWith('/recepcionista/pacienterecepcion.jsp')) return 'recepcionista-pacientes';
        if (path.startsWith('/recepcionista/')) return 'recepcionista-general';
        if (path.endsWith('/farmaceutico/medicamentos') || path.endsWith('/farmaceutico/medicamentos.jsp')) return 'farmaceutico-medicamentos';
        if (path.endsWith('/farmaceutico/ventas') || path.endsWith('/farmaceutico/ventas.jsp')) return 'farmaceutico-ventas';
        if (path.startsWith('/farmaceutico/')) return 'farmaceutico-general';
        if (path.endsWith('/enfermero/triaje') || path.endsWith('/enfermero/triajeenfermero.jsp')) return 'enfermero-triaje';
        if (path.endsWith('/enfermero/historial') || path.endsWith('/enfermero/historialenfermeria.jsp')) return 'enfermero-historial';
        if (path.startsWith('/enfermero/')) return 'enfermero-general';
        return 'general';
    }

    function contextActions(context) {
        const base = widget.dataset.context;
        const role = context && context.authenticated && context.user ? context.user.role : null;
        const section = context && context.section;
        if (role === 'PACIENTE' && section === 'paciente-mis-citas') return [
            {label: 'Consultar mis citas', message: 'Quiero ver mis citas'},
            {label: 'Agendar otra cita', message: 'Quiero agendar una cita'},
            {label: 'Mi perfil', url: base + '/paciente/perfil'}
        ];
        if (role === 'ADMIN' && section === 'admin-dashboard') return [
            {label: 'Explicar indicadores', message: '¿Qué significa este indicador?'},
            {label: 'Ver citas', url: base + '/admin/citas'},
            {label: 'Pacientes', url: base + '/admin/gestionPacientes'}
        ];
        if (role === 'PACIENTE' && section === 'paciente-agendar') return [
            {label: 'Ayuda con este paso', message: '¿Qué hago después?'},
            {label: 'Ver mis citas', message: 'Quiero ver mis citas'}
        ];
        if (role === 'PACIENTE') return [
            {label: 'Agendar como invitado', message: 'Quiero agendar una cita como invitado'},
            {label: 'Crear cuenta', message: 'Quiero crear una cuenta'},
            {label: 'Mis citas', message: 'Quiero ver mis citas'},
            {label: 'Perfil', url: base + '/paciente/perfil'},
            {label: 'Resultados', url: base + '/paciente/misResultados'}
        ];
        if (role === 'ADMIN') return [
            {label: 'Dashboard', url: base + '/admin/dashboard'},
            {label: 'Citas', url: base + '/admin/citas'},
            {label: 'Pacientes', url: base + '/admin/gestionPacientes'},
            {label: 'Médicos', url: base + '/admin/gestionMedicos'}
        ];
        if (role === 'MEDICO' || role === 'PRACTICANTE') return [
            {label: 'Mi agenda', url: base + '/personalMedico/agenda'},
            {label: 'Notas', url: base + '/personalMedico/misNotas'},
            {label: 'Teleconsulta', url: base + '/personalMedico/teleconsulta'}
        ];
        if (role === 'RECEPCIONISTA') return [
            {label: 'Citas', url: base + '/recepcionista/citas'},
            {label: 'Pacientes', url: base + '/recepcionista/pacientes'}
        ];
        if (role === 'FARMACEUTICO') return [
            {label: 'Medicamentos', url: base + '/farmaceutico/medicamentos'},
            {label: 'Ventas', url: base + '/farmaceutico/ventas'}
        ];
        if (role === 'ENFERMERO') return [
            {label: 'Triaje', url: base + '/enfermero/triaje'},
            {label: 'Historial', url: base + '/enfermero/historial'}
        ];
        return [
            {label: 'Agendar cita', message: 'Quiero agendar una cita'},
            {label: 'Especialidades', message: '¿Qué especialidades ofrecen?'},
            {label: 'Telemedicina', message: '¿Cómo funciona la telemedicina?'},
            {label: 'Ingresar', url: base + '/loginServlet'}
        ];
    }

    function updateQuickActions(context) {
        quickActions.replaceChildren();
        contextActions(context).forEach(function (item) {
            const button = document.createElement('button');
            button.type = 'button';
            button.textContent = item.label;
            if (item.message) button.dataset.message = item.message;
            if (item.url) button.dataset.url = item.url;
            quickActions.appendChild(button);
        });
    }

    function welcome(context) {
        if (!context || !context.authenticated || !context.user) {
            return 'Hola. Aún no has iniciado sesión. Puedo orientarte sobre los servicios públicos de la clínica y ayudarte a encontrar especialidades.';
        }
        const name = context.user.displayName ? context.user.displayName + ', ' : '';
        const role = ({PACIENTE: 'paciente', ADMIN: 'administrador', MEDICO: 'médico', PRACTICANTE: 'practicante', RECEPCIONISTA: 'recepcionista', FARMACEUTICO: 'farmacéutico', ENFERMERO: 'enfermero'})[context.user.role] || 'usuario';
        return 'Hola, ' + name + 'estás en tu cuenta de ' + role + '. Puedo orientarte según la sección actual y las opciones de tu portal.';
    }

    function applyContext(next) {
        const previous = contextData;
        const changed = previous && (previous.authenticated !== next.authenticated
                || (previous.user && next.user && previous.user.id !== next.user.id));
        contextData = next;
        if (changed) {
            guidedFlow = null;
            Array.from(messages.children).slice(1).forEach(function (item) { item.remove(); });
            sessionStorage.removeItem('assistantSuggestedSlot');
            window.assistantSuggestedSlot = null;
            addMessage(next.authenticated ? 'Cambió la cuenta activa. El contexto anterior se limpió.' : 'La sesión ya no está activa; ahora puedo responder solo como asistente público.', 'bot');
        }
        const initial = messages.querySelector('.assistant-message-bot');
        if (initial) initial.textContent = welcome(next);
        status.textContent = next.sectionLabel || 'Disponible para orientarte';
        updateQuickActions(next);
    }

    function refreshContext() {
        const section = currentSection();
        if (contextRequest && contextRequestSection === section) return contextRequest;
        const generation = ++contextGeneration;
        const url = widget.dataset.contextEndpoint + '?seccion=' + encodeURIComponent(section);
        contextRequestSection = section;
        contextRequest = fetch(url, {method: 'GET', credentials: 'same-origin', cache: 'no-store'})
            .then(function (response) {
                if (!response.ok) throw new Error('No se pudo verificar el contexto.');
                return response.json();
            })
            .then(function (data) {
                if (typeof data.authenticated !== 'boolean' || !Array.isArray(data.permissions)) throw new Error('Respuesta de contexto inválida.');
                if (data.authenticated && (!data.user || typeof data.user.id !== 'number'
                        || typeof data.user.displayName !== 'string' || typeof data.user.role !== 'string')) {
                    throw new Error('Invalid context identity.');
                }
                if (generation === contextGeneration) applyContext(data);
                return data;
            })
            .catch(function () {
                if (generation === contextGeneration && contextData && contextData.authenticated) {
                    Array.from(messages.children).slice(1).forEach(function (item) { item.remove(); });
                    sessionStorage.removeItem('assistantSuggestedSlot');
                    window.assistantSuggestedSlot = null;
                    const initial = messages.querySelector('.assistant-message-bot');
                    if (initial) initial.textContent = welcome(null);
                }
                if (generation === contextGeneration) {
                    contextData = null;
                    updateQuickActions(null);
                    status.textContent = 'Contexto no verificado';
                }
                return null;
            })
            .finally(function () {
                if (generation === contextGeneration) {
                    contextRequest = null;
                    contextRequestSection = null;
                }
            });
        return contextRequest;
    }

    function openPanel(open) {
        panel.hidden = !open;
        launcher.setAttribute('aria-expanded', String(open));
        launcher.setAttribute('aria-label', open ? 'Cerrar asistente virtual' : 'Abrir asistente virtual');
        if (open) input.focus();
    }

    function addMessage(text, kind) {
        const message = document.createElement('div');
        message.className = 'assistant-message ' + (kind === 'user' ? 'assistant-message-user' : 'assistant-message-bot');
        message.textContent = text;
        messages.appendChild(message);
        messages.scrollTop = messages.scrollHeight;
    }

    function addAction(action) {
        if (action === 'confirmHumanSupport') {
            addChoice('Sí, contactar', function () { ask('Sí, contactar'); });
            addChoice('No por ahora', function () { ask('No, cancelar'); });
            return;
        }
        if (action === 'confirmSelection') {
            addChoice('Sí, continuar con esta selección', function () { ask('Confirmo, continuar'); });
            addChoice('No, elegir otro horario', function () { ask('Quiero consultar otro horario'); });
            return;
        }
        if (action === 'continueBooking') {
            // selectedSlot is attached to the response and handled in ask().
            return;
        }
        const actions = {
            appointment: {label: 'Solicitar una cita', run: function () {
                if (widget.dataset.private === 'true') window.location.href = widget.dataset.context + '/CitaPacienteServlet';
                else window.iniciarReservaInvitado();
            }},
            specialties: {label: 'Ver especialidades', href: widget.dataset.private === 'true' ? widget.dataset.context + '/CitaPacienteServlet' : '#especialidades'},
            team: {label: 'Ver profesionales', href: widget.dataset.private === 'true' ? widget.dataset.context + '/CitaPacienteServlet' : '#equipo'},
            telemedicine: {label: 'Ver telemedicina', href: widget.dataset.private === 'true' ? widget.dataset.context + '/paciente/teleconsulta' : '#telemedicina'},
            contact: {label: 'Ver contacto', href: widget.dataset.private === 'true' ? widget.dataset.context + '/#contacto' : '#contacto'},
            login: {label: 'Ingresar a mi cuenta', href: widget.dataset.context + '/loginServlet'},
            appointments: {label: 'Abrir mis citas', href: widget.dataset.context + '/paciente/misCitas'},
            profile: {label: 'Abrir mi perfil', href: widget.dataset.context + '/paciente/perfil'},
            results: {label: 'Abrir mis resultados', href: widget.dataset.context + '/paciente/misResultados'}
        };
        const item = actions[action];
        if (!item) return;
        const wrapper = document.createElement('div');
        wrapper.className = 'assistant-message assistant-message-action';
        const button = document.createElement('button');
        button.type = 'button';
        button.textContent = item.label;
        button.addEventListener('click', function () {
            if (item.run) item.run();
            else window.location.href = item.href;
        });
        wrapper.appendChild(button);
        messages.appendChild(wrapper);
        messages.scrollTop = messages.scrollHeight;
    }

    function addChoice(label, run) {
        const wrapper = document.createElement('div');
        wrapper.className = 'assistant-message assistant-message-action';
        const button = document.createElement('button');
        button.type = 'button';
        button.textContent = label;
        button.addEventListener('click', run, {once: true});
        wrapper.appendChild(button);
        messages.appendChild(wrapper);
        messages.scrollTop = messages.scrollHeight;
    }

    function startGuidedFlow(type, slot) {
        guidedFlow = {type: type, step: 'nombres', data: {}, slot: slot || null};
        addMessage(type === 'booking'
            ? 'Seguimos aquí en el chat, sin abrir el formulario. Te pediré los datos para la reserva. Si aún no tienes cuenta, el sistema creará una al confirmar la cita. No escribas contraseñas aquí.'
            : 'Te guío para crear tu cuenta aquí. No escribas contraseñas: se generará una clave temporal que verás una sola vez al final. Los datos solo se enviarán después de tu confirmación.', 'bot');
        addMessage('Escribe tus nombres.', 'bot');
    }

    function guidedPrompt() {
        const prompts = {
            apellidos: 'Ahora escribe tus apellidos.',
            dni: 'Escribe tu DNI de 8 dígitos. Si ya tienes cuenta, inicia sesión para asociar la cita a tu perfil.',
            telefono: 'Escribe tu teléfono móvil de 9 dígitos.',
            email: 'Escribe tu correo o responde “omitir”.',
            pago: 'Elige el medio de pago: Efectivo, Tarjeta o Yape/Plin.'
        };
        addMessage(prompts[guidedFlow.step], 'bot');
        if (guidedFlow.step === 'pago') {
            ['Efectivo', 'Tarjeta', 'Yape/Plin'].forEach(function (method) {
                addChoice(method, function () { handleGuidedInput(method); });
            });
        }
    }

    async function submitGuidedFlow() {
        const flow = guidedFlow;
        const isBooking = flow.type === 'booking';
        const fields = new URLSearchParams(Object.assign({}, flow.data, {
            assistantFlow: '1', csrf: widget.dataset.csrf
        }));
        const url = widget.dataset.context + (isBooking ? '/publico/agendar' : '/publico/registro-chat');
        if (isBooking) {
            fields.set('idPersonalMedico', String(flow.slot.id));
            fields.set('fecha', flow.slot.date);
            fields.set('hora', flow.slot.time);
            fields.set('motivo', '');
        }
        send.disabled = true;
        const pending = document.createElement('div');
        pending.className = 'assistant-message assistant-message-bot';
        pending.setAttribute('role', 'status');
        pending.textContent = isBooking ? 'Comprobando el horario y guardando la reserva…' : 'Creando tu cuenta…';
        messages.appendChild(pending);
        messages.scrollTop = messages.scrollHeight;
        try {
            const response = await fetch(url, {
                method: 'POST', credentials: 'same-origin', cache: 'no-store',
                headers: {'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8', 'Accept': 'application/json'},
                body: fields.toString()
            });
            const result = await response.json();
            pending.remove();
            if (!response.ok || !result.ok) throw new Error(result.reply || 'No se pudo completar la operación.');
            addMessage(result.reply, 'bot');
            if (result.temporaryPassword) {
                addMessage('Clave temporal (solo se muestra ahora): ' + result.temporaryPassword + '. Usuario: tu DNI. Cópiala y cámbiala al iniciar sesión.', 'bot');
            }
            addAction('login');
            guidedFlow = null;
        } catch (error) {
            pending.remove();
            addMessage(error.message || 'No se pudo completar la operación. No se guardó una confirmación falsa.', 'bot');
            if (/inicia sesión|ya existe|registrad/i.test(error.message || '')) addAction('login');
            guidedFlow = null;
        } finally {
            send.disabled = false;
            input.focus();
        }
    }

    function handleGuidedInput(value) {
        if (!guidedFlow) return false;
        const flow = guidedFlow;
        const step = flow.step;
        const text = value.trim();
        const normalized = text.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();
        const sensitive = ['nombres', 'apellidos', 'dni', 'telefono', 'email'].includes(step);
        addMessage(sensitive ? 'Dato recibido.' : text, 'user');
        input.value = '';
        if (['cancelar', 'salir', 'no continuar'].includes(normalized)) {
            guidedFlow = null;
            addMessage('Proceso cancelado. No envié los datos al servidor.', 'bot');
            return true;
        }
        if (normalized === 'reiniciar conversacion' || normalized === 'empezar de nuevo') {
            guidedFlow = null;
            addMessage('Proceso detenido. No envié los datos al servidor.', 'bot');
            return true;
        }
        if (step === 'confirmar') {
            if (['si', 'confirmo', 'confirmar', 'de acuerdo'].includes(normalized)) submitGuidedFlow();
            else addMessage('No envié los datos. Responde “sí, confirmar” o “cancelar”.', 'bot');
            return true;
        }
        if (step === 'nombres' || step === 'apellidos') {
            if (text.length < 2 || text.length > 60 || /\d/.test(text)) { addMessage('Escribe un nombre válido, sin números.', 'bot'); return true; }
            flow.data[step] = text;
            flow.step = step === 'nombres' ? 'apellidos' : 'dni';
        } else if (step === 'dni') {
            if (!/^\d{8}$/.test(text)) { addMessage('El DNI debe tener exactamente 8 dígitos.', 'bot'); return true; }
            flow.data.dni = text;
            flow.step = 'telefono';
        } else if (step === 'telefono') {
            const phone = text.replace(/\s/g, '');
            if (!/^\d{9}$/.test(phone)) { addMessage('El teléfono debe tener 9 dígitos.', 'bot'); return true; }
            flow.data.telefono = phone;
            flow.step = 'email';
        } else if (step === 'email') {
            if (normalized !== 'omitir' && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(text)) { addMessage('Escribe un correo válido o responde “omitir”.', 'bot'); return true; }
            flow.data.email = normalized === 'omitir' ? '' : text;
            flow.step = flow.type === 'booking' ? 'pago' : 'confirmar';
        } else if (step === 'pago') {
            const method = normalized.includes('efectivo') ? 'Efectivo' : normalized.includes('tarjeta') ? 'Tarjeta' : (normalized.includes('yape') || normalized.includes('plin')) ? 'Yape/Plin' : null;
            if (!method) { addMessage('Elige Efectivo, Tarjeta o Yape/Plin.', 'bot'); guidedPrompt(); return true; }
            flow.data.metodoPago = method;
            flow.step = 'confirmar';
        }
        if (flow.step === 'confirmar') {
            let summary = 'Revisa los datos: ' + flow.data.nombres + ' ' + flow.data.apellidos + ', DNI terminado en ' + flow.data.dni.slice(-4) + ', teléfono terminado en ' + flow.data.telefono.slice(-3);
            if (flow.type === 'booking') summary += '. Cita con ' + flow.slot.name + ' (' + flow.slot.specialty + ') el ' + flow.slot.date + ' a las ' + flow.slot.time + ', pago ' + flow.data.metodoPago;
            addMessage(summary + '. ¿Confirmas el envío?', 'bot');
            addChoice('Sí, confirmar', function () { handleGuidedInput('sí'); });
            addChoice('Cancelar', function () { handleGuidedInput('cancelar'); });
            return true;
        }
        guidedPrompt();
        return true;
    }

    function addSlots(slots) {
        if (!Array.isArray(slots) || !slots.length) return;
        slots.forEach(function (slot, index) {
            const wrapper = document.createElement('div');
            wrapper.className = 'assistant-message assistant-message-action assistant-slot';
            const label = document.createElement('span');
            label.textContent = slot.date + ' · ' + slot.time + ' · ' + slot.name + ' (' + slot.specialty + ')';
            const button = document.createElement('button');
            button.type = 'button';
            button.textContent = 'Elegir este horario';
            button.addEventListener('click', function () {
                ask(['Quiero el primer horario', 'Quiero el segundo horario', 'Quiero el tercer horario', 'Quiero el cuarto horario'][index]);
            });
            wrapper.append(label, button);
            messages.appendChild(wrapper);
        });
        messages.scrollTop = messages.scrollHeight;
    }


    function supportUrl(suffix) { return widget.dataset.supportEndpoint + suffix; }
    let lastResetSupportTicketId = null;
    function resetSupportConversation(ticket) {
        const ticketId = Number(ticket.id);
        if (lastResetSupportTicketId === ticketId) return;
        lastResetSupportTicketId = ticketId;
        const welcomeMessage = messages.querySelector('.assistant-message-bot');
        Array.from(messages.children).forEach(function (item) { if (item !== welcomeMessage) item.remove(); });
        supportTicketId = null;
        supportState = null;
        supportLastMessage = 0;
        renderSupportState(null);
        addMessage(ticket.estado === 'CERRADO'
            ? 'La comunicación con el administrador se cerró. El chat se reinició; puedes escribir una nueva consulta cuando quieras.'
            : 'La solicitud de atención se canceló. El chat se reinició y puedes continuar con otra consulta.', 'bot');
    }
    async function refreshPatientSupport() {
        const path = supportTicketId ? '/tickets/' + supportTicketId : '/paciente/activo';
        const response = await fetch(supportUrl(path), {
            credentials: 'same-origin', cache: 'no-store', headers: {Accept: 'application/json'}
        });
        if (!response.ok || !(response.headers.get('Content-Type') || '').includes('application/json')) {
            throw new Error('No pude actualizar el estado del chat. Recarga la página e inténtalo de nuevo.');
        }
        const data = await response.json();
        const ticket = supportTicketId ? data : data.ticket;
        if (!ticket) {
            supportTicketId = null; supportState = null; supportLastMessage = 0;
            renderSupportState(null);
            return null;
        }
        if (ticket.estado === 'CERRADO' || ticket.estado === 'CANCELADO') {
            resetSupportConversation(ticket);
            return null;
        }
        if (supportTicketId !== Number(ticket.id)) supportLastMessage = 0;
        renderSupportState(ticket);
        return ticket;
    }
    function renderSupportState(ticket) {
        supportTicketId = ticket ? Number(ticket.id) : null; supportState = ticket ? ticket.estado : null;
        let box = messages.querySelector('[data-support-status]');
        if (!ticket) { if (box) box.remove(); return; }
        if (!box) { box=document.createElement('div');box.className='assistant-support-state';box.setAttribute('data-support-status','true');box.setAttribute('role','status');messages.appendChild(box); }
        box.replaceChildren();const label=document.createElement('span');label.textContent=ticket.estado==='PENDIENTE'?'Contactando con un administrador…':ticket.estado==='EN_ATENCION'?'Un administrador está atendiendo tu solicitud.':ticket.estado==='CERRADO'?'Comunicación cerrada. Puedes volver a solicitar atención.':'La solicitud fue cancelada.';box.appendChild(label);
        if(ticket.estado==='PENDIENTE'){const cancel=document.createElement('button');cancel.type='button';cancel.textContent='Cancelar solicitud';cancel.addEventListener('click',async function(){cancel.disabled=true;try{await supportPost('/tickets/'+ticket.id+'/cancelar');renderSupportState({id:ticket.id,estado:'CANCELADO'});}catch(e){cancel.disabled=false;addMessage(e.message,'bot');}});box.appendChild(cancel);}messages.scrollTop=messages.scrollHeight;
    }
    async function supportPost(path,fields){const r=await fetch(supportUrl(path),{method:'POST',credentials:'same-origin',headers:{'Content-Type':'application/x-www-form-urlencoded;charset=UTF-8'},body:new URLSearchParams(fields||{}).toString()});let d={};try{d=await r.json();}catch(_){}if(!r.ok)throw new Error(d.error||'No se pudo completar la solicitud.');return d;}
    async function pollSupport(){
        if(supportPollBusy||widget.dataset.private!=='true')return;
        supportPollBusy=true;
        try{
            let ticket;
            if(supportTicketId){
                const r=await fetch(supportUrl('/tickets/'+supportTicketId),{credentials:'same-origin',cache:'no-store'});
                if(r.status===403||r.status===404){supportTicketId=null;supportState=null;supportLastMessage=0;renderSupportState(null);return;}
                if(!r.ok)throw new Error();
                ticket=await r.json();
            }else{
                const r=await fetch(supportUrl('/paciente/activo'),{credentials:'same-origin',cache:'no-store'});
                if(!r.ok)throw new Error();ticket=(await r.json()).ticket;
            }
            if(!ticket){supportTicketId=null;supportState=null;supportLastMessage=0;renderSupportState(null);return;}
            const first=!supportTicketId;
            if(ticket.estado==='CERRADO'||ticket.estado==='CANCELADO'){
                resetSupportConversation(ticket);
                return;
            }
            renderSupportState(ticket);
            if(first)addMessage('Tienes una solicitud de atención humana pendiente o activa. Continuaré avisándote aquí.','bot');
            if(ticket.estado==='EN_ATENCION'){
                const r=await fetch(supportUrl('/tickets/'+ticket.id+'/mensajes?despues='+supportLastMessage),{credentials:'same-origin',cache:'no-store'});
                if(r.ok){const d=await r.json();(d.mensajes||[]).forEach(function(m){supportLastMessage=Math.max(supportLastMessage,Number(m.id));addMessage((m.rol==='ADMIN'?'Administrador: ':'Tú: ')+m.texto,m.rol==='PACIENTE'?'user':'bot');});}
            }
        }catch(_){ }finally{supportPollBusy=false;}
    }
    function restoreSupport(){if(widget.dataset.private==='true'){pollSupport();window.setInterval(pollSupport,3000);}}
    function finishSupportOnIndexExit(){
        if(widget.dataset.private!=='true'||currentSection()!=='inicio-publico')return;
        window.addEventListener('pagehide',function(){
            const url=supportUrl('/paciente/finalizar'),body=new URLSearchParams();
            if(!navigator.sendBeacon(url,body)){
                fetch(url,{method:'POST',credentials:'same-origin',keepalive:true,
                    headers:{'Content-Type':'application/x-www-form-urlencoded;charset=UTF-8'},body:body.toString()}).catch(function(){});
            }
        });
    }
    async function sendSupportMessage(value){try{await supportPost('/tickets/'+supportTicketId+'/mensajes',{mensaje:value});}catch(e){addMessage(e.message||'No se pudo enviar el mensaje.','bot');}pollSupport();}
    async function ask(question) {
        const value = question.trim();
        if (!value || send.disabled) return;
        if (guidedFlow) { handleGuidedInput(value); return; }
        if (widget.dataset.private === 'true') {
            send.disabled = true;
            try {
                const ticket = await refreshPatientSupport();
                if (ticket && ticket.estado === 'EN_ATENCION') {
                    input.value = '';
                    await supportPost('/tickets/' + ticket.id + '/mensajes', {mensaje: value});
                    await pollSupport();
                    send.disabled = false; input.focus(); return;
                }
                if (ticket && ticket.estado === 'PENDIENTE') {
                    addMessage(value, 'user'); input.value = '';
                    addMessage('Tu solicitud sigue pendiente. Te avisaré aquí cuando el administrador abra el chat.', 'bot');
                    send.disabled = false; input.focus(); return;
                }
            } catch (error) {
                addMessage(error.message || 'No pude conectar con el chat de soporte.', 'bot');
                if (!input.value) input.value = value;
                send.disabled = false; input.focus(); return;
            }
            send.disabled = false;
        }
        if (supportState === 'EN_ATENCION' && supportTicketId) { input.value=''; send.disabled=true; sendSupportMessage(value).finally(function(){send.disabled=false;input.focus();}); return; }
        const normalizedValue = value.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();
        if (contextData && !contextData.authenticated && /\b(crear|abrir|registrar|necesito)\b.*\b(cuenta|usuario)\b/.test(normalizedValue)) {
            startGuidedFlow('account', null);
            return;
        }
        addMessage(value, 'user');
        input.value = '';
        send.disabled = true;
        form.setAttribute('aria-busy', 'true');
        quickActions.querySelectorAll('button').forEach(function (button) { button.disabled = true; });
        const loading = document.createElement('div');
        loading.className = 'assistant-message assistant-message-bot';
        loading.setAttribute('role', 'status');
        loading.textContent = 'Consultando…';
        messages.appendChild(loading);
        messages.scrollTop = messages.scrollHeight;
        try {
            // Actualiza identidad y sección justo antes de la petición; el servidor
            // vuelve a validar la sesión y no confía en identidad enviada por el cliente.
            await refreshContext();
            const body = new URLSearchParams({mensaje: value, seccion: contextData && contextData.section ? contextData.section : currentSection()});
            const response = await fetch(widget.dataset.endpoint, {
                method: 'POST',
                headers: {'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'},
                body: body.toString(),
                credentials: 'same-origin'
            });
            let data;
            try { data = await response.json(); }
            catch (parseError) { throw new Error('El asistente devolvió una respuesta inválida. Inténtalo nuevamente.'); }
            if (!response.ok) throw new Error(typeof data.reply === 'string' ? data.reply : 'No se pudo procesar la consulta.');
            if (typeof data.reply !== 'string' || !data.reply.trim()) throw new Error('No recibimos una respuesta. Inténtalo nuevamente.');
            loading.remove();
            addMessage(data.reply, 'bot');
            addSlots(data.slots);
            if (data.action === 'continueBooking' && data.selectedSlot) {
                if (widget.dataset.private === 'true') {
                    sessionStorage.setItem('assistantSuggestedSlot', JSON.stringify(data.selectedSlot));
                    window.location.href = widget.dataset.context + '/CitaPacienteServlet';
                    return;
                }
                startGuidedFlow('booking', data.selectedSlot);
                return;
            }
            if (data.action === 'supportCreated' && data.ticketId) { supportLastMessage=0; renderSupportState({id:data.ticketId,estado:data.state||'PENDIENTE'}); pollSupport(); }
            if (data.action === 'createAccount') {
                startGuidedFlow('account', null);
                return;
            }
            addAction(data.action);
        } catch (error) {
            loading.remove();
            addMessage(error.message || 'No se pudo conectar con el asistente. Inténtalo de nuevo.', 'bot');
        } finally {
            send.disabled = false;
            form.removeAttribute('aria-busy');
            quickActions.querySelectorAll('button').forEach(function (button) { button.disabled = false; });
            input.focus();
        }
    }

    launcher.addEventListener('click', function () { openPanel(panel.hidden); });
    restoreSupport();
    finishSupportOnIndexExit();
    window.iniciarReservaInvitado = function () {
        openPanel(true);
        ask('Quiero agendar una cita como invitado');
    };
    close.addEventListener('click', function () { openPanel(false); launcher.focus(); });
    form.addEventListener('submit', function (event) {
        event.preventDefault();
        ask(input.value);
    });
    quickActions.addEventListener('click', function (event) {
        const reset = event.target.closest('button[data-reset]');
        if (reset) {
            Array.from(messages.children).slice(1).forEach(function (item) { item.remove(); });
            ask('Reiniciar conversación');
            return;
        }
        const button = event.target.closest('button[data-message]');
        if (button) ask(button.dataset.message);
        const link = event.target.closest('button[data-url]');
        if (link) window.location.assign(link.dataset.url);
    });

    function refreshAfterNavigation() {
        refreshContext();
    }
    window.addEventListener('popstate', refreshAfterNavigation);
    window.addEventListener('hashchange', refreshAfterNavigation);
    document.addEventListener('visibilitychange', function () {
        if (!document.hidden) refreshAfterNavigation();
    });
    ['pushState', 'replaceState'].forEach(function (method) {
        const original = history[method];
        history[method] = function () {
            const result = original.apply(this, arguments);
            refreshAfterNavigation();
            return result;
        };
    });
    document.addEventListener('keydown', function (event) {
        if (event.key === 'Escape' && !panel.hidden) openPanel(false);
    });
    refreshContext();
})();

