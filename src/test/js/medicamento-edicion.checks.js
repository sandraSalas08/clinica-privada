/* Deterministic DOM/fetch doubles. These checks do not replace browser or MySQL integration tests. */
export async function runMedicineEditChecks(sourceModuleUrl) {
    let checks = 0;
    const check = (condition, label) => { if (!condition) throw new Error(label); checks++; };
    let fixtureNumber = 0;
    const fixture = async () => {
        class Element {
            constructor() { this.dataset = {}; this.handlers = {}; this.childNodes = []; this.disabled = false; }
            addEventListener(type, fn) { this.handlers[type] = fn; }
            setAttribute() {}
            removeAttribute() {}
            prepend(child) { this.message = child; }
            closest() { return this; }
            replaceChildren(...children) { this.childNodes = children; }
        }
        const fields = Object.fromEntries(['action', 'idMedicamento', 'nombre', 'descripcion', 'precio'].map(name => [name, {value: ''}]));
        fields.action.value = 'insertar';
        const modal = new Element(), form = new Element(), save = new Element(), body = new Element(), title = new Element();
        form.action = 'http://localhost/admin/farmacia';
        form.elements = {namedItem: name => fields[name]};
        form.querySelector = () => save;
        form.reportValidity = () => true;
        modal.querySelector = selector => selector === 'form' ? form : body;
        const document = new Element();
        document.getElementById = id => id === 'modalMedicamento' ? modal : title;
        document.createElement = () => new Element();
        const notes = [], destinations = [];
        const window = {alert: text => notes.push(text), confirm: () => false};
        const location = {href: 'http://localhost/admin/farmacia', assign: url => destinations.push(url)};
        let shows = 0, fetchImpl;
        const bootstrap = {Modal: {getOrCreateInstance: () => ({show: () => { shows++; modal.handlers['show.bs.modal']?.({}); }})}};
        class FormData {
            constructor() { this.values = Object.entries(fields).map(([key, field]) => [key, field.value]); }
            [Symbol.iterator]() { return this.values[Symbol.iterator](); }
        }
        // Timers are explicit doubles: no wall-clock waits or external traffic.
        Object.assign(globalThis, {document, window, location, bootstrap,
            fetch: (...args) => fetchImpl(...args), Element, FormData,
            setTimeout: () => 1, clearTimeout: () => {}, mostrarCamposLote: () => {}});
        await import(sourceModuleUrl.replace('.mjs', '.' + (++fixtureNumber) + '.mjs'));
        const button = id => { const el = new Element(); el.dataset.id = String(id); el.childNodes = ['existing-icon']; return el; };
        const response = (data, status = 200) => ({ok: status < 400, status, redirected: false,
            headers: {get: () => 'application/json'}, json: async () => data});
        const click = button => { if (!document.handlers.click) throw new Error("No click handler in fixture " + fixtureNumber + " after " + checks + " checks"); return document.handlers.click({target: button, preventDefault() {}}); };
        const submit = () => form.handlers.submit({preventDefault() {}});
        return {fields, modal, form, save, body, notes, destinations, button, response, click, submit,
            setFetch: fn => { fetchImpl = fn; }, shows: () => shows};
    };
    const data = id => ({id, nombre: 'Medicamento ' + id, descripcion: null, precio: 12.5, version: 'v' + id});
    const f = await fixture();
    f.setFetch(async () => f.response(data(1)));
    const first = f.button(1);
    await f.click(first);
    check(f.shows() === 1, 'opens only after successful load');
    check(f.fields.idMedicamento.value === 1, 'correct record ID');
    check(f.fields.nombre.value === 'Medicamento 1', 'name preloaded');
    check(f.fields.descripcion.value === '', 'null description becomes empty');
    check(f.fields.precio.value === 12.5, 'price preloaded');
    check(first.childNodes[0] === 'existing-icon' && !first.disabled, 'icon and button restored');
    f.fields.nombre.value = 'Edited';
    let prevented = false;
    f.modal.handlers['hide.bs.modal']({preventDefault() { prevented = true; }});
    check(prevented, 'closing dirty form can be cancelled');
    let submittedBody;
    f.setFetch(async (url, options) => { submittedBody = options.body; return f.response({error: 'Conflict'}, 409); });
    await f.submit();
    check(f.fields.nombre.value === 'Edited', 'failed save preserves input');
    check(f.body.message.textContent === 'Conflict' && !f.body.message.hidden, 'server error displayed');
    check(!f.save.disabled && f.destinations.length === 0, 'failed save restores button without navigation');
    check(submittedBody.get('version') === 'v1', 'concurrency version submitted');
    check(submittedBody.get('idMedicamento') === '1', 'update uses loaded ID');
    f.setFetch(async () => f.response({ok: true}));
    await f.submit();
    check(f.destinations[0] === 'http://localhost/admin/farmacia?msg=actualizado', 'success refreshes authoritative list');

    const missing = await fixture();
    missing.setFetch(async () => missing.response({error: 'Missing'}, 404));
    await missing.click(missing.button(2));
    check(missing.shows() === 0 && missing.notes[0] === 'Missing', 'missing record never opens empty form');
    missing.setFetch(async () => ({redirected: true}));
    await missing.click(missing.button(2));
    check(missing.shows() === 0 && missing.notes[1].includes('sesión'), 'login redirect not treated as record');

    const race = await fixture(), pending = [];
    race.setFetch(() => new Promise(resolve => pending.push(resolve)));
    const a = race.click(race.button(1)), b = race.click(race.button(2));
    pending[1](race.response(data(2))); await b;
    pending[0](race.response(data(1))); await a;
    check(race.fields.idMedicamento.value === 2 && race.shows() === 1, 'late response cannot replace selected record');

    const duplicate = await fixture();
    duplicate.setFetch(async () => duplicate.response(data(3)));
    await duplicate.click(duplicate.button(3));
    let calls = 0, resolveSave;
    duplicate.setFetch(() => { calls++; return new Promise(resolve => { resolveSave = resolve; }); });
    const saving = duplicate.submit();
    await duplicate.submit();
    check(calls === 1 && duplicate.save.disabled, 'repeated submit sends one request');
    resolveSave(duplicate.response({ok: true})); await saving;
    return 'PASS: ' + checks + ' medication interaction checks (DOM/fetch doubles; no browser or database)';
}
