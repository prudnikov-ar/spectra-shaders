// Build an offline edition using only Node's standard library.
import { readFileSync, writeFileSync, readdirSync } from 'node:fs';
import { scenes } from './scenes.js';

const read = path => readFileSync(path, 'utf8');
const data = (type, bytes) => `data:${type};base64,${Buffer.from(bytes).toString('base64')}`;
const asset = (path, type) => data(type, readFileSync(path));
const shaders = Object.fromEntries(
  readdirSync('shaders').filter(s => s.endsWith('.glsl')).sort()
    .map(file => [file.slice(0, -5), read('shaders/' + file)])
);
const previews = Object.fromEntries(
  scenes.map(({id}) => [id, asset(`assets/${id}.webp`, 'image/webp')])
);

// Use data URLs for module imports so file:// needs no HTTP requests.
function inlineImports(source) {
  return source.replace(/from '\.\/([\w-]+\.js)'/g, (_, name) => {
    const module = inlineImports(read(name));
    return "from '" + data('text/javascript', module) + "'";
  });
}

const css = read('style.css').replace(/assets\/[\w-]+\.woff2/g, path => asset(path, 'font/woff2'));
const html = read('index.html')
  .replaceAll('./assets/mark.svg', asset('assets/mark.svg', 'image/svg+xml'))
  .replace('<link rel="stylesheet" href="./style.css">', () =>
    `<!--\n${read('assets/Onest-OFL.txt')}\n-->\n<style>${css}</style>`)
  .replace('<script type="module" src="./main.js"></script>', () =>
    `<script type="application/json" id="embedded">${JSON.stringify({shaders, previews}).replaceAll('<', '\\u003c')}</script>
  <script type="module">${inlineImports(read('main.js'))}</script>`);
writeFileSync('Spectra.html', html);
console.log('Spectra.html ready');
