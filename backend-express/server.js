require('dotenv').config();
const http = require('http');
const path = require('path');
const express = require('express');
const cors = require('cors');
const app = express();
const allowedOrigins = new Set([
  'http://localhost',
  'http://127.0.0.1',
  'http://localhost:5500',
  'http://127.0.0.1:5500',
  'http://localhost:8080',
  'http://127.0.0.1:8080'
]);
app.use(cors({
  origin(origin, callback) {
    if (!origin || allowedOrigins.has(origin)) return callback(null, true);
    return callback(new Error('Origen no permitido por CORS.'));
  },
  credentials: true
}));
app.use(express.static(path.resolve(__dirname, '..', 'frontend')));

app.use((req, res, next) => {
  if (!req.path.startsWith('/api/')) return next();

  const upstream = http.request({
    hostname: process.env.SAILS_HOST || '127.0.0.1',
    port: Number(process.env.SAILS_PORT || 1337),
    path: req.originalUrl,
    method: req.method,
    headers: { ...req.headers, host: `${process.env.SAILS_HOST || '127.0.0.1'}:${process.env.SAILS_PORT || 1337}` }
  }, response => {
    res.writeHead(response.statusCode, response.headers);
    response.pipe(res);
  });

  upstream.on('error', error => {
    if (res.headersSent) return res.destroy(error);
    res.status(502).json({ error: `No se pudo conectar con la API Sails: ${error.message}` });
  });

  req.pipe(upstream);
});

const port = process.env.PORT || 8080;
app.listen(port, () => console.log(`Sistema disponible en http://localhost:${port}`));
