const db = require('../services/database');
exports.produccion = async (req,res) => {
  try { res.json(await db.callProcedure('sp_reporte_produccion_por_cultivo')); }
  catch(e) { res.status(500).json({error:e.message}); }
};
exports.labores = async (req,res) => {
  try { res.json(await db.callProcedure('sp_reporte_labores_por_cultivo')); }
  catch(e) { res.status(500).json({error:e.message}); }
};
