const { spawn } = require('child_process');
const path = require('path');

const root = __dirname;
const processes = [
  {
    name: 'Sails API',
    cwd: path.join(root, 'backend-sails'),
    args: [path.join(root, 'backend-sails', 'node_modules', 'sails', 'bin', 'sails.js'), 'lift'],
    env: { PORT: '1337' }
  },
  {
    name: 'Frontend y API unificada',
    cwd: path.join(root, 'backend-express'),
    args: [path.join(root, 'backend-express', 'server.js')],
    env: { PORT: '8080', SAILS_PORT: '1337' }
  }
];

const children = [];
let stopping = false;

function stop(exitCode = 0) {
  if (stopping) return;
  stopping = true;
  for (const child of children) {
    if (!child.killed) child.kill();
  }
  setTimeout(() => process.exit(exitCode), 500);
}

for (const service of processes) {
  const child = spawn(process.execPath, service.args, {
    cwd: service.cwd,
    env: { ...process.env, ...service.env },
    stdio: 'inherit'
  });
  children.push(child);
  child.on('error', error => {
    console.error(`No se pudo iniciar ${service.name}: ${error.message}`);
    stop(1);
  });
  child.on('exit', (code, signal) => {
    if (!stopping) {
      console.error(`${service.name} se detuvo (${signal || `código ${code}`}).`);
      stop(code || 1);
    }
  });
}

process.on('SIGINT', () => stop());
process.on('SIGTERM', () => stop());
