import { readFile, stat } from 'node:fs/promises';
import { resolve } from 'node:path';

const root = process.cwd();
const asset = resolve(root, 'dist/ganesh-welcome-original.jpg');
const html = resolve(root, 'dist/index.html');
const bytes = await readFile(asset);
const metadata = await stat(asset);
const htmlText = await readFile(html, 'utf8');
const validJpeg = bytes.length >= 12000 &&
  bytes[0] === 0xff && bytes[1] === 0xd8 && bytes[2] === 0xff &&
  bytes[bytes.length - 2] === 0xff && bytes[bytes.length - 1] === 0xd9;
if (!validJpeg || metadata.size !== bytes.length) {
  throw new Error('Production build is missing a valid bundled Ganesh JPEG.');
}
if (!htmlText.includes('<div id="root">')) {
  throw new Error('Production HTML entry point is missing.');
}
console.log('Verified production bundle includes the original Ganesh image: ' + metadata.size + ' bytes.');
