<%@page pageEncoding="UTF-8"%>
<%-- bootstrap.jsp - Dependencias globales de la aplicación --%>
<%-- Incluido en TODOS los JSPs con: <%@ include file="/bootstrap.jsp" %> --%>

<%-- Bootstrap 5 CSS --%>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">

<%-- Bootstrap Icons --%>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

<%-- Google Fonts --%>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=DM+Sans:ital,opsz,wght@0,9..40,400;0,9..40,500;0,9..40,700;1,9..40,400&family=DM+Serif+Display:ital@0;1&display=swap"
      rel="stylesheet">

<%-- CSS principal de la clinica --%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/main.css?v=3">

<%-- Bootstrap 5 JS --%>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<%-- Reemplazos personalizados de confirm()/alert() nativos del navegador —
     un solo modal/toast compartido, incluido en TODAS las paginas via este
     archivo, para no repetir el mismo HTML/JS en cada JSP. --%>
<div class="modal fade" id="modalConfirmarGenerico" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content" style="border-radius:20px; border:none;">
            <div class="modal-header border-0 pb-0">
                <h5 class="modal-title logo-name"><i class="bi bi-question-circle-fill me-2" style="color:var(--gold, #c4880a);"></i>Confirmar acción</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body pt-2">
                <p class="text-muted mb-0" id="mensajeConfirmarGenerico"></p>
            </div>
            <div class="modal-footer border-0">
                <button type="button" class="btn btn-outline-secondary rounded-pill" data-bs-dismiss="modal">Cancelar</button>
                <button type="button" class="btn btn-gold rounded-pill px-4" id="btnConfirmarGenericoOk">
                    <i class="bi bi-check2-circle me-1"></i>Confirmar
                </button>
            </div>
        </div>
    </div>
</div>

<div class="toast-container position-fixed bottom-0 end-0 p-3" style="z-index:1080;">
    <div id="toastAvisoGenerico" class="toast align-items-center border-0 text-white" style="background:#c4880a;" role="alert" aria-live="assertive" aria-atomic="true">
        <div class="d-flex">
            <div class="toast-body"><i class="bi bi-exclamation-triangle-fill me-2"></i><span id="toastAvisoGenericoTexto"></span></div>
            <button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast" aria-label="Cerrar"></button>
        </div>
    </div>
</div>

<script>
    var __formPendienteConfirmar = null;
    // Reemplaza confirm('mensaje') nativo: usar en un onsubmit/onclick como
    // "return confirmarAccion(this, 'mensaje');" — this puede ser el <form>
    // o cualquier elemento con un .closest('form').
    function confirmarAccion(elemento, mensaje) {
        __formPendienteConfirmar = elemento.tagName === 'FORM' ? elemento : elemento.closest('form');
        document.getElementById('mensajeConfirmarGenerico').textContent = mensaje;
        new bootstrap.Modal(document.getElementById('modalConfirmarGenerico')).show();
        return false;
    }
    // Reemplaza alert('mensaje') nativo (avisos informativos, sin decision).
    function avisoPersonalizado(mensaje) {
        document.getElementById('toastAvisoGenericoTexto').textContent = mensaje;
        new bootstrap.Toast(document.getElementById('toastAvisoGenerico'), {delay: 4000}).show();
    }
    document.addEventListener('DOMContentLoaded', function () {
        var btnOk = document.getElementById('btnConfirmarGenericoOk');
        if (btnOk) {
            btnOk.addEventListener('click', function () {
                if (__formPendienteConfirmar) __formPendienteConfirmar.submit();
            });
        }
    });
</script>
