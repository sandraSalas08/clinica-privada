(() => {
    const panel = document.getElementById('panelAnalitico');
    if (!panel) return;
    const $ = id => document.getElementById(id);
    const desde = $('analiticaDesde'), hasta = $('analiticaHasta'), periodo = $('analiticaPeriodo');
    const estado = $('analiticaEstado'), api = panel.dataset.api;
    const charts = {};
    let ultimaData = null, controladorCarga = null, numeroCarga = 0, rangoInicialAjustado = false;
    const dateInput = d => `${d.getFullYear()}-${String(d.getMonth()+1).padStart(2,'0')}-${String(d.getDate()).padStart(2,'0')}`;
    function setPeriodo(value) {
        const hoy = new Date(), fin = dateInput(hoy);
        if (value === 'personalizado') return;
        if (value === 'proximos') {
            desde.value = fin;
            const futuro = new Date(hoy); futuro.setDate(hoy.getDate() + 29);
            hasta.value = dateInput(futuro); return;
        }
        let inicio;
        if (value === 'mes') inicio = dateInput(new Date(hoy.getFullYear(), hoy.getMonth(), 1));
        else { const inicioDate = new Date(hoy); inicioDate.setDate(hoy.getDate() - (Number(value) - 1)); inicio = dateInput(inicioDate); }
        desde.value = inicio; hasta.value = fin;
    }
    function filas(items) { return {labels: items.map(x => x.etiqueta), values: items.map(x => Number(x.valor) || 0)}; }
    function renderChart(id, type, items, label, options = {}) {
        const source = filas(items || []), canvas = $(id);
        if (charts[id]) { charts[id].destroy(); delete charts[id]; }
        canvas.parentElement.querySelector('.chart-fallback')?.remove();
        canvas.hidden = false;
        if (!source.values.some(value => value > 0) || typeof Chart === 'undefined') {
            canvas.hidden = true;
            const fallback = document.createElement('div');
            fallback.className = 'chart-fallback text-muted small';
            if (!source.values.some(value => value > 0)) fallback.textContent = 'Sin registros para este periodo y filtro.';
            else {
                const table = document.createElement('table'); table.className = 'table table-sm';
                const caption = table.createCaption(); caption.textContent = 'Datos disponibles; el gráfico no pudo cargarse.';
                const body = table.createTBody();
                source.labels.forEach((label, i) => { const row = body.insertRow(); row.insertCell().textContent = label; row.insertCell().textContent = source.values[i]; });
                fallback.appendChild(table);
            }
            canvas.parentElement.appendChild(fallback); return;
        }
        const ctx = canvas.getContext('2d');
        charts[id] = new Chart(ctx, {type, data: {labels: source.labels, datasets: [{label, data: source.values,
            backgroundColor: type === 'doughnut' ? ['#0d1f3c','#c4880a','#198754','#dc3545','#0dcaf0','#6f42c1','#607d8b'] : 'rgba(13,31,60,.78)',
            borderColor: type === 'line' ? '#c4880a' : undefined, pointBackgroundColor: '#c4880a', fill: type === 'line', tension: .3, borderRadius: type === 'bar' ? 5 : 0}]},
            options: {responsive:true, maintainAspectRatio:false, indexAxis:options.indexAxis || 'x', plugins:{legend:{display:type==='doughnut',position:'bottom'}, tooltip:{enabled:true,callbacks:type==='doughnut'?{label:context=>{const values=context.dataset.data;const total=values.reduce((sum,value)=>sum+Number(value||0),0);const value=Number(context.raw||0);return `${context.label}: ${value} (${total?((value*100/total).toFixed(1)):0}%)`;}}:{}}},
            scales:type==='doughnut'?{}:(options.indexAxis==='y'?{x:{beginAtZero:true,ticks:{precision:0}},y:{grid:{display:false}}}:{x:{ticks:{autoSkip:true,maxRotation:45},grid:{display:false}},y:{beginAtZero:true,ticks:{precision:0}}})}});
    }
    function showKpis(k) {
        const vals={akPacientes:k.pacientes,akMedicos:k.medicos,akCitas:k.citas,akHoy:k.citasHoy,akPendientes:k.pendientes,akCompletadas:k.completadas,
            akCanceladas:k.canceladas,akProgramadas:k.programadas,akTasaCancelacion:`${k.tasaCancelacion}%`,akTasaCumplimiento:`${k.tasaCumplimiento}%`};
        Object.entries(vals).forEach(([id,value]) => { $(id).textContent = value ?? 0; });
    }
    async function cargar() {
        if (controladorCarga) controladorCarga.abort();
        const actual = ++numeroCarga;
        ultimaData = null;
        $('analiticaExportar').disabled = true;
        $('analiticaVerDatos').hidden = true;
        $('analiticaActualizar').disabled=false;
        if (!desde.value || !hasta.value || desde.value > hasta.value) { estado.textContent='Selecciona un rango de fechas válido.'; estado.className='small text-danger mb-2'; return; }
        controladorCarga = new AbortController();
        $('analiticaActualizar').disabled=true; estado.textContent='Actualizando métricas…'; estado.className='small text-muted mb-2';
        const params=new URLSearchParams({desde:desde.value,hasta:hasta.value});
        if ($('analiticaEspecialidad').value) params.set('especialidad',$('analiticaEspecialidad').value);
        try {
            const response=await fetch(`${api}?${params}`,{headers:{'Accept':'application/json'},credentials:'same-origin',signal:controladorCarga.signal});
            if (!response.ok) throw new Error(response.status===403?'Acceso denegado. Inicia sesión como administrador.':'No se pudieron consultar las métricas.');
            const data=await response.json();
            if (actual !== numeroCarga) return;
            if (!rangoInicialAjustado && Number(data.kpis?.citas) === 0 && Number(data.rangoDatos?.total) > 0
                    && !$('analiticaEspecialidad').value && data.rangoDatos.desde && data.rangoDatos.hasta) {
                rangoInicialAjustado = true;
                const fechaFin = new Date(`${data.rangoDatos.hasta}T12:00:00`);
                const limite = new Date(fechaFin); limite.setDate(limite.getDate() - 365);
                desde.value = data.rangoDatos.desde > dateInput(limite) ? data.rangoDatos.desde : dateInput(limite);
                hasta.value = data.rangoDatos.hasta;
                periodo.value = 'personalizado';
                estado.textContent = 'El periodo reciente no tiene citas; mostrando automáticamente el rango con registros reales.';
                cargar(); return;
            }
            rangoInicialAjustado = true;
            ultimaData=data; showKpis(data.kpis);
            $('analiticaExportar').disabled = false;
            if (!$('analiticaEspecialidad').dataset.loaded) {
                data.catalogoEspecialidades.forEach(item=>{const option=document.createElement('option');option.value=item.id;option.textContent=item.nombre;$('analiticaEspecialidad').appendChild(option);});
                $('analiticaEspecialidad').dataset.loaded='true';
            }
            renderChart('analiticaEvolucion','line',data.evolucion,'Citas');
            renderChart('analiticaEstados','doughnut',data.estados,'Citas');
            renderChart('analiticaEspecialidades','bar',data.especialidades,'Citas',{indexAxis:'y'});
            renderChart('analiticaMedicos','bar',data.medicos,'Atenciones',{indexAxis:'y'});
            renderChart('analiticaHoras','bar',data.demandaHora,'Reservas');
            const top=data.especialidades[0], tieneTop=top&&Number(top.valor)>0; $('akTopEspecialidad').textContent=tieneTop?top.etiqueta:'—'; $('akTopEspecialidadTotal').textContent=tieneTop?`${top.valor} citas en el periodo`:'Sin citas';
            const total=data.kpis.citas;
            estado.textContent=total===0?`No hay citas en el periodo ${data.desde} a ${data.hasta}.`:`Datos reales del ${data.desde} al ${data.hasta}${$('analiticaEspecialidad').value?' · especialidad filtrada':''}.`;
            if (total === 0 && data.rangoDatos?.total > 0) {
                estado.textContent += ` Hay ${data.rangoDatos.total} citas registradas fuera de este periodo, entre ${data.rangoDatos.desde} y ${data.rangoDatos.hasta}.`;
                $('analiticaVerDatos').hidden = false;
            }
        } catch(error) { if(error.name!=='AbortError'&&actual===numeroCarga){estado.textContent=error.message||'Error al cargar las estadísticas.';estado.className='small text-danger mb-2'; panel.querySelectorAll('strong[id^="ak"]').forEach(el=>el.textContent='—'); Object.values(charts).forEach(chart=>chart.destroy());Object.keys(charts).forEach(key=>delete charts[key]);panel.querySelectorAll('canvas').forEach(el=>el.hidden=true);panel.querySelectorAll('.chart-fallback').forEach(el=>el.remove());} }
        finally { if(actual===numeroCarga){controladorCarga=null;$('analiticaActualizar').disabled=false;} }
    }
    function exportar() {
        if (!ultimaData) return;
        const k=ultimaData.kpis, rows=[['Indicador','Valor'],['Desde',ultimaData.desde],['Hasta',ultimaData.hasta],['Pacientes (total)',k.pacientes],['Personal médico',k.medicos],['Citas',k.citas],['Pendientes',k.pendientes],['Completadas',k.completadas],['Canceladas',k.canceladas],['Programadas a futuro',k.programadas],['Citas hoy',k.citasHoy],['Tasa cancelación (%)',k.tasaCancelacion],['Tasa cumplimiento (%)',k.tasaCumplimiento],[],['Especialidad','Citas'],...ultimaData.especialidades.map(x=>[x.etiqueta,x.valor])];
        const csvCell=value=>{let text=String(value??'');if(/^[=+\-@]/.test(text))text="'"+text;return `"${text.replaceAll('"','""')}"`;};
        const csv='\uFEFF'+rows.map(row=>row.map(csvCell).join(',')).join('\r\n');
        const link=document.createElement('a');link.href=URL.createObjectURL(new Blob([csv],{type:'text/csv;charset=utf-8'}));link.download=`dashboard-${ultimaData.desde}-${ultimaData.hasta}.csv`;link.click();URL.revokeObjectURL(link.href);
    }
    periodo.addEventListener('change',()=>{setPeriodo(periodo.value);if(periodo.value!=='personalizado')cargar();});
    [desde,hasta,$('analiticaEspecialidad')].forEach(el=>el.addEventListener('change',()=>{if(el===desde||el===hasta)periodo.value='personalizado';cargar();}));
    $('analiticaActualizar').addEventListener('click',cargar); $('analiticaExportar').addEventListener('click',exportar);
    $('analiticaVerDatos').addEventListener('click', () => {
        const rango = ultimaData?.rangoDatos;
        if (!rango?.desde || !rango?.hasta) return;
        const fin = new Date(rango.hasta + 'T12:00:00');
        const limite = new Date(fin); limite.setDate(limite.getDate() - 366);
        desde.value = rango.desde > dateInput(limite) ? rango.desde : dateInput(limite);
        hasta.value = rango.hasta; periodo.value = 'personalizado'; cargar();
    });
    setPeriodo(periodo.value); cargar();
})();
