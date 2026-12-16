const router = require('express').Router();
const controller = require('../controllers/reportesController');
router.get('/produccion', controller.produccion);
router.get('/labores', controller.labores);
module.exports = router;
