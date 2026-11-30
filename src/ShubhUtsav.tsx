import { useEffect } from 'react';

type Props = { onSkip: () => void };

function GaneshIllustration() {
  const primaryPhoto = 'https://images.unsplash.com/photo-1631556373338-52e31188effc?auto=format&fit=crop&fm=jpg&q=85&w=1200';
  const backupPhoto = 'https://images.unsplash.com/photo-1598090216740-eb040d8c3f82?auto=format&fit=crop&fm=jpg&q=85&w=1200';
  return (
    <div className="shubh-ganesh-frame">
      <img
        className="shubh-ganesh-art"
        src={primaryPhoto}
        alt="A golden statue of Shree Ganesh adorned with flowers in an ornate temple"
        loading="eager"
        decoding="async"
        referrerPolicy="no-referrer"
        onError={(event) => {
          const image = event.currentTarget;
          if (image.dataset.backupAttempted === 'true') return;
          image.dataset.backupAttempted = 'true';
          image.src = backupPhoto;
        }}
        style={{ display: 'block', width: '100%', height: '100%', objectFit: 'cover', objectPosition: 'center 42%' }}
      />
    </div>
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
