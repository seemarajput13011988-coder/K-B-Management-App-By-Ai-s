import { ArrowRight, Bell, Globe, Moon, Sun, Wifi, UserRound, ArrowUpRight } from 'lucide-react';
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

export default function SiteHeader({ language, onLanguageChange, appearance, onToggleAppearance, onOpenNotifications, onGoHome, onGoAccount, signedIn, onSignIn, activeTab }: Props) {
  return (
    <header className="topbar nx-topbar n26-topbar">
      <button className="brand nx-brand n26-brand" type="button" onClick={onGoHome} aria-label="K&B Customer Nexus home">
        <span className="brand-mark nx-brand-mark n26-brand-mark"><Wifi size={22} strokeWidth={2.5} /></span>
        <span className="nx-brand-copy n26-brand-copy">
          <b>K&amp;B <strong>Customer Nexus</strong></b>
          <small>INTERNET, MADE HUMAN.</small>
        </span>
      </button>
      <div className="n26-header-context">
        <span className="n26-context-dot" />
        <span>YOUR CUSTOMER SPACE</span>
        <i />
        <b>{activeTab === 'My Connection' ? 'My connection' : activeTab}</b>
      </div>
      <div className="header-actions nx-header-actions n26-header-actions">
        <label className="language-picker nx-language-picker" aria-label="Choose language">
          <Globe size={15} />
          <select value={language} aria-label="Language" onChange={event => onLanguageChange(event.target.value as Language)}>
            <option value="en">EN</option>
            <option value="hi">हि</option>
            <option value="gu">ગુ</option>
          </select>
        </label>
        <button className="icon-btn nx-icon-button" type="button" onClick={onToggleAppearance} aria-label={appearance === 'light' ? 'Switch to night mode' : 'Switch to day mode'}>
          {appearance === 'light' ? <Moon size={18} /> : <Sun size={18} />}
        </button>
        <button className="icon-btn nx-icon-button nx-notification-button" type="button" onClick={onOpenNotifications} aria-label="Notifications"><Bell size={18} /><em /></button>
        {signedIn
          ? <button className="avatar nx-account-avatar n26-account-avatar" type="button" onClick={onGoAccount} aria-label="Open account"><UserRound size={17} /></button>
          : <button className="nx-header-signin n26-signin" type="button" onClick={onSignIn}>Sign in <ArrowUpRight size={15} /></button>}
      </div>
    </header>
  );
}
