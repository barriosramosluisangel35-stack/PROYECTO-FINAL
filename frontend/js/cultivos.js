const config = {
  endpoint: '/cultivos',
  primaryKey: 'id_cultivo',
  fields: ['id_parcela', 'id_variedad', 'codigo_cultivo', 'fecha_plantacion', 'cantidad_arboles', 'sistema_riego', 'estado', 'observaciones'],
  labels: ['Parcela', 'Variedad', 'Código de cultivo', 'Fecha de plantación', 'Cantidad de árboles', 'Sistema de riego', 'Estado', 'Observaciones'],
  columns: ['id_parcela', 'id_variedad', 'codigo_cultivo', 'fecha_plantacion', 'cantidad_arboles', 'sistema_riego', 'estado', 'observaciones']
};
document.addEventListener('DOMContentLoaded', () => initCrud(config));
