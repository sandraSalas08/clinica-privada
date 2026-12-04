(() => {
    'use strict';
    function initialize() {
        document.querySelectorAll('form[data-edit-form]').forEach(form => {
            if (form.dataset.editGuard) return;
            form.dataset.editGuard = '1';
            let submitted = false;
            const snapshot = () => JSON.stringify(Array.from(form.elements)
                .filter(el => el.name && !['submit', 'button', 'hidden'].includes(el.type))
                .map(el => [el.name, el.type === 'checkbox' || el.type === 'radio' ? el.checked : el.value]));
            const initial = snapshot();
            window.addEventListener('beforeunload', event => {
                if (!submitted && snapshot() !== initial) { event.preventDefault(); event.returnValue = ''; }
            });
            form.addEventListener('submit', event => {
                if (submitted) { event.preventDefault(); return; }
                if (!form.checkValidity()) { event.preventDefault(); form.reportValidity(); return; }
                queueMicrotask(() => {
                    if (event.defaultPrevented) return;
                    submitted = true;
                    form.setAttribute('aria-busy', 'true');
                    form.querySelectorAll('[type="submit"]').forEach(button => {
                        button.disabled = true;
                        button.dataset.editDisabled = '1';
                    });
                });
            });
            window.addEventListener('pageshow', () => {
                submitted = false;
                form.removeAttribute('aria-busy');
                form.querySelectorAll('[data-edit-disabled]').forEach(button => {
                    button.disabled = false;
                    delete button.dataset.editDisabled;
                });
            });
        });
    }
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', initialize, {once: true});
    else initialize();
})();
