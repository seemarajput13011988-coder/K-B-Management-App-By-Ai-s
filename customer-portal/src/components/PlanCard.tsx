import { ArrowUpRight, Check, Clock3, Database, Gauge, Wifi } from 'lucide-react';
import { money } from '../data/catalog';
import type { Plan } from '../data/catalog';

type Props = { plan: Plan; onSelect: (plan: Plan) => void };

export default function PlanCard({ plan, onSelect }: Props) {
  return (
    <article className={'plan-card n26-plan-card ' + plan.color + (plan.featured ? ' is-featured' : '')}>
      <div className="n26-plan-top">
        <span className="n26-plan-mark"><Wifi size={14} /> K&amp;B FIBRE</span>
        <span className="n26-plan-tag">{plan.tag || 'BROADBAND PLAN'}</span>
      </div>
      <div className="n26-plan-title">
        <h3>{plan.name}</h3>
        <p>{plan.tagline || 'A dependable connection for everyday life.'}</p>
      </div>
      <div className="n26-plan-speed">
        <span>DOWNLOAD SPEED</span>
        <strong>{plan.speed}</strong>
      </div>
      <div className="n26-plan-price">
        <strong>{money(plan.price)}</strong>
        <span>/ {plan.validity}</span>
        {plan.featured && <em>FEATURED</em>}
      </div>
      <div className="n26-plan-details">
        <div><Database size={15} /><span><small>MONTHLY DATA</small><b>{plan.data}</b></span></div>
        <div><Clock3 size={15} /><span><small>VALIDITY</small><b>{plan.validity}</b></span></div>
      </div>
      {plan.idealFor && <p className="n26-plan-fit"><b>IDEAL FOR</b> {plan.idealFor}</p>}
      {plan.features.length > 0 && <ul className="n26-plan-features">{plan.features.slice(0, 3).map((feature, index) => <li key={plan.id + '-' + index}><Check size={14} />{feature}</li>)}</ul>}
      <button className="n26-plan-button" type="button" onClick={() => onSelect(plan)}>See plan details <ArrowUpRight size={16} /></button>
      <small className="n26-plan-foot">Final coverage and charges confirmed by K&amp;B.</small>
    </article>
  );
}
