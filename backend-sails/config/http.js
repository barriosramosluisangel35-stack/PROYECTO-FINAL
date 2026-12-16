const express = require('express');
const path = require('path');

module.exports.http = {
  middleware: {
    order: [
      'cookieParser',
      'session',
      'bodyParser',
      'compress',
      'poweredBy',
      'frontend',
      'router',
      'www',
      'favicon'
    ],
    frontend: express.static(path.resolve(__dirname, '..', '..', 'frontend'))
  }
};
