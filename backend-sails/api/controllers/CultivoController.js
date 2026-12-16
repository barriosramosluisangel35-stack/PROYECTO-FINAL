const db = require('../services/DatabaseService');
const singular = 'cultivo';
const pk = 'id_cultivo';
const required = ['id_parcela', 'id_variedad', 'codigo_cultivo', 'fecha_plantacion', 'cantidad_arboles'];
function values(body, fields) { return fields.map(k => body[k] === undefined ? null : body[k]); }
function validate(body) {
  const missing = required.filter(k => body[k] === undefined || body[k] === null || String(body[k]).trim() === '');
  if (missing.length) return 'Campos obligatorios: ' + missing.join(', ');
  if ('area_hectareas' in body && Number(body.area_hectareas) <= 0) return 'El área debe ser mayor que cero';
  if ('cantidad_arboles' in body && Number(body.cantidad_arboles) <= 0) return 'La cantidad de árboles debe ser mayor que cero';
  if ('costo' in body && Number(body.costo) < 0) return 'El costo no puede ser negativo';
  if ('cantidad_kg' in body && Number(body.cantidad_kg) <= 0) return 'Los kilogramos deben ser mayores que cero';
  return null;
}
module.exports = {
  listar: async (req,res) => {
    try {
      const rows = await db.callProcedure('sp_cultivo_listar');
      return res.json(rows);
    } catch(e) { req._sails.log.error(e); return res.serverError({error:e.message}); }
  },
  obtener: async (req,res) => {
    try {
      const rows = await db.callProcedure('sp_cultivo_obtener', [req.params.id]);
      if (!rows.length) return res.notFound({error:'Registro no encontrado'});
      return res.json(rows[0]);
    } catch(e) { req._sails.log.error(e); return res.serverError({error:e.message}); }
  },
  registrar: async (req,res) => {
    try {
      const error = validate(req.body || {}); if (error) return res.badRequest({error});
      const params = values(req.body, ['id_parcela', 'id_variedad', 'codigo_cultivo', 'fecha_plantacion', 'cantidad_arboles', 'sistema_riego', 'estado', 'observaciones']);
      if (params[6] === null || params[6] === '') params[6] = 'En desarrollo';
      const rows = await db.callProcedure('sp_cultivo_registrar', params);
      return res.status(201).json({mensaje:'Registro creado correctamente', resultado:rows[0] || null});
    } catch(e) { req._sails.log.error(e); return res.badRequest({error:e.message}); }
  },
  actualizar: async (req,res) => {
    try {
      const error = validate(req.body || {}); if (error) return res.badRequest({error});
      const params = values(req.body, ['id_parcela', 'id_variedad', 'codigo_cultivo', 'fecha_plantacion', 'cantidad_arboles', 'sistema_riego', 'estado', 'observaciones']);
      if (params[6] === null || params[6] === '') params[6] = 'En desarrollo';
      const rows = await db.callProcedure('sp_cultivo_actualizar', [req.params.id, ...params]);
      return res.json({mensaje:'Registro actualizado', resultado:rows[0] || null});
    } catch(e) { req._sails.log.error(e); return res.badRequest({error:e.message}); }
  },
  eliminar: async (req,res) => {
    try {
      const rows = await db.callProcedure('sp_cultivo_eliminar', [req.params.id]);
      return res.json({mensaje:'Registro eliminado', resultado:rows[0] || null});
    } catch(e) { req._sails.log.error(e); return res.badRequest({error:e.message}); }
  }
};
