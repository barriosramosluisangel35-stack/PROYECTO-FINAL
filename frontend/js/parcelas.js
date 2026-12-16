const config = {
  endpoint: '/parcelas',
  primaryKey: 'id_parcela',
  fields: ['nombre', 'ubicacion', 'area_hectareas', 'cantidad_arboles', 'descripcion', 'estado'],
  labels: ['Nombre de parcela', 'Ubicación', 'Área (hectáreas)', 'Cantidad de árboles', 'Descripción', 'Estado'],
  columns: ['nombre', 'ubicacion', 'area_hectareas', 'cantidad_arboles', 'descripcion', 'estado']
};
document.addEventListener('DOMContentLoaded', () => initCrud(config));
