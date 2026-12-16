const frontendPort = window.location.port;
const isLocalFrontend = ['localhost', '127.0.0.1'].includes(window.location.hostname);
const apiOrigin = isLocalFrontend && (!frontendPort || frontendPort === '5500')
  ? `${window.location.protocol}//${window.location.hostname}:8080`
  : window.location.origin;
const API_BASE = `${apiOrigin}/api`;
async function apiRequest(path, options={}) {
  const response = await fetch(API_BASE + path, {
    headers: { 'Content-Type':'application/json', ...(options.headers || {}) },
    credentials: 'include',
    ...options
  });
  const data = await response.json().catch(() => ({}));
  if (!response.ok) throw new Error(data.error || data.mensaje || `Error HTTP ${response.status}`);
  return data;
}
function showAlert(message, type='success') {
  const el=document.getElementById('alerta');
  if(el) el.innerHTML=`<div class="alert alert-${type} alert-dismissible fade show" role="alert">${escapeHtml(message)}<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>`;
}
function escapeHtml(value) {
  return String(value ?? '').replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
}
async function initCrud(config) {
  const form=document.getElementById('registroForm'), tbody=document.getElementById('tbody');
  const thead=document.getElementById('thead'), search=document.getElementById('buscar');
  const idInput=document.getElementById('registroId');
  const lookupMap={'id_parcela':'/parcelas','id_variedad':'/variedades','id_cultivo':'/cultivos'};
  async function fillLookups() {
    for(const field of config.fields) {
      const sel=document.getElementById(field);
      if(!sel || !lookupMap[field]) continue;
      try {
        const rows=await apiRequest(lookupMap[field]);
        rows.forEach(r=>{
          const id=r.id_parcela ?? r.id_variedad ?? r.id_cultivo;
          const label=r.nombre ?? r.codigo_cultivo ?? r.codigo ?? `Registro ${id}`;
          sel.insertAdjacentHTML('beforeend',`<option value="${id}">${escapeHtml(label)}</option>`);
        });
      } catch(e) { showAlert('No se pudieron cargar listas relacionadas: '+e.message,'warning'); }
    }
  }
  function render(rows) {
    const cols=config.columns;
    thead.innerHTML='<tr>'+cols.map(c=>`<th>${escapeHtml(c.replaceAll('_',' '))}</th>`).join('')+'<th>Acciones</th></tr>';
    if(!rows.length){tbody.innerHTML='<tr><td colspan="'+(cols.length+1)+'" class="text-center text-secondary">No hay registros</td></tr>';return;}
    tbody.innerHTML=rows.map(row=>`<tr>${cols.map(c=>`<td>${escapeHtml(row[c])}</td>`).join('')}<td class="text-nowrap"><button class="btn btn-sm btn-outline-primary me-1" data-edit="${row[config.primaryKey]}">Editar</button><button class="btn btn-sm btn-outline-danger" data-delete="${row[config.primaryKey]}">Eliminar</button></td></tr>`).join('');
  }
  let allRows=[];
  async function load() {
    try { allRows=await apiRequest(config.endpoint); render(allRows); }
    catch(e) { tbody.innerHTML=`<tr><td class="text-danger">Error: ${escapeHtml(e.message)}</td></tr>`; }
  }
  function reset(){form.reset();idInput.value='';document.getElementById('formTitle').textContent='Registrar';}
  document.getElementById('cancelar').addEventListener('click',reset);
  form.addEventListener('submit',async e=>{
    e.preventDefault();
    if(!form.checkValidity()){form.classList.add('was-validated');showAlert('Completa correctamente los campos obligatorios.','warning');return;}
    const body={};
    for(const field of config.fields) {
      const el=document.getElementById(field);
      if(!el) continue;
      body[field]=el.value===''?null:el.value;
    }
    // Validaciones adicionales de negocio en frontend
    if(body.area_hectareas!==undefined && Number(body.area_hectareas)<=0) return showAlert('El área debe ser mayor que cero.','warning');
    if(body.cantidad_arboles!==undefined && Number(body.cantidad_arboles)<=0) return showAlert('La cantidad de árboles debe ser mayor que cero.','warning');
    if(body.cantidad_kg!==undefined && Number(body.cantidad_kg)<=0) return showAlert('Los kilos deben ser mayores que cero.','warning');
    if(body.costo!==undefined && Number(body.costo)<0) return showAlert('El costo no puede ser negativo.','warning');
    try {
      const id=idInput.value;
      await apiRequest(config.endpoint+(id?'/'+id:''),{method:id?'PUT':'POST',body:JSON.stringify(body)});
      showAlert(id?'Registro actualizado correctamente.':'Registro guardado correctamente.');
      reset(); await load();
    } catch(err){showAlert(err.message,'danger');}
  });
  tbody.addEventListener('click',async e=>{
    const edit=e.target.closest('[data-edit]'), del=e.target.closest('[data-delete]');
    if(edit){
      const row=allRows.find(r=>String(r[config.primaryKey])===edit.dataset.edit); if(!row)return;
      idInput.value=row[config.primaryKey];
      config.fields.forEach(f=>{const el=document.getElementById(f);if(el)el.value=row[f]??'';});
      document.getElementById('formTitle').textContent='Editar registro';
      window.scrollTo({top:0,behavior:'smooth'});
    }
    if(del && confirm('¿Seguro que deseas eliminar este registro?')){
      try{await apiRequest(config.endpoint+'/'+del.dataset.delete,{method:'DELETE'});showAlert('Registro eliminado.');await load();}
      catch(err){showAlert(err.message,'danger');}
    }
  });
  search.addEventListener('input',()=>{
    const q=search.value.toLowerCase();
    render(allRows.filter(r=>Object.values(r).some(v=>String(v??'').toLowerCase().includes(q))));
  });
  await fillLookups(); await load();
}
