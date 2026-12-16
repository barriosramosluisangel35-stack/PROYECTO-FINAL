const mysql = require('mysql2/promise');

let pool;
function getPool() {
  if (!pool) {
    const sslMode = (process.env.DB_SSL_MODE || 'DISABLED').toUpperCase();
    const sslCa = process.env.DB_SSL_CA;
    if (!['DISABLED', 'REQUIRED'].includes(sslMode)) {
      throw new Error('DB_SSL_MODE debe ser DISABLED o REQUIRED.');
    }
    if (sslMode === 'REQUIRED' && !sslCa) {
      throw new Error('DB_SSL_CA debe contener el certificado CA cuando DB_SSL_MODE es REQUIRED.');
    }
    const ssl = sslMode === 'REQUIRED'
      ? { ca: sslCa.replace(/\\n/g, '\n'), rejectUnauthorized: true }
      : undefined;

    pool = mysql.createPool({
      host: process.env.DB_HOST || '127.0.0.1',
      port: Number(process.env.DB_PORT || 3306),
      user: process.env.DB_USER || 'root',
      password: process.env.DB_PASSWORD || '',
      database: process.env.DB_NAME || 'produccion_mandarina',
      ssl,
      waitForConnections: true,
      connectionLimit: 10,
      queueLimit: 0,
      dateStrings: true
    });
  }
  return pool;
}
async function callProcedure(name, params = []) {
  if (!/^sp_[a-z_]+$/.test(name)) throw new Error('Nombre de procedimiento no permitido');
  const placeholders = params.map(() => '?').join(',');
  const [result] = await getPool().query(`CALL ${name}(${placeholders})`, params);
  // MySQL devuelve un arreglo de resultsets; se toma el primero que contiene filas.
  const sets = Array.isArray(result) ? result : [];
  return sets.find(item => Array.isArray(item)) || [];
}
module.exports = { getPool, callProcedure };
