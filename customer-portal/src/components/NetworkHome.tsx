import { ArrowRight, ArrowUpRight, Award, BadgeCheck, Building2, CheckCircle2, Headphones, MessageSquareText, Router, ShieldCheck, Sparkles, Wifi, Zap } from 'lucide-react';
import PlanCard from './PlanCard';
import type { Plan } from '../data/catalog';
import type { PortalContent } from '../data/portalContent';

type Props = {
  todayLabel: string;
  greeting: string;
  isSignedIn: boolean;
  hasLinkedService: boolean;
  planSource: string;
  plans: PortalContent['plans'];
  featuredPlan?: Plan;
  portalContent: PortalContent;
  promoVideoUrl: string;
  onExplore: () => void;
  onConnection: () => void;
  onSupport: () => void;
  onAccount: () => void;
  onRequestConnection: () => void;
  onPlanChange: () => void;
  onComplaint: () => void;
  onInvoices: () => void;
  onAdvisor: () => void;
  onSignIn: () => void;
  onSelectPlan: (plan: Plan) => void;
};

export default function NetworkHome({
  todayLabel, greeting, isSignedIn, hasLinkedService, planSource, plans, featuredPlan, portalContent,
  promoVideoUrl, onExplore, onConnection, onSupport, onAccount, onRequestConnection,
  onPlanChange, onComplaint, onInvoices, onAdvisor, onSignIn, onSelectPlan,
}: Props) {
  const activePlans = plans.filter(plan => plan.active !== false);
  const visiblePlans = (activePlans.some(plan => plan.featured) ? activePlans.filter(plan => plan.featured) : activePlans).slice(0, 3);
  const references = portalContent.institutionImages.slice(0, 11);
  const awardImage = portalContent.awardImages[0]?.src || '/media/kb-awards-original.webp';

  return (
    <div className="nx-home">
      <section className="nx-hero">
        <div className="nx-hero-copy">
          <div className="nx-eyebrow"><span className="nx-live-dot" /> K&amp;B NET SERVICE <i /> {todayLabel}</div>
          <div className="nx-experience-tag"><Award size={15} /> 7+ YEARS OF NETWORKING EXPERIENCE</div>
          <h1>More than internet.<br /><span>Your world, connected.</span></h1>
          <p>{greeting}. Reliable connectivity for homes, workspaces and the places that keep our communities moving.</p>
          <div className="nx-hero-actions">
            <button type="button" className="nx-btn-primary" onClick={onExplore}>Explore connections <ArrowRight size={17} /></button>
            <button type="button" className="nx-btn-glass" onClick={onRequestConnection}>Request a connection <ArrowUpRight size={16} /></button>
          </div>
          <div className="nx-hero-trust"><ShieldCheck size={16} /> Service support from a real K&amp;B team</div>
        </div>
        <div className="nx-hero-art" aria-hidden="true">
          <div className="nx-art-grid" /><div className="nx-art-orbit nx-art-orbit-a" /><div className="nx-art-orbit nx-art-orbit-b" />
          <div className="nx-art-core"><div className="nx-art-core-ring"><Wifi size={48} /></div><span>K&amp;B NETWORK</span></div>
          <div className="nx-art-node nx-art-node-a"><Router size={18} /><span>FIBRE</span></div>
          <div className="nx-art-node nx-art-node-b"><Building2 size={18} /><span>BUSINESS</span></div>
          <div className="nx-art-node nx-art-node-c"><Zap size={18} /><span>CONNECTED</span></div>
          <div className="nx-art-caption"><b>7+</b><span>YEARS OF<br />NETWORKING</span><small>{featuredPlan?.speed || 'FIBRE NETWORK'}</small></div>
        </div>
        <div className="nx-hero-bottomline"><span>BUILT AROUND YOUR CONNECTION</span><span>RELIABLE NETWORKS. REAL PEOPLE.</span></div>
      </section>

      <section className="nx-proof-row" aria-label="K&amp;B experience highlights">
        <article><span className="nx-proof-icon"><Award size={20} /></span><div><b>7+ years</b><small>Networking experience</small></div></article>
        <article><span className="nx-proof-icon"><Wifi size={20} /></span><div><b>Multiple providers</b><small>More ways to get connected</small></div></article>
        <article><span className="nx-proof-icon"><Headphones size={20} /></span><div><b>Human support</b><small>Help from the K&amp;B team</small></div></article>
      </section>

      <section className="nx-section">
        <div className="nx-section-head"><div><span className="nx-kicker">THE K&amp;B NETWORK</span><h2>One network. More ways to connect.</h2><p>Explore the service providers represented in K&amp;B NET SERVICE.</p></div><button type="button" className="nx-text-link" onClick={onExplore}>Explore services <ArrowRight size={16} /></button></div>
        <div className="nx-provider-logo-grid" aria-label="Original network partner logos">
          <figure className="nx-provider-logo-card">
            <div className="nx-provider-logo-frame"><img src="https://commons.wikimedia.org/wiki/Special:Redirect/file/BSNL_New_Logo.png" alt="BSNL official logo" loading="lazy" onError={event=>event.currentTarget.parentElement?.classList.add('logo-unavailable')}/><span>BSNL</span></div>
            <figcaption>BSNL</figcaption>
          </figure>
          <figure className="nx-provider-logo-card">
            <div className="nx-provider-logo-frame"><img src="https://www.getskynet.in/resources/images/one-broadband-logo.jpg" alt="One Broadband provider logo" loading="lazy" onError={event=>event.currentTarget.parentElement?.classList.add('logo-unavailable')}/><span>One Broadband</span></div>
            <figcaption>One Broadband</figcaption>
          </figure>
          <figure className="nx-provider-logo-card">
            <div className="nx-provider-logo-frame"><img src="https://svgbrand.com/uploads/images/webp/202311/SVG_Brand_railtel_corporation_of_india.webp" alt="RailTel and RailWire logo" loading="lazy" onError={event=>event.currentTarget.parentElement?.classList.add('logo-unavailable')}/><span>RailTel / RailWire</span></div>
            <figcaption>RailTel / RailWire</figcaption>
          </figure>
          <figure className="nx-provider-logo-card">
            <div className="nx-provider-logo-frame"><img src="https://selfcare.tikona.in/images/logo.png" alt="Tikona broadband logo" loading="lazy" onError={event=>event.currentTarget.parentElement?.classList.add('logo-unavailable')}/><span>Tikona</span></div>
            <figcaption>Tikona</figcaption>
          </figure>
        </div>
      </section>

      <section className="nx-section nx-plan-section">
        <div className="nx-section-head"><div><span className="nx-kicker">CHOOSE WHAT FITS</span><h2>Plans for the way you live.</h2><p>Current plans are loaded from K&amp;B Management Nexus. Final availability is confirmed by the team.</p></div><button type="button" className="nx-text-link" onClick={onExplore}>View all plans <ArrowRight size={16} /></button></div>
        {planSource === 'unavailable' && <div className="nx-plan-alert" role="status"><ShieldCheck size={17} /> Live plans are temporarily unavailable. We are not displaying sample prices.</div>}
        <div className="nx-plan-grid">
          {visiblePlans.length ? visiblePlans.map(plan => <PlanCard key={plan.id} plan={plan} onSelect={onSelectPlan} />) : <div className="nx-empty-plan"><b>{planSource === 'loading' ? 'Loading current K&amp;B plans…' : 'No active plans are published right now.'}</b><span>Contact K&amp;B to confirm current availability and pricing.</span><button type="button" onClick={onSupport}>Contact support <ArrowRight size={15} /></button></div>}
        </div>
      </section>

      <section className="nx-connection-band">
        <div className="nx-connection-mark"><Router size={28} /></div>
        <div className="nx-connection-copy"><span>YOUR K&amp;B ACCOUNT</span><h2>{hasLinkedService ? 'Your service is ready to explore.' : 'Your connection journey starts here.'}</h2><p>{hasLinkedService ? 'Open your account to view the service information linked to your verified mobile number.' : 'Sign in with your mobile number to access verified connection details, requests and invoices.'}</p></div>
        <div className="nx-connection-actions"><button type="button" className="nx-btn-dark" onClick={isSignedIn ? onConnection : onSignIn}>{isSignedIn ? 'View my connection' : 'Sign in securely'} <ArrowRight size={16} /></button>{isSignedIn && <button type="button" className="nx-secondary-link" onClick={onAccount}>Account settings</button>}</div>
      </section>

      <section className="nx-section">
        <div className="nx-section-head"><div><span className="nx-kicker">SELECTED CONNECTIVITY REFERENCES</span><h2>Connected to places that matter.</h2><p>Institutional and infrastructure photographs shared by K&amp;B, shown as project references.</p></div><span className="nx-section-count">11<small>references</small></span></div>
        {references.length ? <div className="nx-reference-grid">{references.map((item,index) => <figure className="nx-reference-card" key={item.path || item.src || index}><div className="nx-reference-image"><img src={item.src} alt={item.alt || 'K&amp;B connectivity reference'} loading="lazy" onError={event=>event.currentTarget.parentElement?.classList.add('image-unavailable')}/><span className="nx-reference-unavailable">Original K&amp;B photograph unavailable in the current deployment</span></div><figcaption><span>{String(index+1).padStart(2,'0')}</span><b>{item.alt?.replace(/\s*\([^)]*\)/g,'') || 'K&amp;B project reference'}</b></figcaption></figure>)}</div> : <div className="nx-reference-empty">K&amp;B project photographs will appear here.</div>}
      </section>

      <section className="nx-award-section">
        <div className="nx-award-photo"><img src={awardImage} alt="Original K&amp;B award and recognition photograph" loading="lazy" onError={event=>event.currentTarget.parentElement?.classList.add('image-unavailable')}/><span className="nx-award-unavailable">Original award photograph needs to be restored from the K&amp;B media archive</span></div>
        <div className="nx-award-copy"><span className="nx-kicker">MILESTONES &amp; RECOGNITION</span><h2>Built on experience.<br />Driven by connection.</h2><p>Our journey is shaped by the people, projects and partnerships that have helped K&amp;B grow. The photograph shown is an original image supplied by K&amp;B.</p><div className="nx-award-note"><BadgeCheck size={17} /> Original K&amp;B recognition photograph</div></div>
      </section>

      <section className="nx-review-section">
        <div className="nx-review-heading"><span className="nx-kicker">CUSTOMER REVIEWS</span><h2>Your experience matters.</h2><p>Every honest review helps us improve the service we provide.</p></div>
        <div className="nx-review-card"><div className="nx-review-label">VERIFIED CUSTOMER FEEDBACK</div><b>Real voices. Real experiences.</b><p>Customer reviews will appear here after they are shared and verified. We do not publish invented names, ratings or testimonials.</p><button type="button" onClick={onSupport}>Share feedback with K&amp;B <ArrowUpRight size={16} /></button></div>
      </section>

      {promoVideoUrl && <section className="nx-video-section"><div><span className="nx-kicker">DISCOVER K&amp;B</span><h2>Get to know your network.</h2><p>A closer look at K&amp;B NET SERVICE.</p></div><video controls playsInline preload="metadata" poster={awardImage}><source src={promoVideoUrl} type="video/mp4" />Your browser does not support HTML video.</video></section>}

      <section className="nx-action-grid" aria-label="Customer services">
        <button type="button" onClick={onRequestConnection}><span className="nx-action-icon"><Wifi size={20} /></span><b>New connection</b><small>Bring K&amp;B to your home</small><ArrowUpRight size={17} /></button>
        <button type="button" onClick={onPlanChange}><span className="nx-action-icon"><Sparkles size={20} /></span><b>Change my plan</b><small>Explore another plan</small><ArrowUpRight size={17} /></button>
        <button type="button" onClick={onComplaint}><span className="nx-action-icon"><MessageSquareText size={20} /></span><b>Raise a complaint</b><small>Get help with your service</small><ArrowUpRight size={17} /></button>
        <button type="button" onClick={onInvoices}><span className="nx-action-icon"><CheckCircle2 size={20} /></span><b>Invoices &amp; payments</b><small>View confirmed invoices</small><ArrowUpRight size={17} /></button>
        <button type="button" onClick={onAdvisor}><span className="nx-action-icon"><Sparkles size={20} /></span><b>Ask K&amp;B AI</b><small>Find a suitable connection</small><ArrowUpRight size={17} /></button>
      </section>

      <section className="nx-final-note"><div><span className="nx-kicker">K&amp;B NET SERVICE</span><h2>Reliable networks. Real people. Better connected.</h2></div><button type="button" onClick={onSupport}>Talk to our team <ArrowRight size={17} /></button></section>
    </div>
  );
}
