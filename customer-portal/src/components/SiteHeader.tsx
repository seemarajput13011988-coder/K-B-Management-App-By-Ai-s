import { ArrowRight, Bell, Globe, Moon, Sun, Wifi, Home, Router, Compass, Headphones, UserRound } from 'lucide-react';
import type { Language } from '../i18n/LanguageLayer';

export type SiteTab = 'Home' | 'My Connection' | 'Explore' | 'Support' | 'Account';
type Props = {
  language: Language;
  onLanguageChange: (language: Language) => void;
  appearance: 'light' | 'dark';
  onToggleAppearance: () => void;
  onOpenNotifications: () => void;
  onGoHome: () => void;
  onGoAccount: () => void;
  signedIn: boolean;
  onSignIn: () => void;
  activeTab: SiteTab;
  onTabChange: (tab: SiteTab) => void;
};
const navItems: { label: SiteTab; icon: typeof Home }[] = [
  { label: 'Home', icon: Home }, { label: 'My Connection', icon: Router },
  { label: 'Explore', icon: Compass }, { label: 'Support', icon: Headphones },
  { label: 'Account', icon: UserRound },
];
export default function SiteHeader({ language, onLanguageChange, appearance, onToggleAppearance, onOpenNotifications, onGoHome, onGoAccount, signedIn, onSignIn, activeTab, onTabChange }: Props) {
  return (
    <header className="topbar nx-topbar">
      <button className="brand nx-brand" type="button" onClick={onGoHome} aria-label="K&B home">
        <span className="brand-mark nx-brand-mark"><Wifi size={21} strokeWidth={2.4} /></span>
        <span className="nx-brand-copy"><b>K&amp;B <strong>Customer Nexus</strong></b><small>YOUR CONNECTION, YOUR WAY</small></span>
      </button>
      <nav className="nx-header-nav" aria-label="Main navigation">
        {navItems.map(({ label, icon: Icon }) => <button key={label} type="button" className={activeTab === label ? 'active' : ''} aria-current={activeTab === label ? 'page' : undefined} onClick={() => onTabChange(label)}><Icon size={16} /><span>{label === 'My Connection' ? 'My connection' : label}</span></button>)}
      </nav>
      <div className="header-actions nx-header-actions">
        <span className="online-pill nx-network-status"><i aria-hidden="true" /> NETWORK PORTAL</span>
        <label className="language-picker nx-language-picker" aria-label="Language"><Globe size={15} /><select value={language} aria-label="Language" onChange={event => onLanguageChange(event.target.value as Language)}><option value="en">EN</option><option value="hi">हि</option><option value="gu">ગુ</option></select></label>
        <button className="icon-btn nx-icon-button" type="button" onClick={onToggleAppearance} aria-label={appearance === 'light' ? 'Switch to night mode' : 'Switch to day mode'} title={appearance === 'light' ? 'Night mode' : 'Day mode'}>{appearance === 'light' ? <Moon size={18} /> : <Sun size={18} />}</button>
        <button className="icon-btn nx-icon-button nx-notification-button" type="button" onClick={onOpenNotifications} aria-label="Notifications"><Bell size={18} /><em /></button>
        {signedIn ? <button className="avatar nx-account-avatar" type="button" onClick={onGoAccount} aria-label="Open account"><UserRound size={17} /></button> : <button className="nx-header-signin" type="button" onClick={onSignIn}>Sign in <ArrowRight size={15} /></button>}
      </div>
    </header>
  );
}
