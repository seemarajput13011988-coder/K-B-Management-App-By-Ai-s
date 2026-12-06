import { ArrowRight, Check, Clock3, Database, Gauge, Wifi } from 'lucide-react';
import { money } from '../data/catalog';
import type { Plan } from '../data/catalog';
type Props = { plan: Plan; onSelect: (plan: Plan) => void };
export default function PlanCard({ plan, onSelect }: Props) {
  return (
    <article className={'plan-card nx-plan-card ' + plan.color + (plan.featured ? ' is-featured' : '')}>
      <div className="nx-plan-topline">
        <span className="nx-plan-brand"><span><Wifi size={14} /></span> K&amp;B FIBRE</span>
        <div className="nx-plan-labels">{plan.featured && <span className="nx-plan-featured">POPULAR</span>}{plan.tag && <span className="nx-plan-tag">{plan.tag}</span>}</div>
      </div>
      <div className="nx-plan-intro"><h3>{plan.name}</h3><p>{plan.tagline || 'A reliable connection for your everyday digital life.'}</p></div>
      <div className="nx-plan-price-row"><div><small>MONTHLY FROM</small><strong>{money(plan.price)}</strong><span> / {plan.validity}</span></div>{plan.offerLabel && <span className="nx-plan-offer">{plan.offerLabel}</span>}</div>
      <div className="nx-plan-speed-panel"><div><Gauge size={17} /><small>DOWNLOAD SPEED</small></div><strong>{plan.speed}</strong><div className="nx-speed-track"><i /></div></div>
      <div className="nx-plan-facts">
        <div><Database size={15} /><span><small>MONTHLY DATA</small><b>{plan.data}</b></span></div>
        <div><Clock3 size={15} /><span><small>VALIDITY</small><b>{plan.validity}</b></span></div>
      </div>
      {plan.idealFor && <p className="nx-plan-fit"><b>Works well for</b> {plan.idealFor}</p>}
      {plan.features.length > 0 && <ul className="nx-plan-benefits">{plan.features.slice(0, 3).map((feature, index) => <li key={plan.id + '-feature-' + index}><Check size={14} />{feature}</li>)}</ul>}
      <button className="nx-plan-cta" type="button" onClick={() => onSelect(plan)}>Explore this plan <ArrowRight size={16} /></button>
      <small className="nx-plan-disclaimer">Coverage, taxes and fair-use terms are confirmed by K&amp;B.</small>
    </article>
  );
}
