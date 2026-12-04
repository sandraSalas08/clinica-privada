(() => {
    'use strict';
    const modal = document.getElementById('modalMedicamento');
    if (!modal || modal.dataset.editBound) return;
    modal.dataset.editBound = '1';
    const form = modal.querySelector('form');
    const field = name => form.elements.namedItem(name);
    const save = form.querySelector('[type="submit"]');
    const message = document.createElement('div');
    message.className = 'alert alert-danger';
    message.setAttribute('role', 'alert');
    message.hidden = true;
    modal.querySelector('.modal-body').prepend(message);
    let controller, generation = 0, saving = false, original = '', version = '';
    const snapshot = () => JSON.stringify(['nombre', 'descripcion', 'precio'].map(n => field(n).value));
    const notify = text => {
        if (typeof avisoPersonalizado === 'function') avisoPersonalizado(text);
        else window.alert(text);
    };
    async function read(response) {
        if (response.redirected || !(response.headers.get('content-type') || '').includes('application/json')) {
            throw new Error('La sesión expiró o el servidor no pudo responder. Vuelve a iniciar sesión.');
        }
        const data = await response.json();
        if (!response.ok) throw new Error(data.error || 'No se pudo completar la operación.');
        return data;
    }
    // Delegation also covers rows detached/reinserted by DataTables pagination.
    document.addEventListener('click', async event => {
        const button = event.target instanceof Element ? event.target.closest('.btn-editar-med') : null;
        if (!button || saving) return;
        event.preventDefault();
        const current = ++generation;
        controller?.abort();
        controller = new AbortController();
        const pending = controller;
        const timeout = setTimeout(() => pending.abort(), 15000);
        button.disabled = true;
        button.setAttribute('aria-busy', 'true');
        const previousNodes = Array.from(button.childNodes);
        button.textContent = 'Cargando…';
        try {
            const url = new URL(form.action, location.href);
            url.searchParams.set('action', 'editar');
            url.searchParams.set('idMedicamento', button.dataset.id);
            const data = await read(await fetch(url, {signal: pending.signal, cache: 'no-store', headers: {Accept: 'application/json'}}));
            if (current !== generation) return;
            if (String(data.id) !== button.dataset.id) throw new Error('El registro recibido no corresponde a la selección.');
            field('action').value = 'actualizar';
            field('idMedicamento').value = data.id;
            field('nombre').value = data.nombre ?? '';
            field('descripcion').value = data.descripcion ?? '';
            field('precio').value = data.precio;
            version = data.version;
            message.hidden = true;
            document.getElementById('modalMedicamentoLabel').textContent = 'Editar Medicamento';
            mostrarCamposLote(false);
            original = snapshot();
            bootstrap.Modal.getOrCreateInstance(modal).show();
        } catch (error) {
            if (current === generation) notify(error.name === 'AbortError' ? 'La carga tardó demasiado. Intenta nuevamente.' : error.message);
        } finally {
            clearTimeout(timeout);
            button.disabled = false;
            button.removeAttribute('aria-busy');
            // Preserve the existing icon rather than rebuilding its markup.
            button.replaceChildren(...previousNodes);
        }
    });
    modal.addEventListener('hide.bs.modal', event => {
        if (saving) { event.preventDefault(); return; }
        if (field('action').value === 'actualizar' && original && snapshot() !== original &&
                !window.confirm('Hay cambios sin guardar. ¿Quieres descartarlos?')) event.preventDefault();
    });
    modal.addEventListener('show.bs.modal', () => {
        message.hidden = true;
        if (field('action').value !== 'actualizar') { ++generation; controller?.abort(); }
    });
    form.addEventListener('submit', async event => {
        if (field('action').value !== 'actualizar') return;
        event.preventDefault();
        if (saving || !form.reportValidity()) return;
        saving = true;
        save.disabled = true;
        form.setAttribute('aria-busy', 'true');
        message.hidden = true;
        const body = new URLSearchParams(new FormData(form));
        body.set('version', version);
        const saveController = new AbortController();
        const saveTimeout = setTimeout(() => saveController.abort(), 15000);
        try {
            await read(await fetch(form.action, {method: 'POST', headers: {Accept: 'application/json'}, body, signal: saveController.signal}));
            original = snapshot();
            // Existing list and stock totals are server rendered; reload authoritative values.
            location.assign(form.action + '?msg=actualizado');
        } catch (error) {
            message.textContent = error.name === 'AbortError' ? 'No se recibió confirmación. Consulta el registro antes de volver a guardar.' : error.message;
            message.hidden = false;
        } finally {
            clearTimeout(saveTimeout);
            saving = false;
            save.disabled = false;
            form.removeAttribute('aria-busy');
        }
    });
})();
