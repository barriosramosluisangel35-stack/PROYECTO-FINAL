module.exports = {
  index: async function (req, res) {
    return res.json({ ok: true, servicio: 'Sails.js', mensaje: 'API disponible' });
  }
};
