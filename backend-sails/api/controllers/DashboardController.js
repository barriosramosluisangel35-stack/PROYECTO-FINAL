const db = require('../services/DatabaseService');
module.exports = {
  index: async function(req,res) {
    try {
      const rows = await db.callProcedure('sp_dashboard_resumen');
      return res.json(rows[0] || {});
    } catch(e) { req._sails.log.error(e); return res.serverError({error:e.message}); }
  }
};
