import { useEffect } from 'react';

type Props = { onSkip: () => void };

// This image is downloaded into /public before every web, OTA and Android build.
// Keeping it local prevents Android WebView/network/referrer failures at first launch.
const GANESH_IMAGE_SRC = `${import.meta.env.BASE_URL}ganesh-welcome-original.jpg`;

function GaneshIllustration() {
  return (
    <div className="shubh-ganesh-frame">
      <img
        className="shubh-ganesh-art"
        src={GANESH_IMAGE_SRC}
        alt="The original Shree Ganesh murti image used in the earlier welcome design"
        loading="eager"
        decoding="async"
        fetchPriority="high"
        onLoad={(event) => { event.currentTarget.dataset.imageLoaded = 'true'; }}
        onError={(event) => {
          event.currentTarget.dataset.imageLoaded = 'false';
          console.error('K&B Shree Ganesh welcome artwork failed to load from the bundled app asset.');
        }}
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
