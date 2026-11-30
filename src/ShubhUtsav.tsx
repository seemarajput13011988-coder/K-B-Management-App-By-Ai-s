import { useEffect } from 'react';

type Props = { onSkip: () => void };

const GANESH_FALLBACK = "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 400 400\"><defs><radialGradient id=\"b\"><stop stop-color=\"#fff4d1\"/><stop offset=\"1\" stop-color=\"#e9b85e\"/></radialGradient><linearGradient id=\"g\" x2=\"0\" y2=\"1\"><stop stop-color=\"#fff0a6\"/><stop offset=\"1\" stop-color=\"#c47a25\"/></linearGradient></defs><circle cx=\"200\" cy=\"200\" r=\"196\" fill=\"url(#b)\"/><circle cx=\"200\" cy=\"200\" r=\"178\" fill=\"none\" stroke=\"#b8752d\" stroke-width=\"5\"/><path d=\"M105 128Q38 80 55 210Q65 290 145 270L150 190Z\" fill=\"#d77d45\" stroke=\"#9d4d2b\" stroke-width=\"8\"/><path d=\"M295 128Q362 80 345 210Q335 290 255 270L250 190Z\" fill=\"#d77d45\" stroke=\"#9d4d2b\" stroke-width=\"8\"/><path d=\"M118 145Q200 65 282 145L270 265Q250 325 200 335Q150 325 130 265Z\" fill=\"#e99b60\" stroke=\"#9d4d2b\" stroke-width=\"8\"/><path d=\"M135 142Q200 30 265 142L248 160H152Z\" fill=\"url(#g)\" stroke=\"#9d6a25\" stroke-width=\"7\"/><circle cx=\"200\" cy=\"103\" r=\"18\" fill=\"#b63c32\"/><path d=\"M200 40L216 84H184Z\" fill=\"#d5a13b\"/><path d=\"M155 205Q175 190 188 207M245 205Q225 190 212 207\" fill=\"none\" stroke=\"#542c24\" stroke-width=\"9\" stroke-linecap=\"round\"/><path d=\"M200 215Q165 245 195 278Q220 303 244 274Q263 251 235 239\" fill=\"none\" stroke=\"#9d4d2b\" stroke-width=\"24\" stroke-linecap=\"round\"/><path d=\"M200 216Q177 244 202 263\" fill=\"none\" stroke=\"#ffe0ad\" stroke-width=\"7\" stroke-linecap=\"round\"/><path d=\"M150 286Q200 320 250 286\" fill=\"none\" stroke=\"#b63c32\" stroke-width=\"9\" stroke-linecap=\"round\"/><circle cx=\"200\" cy=\"350\" r=\"10\" fill=\"#b63c32\"/></svg>";

function GaneshIllustration() {
  return (
    <img
      className="shubh-ganesh-art"
      src="https://images.unsplash.com/photo-1630567397049-39d9a45d3d4a?auto=format&fit=crop&w=1000&q=85"
      alt="A real, richly decorated Shree Ganesh murti with a golden crown and flower garlands"
      loading="eager"
      decoding="async"
      referrerPolicy="no-referrer"
      onError={(event) => {
        const image = event.currentTarget;
        if (image.dataset.fallbackApplied === "true") return;
        image.dataset.fallbackApplied = "true";
        image.src = "data:image/svg+xml;charset=UTF-8," + encodeURIComponent(GANESH_FALLBACK);
        image.alt = "Illustration of Shree Ganesh";
      }}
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
