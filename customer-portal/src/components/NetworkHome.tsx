import { ArrowRight, ArrowUpRight, Award, BadgeCheck, Building2, CheckCircle2, Headphones, MapPin, MessageSquareText, Router, ShieldCheck, Sparkles, Wifi } from 'lucide-react';
import PlanCard from './PlanCard';
import type { Plan } from '../data/catalog';
import type { PortalContent } from '../data/portalContent';
type Props = {
  todayLabel: string; greeting: string; isSignedIn: boolean; hasLinkedService: boolean; planSource: string;
  plans: PortalContent['plans']; featuredPlan?: Plan; portalContent: PortalContent; promoVideoUrl: string;
  onExplore: () => void; onConnection: () => void; onSupport: () => void; onAccount: () => void;
  onRequestConnection: () => void; onPlanChange: () => void; onComplaint: () => void; onInvoices: () => void;
  onAdvisor: () => void; onSignIn: () => void; onSelectPlan: (plan: Plan) => void;
};
const partners = [
  { name: 'BSNL', src: '/media/partners/bsnl.webp' },
  { name: 'One Broadband', src: '/media/partners/one-broadband.webp' },
  { name: 'RailTel', src: '/media/partners/railtel.webp' },
  { name: 'Tikona', src: '/media/partners/tikona.webp' },
];
const actions = [
  { title: 'New connection', copy: 'Explore plans and request installation', icon: Wifi, id: 'booking' },
  { title: 'Change my plan', copy: 'Ask about another available plan', icon: Sparkles, id: 'plan' },
  { title: 'Report an issue', copy: 'Send details with a router photo', icon: MessageSquareText, id: 'complaint' },
  { title: 'Invoices', copy: 'View confirmed bills and receipts', icon: CheckCircle2, id: 'invoices' },
  { title: 'K&B assistant', copy: 'Get help choosing a connection', icon: Headphones, id: 'advisor' },
];
export default function NetworkHome({ todayLabel, greeting, isSignedIn, hasLinkedService, planSource, plans, featuredPlan, portalContent, promoVideoUrl, onExplore, onConnection, onSupport, onAccount, onRequestConnection, onPlanChange, onComplaint, onInvoices, onAdvisor, onSignIn, onSelectPlan }: Props) {
  const activePlans = plans.filter(plan => plan.active !== false);
  const visiblePlans = (activePlans.some(plan => plan.featured) ? activePlans.filter(plan => plan.featured) : activePlans).slice(0, 3);
  const references = portalContent.institutionImages;
  const awardImage = portalContent.awardImages[0]?.src || '/media/kb-awards-original.webp';
  const runAction = (id: string) => {
    if (id === 'booking') onRequestConnection();
    else if (id === 'plan') onPlanChange();
    else if (id === 'complaint') onComplaint();
    else if (id === 'invoices') onInvoices();
    else onAdvisor();
  };
  return (
    <div className="nx-home">
      <section className="nx-hero-v2">
        <div className="nx-hero-copy-v2">
          <div className="nx-hero-kicker"><span className="nx-kicker-pulse" /> K&amp;B NET SERVICE <i /> {todayLabel}</div>
          <div className="nx-hero-welcome">{greeting}</div>
          <h1>Internet that keeps<br /><span>your world moving.</span></h1>
          <p>Find a connection for home, work and everything in between. Explore plans from our provider network and get support from the K&amp;B team.</p>
          <div className="nx-hero-actions-v2"><button className="nx-primary-cta" type="button" onClick={onExplore}>Explore plans <ArrowRight size={17} /></button><button className="nx-secondary-cta" type="button" onClick={onRequestConnection}>Request a connection <ArrowUpRight size={16} /></button></div>
          <div className="nx-hero-assurance"><ShieldCheck size={16} /> Local support · Multiple provider options · Clear request tracking</div>
          <div className="nx-hero-location"><MapPin size={14} /> Ahmedabad, Gujarat</div>
        </div>
        <div className="nx-hero-visual-v2">
          <div className="nx-hero-visual-glow" /><div className="nx-hero-image-caption"><span><Award size={15} /> K&amp;B recognition</span><small>Original award photograph</small></div>
          <div className="nx-hero-award-frame"><img src={awardImage} alt="Original K&amp;B award and recognition photograph" /></div>
          <div className="nx-floating-reference nx-floating-reference-one"><img src={references[0]?.src || '/media/institutions/nioh.webp'} alt={references[0]?.alt || 'NIOH reference'} /><span><b>NIOH</b><small>Project reference</small></span></div>
          <div className="nx-floating-reference nx-floating-reference-two"><img src={references[2]?.src || '/media/institutions/railway-station.webp'} alt={references[2]?.alt || 'Railway reference'} /><span><b>Railway</b><small>Infrastructure reference</small></span></div>
          <div className="nx-hero-orbit nx-hero-orbit-one" /><div className="nx-hero-orbit nx-hero-orbit-two" />
          <div className="nx-hero-speed-chip"><Wifi size={15} /><span><b>{featuredPlan?.speed || 'Fibre options'}</b><small>Plan speeds</small></span></div>
        </div>
        <div className="nx-hero-bottomline"><span>CONNECTED TO WHAT MATTERS</span><span>REAL PEOPLE · RELIABLE NETWORKS</span></div>
      </section>

      <section className="nx-value-strip" aria-label="K&B service principles">
        <article><span className="nx-value-icon"><Router size={19} /></span><div><b>Provider choice</b><small>Multiple broadband options</small></div></article>
        <article><span className="nx-value-icon"><ShieldCheck size={19} /></span><div><b>Clear process</b><small>Requests reviewed by K&amp;B</small></div></article>
        <article><span className="nx-value-icon"><Headphones size={19} /></span><div><b>Human support</b><small>Help from the local team</small></div></article>
      </section>

      <section className="nx-section-v2">
        <div className="nx-section-heading-v2"><div><span className="nx-section-kicker">OUR PROVIDER NETWORK</span><h2>More choice. One K&amp;B touchpoint.</h2><p>Explore services available through our broadband provider network.</p></div><button className="nx-inline-link" type="button" onClick={onExplore}>Explore services <ArrowRight size={15} /></button></div>
        <div className="nx-partner-logos">{partners.map(item => <div className="nx-partner-logo" key={item.name}><img src={item.src} alt={item.name + ' logo'} /><span>{item.name}</span></div>)}<div className="nx-partner-note"><Building2 size={17} /><span><b>One customer portal</b><small>For K&amp;B service requests</small></span></div></div>
      </section>

      <section className="nx-section-v2 nx-plans-v2">
        <div className="nx-section-heading-v2"><div><span className="nx-section-kicker">LIVE PLAN CATALOGUE</span><h2>A plan for the way you connect.</h2><p>Plans and prices are loaded from K&amp;B Management Nexus. Final availability is confirmed by the team.</p></div><button className="nx-inline-link" type="button" onClick={onExplore}>View all plans <ArrowRight size={15} /></button></div>
        {planSource === 'unavailable' && <div className="nx-live-plan-alert" role="status"><ShieldCheck size={17} /> Live plans are temporarily unavailable. We are not displaying sample prices.</div>}
        <div className="nx-plan-grid-v2">{visiblePlans.length ? visiblePlans.map(plan => <PlanCard key={plan.id} plan={plan} onSelect={onSelectPlan} />) : <div className="nx-empty-plans"><b>{planSource === 'loading' ? 'Loading current K&amp;B plans…' : 'No active plans are published right now.'}</b><span>Contact K&amp;B to confirm current availability and pricing.</span><button type="button" onClick={onSupport}>Contact support <ArrowRight size={15} /></button></div>}</div>
      </section>

      <section className="nx-account-banner">
        <div className="nx-account-banner-icon"><Router size={25} /></div>
        <div className="nx-account-banner-copy"><span>YOUR K&amp;B ACCOUNT</span><h2>{hasLinkedService ? 'Your connection details are ready.' : 'Your connection journey starts here.'}</h2><p>{hasLinkedService ? 'View your service details, request progress and updates in one place.' : 'Verify your mobile number to access service details, requests, notifications and invoices.'}</p></div>
        <div className="nx-account-banner-actions"><button type="button" onClick={isSignedIn ? onConnection : onSignIn}>{isSignedIn ? 'Open my connection' : 'Sign in securely'} <ArrowRight size={16} /></button>{isSignedIn && <button className="nx-account-text-link" type="button" onClick={onAccount}>Account settings</button>}</div>
      </section>

      <section className="nx-section-v2">
        <div className="nx-section-heading-v2"><div><span className="nx-section-kicker">SELECTED CONNECTIVITY REFERENCES</span><h2>Connected to places that matter.</h2><p>Institutional and infrastructure photographs shared by K&amp;B as project references.</p></div><div className="nx-reference-count"><b>{references.length.toString().padStart(2, '0')}</b><small>references</small></div></div>
        <div className="nx-reference-grid-v2">{references.map((item, index) => <figure className="nx-reference-card-v2" key={item.path || item.src || index}><div className="nx-reference-photo"><img src={item.src} alt={item.alt || 'K&B connectivity reference'} loading="lazy" /></div><figcaption><span>{String(index + 1).padStart(2, '0')}</span><b>{item.alt || 'K&B project reference'}</b><ArrowUpRight size={14} /></figcaption></figure>)}</div>
      </section>

      <section className="nx-about-v2">
        <div className="nx-about-heading"><span className="nx-section-kicker">ABOUT K&amp;B NET SERVICE</span><h2>Technology connects us.<br /><span>Service brings us closer.</span></h2><p>K&amp;B NET SERVICE helps customers explore broadband options across established providers, request a connection and stay informed as the team reviews their service needs.</p><div className="nx-about-location"><MapPin size={16} /> Ahmedabad, Gujarat</div></div>
        <div className="nx-about-details">
          <article><span>01</span><div><b>Provider-led connectivity</b><p>RailWire / RailTel, BSNL, Tikona, One Broadband and Air Fibre options.</p></div></article>
          <article><span>02</span><div><b>A clear customer journey</b><p>Plan exploration, connection requests, support tickets and request updates in one portal.</p></div></article>
          <article><span>03</span><div><b>Support that stays human</b><p>Our team reviews each request and confirms coverage, pricing and installation details directly.</p></div></article>
          <div className="nx-about-contact"><span>Need help choosing?</span><button type="button" onClick={onSupport}>Talk to K&amp;B <ArrowRight size={15} /></button></div>
        </div>
      </section>

      {promoVideoUrl && <section className="nx-discover-v2"><div className="nx-discover-copy"><span className="nx-section-kicker">DISCOVER K&amp;B</span><h2>Get to know your network.</h2><p>A closer look at K&amp;B NET SERVICE and the work behind your connection.</p><div><BadgeCheck size={16} /> Discover K&amp;B</div></div><video controls playsInline preload="metadata" poster={awardImage}><source src={promoVideoUrl} type="video/mp4" />Your browser does not support HTML video.</video></section>}

      <section className="nx-section-v2">
        <div className="nx-section-heading-v2"><div><span className="nx-section-kicker">CUSTOMER SERVICES</span><h2>What can we help you with?</h2><p>Choose a service to get started. Your requests stay connected to your K&amp;B account.</p></div></div>
        <div className="nx-service-grid-v2">{actions.map(({ title, copy, icon: Icon, id }) => <button type="button" key={id} onClick={() => runAction(id)}><span className="nx-service-icon"><Icon size={20} /></span><span className="nx-service-copy"><b>{title}</b><small>{copy}</small></span><ArrowUpRight size={17} /></button>)}</div>
      </section>

      <section className="nx-closing-v2"><div><span className="nx-section-kicker">K&amp;B NET SERVICE</span><h2>Let’s make your next connection a better one.</h2><p>Browse plans, share your requirements and let the K&amp;B team guide you through the next steps.</p></div><button type="button" onClick={onRequestConnection}>Start a connection request <ArrowRight size={17} /></button></section>
    </div>
  );
}
