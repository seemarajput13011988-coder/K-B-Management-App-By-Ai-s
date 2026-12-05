import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import type { FormEvent } from 'react';
import { api } from './lib/api';
import { CircleDollarSign, ClipboardList, Download, Edit3, PackagePlus, RefreshCw, Search, Send, ShieldCheck, Sparkles, Trash2, Wifi, X } from 'lucide-react';

type Plan = { id:string; name:string; provider:string; speed:string; data:string; price:number; note:string; details?:string; connectionType:string; featured:boolean; active:boolean };
type Booking = { id:string; requestId?:string; customerId:string; customerName:string; phone:string; email?:string; address:string; planId?:string; planName:string; amount:number; status:string; paymentStatus?:string; paymentConfirmedAt?:string; invoiceId?:string; createdAt:string; updatedAt?:string; adminNotes?:string; appointmentAt?:string; statusHistory?:Array<{status:string;at:string;byName?:string;message?:string}> };
const STATUSES = ['Request Submitted','Under Admin Review','Contact Pending','Customer Contacted','Approved','Installation Scheduled','Technician Assigned','Installation Completed','Connection Activated','Rejected','Cancelled'];
const money = (value:number) => '₹' + Number(value || 0).toLocaleString('en-IN');
const dateTime = (value:string) => { if(!value)return '—'; const date=new Date(value); return Number.isFinite(date.getTime())?date.toLocaleString('en-IN',{dateStyle:'medium',timeStyle:'short'}):'—'; };
const localDateTime = (value?:string) => { if(!value)return ''; const date=new Date(value); if(!Number.isFinite(date.getTime()))return ''; const pad=(n:number)=>String(n).padStart(2,'0'); return date.getFullYear()+'-'+pad(date.getMonth()+1)+'-'+pad(date.getDate())+'T'+pad(date.getHours())+':'+pad(date.getMinutes()); };

export default function PortalControlWorkspace({ flash }: { flash:(message:string)=>void }) {
  const flashRef=useRef(flash);
  flashRef.current=flash;
  const [tab,setTab]=useState<'requests'|'plans'>('requests');
  const [requests,setRequests]=useState<Booking[]>([]);
  const [plans,setPlans]=useState<Plan[]>([]);
  const [loading,setLoading]=useState(true);
  const [busy,setBusy]=useState('');
  const [search,setSearch]=useState('');
  const [filter,setFilter]=useState('All');
  const [editing,setEditing]=useState<Plan|null>(null);
  const [showPlan,setShowPlan]=useState(false);
  const [planForm,setPlanForm]=useState({name:'',provider:'K&B NET SERVICE',speed:'',data:'',price:'',note:'',details:'',connectionType:'Fibre',featured:false,active:true});
  const [paymentFor,setPaymentFor]=useState<Booking|null>(null);
  const [notesDraft,setNotesDraft]=useState<Record<string,string>>({});
  const [appointmentDraft,setAppointmentDraft]=useState<Record<string,string>>({});
  const [paymentForm,setPaymentForm]=useState({amount:'',method:'Cash',paidAt:new Date().toISOString().slice(0,10)});\n  const [aiInput,setAiInput]=useState('');\n  const [aiBusy,setAiBusy]=useState(false);\n  const [aiMessages,setAiMessages]=useState<Array<{role:'user'|'assistant';content:string}>>([]);

  const load=useCallback(async(silent=false)=>{
    if(!silent)setLoading(true);
    try {
      const [requestResult,planResult]=await Promise.all([
        api.get<{items:Booking[]}>('/api/customer-portal/requests'),
        api.get<{items:Plan[]}>('/api/plans')
      ]);
      setRequests(requestResult.data.items||[]);
      setPlans(planResult.data.items||[]);
    } catch(error) {
      flashRef.current(error instanceof Error?error.message:'Could not load Customer Portal Control.');
    } finally { setLoading(false); }
  },[]);
  useEffect(()=>{void load();},[load]);

  const visibleRequests=useMemo(()=>requests.filter(item=>{
    const matches=[item.requestId,item.customerName,item.phone,item.address,item.planName,item.id].join(' ').toLowerCase().includes(search.trim().toLowerCase());
    const age=Date.now()-Date.parse(item.createdAt||'');
    const needsFollowUp=['Request Submitted','Under Admin Review','Contact Pending','Customer Contacted'].includes(item.status)&&Number.isFinite(age)&&age>24*60*60*1000;
    const appointmentTime=item.appointmentAt?Date.parse(item.appointmentAt):NaN;
    const upcomingAppointment=Number.isFinite(appointmentTime)&&appointmentTime>=Date.now();
    return matches&&(filter==='All'||(filter==='Payment pending'?!item.paymentConfirmedAt:filter==='Needs follow-up'?needsFollowUp:filter==='Upcoming appointments'?upcomingAppointment:item.status===filter));
  }).sort((a,b)=>(Date.parse(b.createdAt||'')||0)-(Date.parse(a.createdAt||'')||0)),[requests,search,filter]);

  function exportRequests(){
    const columns=['Request ID','Customer','Phone','Email','Address','Plan','Amount','Status','Payment status','Appointment','Invoice','Submitted'];
    const rows=visibleRequests.map(item=>[item.requestId||item.id,item.customerName,item.phone,item.email||'',item.address,item.planName,item.amount,item.status,item.paymentConfirmedAt?'Paid':'Pending',item.appointmentAt||'',item.invoiceId||'',item.createdAt]);
    const csv=[columns,...rows].map(row=>row.map(value=>'"'+String(value??'').replace(/"/g,'""')+'"').join(',')).join('\r\n');
    const blob=new Blob(['\uFEFF'+csv],{type:'text/csv;charset=utf-8'});
    const url=URL.createObjectURL(blob);
    const link=document.createElement('a');link.href=url;link.download='kb-customer-requests-'+new Date().toISOString().slice(0,10)+'.csv';document.body.appendChild(link);link.click();link.remove();URL.revokeObjectURL(url);
    flash('Exported '+visibleRequests.length+' visible booking requests.');
  }
  async function askKbAi(event:FormEvent<HTMLFormElement>){
    event.preventDefault();
    const message=aiInput.trim();
    if(!message||aiBusy)return;
    setAiMessages(previous=>[...previous,{role:'user',content:message}]);
    setAiInput('');setAiBusy(true);
    try{
      const result=await api.post<{answer:string}>('/api/ai/assist',{mode:'admin',message});
      setAiMessages(previous=>[...previous,{role:'assistant',content:result.data.answer}]);
    }catch(error){
      setAiMessages(previous=>[...previous,{role:'assistant',content:error instanceof Error?error.message:'K&B AI is temporarily unavailable.'}]);
    }finally{setAiBusy(false);}
  }
  async function updateStatus(item:Booking,status:string){
    setBusy(item.id);
    try { await api.put('/api/customer-portal/requests/'+encodeURIComponent(item.id),{status}); await load(true); flash('Request status updated.'); }
    catch(error){flash(error instanceof Error?error.message:'Could not update request.');}
    finally{setBusy('');}
  }
  async function saveAppointment(item:Booking){
    const appointmentAt=appointmentDraft[item.id]||'';
    if(appointmentAt && !Number.isFinite(new Date(appointmentAt).getTime())){flash('Choose a valid appointment date and time.');return;}
    setBusy(item.id);
    try { await api.put('/api/customer-portal/requests/'+encodeURIComponent(item.id),{appointmentAt:appointmentAt?new Date(appointmentAt).toISOString():''}); await load(true); flash(appointmentAt?'Installation appointment saved.':'Appointment cleared.'); }
    catch(error){flash(error instanceof Error?error.message:'Could not save appointment.');}
    finally{setBusy('');}
  }
  async function saveAdminNotes(item:Booking){
    const adminNotes=notesDraft[item.id]??item.adminNotes??'';
    setBusy(item.id);
    try { await api.put('/api/customer-portal/requests/'+encodeURIComponent(item.id),{adminNotes}); await load(true); flashRef.current('Private admin note saved.'); }
    catch(error){flashRef.current(error instanceof Error?error.message:'Could not save admin note.');}
    finally{setBusy('');}
  }
  async function confirmPayment(){
    if(!paymentFor)return;
    const amount=Number(paymentForm.amount);
    if(!Number.isFinite(amount)||amount<=0||amount>1000000){flash('Enter a valid payment amount.');return;}
    setBusy(paymentFor.id);
    try {
      const result=await api.post<{invoiceId:string;alreadyConfirmed?:boolean}>('/api/customer-portal/requests/'+encodeURIComponent(paymentFor.id)+'/confirm-payment',{amount,method:paymentForm.method,paidAt:paymentForm.paidAt});
      setPaymentFor(null);await load(true);
      flash(result.data.alreadyConfirmed?'Payment was already confirmed; the existing invoice is unchanged.':'Payment confirmed. Invoice '+result.data.invoiceId+' is ready for the customer.');
    } catch(error){flash(error instanceof Error?error.message:'Could not confirm payment.');}
    finally{setBusy('');}
  }
  function startPlan(plan?:Plan){
    setEditing(plan||null);
    setPlanForm(plan?{name:plan.name,provider:plan.provider,speed:plan.speed,data:plan.data,price:String(plan.price),note:plan.note||'',details:plan.details||'',connectionType:plan.connectionType||'Fibre',featured:!!plan.featured,active:!!plan.active}:{name:'',provider:'K&B NET SERVICE',speed:'',data:'',price:'',note:'',details:'',connectionType:'Fibre',featured:false,active:true});
    setShowPlan(true);
  }
  async function savePlan(event:FormEvent){
    event.preventDefault();
    const price=Number(planForm.price);
    if(!planForm.name.trim()||!planForm.speed.trim()||!Number.isFinite(price)||price<0||price>1000000){flash('Enter a plan name, speed and valid price.');return;}
    setBusy('plan');
    const payload={...planForm,price,name:planForm.name.trim(),speed:planForm.speed.trim(),data:planForm.data.trim(),provider:planForm.provider.trim(),note:planForm.note.trim(),details:planForm.details.trim()};
    try { if(editing)await api.put('/api/plans/'+encodeURIComponent(editing.id),payload);else await api.post('/api/plans',payload);setShowPlan(false);await load(true);flash(editing?'Plan updated.':'Plan added.'); }
    catch(error){flash(error instanceof Error?error.message:'Could not save plan.');}
    finally{setBusy('');}
  }
  async function archivePlan(plan:Plan){
    if(!window.confirm((plan.active?'Archive ':'Restore ')+plan.name+'? Existing customer records will remain unchanged.'))return;
    setBusy(plan.id);
    try{await api.put('/api/plans/'+encodeURIComponent(plan.id),{...plan,active:!plan.active});await load(true);flash(plan.active?'Plan archived.':'Plan restored.');}
    catch(error){flash(error instanceof Error?error.message:'Could not update plan.');}
    finally{setBusy('');}
  }
  async function deletePlan(plan:Plan){
    if(!window.confirm('Permanently remove '+plan.name+'? This is allowed only when no customer record is linked to the plan.'))return;
    setBusy(plan.id);
    try{await api.delete('/api/plans/'+encodeURIComponent(plan.id));await load(true);flash('Plan removed.');}
    catch(error){flash(error instanceof Error?error.message:'Could not remove plan.');}
    finally{setBusy('');}
  }

  return <section className="portal-control-workspace">
    <div className="portal-control-hero"><div><span className="portal-control-kicker"><ShieldCheck size={14}/> ADMIN ONLY · CUSTOMER NEXUS</span><h2>Customer Portal Control</h2><p>Manage public plans, review customer booking requests and confirm payments. Customer payments are handled directly with your office, not through online checkout.</p></div><button className="btn secondary" onClick={()=>void load()} disabled={loading}><RefreshCw size={15}/> Refresh</button></div>
    <details className="kb-ai-admin">
      <summary><span><Sparkles size={17}/> K&B AI Admin Assistant</span><small>Read-only insights · Requests, follow-ups and plans</small></summary>
      <div className="kb-ai-admin-chat" aria-live="polite">
        {aiMessages.length===0&&<p className="kb-ai-admin-empty">Ask about request workload, overdue follow-ups, upcoming appointments or active plans. K&B AI cannot change records or confirm payments.</p>}
        {aiMessages.map((item,index)=><article key={index} className={'kb-ai-admin-message '+item.role}><b>{item.role==='user'?'You':'K&B AI'}</b><p>{item.content}</p></article>)}
        {aiBusy&&<p className="kb-ai-admin-loading">K&B AI is preparing an answer…</p>}
      </div>
      <form className="kb-ai-admin-form" onSubmit={askKbAi}><input value={aiInput} onChange={event=>setAiInput(event.target.value)} maxLength={1600} placeholder="Ask K&B AI about your portal operations…" aria-label="Ask K&B AI" disabled={aiBusy}/><button className="btn primary compact" type="submit" disabled={aiBusy||!aiInput.trim()}><Send size={15}/> Ask</button></form>
    </details>
    <div className="portal-control-tabs"><button className={tab==='requests'?'active':''} onClick={()=>setTab('requests')}><ClipboardList size={16}/> Booking requests <b>{requests.length}</b></button><button className={tab==='plans'?'active':''} onClick={()=>setTab('plans')}><Wifi size={16}/> Plans & offers <b>{plans.length}</b></button></div>
    {tab==='requests'?<div className="portal-control-panel">
      <div className="portal-control-toolbar"><label><Search size={16}/><input value={search} onChange={e=>setSearch(e.target.value)} placeholder="Search customer, phone, request or plan"/></label><select value={filter} onChange={e=>setFilter(e.target.value)}><option>All</option><option>Needs follow-up</option><option>Upcoming appointments</option><option>Payment pending</option>{STATUSES.map(status=><option key={status}>{status}</option>)}</select><button type="button" className="btn secondary compact" onClick={exportRequests} disabled={!visibleRequests.length}><Download size={15}/> Export CSV</button></div>
      <div className="portal-request-summary"><article><span>New requests</span><strong>{requests.filter(item=>['Request Submitted','Under Admin Review','Contact Pending'].includes(item.status)).length}</strong><small>Need review or contact</small></article><article><span>Needs follow-up</span><strong>{requests.filter(item=>['Request Submitted','Under Admin Review','Contact Pending','Customer Contacted'].includes(item.status)&&Date.now()-Date.parse(item.createdAt||'')>24*60*60*1000).length}</strong><small>Open for more than 24 hours</small></article><article><span>Appointments</span><strong>{requests.filter(item=>!!item.appointmentAt).length}</strong><small>Visits scheduled</small></article><article><span>Payment pending</span><strong>{requests.filter(item=>!item.paymentConfirmedAt).length}</strong><small>Awaiting office confirmation</small></article></div>
      {loading?<p className="portal-control-empty">Loading booking requests…</p>:visibleRequests.length===0?<p className="portal-control-empty">No booking requests match this filter. New requests will appear here after the customer portal is connected to this API.</p>:<div className="portal-request-list">{visibleRequests.map(item=><article className="portal-request-card" key={item.id}>
        <div className="portal-request-top"><div><span className="portal-request-ref">{item.requestId||item.id}</span><h3>{item.customerName||'Customer'}</h3><p>{item.phone} · {item.address||'Address not provided'}</p><div className="portal-request-contact"><a href={'tel:'+item.phone}>Call customer</a><a href={'https://wa.me/91'+String(item.phone||'').replace(/\D/g,'').replace(/^91/,'')} target="_blank" rel="noreferrer">Open WhatsApp</a></div></div><span className={'portal-request-status '+(item.paymentConfirmedAt?'paid':'pending')}>{item.paymentConfirmedAt?'Payment confirmed':item.status}</span></div>
        <div className="portal-request-meta"><span><b>Plan</b>{item.planName||'—'}</span><span><b>Request amount</b>{money(item.amount||0)}</span><span><b>Submitted</b>{dateTime(item.createdAt)}</span><span><b>Invoice</b>{item.invoiceId||'Not generated'}</span></div>
        <details className="portal-request-history"><summary>Request activity history <span>{item.statusHistory?.length||0} updates</span></summary>{item.statusHistory?.length?<ol>{[...item.statusHistory].sort((a,b)=>Date.parse(b.at||'')-Date.parse(a.at||'')).map((entry,index)=><li key={entry.at+'-'+index}><b>{entry.status}</b><time>{dateTime(entry.at)}</time>{entry.byName&&<small>By {entry.byName}</small>}{entry.message&&<p>{entry.message}</p>}</li>)}</ol>:<p>No status history has been recorded yet.</p>}</details>

        <div className="portal-request-actions"><label>Status <select disabled={busy===item.id} value={item.status||'Request Submitted'} onChange={e=>void updateStatus(item,e.target.value)}>{STATUSES.map(status=><option key={status}>{status}</option>)}</select></label><button className="btn secondary compact" disabled={!!item.paymentConfirmedAt||busy===item.id} onClick={()=>{setPaymentFor(item);setPaymentForm({amount:String(item.amount||''),method:'Cash',paidAt:new Date().toISOString().slice(0,10)});}}><CircleDollarSign size={15}/>{item.paymentConfirmedAt?'Paid':'Confirm payment & invoice'}</button></div>
        <div className="portal-request-appointment"><label>Installation / visit appointment<input type="datetime-local" value={appointmentDraft[item.id]??localDateTime(item.appointmentAt)} min={new Date().toISOString().slice(0,16)} onChange={e=>setAppointmentDraft(previous=>({...previous,[item.id]:e.target.value}))}/></label><button type="button" className="btn secondary compact" disabled={busy===item.id||(appointmentDraft[item.id]??localDateTime(item.appointmentAt))===localDateTime(item.appointmentAt)} onClick={()=>void saveAppointment(item)}>Save appointment</button><small>{item.appointmentAt?'Scheduled: '+dateTime(item.appointmentAt):'No appointment scheduled yet'}</small></div>
        <div className="portal-request-admin-note"><label>Private admin notes<textarea rows={2} maxLength={1000} value={notesDraft[item.id]??item.adminNotes??''} onChange={e=>setNotesDraft(previous=>({...previous,[item.id]:e.target.value}))} placeholder="Call outcome, installation details, follow-up…"/></label><button type="button" className="btn secondary compact" disabled={busy===item.id||(notesDraft[item.id]??item.adminNotes??'')===(item.adminNotes??'')} onClick={()=>void saveAdminNotes(item)}>Save note</button></div>
      </article>)}</div>}
    </div>:<div className="portal-control-panel">
      <div className="portal-control-toolbar"><div><h3>Public plan catalogue</h3><p>Changes here should be reflected in Customer Nexus once its frontend reads the shared plans API.</p></div><button className="btn primary" onClick={()=>startPlan()}><PackagePlus size={16}/> Add plan</button></div>
      <div className="portal-plan-list">{plans.map(plan=><article className="portal-plan-row" key={plan.id}><div className="portal-plan-icon"><Wifi size={20}/></div><div className="portal-plan-copy"><b>{plan.name}</b><span>{plan.speed} · {plan.data} · {plan.connectionType}</span><small>{plan.provider} · {money(plan.price)} / month {plan.featured?'· Featured':''}</small></div><span className={'portal-plan-state '+(plan.active?'active':'archived')}>{plan.active?'Published':'Archived'}</span><button className="row-action" title="Edit plan" onClick={()=>startPlan(plan)}><Edit3 size={15}/></button><button className="btn secondary compact" disabled={busy===plan.id} onClick={()=>void archivePlan(plan)}>{plan.active?'Archive':'Restore'}</button><button className="row-action danger" disabled={busy===plan.id} title="Remove plan" aria-label={'Remove '+plan.name} onClick={()=>void deletePlan(plan)}><Trash2 size={15}/></button></article>)}</div>
    </div>}
    {showPlan&&<div className="modal-backdrop" role="presentation" onMouseDown={e=>{if(e.target===e.currentTarget)setShowPlan(false);}}><form className="modal portal-plan-modal" onSubmit={savePlan}><div className="modal-head"><div><h2>{editing?'Edit plan':'Add plan'}</h2><p>Plan changes are saved to the shared K&B plans catalogue.</p></div><button type="button" className="row-action" onClick={()=>setShowPlan(false)} aria-label="Close"><X size={18}/></button></div><div className="portal-plan-form"><label>Plan name<input required maxLength={80} value={planForm.name} onChange={e=>setPlanForm({...planForm,name:e.target.value})}/></label><label>Provider<input required maxLength={80} value={planForm.provider} onChange={e=>setPlanForm({...planForm,provider:e.target.value})}/></label><label>Speed<input required maxLength={40} value={planForm.speed} onChange={e=>setPlanForm({...planForm,speed:e.target.value})}/></label><label>Monthly data<input maxLength={60} value={planForm.data} onChange={e=>setPlanForm({...planForm,data:e.target.value})}/></label><label>Monthly price (₹)<input required type="number" min="0" max="1000000" step="0.01" value={planForm.price} onChange={e=>setPlanForm({...planForm,price:e.target.value})}/></label><label>Connection type<select value={planForm.connectionType} onChange={e=>setPlanForm({...planForm,connectionType:e.target.value})}><option>Fibre</option><option>Air Fibre</option><option>Wireless</option><option>Cable</option></select></label><label className="portal-plan-wide">Offer details<textarea rows={3} value={planForm.details} onChange={e=>setPlanForm({...planForm,details:e.target.value})}/></label><label className="portal-plan-wide">Short note<input maxLength={180} value={planForm.note} onChange={e=>setPlanForm({...planForm,note:e.target.value})}/></label><label className="portal-plan-check"><input type="checkbox" checked={planForm.featured} onChange={e=>setPlanForm({...planForm,featured:e.target.checked})}/> Featured plan</label><label className="portal-plan-check"><input type="checkbox" checked={planForm.active} onChange={e=>setPlanForm({...planForm,active:e.target.checked})}/> Published to portal</label></div><div className="modal-actions"><button type="button" className="btn secondary" onClick={()=>setShowPlan(false)}>Cancel</button><button type="submit" className="btn primary" disabled={busy==='plan'}>{busy==='plan'?'Saving…':'Save plan'}</button></div></form></div>}
    {paymentFor&&<div className="modal-backdrop" role="presentation"><form className="modal portal-payment-modal" onSubmit={e=>{e.preventDefault();void confirmPayment();}}><div className="modal-head"><div><h2>Confirm customer payment</h2><p>{paymentFor.customerName} · {paymentFor.requestId||paymentFor.id}</p></div><button type="button" className="row-action" onClick={()=>setPaymentFor(null)} aria-label="Close"><X size={18}/></button></div><div className="portal-plan-form"><label>Amount received (₹)<input required type="number" min="0.01" max="1000000" step="0.01" value={paymentForm.amount} onChange={e=>setPaymentForm({...paymentForm,amount:e.target.value})}/></label><label>Payment method<select value={paymentForm.method} onChange={e=>setPaymentForm({...paymentForm,method:e.target.value})}><option>Cash</option><option>UPI</option><option>Bank transfer</option><option>Cheque</option><option>Other</option></select></label><label>Payment date<input required type="date" value={paymentForm.paidAt} onChange={e=>setPaymentForm({...paymentForm,paidAt:e.target.value})}/></label></div><p className="portal-payment-warning">This records payment received by your office. It does not charge the customer. An invoice is created only after this confirmation.</p><div className="modal-actions"><button type="button" className="btn secondary" onClick={()=>setPaymentFor(null)}>Cancel</button><button type="submit" className="btn primary" disabled={!!busy}>Confirm payment & generate invoice</button></div></form></div>}
  </section>;
}
