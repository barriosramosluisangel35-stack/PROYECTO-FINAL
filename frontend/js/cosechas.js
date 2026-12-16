const config = {
  endpoint: '/cosechas',
  primaryKey: 'id_cosecha',
  fields: ['id_cultivo', 'fecha_cosecha', 'cantidad_kg', 'calidad', 'responsable', 'observaciones'],
  labels: ['Cultivo', 'Fecha de cosecha', 'Cantidad (kg)', 'Calidad', 'Responsable', 'Observaciones'],
  columns: ['id_cultivo', 'fecha_cosecha', 'cantidad_kg', 'calidad', 'responsable', 'observaciones']
};
document.addEventListener('DOMContentLoaded', () => initCrud(config));
