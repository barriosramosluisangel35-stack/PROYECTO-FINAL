const db = require('../services/DatabaseService');

module.exports = {
  produccion: async function (req, res) {
    try {
      const rows = await db.callProcedure('sp_reporte_produccion_por_cultivo');
      return res.json(rows);
    } catch (error) {
      req._sails.log.error(error);
      return res.serverError({ error: 'No se pudo cargar el reporte de producción.' });
    }
  },

  labores: async function (req, res) {
    try {
      const rows = await db.callProcedure('sp_reporte_labores_por_cultivo');
      return res.json(rows);
    } catch (error) {
      req._sails.log.error(error);
      return res.serverError({ error: 'No se pudo cargar el reporte de labores.' });
    }
  }
};
