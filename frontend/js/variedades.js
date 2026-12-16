const config = {
  endpoint: '/variedades',
  primaryKey: 'id_variedad',
  fields: ['nombre', 'descripcion', 'temporada', 'estado'],
  labels: ['Nombre', 'Descripción', 'Temporada', 'Estado'],
  columns: ['nombre', 'descripcion', 'temporada', 'estado']
};
document.addEventListener('DOMContentLoaded', () => initCrud(config));
