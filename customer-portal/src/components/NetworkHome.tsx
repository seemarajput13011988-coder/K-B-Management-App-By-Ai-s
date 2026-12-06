import { ArrowRight, ArrowUpRight, Award, BadgeCheck, Building2, CheckCircle2, Headphones, MapPin, MessageCircle, Network, RefreshCw, Router, ShieldCheck, Sparkles, Wifi, Zap } from 'lucide-react';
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

const partnerNames = ['RailWire / RailTel', 'BSNL', 'Tikona', 'One Broadband', 'Air Fibre'];
const connectionLabels = ['NIOH', 'EPFO', 'Railway Station', 'Bullet Train Project', 'Bank of India', 'Canara Bank', 'Bank of Baroda', 'Union Bank', 'Airport', 'UGVCL', 'IPR Ahmedabad'];
const connectionNotes = ['National health research', 'Public services', 'Railway infrastructure', 'Rail infrastructure project', 'Banking', 'Banking', 'Banking', 'Banking', 'Aviation', 'Power utility', 'Research institution'];
const quickActions = [
  { title: 'Get a new connection', description: 'Find a plan and request installation', icon: Wifi, action: 'booking', tone: 'lime' },
  { title: 'My connection', description: 'Service details and request progress', icon: Router, action: 'connection', tone: 'clay' },
  { title: 'Need support?', description: 'Tell us what is happening', icon: Headphones, action: 'support', tone: 'olive' },
  { title: 'Change my plan', description: 'Ask about another available plan', icon: RefreshCw, action: 'plan', tone: 'gold' },
  { title: 'Report an issue', description: 'Send a complaint to K&B', icon: MessageCircle, action: 'complaint', tone: 'clay' },
  { title: 'Invoices & bills', description: 'See confirmed bills and receipts', icon: CheckCircle2, action: 'invoices', tone: 'gold' },
];

export default function NetworkHome({
  todayLabel, greeting, isSignedIn, hasLinkedService, planSource, plans, featuredPlan,
  portalContent, promoVideoUrl, onExplore, onConnection, onSupport, onAccount,
  onRequestConnection, onPlanChange, onComplaint, onInvoices, onAdvisor, onSignIn, onSelectPlan
}: Props) {
  const activePlans = plans.filter(plan => plan.active !== false);
  const visiblePlans = (activePlans.some(plan => plan.featured) ? activePlans.filter(plan => plan.featured) : activePlans).slice(0, 3);
  const references = portalContent.institutionImages;
  const awardImage = portalContent.awardImages[0]?.src || '/media/kb-awards-original.webp';
  const renderConnectionCard = (item: (typeof references)[number], imageIndex: number, key: string) => {
    const title = connectionLabels[imageIndex] || item.alt || 'K&B connection';
    const note = connectionNotes[imageIndex] || 'Connection showcase';
    const spritePosition = `${(imageIndex % 3) * 50}% ${Math.floor(imageIndex / 3) * (100 / 3)}%`;
    const usesOriginalSprite = imageIndex >= 0 && imageIndex < 11;
    const isLogo = /NIOH|Bank|UGVCL|Plasma Research/i.test(title);
    return (
      <figure className="n26-connection-card" key={key}>
        <div
          className={'n26-connection-media ' + (isLogo ? 'is-logo' : 'is-photo') + (usesOriginalSprite ? ' uses-sprite' : '')}
          style={usesOriginalSprite ? { backgroundPosition: spritePosition } : undefined}
          role="img"
          aria-label={item.alt || title}
        >
          {!usesOriginalSprite && <img src={item.src} alt="" loading="lazy" />}
          <span className="n26-connection-image-glint" />
          <span className="n26-connection-index">{String(imageIndex + 1).padStart(2, '0')}</span>
        </div>
        <figcaption>
          <span>{note}</span>
          <b>{title}</b>
          <ArrowUpRight size={15} aria-hidden="true" />
        </figcaption>
      </figure>
    );
  };

  const runAction = (action: string) => {
    if (action === 'booking') onRequestConnection();
    else if (action === 'connection') onConnection();
    else if (action === 'support') onSupport();
    else if (action === 'plan') onPlanChange();
    else if (action === 'complaint') onComplaint();
    else if (action === 'invoices') onInvoices();
    else onAdvisor();
  };

  return (
    <div className="n26-home">
      <section className="n26-hero">
        <div className="n26-hero-copy">
          <div className="n26-eyebrow"><span /> K&amp;B NET SERVICE <i /> {todayLabel}</div>
          <p className="n26-greeting">{greeting}</p>
          <h1>Good internet.<br /><em>Good days.</em><br />That’s the connection.</h1>
          <p className="n26-hero-description">Your home, your work, your everyday moments — connected through people who know the local network and help you find the right service.</p>
          <div className="n26-hero-actions">
            <button className="n26-button-primary" type="button" onClick={onExplore}>Explore plans <ArrowRight size={17} /></button>
            <button className="n26-button-secondary" type="button" onClick={onRequestConnection}>Request installation <ArrowUpRight size={16} /></button>
          </div>
          <div className="n26-hero-note"><span><ShieldCheck size={15} /></span> Local guidance. Provider choice. Support from a real team.</div>
        </div>
        <div className="n26-hero-art" aria-label="K&B network illustration">
          <div className="n26-network-label"><Network size={14} /> THE K&amp;B NETWORK</div>
          <svg className="n26-network-lines" viewBox="0 0 560 440" aria-hidden="true">
            <path d="M64 96 L190 150 L286 75 L414 130 L505 62 M190 150 L248 294 L405 328 L505 250 M286 75 L310 212 L414 130 M64 96 L106 300 L248 294 M310 212 L505 250" />
            <path d="M106 300 L190 150 M414 130 L505 250 M286 75 L505 62" />
            <circle cx="64" cy="96" r="7"/><circle cx="190" cy="150" r="11"/><circle cx="286" cy="75" r="6"/><circle cx="414" cy="130" r="9"/><circle cx="505" cy="62" r="5"/><circle cx="106" cy="300" r="6"/><circle cx="248" cy="294" r="10"/><circle cx="310" cy="212" r="7"/><circle cx="405" cy="328" r="6"/><circle cx="505" cy="250" r="8"/>
          </svg>
          <div className="n26-art-ring n26-ring-one" />
          <div className="n26-art-ring n26-ring-two" />
          <div className="n26-art-core"><div className="n26-core-icon"><Wifi size={36} /></div><b>CONNECTED</b><small>through K&amp;B</small></div>
          <div className="n26-floating-tag n26-tag-top"><span className="n26-tag-icon"><Zap size={15} /></span><span><b>{featuredPlan?.speed || 'Multiple plans'}</b><small>Plan options</small></span></div>
          <div className="n26-floating-tag n26-tag-bottom"><span className="n26-tag-icon"><MapPin size={15} /></span><span><b>Ahmedabad</b><small>Local service team</small></span></div>
          <div className="n26-art-index">01 <span>/</span> NETWORK</div>
        </div>
        <div className="n26-hero-baseline"><span>CONNECTIVITY WITH A HUMAN SIDE</span><span>AHMEDABAD · GUJARAT · INDIA</span></div>
      </section>

      <section className="n26-quick-section">
        <div className="n26-section-intro"><span className="n26-overline">START HERE</span><h2>What brings you in today?</h2><p>Choose a starting point. We’ll take you to the right place.</p></div>
        <div className="n26-quick-grid">
          {quickActions.map(({title,description,icon:Icon,action,tone},index) => <button className={'n26-quick-card tone-'+tone} type="button" key={action} onClick={()=>runAction(action)}><span className="n26-quick-number">0{index+1}</span><span className="n26-quick-icon"><Icon size={21}/></span><b>{title}</b><small>{description}</small><ArrowUpRight className="n26-quick-arrow" size={17}/></button>)}
        </div>
      </section>

      <section className="n26-provider-section">
        <div className="n26-provider-copy"><span className="n26-overline">ONE LOCAL POINT OF CONTACT</span><h2>Different networks.<br /><em>One K&amp;B team.</em></h2><p>Explore broadband options available through our provider relationships. Coverage and service availability are confirmed by K&amp;B before booking.</p><button type="button" className="n26-text-link" onClick={onExplore}>Compare available plans <ArrowRight size={16}/></button></div>
        <div className="n26-provider-art"><img src="/media/kb-network-partners.webp" alt="K&B broadband provider partner marks" loading="lazy"/><div className="n26-provider-names">{partnerNames.map(name=><span key={name}>{name}</span>)}</div><div className="n26-provider-stamp"><Building2 size={18}/><span><b>YOUR LOCAL CONNECTION DESK</b><small>Plan guidance · Requests · Support</small></span></div></div>
      </section>

      <section className="n26-plans-section">
        <div className="n26-section-heading"><div><span className="n26-overline">THE PLAN COLLECTION</span><h2>Find your kind of fast.</h2><p>Published plans from K&amp;B Management Nexus. Final details are confirmed by the team.</p></div><button type="button" className="n26-text-link" onClick={onExplore}>See all plans <ArrowRight size={16}/></button></div>
        {planSource === 'unavailable' && <div className="n26-catalog-alert" role="status"><ShieldCheck size={17}/> Live plan catalogue is unavailable. Sample prices are not being substituted.</div>}
        <div className="n26-plan-grid">{visiblePlans.length ? visiblePlans.map(plan=><PlanCard key={plan.id} plan={plan} onSelect={onSelectPlan}/>) : <div className="n26-empty-plans"><b>{planSource==='loading'?'Loading current plans…':'No active plans are published right now.'}</b><p>Contact K&amp;B to confirm current availability and pricing.</p><button type="button" onClick={onSupport}>Talk to the team <ArrowRight size={15}/></button></div>}</div>
      </section>

      <section className="n26-awards-feature">
        <div className="n26-awards-orbit n26-awards-orbit-one" />
        <div className="n26-awards-orbit n26-awards-orbit-two" />
        <div className="n26-awards-glow n26-awards-glow-one" />
        <div className="n26-awards-glow n26-awards-glow-two" />
        <div className="n26-awards-copy">
          <span className="n26-awards-kicker"><Award size={15} /> RECOGNITION &amp; APPRECIATION</span>
          <span className="n26-awards-eyebrow">MOMENTS WE KEEP CLOSE</span>
          <h2>A little recognition.<br /><em>A lot of gratitude.</em></h2>
          <p>Every milestone is made possible by people, partners and the trust built along the way. These moments remind us to keep showing up, keep improving and keep every connection personal.</p>
          <div className="n26-awards-signoff"><span className="n26-awards-signoff-mark"><BadgeCheck size={17} /></span><span><b>K&amp;B NET SERVICE</b><small>Our journey, captured in one original photograph</small></span></div>
          <button type="button" className="n26-awards-cta" onClick={onSupport}>Connect with our team <ArrowRight size={16} /></button>
        </div>
        <div className="n26-awards-visual">
          <div className="n26-awards-photo-shadow" />
          <div className="n26-awards-photo-frame">
            <img src={awardImage} alt="Original K&B award and certificate photograph, preserved as supplied" loading="lazy" />
          </div>
          <span className="n26-awards-sticker"><Sparkles size={13} /> ORIGINAL K&amp;B PHOTO</span>
          <span className="n26-awards-side-note">THE PEOPLE<br />BEHIND THE SIGNAL</span>
          <span className="n26-awards-orbit-dot n26-awards-dot-one" />
          <span className="n26-awards-orbit-dot n26-awards-dot-two" />
        </div>
        <div className="n26-awards-footer"><span>01 / RECOGNITION WALL</span><span>GRATEFUL FOR EVERY MILESTONE</span></div>
      </section>

      <section className="n26-connections-section" aria-label="Top connections">
        <div className="n26-connections-bg-grid" />
        <div className="n26-connections-header">
          <div>
            <span className="n26-overline">K&amp;B NETWORK SHOWCASE</span>
            <h2>Top connections<span>.</span></h2>
            <p>Institutions, infrastructure and service locations represented in the K&amp;B connection network.</p>
          </div>
          <div className="n26-connections-loop-label"><span className="n26-loop-indicator" /> CONTINUOUS SHOWCASE</div>
        </div>
        <div className="n26-connections-marquee" aria-label="Animated showcase of K&B top connections">
          <div className="n26-connections-track n26-track-forward" role="list">
            {[...references, ...references].map((item, index) =>
              renderConnectionCard(item, index % references.length, 'top-a-' + index)
            )}
          </div>
          <div className="n26-connections-track n26-track-reverse" aria-hidden="true">
            {[...references.slice().reverse(), ...references.slice().reverse()].map((item, index) =>
              renderConnectionCard(item, references.length - 1 - (index % references.length), 'top-b-' + index)
            )}
          </div>
        </div>
        <div className="n26-connections-footer"><span>REAL PLACES. REAL CONNECTIONS.</span><span>AHMEDABAD, GUJARAT <MapPin size={13}/></span></div>
      </section>

      <section className="n26-account-callout">
        <div className="n26-callout-copy"><span className="n26-overline">YOUR CUSTOMER SPACE</span><h2>{hasLinkedService?'Your connection, all in one place.':'A simpler way to manage your connection.'}</h2><p>{hasLinkedService?'See your service details, track requests and stay up to date.':'Sign in to see verified service details, request updates, notifications and confirmed invoices.'}</p></div>
        <div className="n26-callout-actions"><button type="button" onClick={isSignedIn?onConnection:onSignIn}>{isSignedIn?'Open my connection':'Sign in securely'} <ArrowUpRight size={16}/></button>{isSignedIn&&<button type="button" className="n26-callout-secondary" onClick={onAccount}>Account preferences</button>}</div>
        <div className="n26-callout-decoration"><Network size={110}/></div>
      </section>

      {promoVideoUrl && <section className="n26-video-section"><div><span className="n26-overline">A CLOSER LOOK</span><h2>Discover K&amp;B.</h2><p>Get to know the service and the people behind your connection.</p><span className="n26-video-caption"><Sparkles size={14}/> Discover K&amp;B</span></div><video controls playsInline preload="metadata" poster={awardImage}><source src={promoVideoUrl} type="video/mp4"/>Your browser does not support HTML video.</video></section>}

      <section className="n26-closing"><div><span className="n26-overline">LET’S GET YOU CONNECTED</span><h2>Your next connection starts with a conversation.</h2><p>Tell us what you need. K&amp;B will help you with the next step.</p></div><button type="button" onClick={onRequestConnection}>Start a request <ArrowUpRight size={17}/></button></section>
    </div>
  );
}
