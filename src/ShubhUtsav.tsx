import { useEffect } from 'react';

type Props = { onSkip: () => void };

function GaneshIllustration() {
  return (
    <img
      className="shubh-ganesh-art"
      src="https://images.unsplash.com/photo-1630567397049-39d9a45d3d4a?auto=format&fit=crop&w=1000&q=85"
      alt="A real, richly decorated Shree Ganesh murti with a golden crown and flower garlands"
      loading="eager"
      decoding="async"
      referrerPolicy="no-referrer"
      style={{
        display: 'block',
        width: '100%',
        height: '100%',
        objectFit: 'cover',
        objectPosition: 'center',
        borderRadius: '50%',
        border: '4px solid rgba(255, 225, 157, 0.9)',
        boxShadow: '0 8px 28px rgba(95, 48, 20, 0.24)',
      }}
    />
  );
}

export default function WelcomeIntro({ onSkip }: Props) {
  useEffect(() => {
    const root = document.documentElement;
    root.dataset.shubhUtsav = 'welcome';
    return () => { delete root.dataset.shubhUtsav; };
  }, []);
  return (
    <div className="kb-welcome-intro shubh-utsav-intro" role="dialog" aria-modal="true" aria-label="Shree Ganesh welcome">
      <div className="shubh-utsav-mandala" aria-hidden="true"/>
      <div className="shubh-ganesh-stage"><GaneshIllustration/><span className="shubh-petal shubh-petal-one">✿</span><span className="shubh-petal shubh-petal-two">✿</span><span className="shubh-petal shubh-petal-three">✿</span></div>
      <div className="shubh-utsav-blessing">॥ श्री गणेशाय नमः ॥</div>
      <div className="kb-welcome-brand">K&amp;B <b>NET SERVICE</b></div>
      <div className="kb-welcome-caption">MANAGEMENT NEXUS</div>
      <div className="shubh-utsav-tagline">A शुभ beginning to every new day</div>
      <button type="button" className="shubh-utsav-skip" onClick={onSkip}>Skip intro</button>
    </div>
  );
}
