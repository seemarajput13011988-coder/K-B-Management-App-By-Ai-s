import { useMemo, useState } from 'react';
import {
  ArrowRight, ArrowUpRight, Bell, Check, ChevronDown, ChevronRight, CircleHelp,
  Clock3, CreditCard, FileText, Headphones, Home, Languages, LifeBuoy, Menu,
  MessageCircle, Phone, Play, Plus, Router, ShieldCheck, Sparkles, Wifi,
  Zap, X, Camera, Upload, UserRound, Gauge, Signal, Tv, Download, MapPin
} from 'lucide-react';
import './customer-nexus-lab.css';

type Tab = 'Home' | 'Plans' | 'Support' | 'Bills' | 'Account';

const plans = [
  { name: 'Home Fibre 30', speed: '30 Mbps', price: '₹549', data: '1.5 TB / month', extras: '400+ channels', tag: 'POPULAR CHOICE', featured: true },
  { name: 'Find your next plan', speed: 'More speed. More possibilities.', price: 'Explore', data: 'Compare available plans', extras: 'Offers managed by K&B', tag: 'PERSONALISED', featured: false },
];

export default function CustomerNexusDesignLab() {
  const [tab, setTab] = useState<Tab>('Home');
  const [language, setLanguage] = useState('EN');
  const [showLogin, setShowLogin] = useState(false);
  const [phone, setPhone] = useState('');
  const [otpRequested, setOtpRequested] = useState(false);
  const [showComplaint, setShowComplaint] = useState(false);
  const [complaint, setComplaint] = useState('');
  const [photoName, setPhotoName] = useState('');
  const [notice, setNotice] = useState('');
  const [faqOpen, setFaqOpen] = useState(0);
  const [activePlan, setActivePlan] = useState(0);
  const [menuOpen, setMenuOpen] = useState(false);

  const nav: { label: Tab; icon: typeof Home }[] = [
    { label: 'Home', icon: Home }, { label: 'Plans', icon: Wifi },
    { label: 'Support', icon: LifeBuoy }, { label: 'Bills', icon: FileText },
    { label: 'Account', icon: UserRound },
  ];

  const toast = (message: string) => {
    setNotice(message);
    window.setTimeout(() => setNotice(''), 2600);
  };

  const currentTitle = useMemo(() => ({
    Home: 'Your connection, in control.',
    Plans: 'Find your perfect connection.',
    Support: 'We’re here when you need us.',
    Bills: 'Everything clear. Everything in one place.',
    Account: 'Your K&B account.',
  }[tab]), [tab]);

  function go(next: Tab) {
    setTab(next);
    setMenuOpen(false);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  }

  return (
    <div className="knx-app">
      <div className="knx-ambient knx-ambient-one" />
      <div className="knx-ambient knx-ambient-two" />
      <header className="knx-header">
        <button className="knx-brand" onClick={() => go('Home')} aria-label="K&B home">
          <span className="knx-brand-mark"><Wifi size={21} strokeWidth={2.4}/></span>
          <span><b>K&B <i>NEXUS</i></b><small>YOUR DIGITAL HOME</small></span>
        </button>
        <nav className="knx-desktop-nav" aria-label="Main navigation">
          {nav.map(({label}) => <button key={label} className={tab === label ? 'is-active' : ''} onClick={() => go(label)}>{label}</button>)}
        </nav>
        <div className="knx-header-actions">
          <button className="knx-language" onClick={() => setLanguage(language === 'EN' ? 'HI' : language === 'HI' ? 'GU' : 'EN')}><Languages size={15}/>{language}<ChevronDown size={13}/></button>
          <button className="knx-icon-btn" aria-label="Notifications" onClick={() => toast('You’re all caught up.')}><Bell size={18}/><i/></button>
          <button className="knx-login-btn" onClick={() => setShowLogin(true)}>Sign in <ArrowUpRight size={15}/></button>
          <button className="knx-menu-btn" onClick={() => setMenuOpen(!menuOpen)} aria-label="Open menu">{menuOpen ? <X/> : <Menu/>}</button>
        </div>
      </header>

      {menuOpen && <div className="knx-mobile-menu">{nav.map(({label,icon:Icon}) => <button key={label} onClick={() => go(label)}><Icon size={18}/>{label}<ChevronRight size={16}/></button>)}</div>}

      <main className="knx-main">
        <div className="knx-page-kicker"><span className="knx-live-dot"/> K&B NET SERVICE <span className="knx-kicker-sep">/</span> CUSTOMER NEXUS <span className="knx-kicker-sep">/</span> DESIGN LAB PREVIEW</div>
        <div className="knx-page-title-row"><div><h1>{currentTitle}</h1><p>Simple controls for a better-connected everyday.</p></div><span className="knx-preview-pill">INTERACTIVE PREVIEW</span></div>

        {tab === 'Home' && <>
          <section className="knx-hero">
            <div className="knx-hero-grid"/>
            <div className="knx-hero-copy">
              <div className="knx-hero-eyebrow"><Sparkles size={14}/> THE INTERNET, REIMAGINED</div>
              <h2>Make room for<br/><em>more life.</em></h2>
              <p>Work without pauses. Stream without waiting. Keep every device in your world connected.</p>
              <div className="knx-hero-ctas"><button className="knx-primary-btn" onClick={() => go('Plans')}>Explore plans <ArrowRight size={17}/></button><button className="knx-play-btn" onClick={() => toast('Cinematic service film preview is being prepared.')}><span><Play size={13} fill="currentColor"/></span> Discover K&B</button></div>
              <div className="knx-hero-proof"><span><ShieldCheck size={15}/> Local support</span><span><Zap size={15}/> Fibre-powered</span><span><Signal size={15}/> Made for every day</span></div>
            </div>
            <div className="knx-hero-art" aria-label="Abstract fibre optic network artwork">
              <div className="knx-orbit orbit-a"/><div className="knx-orbit orbit-b"/><div className="knx-orbit orbit-c"/>
              <div className="knx-fibre-core"><div className="knx-core-inner"><Wifi size={47}/></div></div>
              <div className="knx-float-card knx-speed-card"><span className="knx-mini-icon"><Gauge size={15}/></span><span><b>Always in motion</b><small>Built around your day</small></span><i>↗</i></div>
              <div className="knx-float-card knx-tv-card"><span className="knx-mini-icon"><Tv size={16}/></span><span><b>Entertainment</b><small>400+ channels*</small></span></div>
              <div className="knx-hero-stamp">FIBRE<br/><b>FORWARD</b></div>
            </div>
            <div className="knx-hero-bottom"><span>01 — CONNECT</span><span>BUILT FOR YOUR EVERYDAY <i>✳</i></span></div>
          </section>

          <section className="knx-service-row">
            <div><span className="knx-service-icon"><Wifi/></span><span><b>Your internet</b><small>Plan and connection</small></span><ChevronRight/></div>
            <div><span className="knx-service-icon coral"><CreditCard/></span><span><b>Payments</b><small>Bills and receipts</small></span><ChevronRight/></div>
            <div><span className="knx-service-icon violet"><Headphones/></span><span><b>Need help?</b><small>We’re one tap away</small></span><ChevronRight/></div>
          </section>

          <section className="knx-section">
            <div className="knx-section-heading"><div><span className="knx-overline">MADE FOR YOUR HOME</span><h2>Good internet. <em>Great days.</em></h2></div><button className="knx-text-link" onClick={() => go('Plans')}>View plans <ArrowRight size={16}/></button></div>
            <div className="knx-plan-feature">
              <div className="knx-plan-feature-art"><div className="knx-plan-glow"/><Router size={76}/><span>HOME<br/>FIBRE</span></div>
              <div className="knx-plan-feature-info"><span className="knx-plan-tag">POPULAR CHOICE</span><h3>Home Fibre 30</h3><p>Reliable everyday connectivity for work, learning and entertainment.</p><div className="knx-plan-specs"><span><b>30</b> Mbps</span><span><b>1.5 TB</b> monthly data</span><span><b>400+</b> channels*</span></div><div className="knx-plan-price"><strong>₹549</strong><small>/ month <i>incl. GST</i></small><button className="knx-dark-btn" onClick={() => toast('Plan enquiry preview — no order has been placed.')}>View plan <ArrowRight size={16}/></button></div></div>
            </div>
            <p className="knx-footnote">*Channel availability depends on the selected service bundle. Plan details shown for design preview.</p>
          </section>

          <section className="knx-promo-band"><div><span className="knx-overline">YOUR NEXT CHAPTER STARTS HERE</span><h2>One connection.<br/><em>Countless possibilities.</em></h2><p>Discover a plan that keeps up with your world.</p><button className="knx-light-btn" onClick={() => go('Plans')}>Find your plan <ArrowRight size={16}/></button></div><div className="knx-promo-art"><div className="knx-promo-ring"/><div className="knx-promo-ring second"/><span>∞</span><small>CONNECTED<br/>TO MORE</small></div></section>

          <section className="knx-section knx-faq-section"><div className="knx-section-heading"><div><span className="knx-overline">QUICK ANSWERS</span><h2>Good to <em>know.</em></h2></div><button className="knx-text-link" onClick={() => go('Support')}>All support <ArrowRight size={16}/></button></div>{['How can I check my current plan?','How do I raise a connection complaint?','Where can I find my invoices?'].map((q,i)=><div className="knx-faq" key={q}><button onClick={() => setFaqOpen(faqOpen === i ? -1 : i)}>{q}<Plus size={18}/></button>{faqOpen === i && <p>You’ll be able to manage this directly from your K&B Customer Nexus account. Sign in to see information linked to your connection.</p>}</div>)}</section>
        </>}

        {tab === 'Plans' && <section className="knx-section knx-inner-page"><div className="knx-plans-banner"><span className="knx-overline">PLANS THAT FIT YOUR WORLD</span><h2>Choose your<br/><em>kind of connected.</em></h2><p>Compare the currently available K&B services and find the right fit.</p><div className="knx-banner-orb"><Wifi size={56}/></div></div><div className="knx-plan-list">{plans.map((plan,i)=><article key={plan.name} className={'knx-plan-card '+(activePlan===i?'selected':'')} onClick={() => setActivePlan(i)}><div className="knx-plan-card-top"><span className="knx-plan-tag">{plan.tag}</span><span className="knx-plan-radio">{activePlan===i && <Check size={13}/>}</span></div><h3>{plan.name}</h3><p>{plan.speed}</p><div className="knx-plan-card-price">{plan.price}<small>{i===0?'/ month':'plans'}</small></div><div className="knx-plan-divider"/><span><Check size={15}/>{plan.data}</span><span><Check size={15}/>{plan.extras}</span><button className={i===0?'knx-dark-btn':'knx-outline-btn'} onClick={(e) => {e.stopPropagation();toast(i===0?'Plan details preview opened.':'Plan availability will be loaded from K&B admin offers.')}}>{i===0?'View plan':'Explore options'} <ArrowRight size={15}/></button></article>)}</div><div className="knx-note-panel"><ShieldCheck/><div><b>Offers stay up to date</b><p>Promotional labels, featured plans and plan availability will be synced from the K&B management system.</p></div></div></section>}

        {tab === 'Support' && <section className="knx-section knx-inner-page"><div className="knx-support-grid"><button className="knx-support-card" onClick={() => setShowComplaint(true)}><span className="knx-service-icon coral"><MessageCircle/></span><b>Raise a complaint</b><small>Tell us what’s happening with your connection.</small><ArrowUpRight/></button><button className="knx-support-card" onClick={() => toast('Callback request preview opened.')}><span className="knx-service-icon"><Phone/></span><b>Request a callback</b><small>Ask the K&B team to contact you.</small><ArrowUpRight/></button><button className="knx-support-card" onClick={() => toast('FAQs opened below.')}><span className="knx-service-icon violet"><CircleHelp/></span><b>Help centre</b><small>Quick answers to common questions.</small><ArrowUpRight/></button></div><div className="knx-contact-panel"><div><span className="knx-overline">HERE FOR YOU</span><h2>Real people.<br/><em>Local support.</em></h2><p>Get help with your K&B connection and account.</p></div><div className="knx-contact-number"><Phone size={18}/><b>079-29992999</b><small>Support contact</small></div></div><div className="knx-section-heading"><div><span className="knx-overline">HELP CENTRE</span><h2>Frequently asked <em>questions.</em></h2></div></div>{['How do I report slow internet?','How can I update my contact details?','How do I check payment status?'].map((q,i)=><div className="knx-faq" key={q}><button onClick={() => setFaqOpen(faqOpen===i?-1:i)}>{q}<Plus size={18}/></button>{faqOpen===i && <p>Sign in to your account and use the relevant support or account section. Our team can help if you need more assistance.</p>}</div>)}</section>}

        {tab === 'Bills' && <section className="knx-section knx-inner-page"><div className="knx-bill-empty"><div className="knx-bill-icon"><FileText size={32}/></div><span className="knx-overline">YOUR BILLING SPACE</span><h2>All your bills.<br/><em>One clear view.</em></h2><p>Sign in to view your current dues, payment history and downloadable invoices.</p><button className="knx-primary-btn" onClick={() => setShowLogin(true)}>Sign in to view bills <ArrowRight size={16}/></button></div><div className="knx-bill-features"><span><CreditCard/>Payment status</span><span><Download/>Invoice downloads</span><span><ShieldCheck/>Secure account access</span></div></section>}

        {tab === 'Account' && <section className="knx-section knx-inner-page"><div className="knx-account-panel"><div className="knx-account-avatar"><UserRound size={30}/></div><span className="knx-overline">CUSTOMER ACCOUNT</span><h2>Your connection,<br/><em>your details.</em></h2><p>Sign in securely to access your plan, payment records, service requests and account details.</p><button className="knx-primary-btn" onClick={() => setShowLogin(true)}>Sign in / Create account <ArrowRight size={16}/></button></div><div className="knx-account-list"><div><ShieldCheck/><span><b>Secure sign-in</b><small>OTP-based access</small></span><ChevronRight/></div><div><FileText/><span><b>Invoices and payments</b><small>View your account history</small></span><ChevronRight/></div><div><MapPin/><span><b>Connection details</b><small>Service address and plan</small></span><ChevronRight/></div></div></section>}
      </main>

      <footer className="knx-footer"><div className="knx-footer-brand"><span className="knx-brand-mark"><Wifi size={18}/></span><b>K&B NEXUS</b></div><span>© 2026 K&B NET SERVICE</span><span>CONNECTED TO MORE.</span></footer>
      <nav className="knx-bottom-nav">{nav.map(({label,icon:Icon})=><button key={label} className={tab===label?'active':''} onClick={() => go(label)}><Icon size={19}/><small>{label}</small></button>)}</nav>

      {notice && <div className="knx-toast"><Check size={16}/>{notice}</div>}
      {showLogin && <div className="knx-modal-backdrop" onClick={() => setShowLogin(false)}><section className="knx-modal" onClick={e=>e.stopPropagation()}><button className="knx-modal-close" onClick={() => setShowLogin(false)}><X/></button><span className="knx-overline">WELCOME TO K&B NEXUS</span><h2>Let’s get you<br/><em>connected.</em></h2><p>Enter your registered mobile number to continue.</p><label>Mobile number</label><div className="knx-phone-input"><span>+91</span><input value={phone} onChange={e=>{setPhone(e.target.value.replace(/\D/g,'').slice(0,10));setOtpRequested(false)}} placeholder="10-digit mobile number" inputMode="numeric"/></div>{otpRequested && <div className="knx-preview-message">Preview only: OTP delivery is not connected in Design Lab.</div>}<button className="knx-primary-btn full" disabled={phone.length!==10} onClick={() => setOtpRequested(true)}>Continue with OTP <ArrowRight size={16}/></button><small className="knx-modal-foot">Your account and service data remain protected.</small></section></div>}

      {showComplaint && <div className="knx-modal-backdrop" onClick={() => setShowComplaint(false)}><section className="knx-modal" onClick={e=>e.stopPropagation()}><button className="knx-modal-close" onClick={() => setShowComplaint(false)}><X/></button><span className="knx-overline">CUSTOMER SUPPORT</span><h2>Let’s fix <em>that.</em></h2><p>Describe the issue and attach a photo to continue.</p><label>What’s happening?</label><textarea value={complaint} onChange={e=>setComplaint(e.target.value)} placeholder="Tell us briefly about your issue…"/><label className="knx-upload-label"><Upload size={17}/>{photoName || 'Attach a photo (required)'}<input type="file" accept="image/*" onChange={e=>setPhotoName(e.target.files?.[0]?.name||'')}/></label><button className="knx-primary-btn full" disabled={!complaint.trim()||!photoName} onClick={() => {setShowComplaint(false);setComplaint('');setPhotoName('');toast('Design preview only — complaint not submitted.')}}>Continue <ArrowRight size={16}/></button><small className="knx-modal-foot">Design preview only. No complaint is sent to production.</small></section></div>}
      <div className="knx-lab-watermark">K&B NEXUS DESIGN LAB · DEMO EXPERIENCE</div>
    </div>
  );
}
