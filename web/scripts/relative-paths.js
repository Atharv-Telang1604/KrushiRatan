// Make the exported site work from any folder (GitHub Pages /KrushiRatan/, Firebase, a claude.ai page):
// Expo writes absolute "/_expo/..." and "/favicon.ico" paths. Move the bundle to app/ (some hosts
// reserve names that start with "_") and point index.html at it with relative paths.
const fs = require('fs');
const path = require('path');
const dist = path.join(__dirname, '..', 'dist');
if (fs.existsSync(path.join(dist, '_expo'))) {
  fs.rmSync(path.join(dist, 'app'), { recursive: true, force: true });
  fs.renameSync(path.join(dist, '_expo'), path.join(dist, 'app'));
}
const file = path.join(dist, 'index.html');
let html = fs.readFileSync(file, 'utf8');
html = html.replace(/(src|href)="\/_expo\//g, '$1="./app/').replace(/(src|href)="\/favicon\.ico/g, '$1="./favicon.ico');
fs.writeFileSync(file, html);
fs.writeFileSync(path.join(dist, '.nojekyll'), '');
console.log('dist/ ready: bundle in app/, relative paths in index.html');
