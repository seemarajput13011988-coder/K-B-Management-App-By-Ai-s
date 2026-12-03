import { useEffect, useState } from 'react';
import { Wifi } from 'lucide-react';
import './startup-intro.css';

export default function StartupIntro() {
  const [leaving, setLeaving] = useState(false);
  const [visible, setVisible] = useState(true);

  useEffect(() => {
    const leaveTimer = window.setTimeout(() => setLeaving(true), 1750);
    const removeTimer = window.setTimeout(() => setVisible(false), 2250);
    return () => {
      window.clearTimeout(leaveTimer);
      window.clearTimeout(removeTimer);
    };
  }, []);

  if (!visible) return null;

  return (
    <div className={`knx-startup-intro${leaving ? ' is-leaving' : ''}`} role="status" aria-label="Opening K&B Nexus">
      <div className="knx-startup-glow knx-startup-glow-a" />
      <div className="knx-startup-glow knx-startup-glow-b" />
      <div className="knx-startup-orbit knx-startup-orbit-a" />
      <div className="knx-startup-orbit knx-startup-orbit-b" />
      <div className="knx-startup-content">
        <div className="knx-startup-mark">
          <span className="knx-startup-mark-halo" />
          <Wifi size={37} strokeWidth={1.8} />
        </div>
        <div className="knx-startup-wordmark">K&amp;B <span>NEXUS</span></div>
        <div className="knx-startup-rule"><i /></div>
        <p className="knx-startup-tagline">YOUR DIGITAL HOME</p>
      </div>
      <div className="knx-startup-bottom">CONNECTED TO MORE.</div>
    </div>
  );
}
