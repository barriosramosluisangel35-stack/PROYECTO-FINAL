module.exports.routes = {
  'GET /api/health': 'HealthController.index',
  'POST /api/auth/login': 'AuthController.login',
  'GET /api/auth/session': 'AuthController.session',
  'POST /api/auth/logout': 'AuthController.logout',
  'GET /api/users': 'UsersController.listar',
  'POST /api/users': 'UsersController.registrar',
  'GET /api/reportes/produccion': 'ReportesController.produccion',
  'GET /api/reportes/labores': 'ReportesController.labores',

  'GET /api/parcelas': 'ParcelaController.listar',
  'GET /api/parcelas/:id': 'ParcelaController.obtener',
  'POST /api/parcelas': 'ParcelaController.registrar',
  'PUT /api/parcelas/:id': 'ParcelaController.actualizar',
  'DELETE /api/parcelas/:id': 'ParcelaController.eliminar',

  'GET /api/variedades': 'VariedadController.listar',
  'GET /api/variedades/:id': 'VariedadController.obtener',
  'POST /api/variedades': 'VariedadController.registrar',
  'PUT /api/variedades/:id': 'VariedadController.actualizar',
  'DELETE /api/variedades/:id': 'VariedadController.eliminar',

  'GET /api/cultivos': 'CultivoController.listar',
  'GET /api/cultivos/:id': 'CultivoController.obtener',
  'POST /api/cultivos': 'CultivoController.registrar',
  'PUT /api/cultivos/:id': 'CultivoController.actualizar',
  'DELETE /api/cultivos/:id': 'CultivoController.eliminar',

  'GET /api/labores': 'LaborController.listar',
  'GET /api/labores/:id': 'LaborController.obtener',
  'POST /api/labores': 'LaborController.registrar',
  'PUT /api/labores/:id': 'LaborController.actualizar',
  'DELETE /api/labores/:id': 'LaborController.eliminar',

  'GET /api/cosechas': 'CosechaController.listar',
  'GET /api/cosechas/:id': 'CosechaController.obtener',
  'POST /api/cosechas': 'CosechaController.registrar',
  'PUT /api/cosechas/:id': 'CosechaController.actualizar',
  'DELETE /api/cosechas/:id': 'CosechaController.eliminar',

  'GET /api/dashboard': 'DashboardController.index'
};
