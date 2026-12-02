import fs from 'node:fs';

const source = fs.readFileSync('src/InvoiceWorkspace.tsx', 'utf8');
const checks = [
  ['invoice dialog uses a bounded flex layout', source.includes('.invoice-modal{display:flex;flex-direction:column')],
  ['invoice form owns its scroll area', source.includes('min-height:0;overflow-y:auto;overscroll-behavior:contain')],
  ['invoice action bar remains visible inside the form', source.includes('.invoice-submit{position:sticky;bottom:0;z-index:5')],
  ['mobile dialog respects device safe areas', source.includes('height:calc(100dvh - env(safe-area-inset-top) - env(safe-area-inset-bottom)')],
  ['PDF table wraps long cell content without silent line truncation', source.includes('doc.splitTextToSize(value,Math.max(5,colWidths[index]-3))') && !source.includes('doc.splitTextToSize(value,Math.max(5,colWidths[index]-3)).slice(0,6)')],
  ['PDF service details use real line breaks', source.includes("r.item.details?'\\n'+r.item.details:''") && source.includes("r.item.sac?'\\nSAC: '+r.item.sac:''")],
  ['PDF pagination guard is present', source.includes('const ensureSpace = (height:number)')],
  ['save action remains part of invoice submit footer', source.includes('className="invoice-submit"') && source.includes('Save PDF to device')],
];

let failed = false;
for (const [name, passed] of checks) {
  console.log(`${passed ? 'PASS' : 'FAIL'}: ${name}`);
  if (!passed) failed = true;
}
if (failed) process.exit(1);
console.log('Invoice layout source audit passed.');
