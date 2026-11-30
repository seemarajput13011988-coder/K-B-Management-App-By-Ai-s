import { useEffect } from 'react';

type Props = { onSkip: () => void };

function GaneshIllustration() {
  return (
    <svg className="shubh-ganesh-art" viewBox="0 0 240 240" role="img" aria-label="Respectful golden illustration of Shree Ganesh">
      <defs>
        <radialGradient id="ganeshAura"><stop offset="0" stopColor="#fff8d8"/><stop offset=".72" stopColor="#f4c96a"/><stop offset="1" stopColor="#c77a2b" stopOpacity=".08"/></radialGradient>
        <linearGradient id="ganeshGold" x1="0" y1="0" x2="1" y2="1"><stop stopColor="#fff1b1"/><stop offset=".48" stopColor="#d99532"/><stop offset="1" stopColor="#9e4d21"/></linearGradient>
        <linearGradient id="ganeshCloth" x1="0" y1="0" x2="1" y2="1"><stop stopColor="#f9a64b"/><stop offset="1" stopColor="#b8462e"/></linearGradient>
      </defs>
      <circle cx="120" cy="120" r="108" fill="url(#ganeshAura)" opacity=".88"/>
      <circle cx="120" cy="120" r="94" fill="none" stroke="#f8dc91" strokeWidth="1.5" strokeDasharray="2 7"/>
      <g className="shubh-ganesh-halo" fill="none" stroke="#ffe6a3" strokeWidth="2" opacity=".9">
        <path d="M120 9v15M120 216v15M9 120h15M216 120h15M42 42l11 11M187 187l11 11M198 42l-11 11M53 187l-11 11"/>
        <circle cx="120" cy="120" r="78"/>
      </g>
      <g stroke="#8e451f" strokeWidth="3" strokeLinejoin="round">
        <path fill="url(#ganeshGold)" d="M83 75Q44 43 42 94q-1 39 42 49l18-23z"/>
        <path fill="url(#ganeshGold)" d="M157 75q39-32 41 19 1 39-42 49l-18-23z"/>
        <path fill="url(#ganeshGold)" d="M120 48c-32 0-49 24-49 56 0 36 20 57 49 57s49-21 49-57c0-32-17-56-49-56z"/>
        <path fill="url(#ganeshGold)" d="M108 145q-11 25 4 47 13 15 26 3 7-7 1-17-7-9-3-23l-12-15z"/>
        <path fill="#fff0bb" d="M111 161q-3 13 6 23 7 6 12-1 4-7-2-12-6-4-5-11z" strokeWidth="1.5"/>
        <path fill="url(#ganeshCloth)" d="M65 184q55-35 110 0l20 35H45z"/>
        <path fill="url(#ganeshGold)" d="M91 48l10-26 19 15 19-15 10 26-29 13z"/>
        <path fill="#b84a2b" d="M115 72q5-7 10 0l-5 15z" stroke="none"/>
        <path fill="none" stroke="#8e451f" strokeWidth="4" strokeLinecap="round" d="M96 103q8 7 16 0M128 103q8 7 16 0"/>
        <path fill="none" stroke="#8e451f" strokeWidth="2" d="M120 113v8"/>
      </g>
      <path d="M120 124q-1 12-14 12" fill="none" stroke="#8e451f" strokeWidth="4" strokeLinecap="round"/>
      <circle cx="120" cy="62" r="4" fill="#a93d27"/>
      <g fill="#ffe9ac"><circle cx="57" cy="151" r="3"/><circle cx="183" cy="151" r="3"/><circle cx="72" cy="65" r="2"/><circle cx="168" cy="65" r="2"/></g>
    </svg>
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
