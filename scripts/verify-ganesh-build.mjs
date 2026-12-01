import { readFile, readdir, stat } from 'node:fs/promises';
import { resolve } from 'node:path';

const root = process.cwd();
const asset = resolve(root, 'dist/ganesh-welcome-original.jpg');
const html = resolve(root, 'dist/index.html');
const assetBytes = await readFile(asset);
const assetStat = await stat(asset);
const htmlText = await readFile(html, 'utf8');
const validJpeg = assetBytes.length >= 12000 &&
  assetBytes[0] === 0xff && assetBytes[1] === 0xd8 && assetBytes[2] === 0xff &&
  assetBytes[assetBytes.length - 2] === 0xff && assetBytes[assetBytes.length - 1] === 0xd9;
if (!validJpeg || assetStat.size !== assetBytes.length) {
  throw new Error('Production build is missing a valid bundled Ganesh JPEG.');
}
if (!htmlText.includes('<div id="root">')) {
  throw new Error('Production HTML entry point is missing.');
}

const assetDirectory = resolve(root, 'dist/assets');
const files = await readdir(assetDirectory);
const jsFiles = files.filter(name => name.endsWith('.js'));
const cssFiles = files.filter(name => name.endsWith('.css'));
if (!jsFiles.length || !cssFiles.length) throw new Error('Vite production JavaScript or CSS assets are missing.');

const [jsBundles, cssBundles] = await Promise.all([
  Promise.all(jsFiles.map(name => readFile(resolve(assetDirectory, name), 'utf8'))),
  Promise.all(cssFiles.map(name => readFile(resolve(assetDirectory, name), 'utf8'))),
]);
const jsText = jsBundles.join('\n');
const cssText = cssBundles.join('\n');
if (!jsText.includes('ganesh-welcome-original.jpg')) {
  throw new Error('The welcome component does not reference the bundled Ganesh artwork.');
}
if (jsText.includes('images.unsplash.com/photo-1630567397049-39d9a45d3d4a')) {
  throw new Error('The welcome component still depends on the remote Ganesh image at runtime.');
}
if (!jsText.includes('nexus-dashboard-ganesh-image')) {
  throw new Error('The dashboard does not reference its dedicated Ganesh image class.');
}
if (!cssText.includes('.nexus-dashboard-ganesh-image') || !cssText.includes('object-fit:cover')) {
  throw new Error('The production CSS is missing the dashboard image crop and frame rules.');
}
for (const animation of ['shubhGaneshArrive', 'shubhMandala', 'shubhPetalFloat']) {
  if (!cssText.includes(animation)) throw new Error('Production CSS is missing the ' + animation + ' welcome animation.');
}
console.log('Verified original Ganesh image (' + assetStat.size + ' bytes), local asset reference, and all three welcome animations in the production bundle.');
