import fs from 'node:fs';

const source = fs.readFileSync('src/InvoiceWorkspace.tsx', 'utf8');
const checks = [
  ['invoice dialog is portaled to document.body to avoid transformed section clipping', source.includes("import { createPortal } from 'react-dom'") && source.includes('createPortal(<div className="invoice-modal-backdrop"') && source.includes('document.body)}')],
  ['invoice dialog uses the shared high-priority global dialog layer', source.includes('z-index:20000;isolation:isolate') && source.includes('z-index:20001;')],
  ['invoice dialog uses a bounded flex layout', source.includes('.invoice-modal{position:relative;z-index:20001;box-sizing:border-box;display:flex;flex-direction:column') && source.includes('height:min(92dvh,calc(100dvh - env(safe-area-inset-top) - env(safe-area-inset-bottom) - 24px))')],
  ['mobile invoice dialog stays inside the safe viewport', source.includes('align-items:center;justify-content:center;overflow-y:auto') && source.includes('height:calc(100dvh - env(safe-area-inset-top) - env(safe-area-inset-bottom) - 16px)') && source.includes('align-items:center;justify-content:center;overflow-y:auto')],
  ['invoice form is a vertically scrolling flex column', source.includes('.invoice-form{display:flex;flex-direction:column;') && source.includes('min-height:0;overflow-y:auto;overscroll-behavior:contain')],
  ['customer/business inputs cannot shrink or overflow their grid cells', source.includes('.invoice-grid label{display:grid;grid-template-columns:minmax(0,1fr);min-width:0;') && source.includes('.invoice-modal .invoice-grid label>*{width:100%;min-width:0;max-width:100%')],
  ['invoice payable summary is forced to the end of the normal form flow', source.includes('.invoice-submit{position:static!important;inset:auto!important;order:999;') && source.includes('transform:none!important') && !source.includes('position:sticky;bottom:0;z-index:5')],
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
