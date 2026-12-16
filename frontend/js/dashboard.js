document.addEventListener('DOMContentLoaded', async()=>{
 const cards=document.getElementById('indicadores'), status=document.getElementById('apiStatus');
 try{
  const d=await apiRequest('/dashboard'); status.textContent='Conectada';
  const items=[['Parcelas activas',d.total_parcelas],['Cultivos activos',d.total_cultivos],['Labores registradas',d.total_labores],['Cosechas registradas',d.total_cosechas],['Producción acumulada',`${Number(d.total_kg_cosechados||0).toLocaleString('es-PE')} kg`]];
  cards.innerHTML=items.map(([t,v])=>`<div class="col-sm-6 col-lg-4"><div class="card p-4"><div class="text-secondary">${escapeHtml(t)}</div><div class="display-6 fw-bold text-success">${escapeHtml(v??0)}</div></div></div>`).join('');
 }catch(e){
  try{
   const health=await apiRequest('/health');
   status.textContent=health.ok?'Conectada':'Respuesta inesperada';
   cards.innerHTML=`<div class="col-12"><div class="alert alert-warning"><strong>Sails.js está iniciado, pero no se pudieron cargar los indicadores.</strong><br>${escapeHtml(e.message)}<br>Revisa que la aplicación y phpMyAdmin usen la misma instancia y base de datos MySQL.</div></div>`;
  }catch(healthError){
   status.textContent='No disponible: '+healthError.message;
   cards.innerHTML='<div class="col-12"><div class="alert alert-danger">No se pudo conectar con Sails.js. Confirma que el sistema esté iniciado con <code>npm.cmd start</code>.</div></div>';
  }
 }
 const links=[['parcelas','Parcelas'],['variedades','Variedades'],['cultivos','Cultivos'],['labores','Labores agrícolas'],['cosechas','Cosechas']];
 const base=window.location.pathname.includes('/dashboard/')?'../':'';
 document.getElementById('modulos').innerHTML=links.map(([u,n])=>`<div class="col-sm-6 col-lg-4"><a class="card p-3 text-decoration-none text-dark" href="${base}${u}/index.html"><strong>${n}</strong><span class="text-secondary small">Abrir módulo →</span></a></div>`).join('');
});
