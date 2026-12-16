const config = {
  endpoint: '/labores',
  primaryKey: 'id_labor',
  fields: ['id_cultivo', 'tipo_labor', 'fecha_labor', 'descripcion', 'responsable', 'costo', 'productos_utilizados', 'observaciones'],
  labels: ['Cultivo', 'Tipo de labor', 'Fecha', 'Descripción', 'Responsable', 'Costo (S/)', 'Productos utilizados', 'Observaciones'],
  columns: ['id_cultivo', 'tipo_labor', 'fecha_labor', 'descripcion', 'responsable', 'costo', 'productos_utilizados', 'observaciones']
};
document.addEventListener('DOMContentLoaded', () => initCrud(config));
