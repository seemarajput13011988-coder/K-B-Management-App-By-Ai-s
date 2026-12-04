import { useEffect, useMemo, useRef, useState } from 'react';
import {
  ArrowRight, ArrowUpRight, Bell, Check, ChevronDown, ChevronRight, CircleHelp,
  CreditCard, FileText, Headphones, Home, Languages, LifeBuoy, Menu,
  MessageCircle, Phone, Play, Plus, Router, ShieldCheck, Sparkles, Wifi, Laptop, Smartphone,
  Zap, X, Upload, UserRound, Gauge, Signal, Tv, Download, MapPin
} from 'lucide-react';
import './customer-nexus-lab.css';
import './discover-film.css';

type Tab = 'Home' | 'Plans' | 'Support' | 'Bills' | 'Account';

const plans = [
  { name: 'Home Fibre 30', speed: '30 Mbps', price: '₹549', data: '1.5 TB / month', extras: '400+ channels', tag: 'POPULAR CHOICE', featured: true },
  { name: 'Find your next plan', speed: 'More speed. More possibilities.', price: 'Explore', data: 'Compare available plans', extras: 'Offers managed by K&B', tag: 'PERSONALISED', featured: false },
];

export default function CustomerNexusDesignLab() {
  const [tab, setTab] = useState<Tab>('Home');
  const [language, setLanguage] = useState('EN');
  const [theme, setTheme] = useState<'dark' | 'light' | 'mixed'>('dark');
  const [detailsPlan, setDetailsPlan] = useState(0);
  const copy: Record<string, Record<string, string>> = {
    EN: { Home:'Home', Plans:'Plans', Support:'Support', Bills:'Bills', Account:'Account', homeTitle:'Your connection, in control.', plansTitle:'Find your perfect connection.', supportTitle:'We’re here when you need us.', billsTitle:'Everything clear. Everything in one place.', accountTitle:'Your K&B account.', tagline:'Simple controls for a better-connected everyday.', signIn:'Sign in', explore:'Explore plans', discover:'Discover K&B', local:'Local support', fibre:'Fibre-powered', everyday:'Made for every day', viewPlans:'View plans', popular:'POPULAR CHOICE', planName:'Home Fibre 30', planDesc:'Reliable everyday connectivity for work, learning and entertainment.', viewPlan:'View plan', choose:'Choose your kind of connected.', offers:'Offers stay up to date', details:'Plan details', benefits:'What you get', theme:'THEME', light:'Light', dark:'Dark', mixed:'Mixed', heroEyebrow:'THE INTERNET, REIMAGINED', heroBody:'Work without pauses. Stream without waiting. Keep every device in your world connected.', yourInternet:'Your internet', planConnection:'Plan and connection', payments:'Payments', billsReceipts:'Bills and receipts', needHelp:'Need help?', oneTap:'We’re one tap away', madeHome:'MADE FOR YOUR HOME', goodInternet:'Good internet.', greatDays:'Great days.', popularChoice:'POPULAR CHOICE', monthlyData:'monthly data', channels:'channels*', promoKicker:'YOUR NEXT CHAPTER STARTS HERE', promoTitle:'One connection.', promoSub:'Countless possibilities.', discoverPlan:'Discover a plan that keeps up with your world.', findPlan:'Find your plan', quickAnswers:'QUICK ANSWERS', goodToKnow:'Good to', know:'know.', allSupport:'All support', plansKicker:'PLANS THAT FIT YOUR WORLD', plansIntro:'Compare the currently available K&B services and find the right fit.', supportKicker:'HERE FOR YOU', realPeople:'Real people.', localSupport:'Local support.', helpCentre:'HELP CENTRE', frequentQuestions:'Frequently asked', questions:'questions.', raiseComplaint:'Raise a complaint', complaintDesc:'Tell us what’s happening with your connection.', requestCallback:'Request a callback', callbackDesc:'Ask the K&B team to contact you.', helpCentreDesc:'Quick answers to common questions.', billingSpace:'YOUR BILLING SPACE', allBills:'All your bills.', oneClear:'One clear view.', billsIntro:'Sign in to view your current dues, payment history and downloadable invoices.', signBills:'Sign in to view bills', customerAccount:'CUSTOMER ACCOUNT', yourConnection:'Your connection,', yourDetails:'your details.', accountIntro:'Sign in securely to access your plan, payment records, service requests and account details.', createAccount:'Sign in / Create account', secureSignin:'Secure sign-in', otpAccess:'OTP-based access', invoicePayments:'Invoices and payments', accountHistory:'View your account history', connectionDetails:'Connection details', serviceAddress:'Service address and plan', mobileNumber:'Mobile number', continueOtp:'Continue with OTP', complaintQuestion:'What’s happening?', attachPhoto:'Attach a photo (required)', continue:'Continue', },
    HI: { Home:'होम', Plans:'प्लान', Support:'सहायता', Bills:'बिल', Account:'खाता', homeTitle:'आपका कनेक्शन, अब आपके नियंत्रण में।', plansTitle:'अपने लिए सही कनेक्शन चुनें।', supportTitle:'ज़रूरत पड़ने पर हम साथ हैं।', billsTitle:'सभी बिल, एक ही जगह।', accountTitle:'आपका K&B खाता।', tagline:'हर दिन बेहतर इंटरनेट का आसान अनुभव।', signIn:'साइन इन', explore:'प्लान देखें', discover:'K&B जानें', local:'स्थानीय सहायता', fibre:'फाइबर इंटरनेट', everyday:'हर दिन के लिए', viewPlans:'प्लान देखें', popular:'लोकप्रिय प्लान', planName:'होम फाइबर 30', planDesc:'काम, पढ़ाई और मनोरंजन के लिए भरोसेमंद इंटरनेट।', viewPlan:'प्लान देखें', choose:'अपनी ज़रूरत का प्लान चुनें।', offers:'ऑफ़र की जानकारी', details:'प्लान की जानकारी', benefits:'आपको क्या मिलेगा', theme:'थीम', light:'लाइट', dark:'डार्क', mixed:'मिक्स', heroEyebrow:'इंटरनेट का नया अनुभव', heroBody:'बिना रुकावट काम करें, बिना इंतज़ार मनोरंजन देखें और अपने सभी डिवाइस जुड़े रखें।', yourInternet:'आपका इंटरनेट', planConnection:'प्लान और कनेक्शन', payments:'भुगतान', billsReceipts:'बिल और रसीदें', needHelp:'मदद चाहिए?', oneTap:'मदद बस एक टैप दूर', madeHome:'आपके घर के लिए', goodInternet:'अच्छा इंटरनेट।', greatDays:'बेहतरीन दिन।', popularChoice:'लोकप्रिय प्लान', monthlyData:'मासिक डेटा', channels:'चैनल*', promoKicker:'आपकी अगली शुरुआत यहीं से', promoTitle:'एक कनेक्शन।', promoSub:'अनगिनत संभावनाएँ।', discoverPlan:'ऐसा प्लान चुनें जो आपकी ज़िंदगी के साथ चले।', findPlan:'अपना प्लान चुनें', quickAnswers:'झटपट जवाब', goodToKnow:'जानना', know:'अच्छा है।', allSupport:'सभी सहायता', plansKicker:'आपकी ज़रूरत के प्लान', plansIntro:'उपलब्ध K&B सेवाओं की तुलना करें और सही प्लान चुनें।', supportKicker:'हम आपके साथ हैं', realPeople:'अपनी टीम।', localSupport:'स्थानीय सहायता।', helpCentre:'सहायता केंद्र', frequentQuestions:'अक्सर पूछे जाने वाले', questions:'सवाल।', raiseComplaint:'शिकायत दर्ज करें', complaintDesc:'अपने कनेक्शन की समस्या बताएं।', requestCallback:'कॉल बैक का अनुरोध', callbackDesc:'K&B टीम से संपर्क करने के लिए कहें।', helpCentreDesc:'आम सवालों के आसान जवाब।', billingSpace:'आपके बिल', allBills:'आपके सभी बिल।', oneClear:'एक ही जगह।', billsIntro:'बकाया, भुगतान इतिहास और इनवॉइस देखने के लिए साइन इन करें।', signBills:'बिल देखने के लिए साइन इन', customerAccount:'ग्राहक खाता', yourConnection:'आपका कनेक्शन,', yourDetails:'आपकी जानकारी।', accountIntro:'अपने प्लान, भुगतान, सेवा अनुरोध और खाते की जानकारी के लिए सुरक्षित साइन इन करें।', createAccount:'साइन इन / खाता बनाएं', secureSignin:'सुरक्षित साइन इन', otpAccess:'OTP आधारित प्रवेश', invoicePayments:'इनवॉइस और भुगतान', accountHistory:'खाते का इतिहास देखें', connectionDetails:'कनेक्शन की जानकारी', serviceAddress:'सेवा का पता और प्लान', mobileNumber:'मोबाइल नंबर', continueOtp:'OTP के साथ आगे बढ़ें', complaintQuestion:'क्या समस्या है?', attachPhoto:'फोटो जोड़ें (ज़रूरी)', continue:'आगे बढ़ें', },
    GU: { Home:'હોમ', Plans:'પ્લાન', Support:'સહાય', Bills:'બિલ', Account:'ખાતું', homeTitle:'તમારું કનેક્શન, હવે તમારા નિયંત્રણમાં.', plansTitle:'તમારા માટે યોગ્ય કનેક્શન પસંદ કરો.', supportTitle:'જ્યારે જરૂર હોય ત્યારે અમે સાથે છીએ.', billsTitle:'બધા બિલ, એક જ જગ્યાએ.', accountTitle:'તમારું K&B ખાતું.', tagline:'દરરોજ વધુ સારા ઇન્ટરનેટનો સરળ અનુભવ.', signIn:'સાઇન ઇન', explore:'પ્લાન જુઓ', discover:'K&B વિશે જાણો', local:'સ્થાનિક સહાય', fibre:'ફાઇબર ઇન્ટરનેટ', everyday:'દરરોજ માટે', viewPlans:'પ્લાન જુઓ', popular:'લોકપ્રિય પ્લાન', planName:'હોમ ફાઇબર 30', planDesc:'કામ, અભ્યાસ અને મનોરંજન માટે વિશ્વસનીય ઇન્ટરનેટ.', viewPlan:'પ્લાન જુઓ', choose:'તમારી જરૂરિયાતનો પ્લાન પસંદ કરો.', offers:'ઓફરની માહિતી', details:'પ્લાનની વિગતો', benefits:'તમને શું મળશે', theme:'થીમ', light:'લાઇટ', dark:'ડાર્ક', mixed:'મિક્સ', heroEyebrow:'ઇન્ટરનેટનો નવો અનુભવ', heroBody:'વિરામ વિના કામ કરો, રાહ જોયા વિના મનોરંજન માણો અને તમારા બધા ઉપકરણો જોડાયેલા રાખો.', yourInternet:'તમારું ઇન્ટરનેટ', planConnection:'પ્લાન અને કનેક્શન', payments:'ચુકવણી', billsReceipts:'બિલ અને રસીદ', needHelp:'મદદ જોઈએ?', oneTap:'મદદ એક ટેપ દૂર', madeHome:'તમારા ઘર માટે', goodInternet:'સારું ઇન્ટરનેટ.', greatDays:'સારા દિવસો.', popularChoice:'લોકપ્રિય પ્લાન', monthlyData:'માસિક ડેટા', channels:'ચેનલ*', promoKicker:'તમારી નવી શરૂઆત અહીંથી', promoTitle:'એક કનેક્શન.', promoSub:'અનંત શક્યતાઓ.', discoverPlan:'તમારી દિનચર્યા સાથે ચાલે એવો પ્લાન શોધો.', findPlan:'તમારો પ્લાન શોધો', quickAnswers:'ઝડપી જવાબો', goodToKnow:'જાણવું', know:'સારું છે.', allSupport:'બધી સહાય', plansKicker:'તમારી જરૂરિયાતના પ્લાન', plansIntro:'ઉપલબ્ધ K&B સેવાઓની સરખામણી કરો અને યોગ્ય પ્લાન પસંદ કરો.', supportKicker:'અમે તમારી સાથે છીએ', realPeople:'અમારી ટીમ.', localSupport:'સ્થાનિક સહાય.', helpCentre:'મદદ કેન્દ્ર', frequentQuestions:'વારંવાર પૂછાતા', questions:'પ્રશ્નો.', raiseComplaint:'ફરિયાદ નોંધાવો', complaintDesc:'તમારા કનેક્શનની સમસ્યા જણાવો.', requestCallback:'કૉલબૅકની વિનંતી', callbackDesc:'K&B ટીમને તમારો સંપર્ક કરવા કહો.', helpCentreDesc:'સામાન્ય પ્રશ્નોના સરળ જવાબો.', billingSpace:'તમારું બિલિંગ', allBills:'તમારા બધા બિલ.', oneClear:'એક જ જગ્યાએ.', billsIntro:'બાકી રકમ, ચુકવણી ઇતિહાસ અને ઇન્વૉઇસ જોવા સાઇન ઇન કરો.', signBills:'બિલ જોવા સાઇન ઇન', customerAccount:'ગ્રાહક ખાતું', yourConnection:'તમારું કનેક્શન,', yourDetails:'તમારી વિગતો.', accountIntro:'તમારા પ્લાન, ચુકવણી અને સેવા વિનંતીઓ માટે સુરક્ષિત રીતે સાઇન ઇન કરો.', createAccount:'સાઇન ઇન / ખાતું બનાવો', secureSignin:'સુરક્ષિત સાઇન ઇન', otpAccess:'OTP દ્વારા પ્રવેશ', invoicePayments:'ઇન્વૉઇસ અને ચુકવણી', accountHistory:'ખાતાનો ઇતિહાસ જુઓ', connectionDetails:'કનેક્શન વિગતો', serviceAddress:'સેવાનું સરનામું અને પ્લાન', mobileNumber:'મોબાઇલ નંબર', continueOtp:'OTP સાથે આગળ વધો', complaintQuestion:'શું સમસ્યા છે?', attachPhoto:'ફોટો જોડો (જરૂરી)', continue:'આગળ વધો', }
  };
  const t = (key: string) => copy[language]?.[key] || copy.EN[key] || key;
  const [showLogin, setShowLogin] = useState(false);
  const [showDiscoverFilm, setShowDiscoverFilm] = useState(false);
  const [phone, setPhone] = useState('');
  const [otpRequested, setOtpRequested] = useState(false);
  const [otpCode, setOtpCode] = useState('');
  const [loggedIn, setLoggedIn] = useState(false);
  const [bookingPlan, setBookingPlan] = useState('');
  const [bookingName, setBookingName] = useState('');
  const [bookingAddress, setBookingAddress] = useState('');
  const [bookingSent, setBookingSent] = useState(false);
  const [bookings, setBookings] = useState<{ plan: string; address: string; createdAt: string }[]>([]);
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

  const toastTimer = useRef<ReturnType<typeof window.setTimeout> | null>(null);

  useEffect(() => () => {
    if (toastTimer.current !== null) window.clearTimeout(toastTimer.current);
  }, []);

  const toast = (message: string) => {
    setNotice(message);
    if (toastTimer.current !== null) window.clearTimeout(toastTimer.current);
    toastTimer.current = window.setTimeout(() => {
      setNotice('');
      toastTimer.current = null;
    }, 2600);
  };

  function startBooking(planName: string) {
    setBookingPlan(planName);
    setBookingSent(false);
    if (!loggedIn) setShowLogin(true);
  }

  function verifyPreviewOtp() {
    if (otpCode === '246810') {
      setLoggedIn(true);
      setShowLogin(false);
      setOtpRequested(false);
      setOtpCode('');
      toast('You are signed in to the local Design Lab preview.');
    } else {
      toast('That test code is not correct. Use 246810 in this preview.');
    }
  }

  function submitPreviewBooking() {
    if (!bookingPlan || !bookingName.trim() || !bookingAddress.trim()) return;
    setBookings(current => [{ plan: bookingPlan, address: bookingAddress.trim(), createdAt: new Date().toLocaleString() }, ...current]);
    setBookingSent(true);
    toast('Preview request saved on this screen only. K&B has not received a booking.');
  }

  const currentTitle = useMemo(() => ({
    Home: t('homeTitle'), Plans: t('plansTitle'), Support: t('supportTitle'), Bills: t('billsTitle'), Account: t('accountTitle'),
  }[tab]), [tab, language]);

  function go(next: Tab) {
    setTab(next);
    setMenuOpen(false);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  }

  return (
    <div className="knx-app" data-theme={theme}>
      <div className="knx-ambient knx-ambient-one" />
      <div className="knx-ambient knx-ambient-two" />
      <header className="knx-header">
        <button className="knx-brand" onClick={() => go('Home')} aria-label="K&B home">
          <span className="knx-brand-mark"><Wifi size={21} strokeWidth={2.4}/></span>
          <span><b>K&B <i>NEXUS</i></b><small>YOUR DIGITAL HOME</small></span>
        </button>
        <nav className="knx-desktop-nav" aria-label="Main navigation">
          {nav.map(({label}) => <button key={label} className={tab === label ? 'is-active' : ''} onClick={() => go(label)}>{t(label)}</button>)}
        </nav>
        <div className="knx-header-actions">
          <label className="knx-language"><Languages size={15}/><select aria-label="Choose language" value={language} onChange={e=>setLanguage(e.target.value)}><option value="EN">EN</option><option value="HI">हिंदी</option><option value="GU">ગુજરાતી</option></select><ChevronDown size={13}/></label>
          <button className="knx-icon-btn" aria-label="Notifications" onClick={() => toast('You’re all caught up.')}><Bell size={18}/><i/></button>
          <div className="knx-theme-control" aria-label="Theme selector"><span>{t('theme')}</span>{(['light','dark','mixed'] as const).map(v=><button key={v} className={theme===v?'chosen':''} onClick={()=>setTheme(v)}>{t(v)}</button>)}</div>{loggedIn ? <button className="knx-login-btn knx-signout-btn" onClick={() => {setLoggedIn(false);setShowLogin(false);setOtpRequested(false);setOtpCode('');toast('You are signed out.');}}>Sign out <ArrowUpRight size={15}/></button> : <button className="knx-login-btn" onClick={() => setShowLogin(true)}>{t('signIn')} <ArrowUpRight size={15}/></button>}
          <button className="knx-menu-btn" onClick={() => setMenuOpen(!menuOpen)} aria-label="Open menu">{menuOpen ? <X/> : <Menu/>}</button>
        </div>
      </header>

      {menuOpen && <div className="knx-mobile-menu">{nav.map(({label,icon:Icon}) => <button key={label} onClick={() => go(label)}><Icon size={18}/>{t(label)}<ChevronRight size={16}/></button>)}</div>}

      <main className="knx-main">
        <div className="knx-page-kicker"><span className="knx-live-dot"/> K&B NET SERVICE <span className="knx-kicker-sep">/</span> CUSTOMER NEXUS <span className="knx-kicker-sep">/</span> DESIGN LAB PREVIEW</div>
        <div className="knx-page-title-row"><div><h1 key={tab}>{currentTitle}</h1><p>{t('tagline')}</p></div><span className="knx-preview-pill">INTERACTIVE PREVIEW</span></div>

        {tab === 'Home' && <>
          <section className="knx-hero">
            <div className="knx-hero-grid"/>
            <div className="knx-hero-copy">
              <div className="knx-hero-eyebrow"><Sparkles size={14}/> {t('heroEyebrow')}</div>
              <h2>Make room for<br/><em>more life.</em></h2>
              <p>{t('heroBody')}</p>
              <div className="knx-hero-ctas"><button className="knx-primary-btn" onClick={() => go('Plans')}>{t('explore')} <ArrowRight size={17}/></button><button className="knx-play-btn" onClick={() => setShowDiscoverFilm(true)}><span><Play size={13} fill="currentColor"/></span> {t('discover')}</button></div>
              <div className="knx-hero-proof"><span><ShieldCheck size={15}/> {t('local')}</span><span><Zap size={15}/> {t('fibre')}</span><span><Signal size={15}/> {t('everyday')}</span></div>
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
            <div><span className="knx-service-icon"><Wifi/></span><span><b>{t('yourInternet')}</b><small>{t('planConnection')}</small></span><ChevronRight/></div>
            <div><span className="knx-service-icon coral"><CreditCard/></span><span><b>{t('payments')}</b><small>{t('billsReceipts')}</small></span><ChevronRight/></div>
            <div><span className="knx-service-icon violet"><Headphones/></span><span><b>{t('needHelp')}</b><small>{t('oneTap')}</small></span><ChevronRight/></div>
          </section>

          <section className="knx-section">
            <div className="knx-section-heading"><div><span className="knx-overline">{t('madeHome')}</span><h2>{t('goodInternet')} <em>{t('greatDays')}</em></h2></div><button className="knx-text-link" onClick={() => go('Plans')}>{t('viewPlans')} <ArrowRight size={16}/></button></div>
            <div className="knx-plan-feature">
              <div className="knx-plan-feature-art"><div className="knx-plan-glow"/><Router size={76}/><span>HOME<br/>FIBRE</span></div>
              <div className="knx-plan-feature-info"><span className="knx-plan-tag">{t('popular')}</span><h3>{t('planName')}</h3><p>{t('planDesc')}</p><div className="knx-plan-specs"><span><b>30</b> Mbps</span><span><b>1.5 TB</b> monthly data</span><span><b>400+</b> channels*</span></div><div className="knx-plan-price"><strong>₹549</strong><small>/ month <i>incl. GST</i></small><button className="knx-dark-btn" onClick={() => startBooking('Home Fibre 30')}>{t('viewPlan')} <ArrowRight size={16}/></button></div></div>
            </div>
            <p className="knx-footnote">*Channel availability depends on the selected service bundle. Plan details shown for design preview.</p>
          </section>

          <section className="knx-promo-band"><div><span className="knx-overline">{t('promoKicker')}</span><h2>{t('promoTitle')}<br/><em>{t('promoSub')}</em></h2><p>{t('discoverPlan')}</p><button className="knx-light-btn" onClick={() => go('Plans')}>{t('findPlan')} <ArrowRight size={16}/></button></div><div className="knx-promo-art"><div className="knx-promo-ring"/><div className="knx-promo-ring second"/><span>∞</span><small>CONNECTED<br/>TO MORE</small></div></section>

          <section className="knx-cinema-ad">
            <div className="knx-cinema-copy">
              <span>THE NEXT WAVE OF HOME CONNECTIVITY</span>
              <h2>Less waiting.<br/><em>More living.</em></h2>
              <p>From the first video call to the final scene, make every online moment feel effortless with a connection built around your everyday.</p>
              <button className="knx-light-btn" onClick={() => go('Plans')}>Find your connection <ArrowRight size={16}/></button>
            </div>
            <div className="knx-ad-orb" aria-hidden="true">∞</div>
            <span className="knx-ad-label">K&B NET SERVICE · CONNECTED TO MORE</span>
          </section>

          <section className="knx-section knx-faq-section"><div className="knx-section-heading"><div><span className="knx-overline">{t('quickAnswers')}</span><h2>{t('goodToKnow')} <em>{t('know')}</em></h2></div><button className="knx-text-link" onClick={() => go('Support')}>{t('allSupport')} <ArrowRight size={16}/></button></div>{['How can I check my current plan?','How do I raise a connection complaint?','Where can I find my invoices?'].map((q,i)=><div className="knx-faq" key={q}><button onClick={() => setFaqOpen(faqOpen === i ? -1 : i)}>{q}<Plus size={18}/></button>{faqOpen === i && <p>You’ll be able to manage this directly from your K&B Customer Nexus account. Sign in to see information linked to your connection.</p>}</div>)}</section>
        </>}

        {tab === 'Plans' && <section className="knx-section knx-inner-page"><div className="knx-plans-banner"><span className="knx-overline">{t('plansKicker')}</span><h2>{t('choose')}</h2><p>{t('plansIntro')}</p><div className="knx-banner-orb"><Wifi size={56}/></div></div><div className="knx-plan-list">{plans.map((plan,i)=><article key={plan.name} className={'knx-plan-card '+(activePlan===i?'selected':'')} onClick={() => {setActivePlan(i);setDetailsPlan(i);}}><div className="knx-plan-card-top"><span className="knx-plan-tag">{plan.tag}</span><span className="knx-plan-radio">{activePlan===i && <Check size={13}/>}</span></div><h3>{plan.name}</h3><p>{plan.speed}</p><div className="knx-plan-card-price">{plan.price}<small>{i===0?'/ month':'plans'}</small></div><div className="knx-plan-divider"/><span><Check size={15}/>{plan.data}</span><span><Check size={15}/>{plan.extras}</span><div className="knx-plan-offer-line"><b>{i===0?'VALUE PACK':'PERSONALISED MATCH'}</b><small>{i===0?'Great for everyday streaming, study and work':'Discover plans available at your address'}</small></div>{detailsPlan===i && <div className="knx-plan-extra-details"><b>{t('details')}</b><p>{i===0?'30 Mbps speed · 1.5 TB monthly data · 400+ channels* · ₹549 per month including GST.':'Compare active K&B plans and current promotional offers. Availability and final pricing are confirmed by K&B.'}</p><small>{t('benefits')}: {i===0?'Home browsing, online classes, video calls and entertainment.':'Plan recommendations based on your usage and service area.'}</small></div>}<button className={i===0?'knx-dark-btn':'knx-outline-btn'} onClick={(e) => {e.stopPropagation();setDetailsPlan(detailsPlan===i?-1:i);}}>{detailsPlan===i?'Hide details':t('details')} <ArrowRight size={15}/></button><button className="knx-book-btn" onClick={(e) => {e.stopPropagation();startBooking(plan.name);}}>{i===0?'Book this plan':'Check availability'} <ArrowUpRight size={15}/></button></article>)}</div><div className="knx-note-panel"><ShieldCheck/><div><b>{t('offers')}</b><p>Promotional labels, featured plans and plan availability will be synced from the K&B management system.</p></div></div></section>}

        {tab === 'Support' && <section className="knx-section knx-inner-page"><div className="knx-support-grid"><button className="knx-support-card" onClick={() => setShowComplaint(true)}><span className="knx-service-icon coral"><MessageCircle/></span><b>{t('raiseComplaint')}</b><small>{t('complaintDesc')}</small><ArrowUpRight/></button><button className="knx-support-card" onClick={() => toast('Callback request preview opened.')}><span className="knx-service-icon"><Phone/></span><b>{t('requestCallback')}</b><small>{t('callbackDesc')}</small><ArrowUpRight/></button><button className="knx-support-card" onClick={() => toast('FAQs opened below.')}><span className="knx-service-icon violet"><CircleHelp/></span><b>{t('helpCentre')}</b><small>{t('helpCentreDesc')}</small><ArrowUpRight/></button></div><div className="knx-contact-panel"><div><span className="knx-overline">{t('supportKicker')}</span><h2>{t('realPeople')}<br/><em>{t('localSupport')}</em></h2><p>Get help with your K&B connection and account.</p></div><div className="knx-contact-number"><Phone size={18}/><b>079-29992999</b><small>Support contact</small></div></div><div className="knx-section-heading"><div><span className="knx-overline">{t('helpCentre')}</span><h2>{t('frequentQuestions')} <em>{t('questions')}</em></h2></div></div>{['How do I report slow internet?','How can I update my contact details?','How do I check payment status?'].map((q,i)=><div className="knx-faq" key={q}><button onClick={() => setFaqOpen(faqOpen===i?-1:i)}>{q}<Plus size={18}/></button>{faqOpen===i && <p>Sign in to your account and use the relevant support or account section. Our team can help if you need more assistance.</p>}</div>)}</section>}

        {tab === 'Bills' && <section className="knx-section knx-inner-page"><div className="knx-bill-empty"><div className="knx-bill-icon"><FileText size={32}/></div><span className="knx-overline">{t('billingSpace')}</span><h2>{t('allBills')}<br/><em>{t('oneClear')}</em></h2>{loggedIn ? <p>You are signed in. Your billing records will appear here when connected to the live customer account.</p> : <><p>{t('billsIntro')}</p><button className="knx-primary-btn" onClick={() => setShowLogin(true)}>{t('signBills')} <ArrowRight size={16}/></button></>}</div><div className="knx-bill-features"><span><CreditCard/>Payment status</span><span><Download/>Invoice downloads</span><span><ShieldCheck/>Secure account access</span></div></section>}

        {tab === 'Account' && <section className="knx-section knx-inner-page">{loggedIn ? <div className="knx-account-panel"><div className="knx-account-avatar"><UserRound size={30}/></div><span className="knx-overline">SIGNED-IN PREVIEW</span><h2>Welcome<br/><em>to K&B Nexus.</em></h2><p>Signed in with +91 {phone}. This is a local demo session, not a live customer account.</p><div className="knx-account-list">{bookings.map((booking,index)=><div key={index}><Wifi/><span><b>{booking.plan}</b><small>Request saved locally · {booking.address}</small></span></div>)}</div><button className="knx-outline-btn" onClick={()=>{setLoggedIn(false);setShowLogin(false);setOtpRequested(false);setOtpCode('');toast('You are signed out.')}}>Sign out</button></div> : <><div className="knx-account-panel"><div className="knx-account-avatar"><UserRound size={30}/></div><span className="knx-overline">{t('customerAccount')}</span><h2>{t('yourConnection')}<br/><em>{t('yourDetails')}</em></h2><p>{t('accountIntro')}</p><button className="knx-primary-btn" onClick={() => setShowLogin(true)}>{t('createAccount')} <ArrowRight size={16}/></button></div><div className="knx-account-list"><div><ShieldCheck/><span><b>{t('secureSignin')}</b><small>{t('otpAccess')}</small></span><ChevronRight/></div><div><FileText/><span><b>{t('invoicePayments')}</b><small>{t('accountHistory')}</small></span><ChevronRight/></div><div><MapPin/><span><b>{t('connectionDetails')}</b><small>{t('serviceAddress')}</small></span><ChevronRight/></div></div></> }</section>}
      </main>

      <footer className="knx-footer"><div className="knx-footer-brand"><span className="knx-brand-mark"><Wifi size={18}/></span><b>K&B NEXUS</b></div><span>© 2026 K&B NET SERVICE</span><span>CONNECTED TO MORE.</span></footer>
      <nav className="knx-bottom-nav">{nav.map(({label,icon:Icon})=><button key={label} className={tab===label?'active':''} onClick={() => go(label)}><Icon size={19}/><small>{t(label)}</small></button>)}</nav>

      {showDiscoverFilm && <div className="knx-discover-film-backdrop" onClick={() => setShowDiscoverFilm(false)}>
        <section className="knx-discover-film" role="dialog" aria-modal="true" aria-label="Discover K&B cinematic film" onClick={e=>e.stopPropagation()}>
          <button className="knx-discover-film-close" aria-label="Close film" onClick={() => setShowDiscoverFilm(false)}><X size={20}/></button>
          <div className="knx-film-frame">
            <div className="knx-film-scene scene-one"><span className="film-kicker">K&amp;B NET SERVICE PRESENTS</span><div className="film-signal"><i/><i/><i/><i/><i/></div><h2>Your world.<br/><em>Always connected.</em></h2><small>THE CONNECTION THAT MOVES WITH YOU</small></div>
            <div className="knx-film-scene scene-two"><div className="film-light-trails"/><span className="film-kicker">MADE FOR YOUR EVERYDAY</span><h2>Work. Learn.<br/><em>Explore.</em></h2><p>One reliable connection for the moments that matter.</p><div className="film-device-row"><span><Wifi/></span><span><Laptop/></span><span><Tv/></span><span><Smartphone/></span></div></div>
            <div className="knx-film-scene scene-three"><span className="film-kicker">MORE VALUE AT HOME</span><div className="film-plan-orbit"><Router size={46}/></div><h2>Home Fibre <em>30</em></h2><div className="film-plan-stats"><b>30 Mbps</b><b>1.5 TB<small>monthly data</small></b><b>400+<small>channels*</small></b></div><strong className="film-price">₹549 <small>/ month · incl. GST</small></strong></div>
            <div className="knx-film-scene scene-four"><div className="film-end-mark"><Wifi size={34}/></div><span className="film-kicker">K&amp;B NET SERVICE</span><h2>Connected<br/><em>to more.</em></h2><p>Your next chapter starts here.</p><small className="film-footnote">*Channel availability depends on selected service bundle.</small></div>
            <div className="knx-film-vignette"/>
            <div className="knx-film-brand">K&amp;B <span>NEXUS</span></div>
            <div className="knx-film-progress"><i/></div>
            <span className="knx-film-duration">00:18 · BRAND FILM</span>
          </div>
          <div className="knx-film-controls"><span><Play size={13} fill="currentColor"/> NOW PLAYING</span><button onClick={() => {setShowDiscoverFilm(false);go('Plans');}}>Explore plans <ArrowRight size={16}/></button></div>
        </section>
      </div>}
      {notice && <div className="knx-toast"><Check size={16}/>{notice}</div>}
      {showLogin && !loggedIn && <div className="knx-modal-backdrop" onClick={() => setShowLogin(false)}><section className="knx-modal" onClick={e=>e.stopPropagation()}><button className="knx-modal-close" onClick={() => setShowLogin(false)}><X/></button><span className="knx-overline">WELCOME TO K&B NEXUS</span><h2>Let’s get you<br/><em>connected.</em></h2><p>Enter your mobile number to test the sign-in experience.</p><label>{t('mobileNumber')}</label><div className="knx-phone-input"><span>+91</span><input value={phone} onChange={e=>{setPhone(e.target.value.replace(/\D/g,'').slice(0,10));setOtpRequested(false);setOtpCode('')}} placeholder="10-digit mobile number" inputMode="numeric"/></div>{otpRequested && <><div className="knx-preview-message"><b>Design Lab test mode</b><br/>No SMS is sent. Enter the test code <strong>246810</strong> below.</div><label>6-digit test OTP</label><input className="knx-otp-input" value={otpCode} onChange={e=>setOtpCode(e.target.value.replace(/\D/g,'').slice(0,6))} placeholder="Enter 246810" inputMode="numeric" maxLength={6}/></>}<button className="knx-primary-btn full" disabled={phone.length!==10 || (otpRequested && otpCode.length!==6)} onClick={() => otpRequested ? verifyPreviewOtp() : setOtpRequested(true)}>{otpRequested?'Verify & sign in':'Send test OTP'} <ArrowRight size={16}/></button><small className="knx-modal-foot">Real SMS OTP is not connected yet. This test sign-in does not access live customer accounts.</small></section></div>}

      {bookingPlan && loggedIn && <div className="knx-modal-backdrop" onClick={() => setBookingPlan('')}><section className="knx-modal knx-booking-modal" onClick={e=>e.stopPropagation()}><button className="knx-modal-close" onClick={() => setBookingPlan('')}><X/></button><span className="knx-overline">PLAN BOOKING REQUEST</span><h2>{bookingSent?'Request saved.':'Make it yours.'}</h2>{bookingSent ? <><p>Your demo request for <b>{bookingPlan}</b> is recorded locally in this preview.</p><div className="knx-preview-message">No booking has been sent to K&B. Live booking will be enabled after backend connection.</div><button className="knx-primary-btn full" onClick={() => {setBookingPlan('');setBookingName('');setBookingAddress('');}}>Done <Check size={16}/></button></> : <><p>Choose a plan and share the service address so the K&B team can check availability.</p><label>Selected plan</label><div className="knx-selected-plan">{bookingPlan}</div><label>Your name</label><input className="knx-booking-input" value={bookingName} onChange={e=>setBookingName(e.target.value)} placeholder="Enter customer name"/><label>Installation address</label><textarea value={bookingAddress} onChange={e=>setBookingAddress(e.target.value)} placeholder="House / flat, area, city and PIN code"/><button className="knx-primary-btn full" disabled={!bookingName.trim()||!bookingAddress.trim()} onClick={submitPreviewBooking}>Submit booking request <ArrowRight size={16}/></button><small className="knx-modal-foot">Preview only. This request is not transmitted to the K&B management system.</small></>}</section></div>}

      {showComplaint && <div className="knx-modal-backdrop" onClick={() => setShowComplaint(false)}><section className="knx-modal" onClick={e=>e.stopPropagation()}><button className="knx-modal-close" onClick={() => setShowComplaint(false)}><X/></button><span className="knx-overline">CUSTOMER SUPPORT</span><h2>Let’s fix <em>that.</em></h2><p>Describe the issue and attach a photo to continue.</p><label>{t('complaintQuestion')}</label><textarea value={complaint} onChange={e=>setComplaint(e.target.value)} placeholder="Tell us briefly about your issue…"/><label className="knx-upload-label"><Upload size={17}/>{photoName || 'Attach a photo (required)'}<input type="file" accept="image/*" onChange={e=>setPhotoName(e.target.files?.[0]?.name||'')}/></label><button className="knx-primary-btn full" disabled={!complaint.trim()||!photoName} onClick={() => {setShowComplaint(false);setComplaint('');setPhotoName('');toast('Design preview only — complaint not submitted.')}}>{t('continue')} <ArrowRight size={16}/></button><small className="knx-modal-foot">Design preview only. No complaint is sent to production.</small></section></div>}
      <div className="knx-lab-watermark">K&B NEXUS DESIGN LAB · DEMO EXPERIENCE</div>
    </div>
  );
}
