import { useEffect, useState } from 'react';
import { api, subscribeToApiChanges } from './lib/api';
import { MapPin, RefreshCw, Save, ExternalLink, LocateFixed } from 'lucide-react';

type StaffMember = { id: string; displayName: string; active: boolean };
type LiveLocation = {
  staffId: string; staffName: string; latitude: number; longitude: number;
  accuracy: number; capturedAt: string; source?: string;
};
type SavedLocation = {
  id: string; staffId: string; staffName: string; latitude: number; longitude: number;
  accuracy: number; address: string; capturedAt: string; savedAt: string; savedByName: string;
};
const stamp=(value?:string)=>value?new Date(value).toLocaleString('en-IN',{dateStyle:'medium',timeStyle:'short'}):'—';
const mapsUrl=(lat:number,lng:number)=>'https://www.google.com/maps/search/?api=1&query='+encodeURIComponent(lat+','+lng);
const mapsEmbedUrl=(lat:number,lng:number)=>'https://maps.google.com/maps?q='+encodeURIComponent(lat+','+lng)+'&z=16&output=embed';
const hasValidCoordinates=(lat:number,lng:number)=>Number.isFinite(lat)&&Number.isFinite(lng)&&lat>=-90&&lat<=90&&lng>=-180&&lng<=180;

export default function GpsTrackingWorkspace({flash}:{flash:(message:string)=>void}) {
  const [staff,setStaff]=useState<StaffMember[]>([]);
  const [onShiftIds,setOnShiftIds]=useState<string[]>([]);
  const [requestingStaffId,setRequestingStaffId]=useState('');
  const [saved,setSaved]=useState<SavedLocation[]>([]);
  const [liveLocation,setLiveLocation]=useState<LiveLocation|null>(null);
  const [selectedStaff,setSelectedStaff]=useState<StaffMember|null>(null);
  const [busyStaffId,setBusyStaffId]=useState('');
  const [loading,setLoading]=useState(true);
  const [section,setSection]=useState<'live'|'saved'>('live');
  const [locationFresh,setLocationFresh]=useState(false);
  const [locationAge,setLocationAge]=useState<number|null>(null);
  const [locationStatus,setLocationStatus]=useState('location-unavailable');
  const [gpsDeadline,setGpsDeadline]=useState<string|null>(null);
  const [gpsCancelled,setGpsCancelled]=useState(false);

  async function load() {
    setLoading(true);
    try {
      const [staffResult,savedResult,attendanceResult]=await Promise.all([
        api.get<{items:StaffMember[]}>('/api/staff'),
        api.get<{items:SavedLocation[]}>('/api/saved-locations'),
        api.get<{items:Array<{userId:string;checkOutAt?:string;autoCheckoutAt?:string;scheduledEndAt?:string;gpsRestartRequired?:boolean;gpsCancelled?:boolean;status?:string}>}>('/api/attendance')
      ]);
      setStaff((staffResult.data.items||[]).filter(item=>item.active));
      setSaved(savedResult.data.items||[]);
      const activeIds=(attendanceResult.data.items||[]).filter(item=>{
        const status=String(item.status||'').toLowerCase();
        const deadline=Date.parse(item.autoCheckoutAt||item.scheduledEndAt||'');
        return !item.checkOutAt&&!item.gpsRestartRequired&&!item.gpsCancelled&&!status.includes('cancelled')&&!status.includes('completed')&&Number.isFinite(deadline)&&deadline>Date.now();
      }).map(item=>item.userId);
      setOnShiftIds(Array.from(new Set(activeIds)));
    } catch(error) {
      flash(error instanceof Error?error.message:'Could not load GPS tracking records.');
    } finally { setLoading(false); }
  }
  useEffect(()=>{void load();},[]);
  useEffect(()=>{
    let stopped=false;
    const refreshShiftStatus=async()=>{
      try{
        const result=await api.get<{items:Array<{userId:string;checkOutAt?:string;autoCheckoutAt?:string;scheduledEndAt?:string;gpsRestartRequired?:boolean;gpsCancelled?:boolean;status?:string}>}>('/api/attendance');
        if(stopped)return;
        const activeIds=(result.data.items||[]).filter(item=>{
          const status=String(item.status||'').toLowerCase();
          const deadline=Date.parse(item.autoCheckoutAt||item.scheduledEndAt||'');
          return !item.checkOutAt&&!item.gpsRestartRequired&&!item.gpsCancelled&&!status.includes('cancelled')&&!status.includes('completed')&&Number.isFinite(deadline)&&deadline>Date.now();
        }).map(item=>item.userId);
        setOnShiftIds(Array.from(new Set(activeIds)));
      }catch{/* Keep the last server-confirmed active-shift list while offline. */}
    };
    void refreshShiftStatus();
    const timer=window.setInterval(()=>void refreshShiftStatus(),15000);
    return()=>{stopped=true;window.clearInterval(timer);};
  },[]);
  useEffect(()=>subscribeToApiChanges(()=>{void load();}),[]);

  async function requestOneTimeLocation(member:StaffMember) {
    setRequestingStaffId(member.id);
    try {
      await api.post('/api/location-requests',{staffId:member.id});
      setSelectedStaff(member);
      flash('One-time GPS request sent to '+member.displayName+'. They must respond in the app during their active shift.');
    } catch(error) {
      flash(error instanceof Error?error.message:'Could not send the one-time location request.');
    } finally { setRequestingStaffId(''); }
  }

  async function getLiveLocation(member:StaffMember) {
    setBusyStaffId(member.id);
    setSelectedStaff(member);
    setLiveLocation(null);
    setLocationFresh(false);
    setLocationAge(null);
    setLocationStatus('pending');
    setGpsDeadline(null);
    setGpsCancelled(false);
    try {
      // Check the current shift and phone GPS state before sending a request.
      // This prevents a generic request error when the staff member is off shift.
      const availability = await api.get<{status?:string;deadlineAt?:string;cancelled?:boolean;item?:LiveLocation|null;isFresh?:boolean;ageSeconds?:number|null}>(
        '/api/staff/'+encodeURIComponent(member.id)+'/live-location'
      );
      const availabilityStatus = String(availability.data.status || '');
      if (availabilityStatus === 'shift-not-active') {
        setLocationStatus('shift-not-active');
        flash(member.displayName+' is not on shift, so their location cannot be viewed right now.');
        return;
      }
      if (availabilityStatus === 'gps-off') {
        setLocationStatus('gps-off');
        setGpsDeadline(availability.data.deadlineAt || null);
        setGpsCancelled(availability.data.cancelled === true);
        flash(availability.data.cancelled
          ? 'GPS is turned off and this shift has ended. An administrator needs to restart the shift.'
          : 'GPS is turned off on '+member.displayName+'’s phone. Their location cannot be viewed until it is turned back on.');
        return;
      }
      // Reuse a very recent server-confirmed point immediately. If it is older
      // than 20 seconds, request a new fix from the staff phone instead.
      if (availability.data.isFresh === true && availability.data.item &&
          (availability.data.ageSeconds ?? 999) <= 20 &&
          hasValidCoordinates(Number(availability.data.item.latitude),Number(availability.data.item.longitude))) {
        setLiveLocation(availability.data.item);
        setLocationFresh(true);
        setLocationAge(availability.data.ageSeconds ?? 0);
        setLocationStatus('live');
        flash('Latest fresh GPS location loaded for '+member.displayName+'.');
        return;
      }
      // The staff app shares its next fresh phone location in response.
      const created = await api.post<{id:string;expiresAt?:string}>('/api/location-requests',{staffId:member.id});
      const requestId = created.data.id;
      if (!requestId) throw new Error('The server did not create a location request.');
      const deadline = Date.now() + 35000;
      while (Date.now() < deadline) {
        const result = await api.get<{item?: (LiveLocation & {status?:string}) | null;isFresh?:boolean;ageSeconds?:number|null}>(
          '/api/location-requests/'+encodeURIComponent(requestId)
        );
        const requestItem = result.data.item;
        const requestStatus = String(requestItem?.status || 'pending');
        if (requestStatus === 'captured') {
          if (requestItem && result.data.isFresh === true && hasValidCoordinates(Number(requestItem.latitude),Number(requestItem.longitude))) {
            setLiveLocation(requestItem);
            setLocationFresh(true);
            setLocationAge(result.data.ageSeconds ?? 0);
            setLocationStatus('live');
            flash('Fresh GPS location received from '+member.displayName+'’s phone.');
            return;
          }
          setLocationStatus('location-unavailable');
          flash('The phone shared an old location. Please ask the staff member to open the app and try again.');
          return;
        }
        if (requestStatus === 'unavailable' || requestStatus === 'expired') {
          setLocationStatus('location-unavailable');
          flash(requestStatus === 'expired' ? 'The location request expired. Please try again.' : 'GPS is turned off or unavailable on '+member.displayName+'’s phone.');
          return;
        }
        setLocationStatus('pending');
        await new Promise(resolve=>window.setTimeout(resolve,1200));
      }
      setLocationStatus('location-unavailable');
      flash('No location came from '+member.displayName+'’s phone. Check that Location is turned on and the phone has an internet connection.');
    } catch(error) {
      setLocationStatus('location-unavailable');
      const message = error instanceof Error ? error.message : '';
      if (/active.*shift|shift.*active|authorised shift/i.test(message)) {
        setLocationStatus('shift-not-active');
        flash(member.displayName+' is not on shift, so their location cannot be viewed right now.');
      } else if (/gps|location.*disabled|location.*unavailable/i.test(message)) {
        setLocationStatus('gps-off');
        flash('GPS is turned off or unavailable on '+member.displayName+'’s phone. Check that phone’s location setting and try again.');
      } else {
        setLocationStatus('location-unavailable');
        flash('Could not get '+member.displayName+'’s location. Check that their phone is connected and try again.');
      }
    } finally { setBusyStaffId(''); }
  }

  // Refresh the selected staff member's map data frequently; the server marks points older than 30 seconds stale.
  // Pause this cached-point refresh while a new server-mediated GPS request is pending.
  useEffect(()=>{
    if(!selectedStaff || section!=='live' || busyStaffId===selectedStaff.id) return;
    let active=true;
    const refresh=async()=>{
      try{
        const result=await api.get<{item?:LiveLocation|null;isFresh?:boolean;ageSeconds?:number|null;status?:string;deadlineAt?:string;cancelled?:boolean}>('/api/staff/'+encodeURIComponent(selectedStaff.id)+'/live-location');
        if(!active)return;
        const item=result.data.item||null;
        setLocationStatus(result.data.status || (result.data.isFresh?'live':'stale'));
        setGpsDeadline(result.data.deadlineAt||null);
        setGpsCancelled(result.data.cancelled===true);
        if(item)setLiveLocation(item);
        setLocationFresh(result.data.isFresh===true);
        setLocationAge(result.data.ageSeconds??(item?Math.max(0,Math.floor((Date.now()-new Date(item.capturedAt).getTime())/1000)):null));
      }catch{
        // Keep the last successful point visible and let its age/status communicate staleness.
        if(active)setLocationFresh(false);
      }
    };
    void refresh();
    const timer=window.setInterval(()=>void refresh(),5000);
    return()=>{active=false;window.clearInterval(timer);};
  },[selectedStaff?.id,section,busyStaffId]);

  async function saveLocation() {
    if(!liveLocation)return;
    try{
      const capturedAt=liveLocation.capturedAt;
      const record={...liveLocation,address:'Coordinates available in Google Maps',savedAt:new Date().toISOString(),savedByName:'Admin'};
      await api.post<{id:string}>('/api/saved-locations',{staffId:record.staffId,staffName:record.staffName,latitude:record.latitude,longitude:record.longitude,accuracy:record.accuracy,capturedAt});
      const refreshed=await api.get<{items:SavedLocation[]}>('/api/saved-locations');
      setSaved(refreshed.data.items||[]);
      flash('Live location saved.');
    }catch(error){flash(error instanceof Error?error.message:'Could not save this location.');}
  }

  return <section className="panel gps-workspace">
    <div className="toolbar">
      <div><h2>GPS Tracking</h2><p className="subtle">Select a staff member to load their latest shared live location.</p></div>
      <button className="btn secondary" onClick={()=>void load()} disabled={loading}><RefreshCw size={15}/> Refresh staff</button>
    </div>
    <div className="gps-tabs">
      <button className={section==='live'?'active':''} onClick={()=>setSection('live')}><LocateFixed size={15}/> Live Staff Location</button>
      <button className={section==='saved'?'active':''} onClick={()=>setSection('saved')}><Save size={15}/> Saved Locations <span>{saved.length}</span></button>
    </div>
    {section==='live' ? <>
      <div className="gps-notice"><MapPin size={17}/><span>Staff location can be viewed only during an active shift, while location is turned on and the staff phone has an internet connection.</span></div>
      {loading?<p className="ops-empty">Loading staff…</p>:<div className="gps-staff-list">
        {staff.map(member=><article className="gps-staff-row" key={member.id}>
          <div className="gps-avatar"><MapPin size={17}/></div>
          <div className="gps-staff-name"><strong>{member.displayName}</strong><small>Staff account</small></div>
          <div className="gps-row-actions"><button className="btn secondary compact" disabled={!!busyStaffId||requestingStaffId===member.id||!onShiftIds.includes(member.id)} title={onShiftIds.includes(member.id)?'Ask staff to share one current GPS point':'Available only while this staff member is on an active shift'} onClick={()=>void requestOneTimeLocation(member)}>{requestingStaffId===member.id?'Sending…':'Request GPS'}</button><button className="btn primary compact" disabled={!!busyStaffId} onClick={()=>void getLiveLocation(member)}>{busyStaffId===member.id?'Fetching…':'View Location'}</button></div>
        </article>)}
        {!staff.length&&<p className="ops-empty">No active staff accounts found.</p>}
      </div>}
      {selectedStaff&&<div className="gps-result">
        <div className="gps-result-head"><div><strong>{selectedStaff.displayName}</strong><small>Latest phone location · {stamp(liveLocation?.capturedAt)}</small></div><span className={'gps-status '+(locationStatus==='gps-off'?'gps-off':locationStatus==='pending'?'pending':locationStatus==='live'&&liveLocation&&locationFresh?'captured':liveLocation?'pending':'unavailable')}>{locationStatus==='gps-off'?'GPS is turned off':locationStatus==='shift-not-active'?'Staff is not on shift':locationStatus==='pending'?'Waiting for phone location…':liveLocation?(locationFresh?'Live location':'Last known location'):'Location unavailable'}</span></div>
        {liveLocation?<>
          <div className="gps-address"><MapPin size={18}/><div><strong>{locationFresh?'Latest location received':'Showing last known location'}</strong><small>{locationAge===null?'':locationAge<60?locationAge+' seconds ago':Math.floor(locationAge/60)+' minutes ago'} · Accuracy ±{Math.round(liveLocation.accuracy||0)} m</small></div></div>
          {hasValidCoordinates(Number(liveLocation.latitude),Number(liveLocation.longitude))&&<div className="gps-map"><iframe title={'Google Map showing '+selectedStaff.displayName+' location'} src={mapsEmbedUrl(Number(liveLocation.latitude),Number(liveLocation.longitude))} loading="lazy" referrerPolicy="no-referrer-when-downgrade" allowFullScreen/></div>}
          <div className="gps-coordinates"><div><small>Latitude</small><strong>{Number(liveLocation.latitude).toFixed(6)}</strong></div><div><small>Longitude</small><strong>{Number(liveLocation.longitude).toFixed(6)}</strong></div><div><small>Captured</small><strong>{stamp(liveLocation.capturedAt)}</strong></div></div>
          <div className="gps-result-actions"><a className="btn secondary" href={mapsUrl(Number(liveLocation.latitude),Number(liveLocation.longitude))} target="_blank" rel="noreferrer"><ExternalLink size={15}/> Open in Google Maps</a><button className="btn primary" onClick={()=>void saveLocation()}><Save size={15}/> Save Location</button></div>
        </>:<p className="gps-error">{locationStatus==='gps-off'?(gpsCancelled?'GPS was turned off and the shift has ended. Ask an administrator to restart the shift.':'GPS is turned off on this staff phone. Turn on Location to share the current position. '+(gpsDeadline?'Please turn it on before '+stamp(gpsDeadline)+'.':'')):locationStatus==='shift-not-active'?'This staff member is not on shift, so their location cannot be viewed right now.':locationStatus==='pending'?'Waiting for this staff phone to share its current location…': 'No location has come from this phone yet. Check that Location is turned on and the staff member has an internet connection.'}</p>}
      </div>}
    </>:<div className="gps-saved-list">
      {loading?<p className="ops-empty">Loading saved locations…</p>:saved.length?saved.map(item=><article className="gps-saved-card" key={item.id}>
        <div><strong>{item.staffName}</strong><small>{item.address||'Coordinates available in Google Maps'}</small><small>Captured {stamp(item.capturedAt)} · Saved {stamp(item.savedAt)} by {item.savedByName||'Admin'}</small><small>{Number(item.latitude).toFixed(6)}, {Number(item.longitude).toFixed(6)} · ±{Math.round(item.accuracy||0)} m</small></div>
        <a className="btn secondary compact" href={mapsUrl(item.latitude,item.longitude)} target="_blank" rel="noreferrer"><ExternalLink size={14}/> Google Maps</a>
      </article>):<p className="ops-empty">No locations saved yet. Select a staff member and save their latest location.</p>}
    </div>}
    <style>{`
      .gps-tabs{display:flex;gap:8px;border-bottom:1px solid var(--border,#e2e8f0);margin:12px 0 16px;flex-wrap:wrap}
      .gps-tabs button{display:flex;align-items:center;gap:7px;border:0;background:transparent;color:var(--muted,#64748b);padding:11px 13px;border-bottom:2px solid transparent;font:inherit;font-size:13px;font-weight:700;cursor:pointer}
      .gps-tabs button.active{color:var(--text,#172033);border-bottom-color:var(--accent,#2563eb)}.gps-tabs span{font-size:11px;border-radius:20px;background:var(--surface-soft,#f1f5f9);padding:2px 7px}
      .gps-notice{display:flex;gap:10px;align-items:flex-start;padding:12px;border-radius:12px;background:var(--surface-soft,#f7f9fc);color:var(--muted,#526176);font-size:13px;line-height:1.5;margin-bottom:14px}
      .gps-staff-list,.gps-saved-list{display:grid;gap:9px}.gps-staff-row,.gps-saved-card{display:flex;align-items:center;gap:12px;padding:12px;border:1px solid var(--border,#e2e8f0);border-radius:12px}
      .gps-avatar{width:36px;height:36px;border-radius:10px;background:var(--surface-soft,#eff6ff);display:grid;place-items:center;color:var(--accent,#2563eb)}
      .gps-staff-name{display:grid;gap:3px;flex:1 1 160px;min-width:0}.gps-staff-name strong{min-width:0;white-space:normal!important;word-break:normal!important;overflow-wrap:break-word!important;hyphens:none!important;letter-spacing:normal!important}.gps-row-actions{display:flex;gap:7px;flex-wrap:wrap}.gps-staff-name small,.gps-result-head small,.gps-address small,.gps-saved-card small{display:block;color:var(--muted,#64748b);font-size:11px;margin-top:3px}
      .gps-result{margin-top:16px;padding:15px;border:1px solid var(--border,#dbe2ec);border-radius:14px;background:var(--surface,#fff)}
      .gps-result-head{display:flex;align-items:center;justify-content:space-between;gap:10px}.gps-status{font-size:11px;font-weight:800;border-radius:30px;padding:6px 9px;background:#f1f5f9;color:#475569;text-transform:capitalize}.gps-status.captured{background:#dcfce7;color:#166534}.gps-status.pending{background:#fef3c7;color:#92400e}.gps-status.gps-off,.gps-status.unavailable{background:#fee2e2;color:#991b1b}
      .gps-error{font-size:13px;color:#b91c1c;display:flex;align-items:center;gap:9px}
      .gps-address{display:flex;align-items:flex-start;gap:10px;margin:16px 0;color:var(--text,#172033)}.gps-address svg{color:var(--accent,#2563eb);flex:none}
      .gps-map{width:100%;aspect-ratio:16/9;min-height:220px;margin:12px 0;border:1px solid var(--border,#dbe2ec);border-radius:12px;overflow:hidden;background:var(--surface-soft,#f7f9fc)}.gps-map iframe{display:block;width:100%;height:100%;min-height:220px;border:0}.gps-coordinates{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:9px;padding:12px;border-radius:10px;background:var(--surface-soft,#f7f9fc)}.gps-coordinates small{display:block;color:var(--muted,#64748b);font-size:10px}.gps-coordinates strong{font-size:13px;overflow-wrap:anywhere}
      .gps-result-actions{display:flex;gap:8px;flex-wrap:wrap;margin-top:14px}.gps-saved-card>div{flex:1;min-width:0}.gps-saved-card>div strong{display:block}.gps-saved-card small{overflow-wrap:anywhere}
      @media(max-width:600px){.gps-coordinates{grid-template-columns:1fr}.gps-saved-card{align-items:flex-start;flex-direction:column}.gps-staff-row{flex-wrap:wrap}}
    `}</style>
  </section>;
}
