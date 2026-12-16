const db = require('../services/DatabaseService');
const singular = 'variedad';
const pk = 'id_variedad';
const required = ['nombre'];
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
      const rows = await db.callProcedure('sp_variedad_listar');
      return res.json(rows);
    } catch(e) { req._sails.log.error(e); return res.serverError({error:e.message}); }
  },
  obtener: async (req,res) => {
    try {
      const rows = await db.callProcedure('sp_variedad_obtener', [req.params.id]);
      if (!rows.length) return res.notFound({error:'Registro no encontrado'});
      return res.json(rows[0]);
    } catch(e) { req._sails.log.error(e); return res.serverError({error:e.message}); }
  },
  registrar: async (req,res) => {
    try {
      const error = validate(req.body || {}); if (error) return res.badRequest({error});
      const rows = await db.callProcedure('sp_variedad_registrar', values(req.body, ['nombre', 'descripcion', 'temporada']));
      return res.status(201).json({mensaje:'Registro creado correctamente', resultado:rows[0] || null});
    } catch(e) { req._sails.log.error(e); return res.badRequest({error:e.message}); }
  },
  actualizar: async (req,res) => {
    try {
      const error = validate(req.body || {}); if (error) return res.badRequest({error});
      const params = values(req.body, ['nombre', 'descripcion', 'temporada', 'estado']);
      if (params[3] === null || params[3] === '') params[3] = 'Activa';
      const rows = await db.callProcedure('sp_variedad_actualizar', [req.params.id, ...params]);
      return res.json({mensaje:'Registro actualizado', resultado:rows[0] || null});
    } catch(e) { req._sails.log.error(e); return res.badRequest({error:e.message}); }
  },
  eliminar: async (req,res) => {
    try {
      const rows = await db.callProcedure('sp_variedad_eliminar', [req.params.id]);
      return res.json({mensaje:'Registro eliminado', resultado:rows[0] || null});
    } catch(e) { req._sails.log.error(e); return res.badRequest({error:e.message}); }
  }
};
