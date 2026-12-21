import http from 'node:http';
import { readFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';

const port = Number(process.env.PORT || 5173);
const types = {
  html: 'text/html; charset=utf-8', css: 'text/css; charset=utf-8',
  js: 'text/javascript; charset=utf-8', glsl: 'text/plain; charset=utf-8',
  svg: 'image/svg+xml', webp: 'image/webp', woff2: 'font/woff2'
};
const server = http.createServer(async (req, res) => {
  try {
    let path = new URL(req.url, 'http://127.0.0.1').pathname.slice(1) || 'index.html';
    if (!/^(?:assets\/|shaders\/)?[\w.-]+$/.test(path) || path === 'server.js') throw Error();
    const type = types[path.split('.').pop()];
    if (!type) throw Error();
    const file = await readFile(fileURLToPath(new URL(path, import.meta.url)));
    res.writeHead(200, { 'Content-Type': type, 'Cache-Control': 'no-cache' });
    res.end(file);
  } catch {
    res.writeHead(404).end('Not found');
  }
});
server.on('error', error => {
  console.error(error.code === 'EADDRINUSE' ? `Порт ${port} занят. Выберите другой, например PORT=5180 npm start` : error.message);
  process.exitCode = 1;
});
server.listen(port, '127.0.0.1', () => {
  console.log(`Spectra  →  http://127.0.0.1:${server.address().port}\nОстановка сервера — Ctrl+C`);
});
