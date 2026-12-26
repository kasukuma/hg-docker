'use strict';

const http = require('node:http');

const port = Number.parseInt(process.env.PORT || '10000', 10);
if (!Number.isInteger(port) || port < 1 || port > 65535) {
  throw new Error(`Invalid PORT value: ${process.env.PORT}`);
}

const server = http.createServer((req, res) => {
  if (req.method !== 'GET' && req.method !== 'HEAD') {
    res.writeHead(405, { Allow: 'GET, HEAD' });
    res.end();
    return;
  }

  if (req.url !== '/' && req.url !== '/healthz') {
    res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' });
    res.end('not found\n');
    return;
  }

  res.writeHead(200, {
    'Content-Type': 'text/plain; charset=utf-8',
    'Cache-Control': 'no-store',
  });
  res.end(req.method === 'HEAD' ? undefined : 'ok\n');
});

server.on('error', (error) => {
  process.stderr.write(`[health] ${error.message}\n`);
  process.exit(1);
});

server.listen(port, '0.0.0.0', () => {
  process.stdout.write(`[health] listening on 0.0.0.0:${port}\n`);
});
