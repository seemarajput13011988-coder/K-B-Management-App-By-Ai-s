import { mkdir, readFile, rename, writeFile } from 'node:fs/promises';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const publicDir = resolve(root, 'public');
const destination = resolve(publicDir, 'ganesh-welcome-original.jpg');
const temporary = destination + '.download';
const source = 'https://images.unsplash.com/photo-1630567397049-39d9a45d3d4a?fit=crop&w=1000&q=90&fm=jpg';

function isValidJpeg(buffer) {
  return buffer.length >= 12000 &&
    buffer[0] === 0xff && buffer[1] === 0xd8 && buffer[2] === 0xff &&
    buffer[buffer.length - 2] === 0xff && buffer[buffer.length - 1] === 0xd9;
}

try {
  const existing = await readFile(destination);
  if (isValidJpeg(existing)) {
    console.log('Verified existing bundled Shree Ganesh artwork.');
    process.exit(0);
  }
} catch {
  // A fresh CI checkout has no generated public asset yet.
}

await mkdir(publicDir, { recursive: true });
let lastError;
for (let attempt = 1; attempt <= 3; attempt += 1) {
  try {
    const response = await fetch(source, {
      headers: { Accept: 'image/jpeg' },
      signal: AbortSignal.timeout(25000),
      redirect: 'follow',
    });
    if (!response.ok) throw new Error('Image source returned HTTP ' + response.status + '.');
    const contentType = response.headers.get('content-type') || '';
    if (!contentType.toLowerCase().startsWith('image/jpeg')) {
      throw new Error('Expected the original JPEG artwork, received ' + contentType + '.');
    }
    const bytes = Buffer.from(await response.arrayBuffer());
    if (!isValidJpeg(bytes)) throw new Error('Downloaded artwork failed JPEG integrity checks.');
    await writeFile(temporary, bytes);
    await rename(temporary, destination);
    console.log('Downloaded and verified the original Shree Ganesh artwork (' + bytes.length + ' bytes).');
    process.exit(0);
  } catch (error) {
    lastError = error;
    console.warn('Ganesh artwork download attempt ' + attempt + ' failed: ' + String(error));
    if (attempt < 3) await new Promise(resolve => setTimeout(resolve, attempt * 1200));
  }
}
throw new Error('Build stopped: original Shree Ganesh artwork could not be bundled. ' + String(lastError));
