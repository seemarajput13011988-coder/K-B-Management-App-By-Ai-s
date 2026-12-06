import { useEffect, useMemo, useRef, useState } from 'react';
import { onAuthStateChanged, RecaptchaVerifier, signInWithPhoneNumber, signOut, updateProfile, type ConfirmationResult, type User } from 'firebase/auth';
import { customerAuth, persistCustomerSession } from './lib/firebaseAuth';
import { api } from './lib/api';
import { plans, money, getSeasonalFestival, getCustomerGreeting, type Plan } from './data/catalog';
import PlanCard from './components/PlanCard';
import AdminStudio from './components/AdminStudio';
import { defaultPortalContent, mergePortalImages, type PortalContent } from './data/portalContent';
import SiteHeader from './components/SiteHeader';
import { LanguageLayer, type Language } from './i18n/LanguageLayer';
import {
  Wifi,
  Building2,
  Award,
  Home,
  Router,
  Compass,
  Headphones,
  UserRound,
  Bell,
  ChevronRight,
  ArrowUpRight,
  Zap,
  ShieldCheck,
  ReceiptText,
  CircleHelp,
  MessageCircle,
  Camera,
  Upload,
  CheckCircle2,
  Signal,
  X,
  LockKeyhole,
  Sparkles,
  Phone,
  Globe,
  RefreshCw,
  Plus,
  Search,
  SlidersHorizontal,
  Ticket,
  Sun,
  Moon,
} from 'lucide-react';

type Tab = 'Home' | 'My Connection' | 'Explore' | 'Support' | 'Account';
type RequestTrackResult = {
  requestId: string;
  plan: string;
  status: string;
  createdAt: string;
  appointmentAt: string | null;
  paymentStatus: string;
  invoiceReady: boolean;
  timeline: { status: string; at: string }[];
};

type CustomerNotice = { id: string; title: string; message: string; type: string; createdAt: string; read: boolean };

type CustomerProfile = {
  id: string;
  name: string;
  phone: string;
  address: string;
  plan: string;
  monthlyFee: number;
  status: string;
  joinedAt: string;
  dueDate: string;
};

type CustomerInvoice = {
  invoiceNumber: string;
  customerName: string;
  customerPhone: string;
  customerAddress: string;
  planName: string;
  period: string;
  issuedAt: string;
  dueDate: string;
  amount: number;
  paidAmount: number;
  status: string;
  paymentStatus: string;
};

type Modal =
  | null
  | 'login'
  | 'renew'
  | 'booking'
  | 'complaint'
  | 'plan'
  | 'notifications'
  | 'payments'
  | 'faq'
  | 'advisor'
  | 'callback'
  | 'terms'
  | 'admin';

function App() {
  const [language,setLanguage]=useState<Language>(()=>{const saved=window.localStorage.getItem('kb-customer-language');return saved==='hi'||saved==='gu'?saved:'en';});
  useEffect(() => { document.documentElement.lang = language; }, [language]);
  useEffect(() => {
    const unsubscribe = onAuthStateChanged(customerAuth, user => {
      setFirebaseUser(user);
      if (user) {
        const verifiedMobile = user.phoneNumber?.startsWith('+91')
          ? user.phoneNumber.slice(3).replace(/\D/g, '').slice(-10)
          : '';
        setPhone(verifiedMobile);
        setBookingPhone(verifiedMobile);
        setRenewPhone(verifiedMobile);
        setComplaintPhone(verifiedMobile);
        const [given, ...family] = (user.displayName || '').split(' ');
        setFirstName(given || '');
        setLastName(family.join(' '));
        // Do not carry request, invoice, complaint or booking data across accounts.
        setCustomerProfile(null);
        setCustomerProfileError('');
        setCustomerRequests([]);
        setCustomerInvoices([]);
        setCustomerInvoice(null);
        setCustomerNotices([]);
        setNoticeLookupError('');
        setComplaintTrackError('');
        setComplaintPhoto(null);
        setPhotoName('');
        setComplaintText('');
        setComplaintSent(false);
        setBookingFullName('');
        setBookingState('');
        setBookingCity('');
        setBookingPincode('');
        setBookingAddress('');
        setBookingMessage('');
        setBookingTermsAccepted(false);
        setBookingRequestSubmitted(false);
        setBookingStep(1);
        setModal(current => current === 'admin' ? current : null);
      } else {
        // A signed-out or switched session must never retain another customer's data.
        setPhone('');
        setBookingPhone('');
        setRenewPhone('');
        setComplaintPhone('');
        setFirstName('');
        setLastName('');
        setCustomerProfile(null);
        setCustomerProfileError('');
        setCustomerRequests([]);
        setCustomerInvoices([]);
        setCustomerInvoice(null);
        setCustomerNotices([]);
        setNoticeLookupError('');
        setComplaintTrackError('');
        setComplaintPhoto(null);
        setPhotoName('');
        setComplaintText('');
        setComplaintSent(false);
        setBookingFullName('');
        setBookingState('');
        setBookingCity('');
        setBookingPincode('');
        setBookingAddress('');
        setBookingMessage('');
        setBookingTermsAccepted(false);
        setBookingRequestSubmitted(false);
        setBookingStep(1);
        setModal(current => current === 'admin' ? current : null);
      }
      setOtpConfirmation(null);
      setOtpCode('');
      setOtpError('');
    });
    return () => {
      unsubscribe();
      recaptchaVerifierRef.current?.clear();
      recaptchaVerifierRef.current = null;
    };
  }, []);
  const [tab, setTab] = useState<Tab>('Home');
  const [modal, setModal] = useState<Modal>(() => window.location.hash.startsWith('#admin-sso=') ? 'admin' : null);
  const [resumeBookingAfterSignIn, setResumeBookingAfterSignIn] = useState(false);
  const [managementHandoffToken, setManagementHandoffToken] = useState(() => {
    const hash = window.location.hash;
    if (!hash.startsWith('#admin-sso=')) return '';
    window.history.replaceState(null, '', window.location.pathname + window.location.search);
    try { return decodeURIComponent(hash.slice('#admin-sso='.length)); } catch { return ''; }
  });
  useEffect(() => {
    const receiveManagementHandoff = (event: MessageEvent) => {
      if (event.source !== window.parent || event.origin !== 'https://kandbnexus.web.app') return;
      const payload = event.data as { type?: unknown; managementToken?: unknown } | null;
      if (payload?.type !== 'KB_MANAGEMENT_PORTAL_CONTROL' || typeof payload.managementToken !== 'string' || !payload.managementToken.trim()) return;
      setManagementHandoffToken(payload.managementToken);
      setModal('admin');
    };
    window.addEventListener('message', receiveManagementHandoff);
    return () => window.removeEventListener('message', receiveManagementHandoff);
  }, []);
  const [registerMode, setRegisterMode] = useState(false);
  const [firstName, setFirstName] = useState('');
  const [lastName, setLastName] = useState('');
  const [selectedPlan, setSelectedPlan] = useState(plans[0]);
  const [phone, setPhone] = useState('');
  const [otpConfirmation, setOtpConfirmation] = useState<ConfirmationResult | null>(null);
  const [otpCode, setOtpCode] = useState('');
  const [otpSending, setOtpSending] = useState(false);
  const [otpVerifying, setOtpVerifying] = useState(false);
  const [otpError, setOtpError] = useState('');
  const [firebaseUser, setFirebaseUser] = useState<User | null>(null);
  const [customerProfile, setCustomerProfile] = useState<CustomerProfile | null>(null);
  const [customerProfileLoading, setCustomerProfileLoading] = useState(false);
  const [customerProfileError, setCustomerProfileError] = useState('');
  const [profileRefreshKey, setProfileRefreshKey] = useState(0);
  const recaptchaVerifierRef = useRef<RecaptchaVerifier | null>(null);
  useEffect(() => {
    let active = true;
    if (!firebaseUser) {
      setCustomerProfile(null);
      setCustomerProfileError('');
      setCustomerProfileLoading(false);
      return () => { active = false; };
    }
    setCustomerProfileLoading(true);
    setCustomerProfileError('');
    api.get('/api/portal/profile')
      .then(result => {
        if (!active) return;
        setCustomerProfile(result.data?.customerLinked ? result.data.profile as CustomerProfile : null);
        if (result.data?.multipleRecords) {
          setCustomerProfileError('K&B found more than one service record for this verified number. Please contact support so the records can be checked.');
        }
      })
      .catch(() => {
        if (!active) return;
        setCustomerProfile(null);
        setCustomerProfileError('Your phone is verified, but the K&B service record could not be loaded. Please refresh or contact support.');
      })
      .finally(() => { if (active) setCustomerProfileLoading(false); });
    return () => { active = false; };
  }, [firebaseUser?.uid, firebaseUser?.phoneNumber, profileRefreshKey]);
  const [complaintType, setComplaintType] = useState('No internet');
  const [complaintText, setComplaintText] = useState('');
  const [complaintPhone, setComplaintPhone] = useState('');
  const [complaintPhoto, setComplaintPhoto] = useState<File | null>(null);
  const [photoName, setPhotoName] = useState('');
  const [complaintSent, setComplaintSent] = useState(false);
  const [complaintSubmitting, setComplaintSubmitting] = useState(false);
  const [complaintMessage, setComplaintMessage] = useState('');
  const [complaintTickets, setComplaintTickets] = useState<{ id: string; status: string; subject: string; createdAt: string; updatedAt: string | null; resolvedAt: string | null }[]>([]);
  const [complaintTrackError, setComplaintTrackError] = useState('');
  const [complaintTrackLoading, setComplaintTrackLoading] = useState(false);
  const [notice, setNotice] = useState('');
  const [search, setSearch] = useState('');
  const [filter, setFilter] = useState('Recommended');
  const [bookingStep, setBookingStep] = useState(1);
  const [bookingFullName, setBookingFullName] = useState('');
  const [bookingPhone, setBookingPhone] = useState('');

  const [bookingState, setBookingState] = useState('');
  const [bookingCity, setBookingCity] = useState('');
  const [bookingPincode, setBookingPincode] = useState('');
  const [bookingAddress, setBookingAddress] = useState('');
  const [bookingMessage, setBookingMessage] = useState('');
  const [bookingTermsAccepted, setBookingTermsAccepted] = useState(false);
  const [renewPhone, setRenewPhone] = useState('');
  const [renewPlanId, setRenewPlanId] = useState('');
  const [renewSubmitting, setRenewSubmitting] = useState(false);
  const [renewSubmitted, setRenewSubmitted] = useState(false);
  const [renewMessage, setRenewMessage] = useState('');
  const [faqOpen, setFaqOpen] = useState(0);
  const [advisorMessages, setAdvisorMessages] = useState<{ role: 'user' | 'assistant'; content: string }[]>([
    { role: 'assistant', content: 'Hi! I can help find a suitable K&B plan. First, how many people and devices usually use your internet at the same time?' }
  ]);
  const [advisorInput, setAdvisorInput] = useState('');
  const [advisorLoading, setAdvisorLoading] = useState(false);
  const [appearance, setAppearance] = useState<'light' | 'dark'>(() => {
    try { return window.localStorage.getItem('kb-customer-appearance') === 'dark' ? 'dark' : 'light'; }
    catch { return 'light'; }
  });
  useEffect(() => {
    try { window.localStorage.setItem('kb-customer-appearance', appearance); } catch { /* Keep the selected theme for this session if storage is unavailable. */ }
    document.documentElement.dataset.theme = appearance;
  }, [appearance]);
  const [floatingOfferDismissed, setFloatingOfferDismissed] = useState(false);
  const [portalContent, setPortalContent] = useState<PortalContent>(() => ({ ...defaultPortalContent, plans: [] }));
  const [planSource, setPlanSource] = useState<'loading' | 'management-nexus' | 'unavailable'>('loading');
  const [bookingSubmitting, setBookingSubmitting] = useState(false);
  const [bookingRequestSubmitted, setBookingRequestSubmitted] = useState(false);
  const [customerRequests, setCustomerRequests] = useState<RequestTrackResult[]>([]);
  const [requestListLoading, setRequestListLoading] = useState(false);
  const [requestListError, setRequestListError] = useState('');
  const [customerInvoice, setCustomerInvoice] = useState<CustomerInvoice | null>(null);
  const [customerInvoices, setCustomerInvoices] = useState<CustomerInvoice[]>([]);
  const [invoiceListLoading, setInvoiceListLoading] = useState(false);
  const [invoiceListError, setInvoiceListError] = useState('');
  const [noticeLoading, setNoticeLoading] = useState(false);
  const [customerNotices, setCustomerNotices] = useState<CustomerNotice[]>([]);
  const [noticeLookupError, setNoticeLookupError] = useState('');
  const [portalFeedsRefreshKey, setPortalFeedsRefreshKey] = useState(0);
  const promoVideoUrl = portalContent.promo.videoUrl || import.meta.env.VITE_KB_PROMO_VIDEO_URL || '';
  const portalPlans = portalContent.plans.filter(plan => plan.active !== false);
  const featuredPlan = portalPlans.find(plan => plan.featured) || portalPlans[0];

  useEffect(() => {
    let active = true;
    const applyPlans = (items: Plan[]) => {
      setPortalContent(current => ({ ...current, plans: items }));
      setPlanSource('management-nexus');
      if (items.length) setSelectedPlan(current => items.find(plan => plan.id === current.id) || items[0]);
    };
    api.get('/api/portal/content').then(response => {
      if (!active) return;
      const content = response.data?.content as Partial<PortalContent> | undefined;
      if (!content || !Array.isArray(content.plans)) throw new Error('Published K&B content is incomplete.');
      const items = content.plans as Plan[];
      setPortalContent({
        ...defaultPortalContent,
        ...content,
        plans: items,
        heroImages: Array.isArray(content.heroImages) ? content.heroImages : defaultPortalContent.heroImages,
        institutionImages: mergePortalImages(defaultPortalContent.institutionImages, content.institutionImages),
        awardImages: mergePortalImages(defaultPortalContent.awardImages, content.awardImages),
        promo: { ...defaultPortalContent.promo, ...(content.promo || {}) },
      });
      setPlanSource('management-nexus');
      if (items.length) setSelectedPlan(current => items.find(plan => plan.id === current.id) || items[0]);
    }).catch(async () => {
      try {
        const response = await api.get('/api/portal/plans');
        if (!active) return;
        const items = Array.isArray(response.data?.items) ? response.data.items as Plan[] : [];
        applyPlans(items);
      } catch {
        if (active) { setPortalContent(current => ({ ...current, plans: [] })); setPlanSource('unavailable'); }
      }
    });
    return () => { active = false; };
  }, []);
  const [festival, setFestival] = useState('auto');
  const [clockNow, setClockNow] = useState(() => new Date());
  useEffect(() => {
    const timer = window.setInterval(() => setClockNow(new Date()), 60000);
    return () => window.clearInterval(timer);
  }, []);
  const activeFestival = festival === 'auto' ? getSeasonalFestival(clockNow) : festival;
  const customerGreeting = getCustomerGreeting(clockNow, [firstName, lastName].filter(Boolean).join(' '));
  const todayLabel = new Intl.DateTimeFormat('en-IN', {
    weekday: 'long',
    day: 'numeric',
    month: 'long',
    timeZone: 'Asia/Kolkata'
  }).format(clockNow).toUpperCase();
  const visiblePlans = useMemo(() => {
    const filtered = portalPlans.filter(p =>
      p.name.toLowerCase().includes(search.toLowerCase())
    );
    return filter === 'Price: low to high'
      ? [...filtered].sort((a, b) => a.price - b.price)
      : filtered;
  }, [portalPlans, search, filter]);

  const toast = (message: string) => {
    setNotice(message);
    window.setTimeout(() => setNotice(''), 3000);
  };

  const sendCustomerOtp = async () => {
    if (otpSending) return;
    if (registerMode && !firstName.trim()) { toast('Please enter your first name.'); return; }
    if (registerMode && !lastName.trim()) { toast('Please enter your last name.'); return; }
    if (!/^[0-9]{10}$/.test(phone)) { toast('Enter a valid 10-digit Indian mobile number.'); return; }
    setOtpSending(true);
    setOtpError('');
    try {
      await persistCustomerSession();
      if (!recaptchaVerifierRef.current) {
        recaptchaVerifierRef.current = new RecaptchaVerifier(customerAuth, 'recaptcha-container', {
          size: 'normal',
          'expired-callback': () => setOtpError('The security check expired. Please complete it again.')
        });
      }
      const result = await signInWithPhoneNumber(customerAuth, '+91' + phone, recaptchaVerifierRef.current);
      setOtpConfirmation(result);
      setOtpCode('');
      toast('Firebase sent a verification code to +91 ' + phone + '.');
    } catch (error) {
      recaptchaVerifierRef.current?.clear();
      recaptchaVerifierRef.current = null;
      const code = typeof error === 'object' && error && 'code' in error ? String((error as {code?:unknown}).code) : '';
      const messages: Record<string,string> = {
        'auth/operation-not-allowed': 'Phone sign-in is disabled for Firebase project kandb-net-sevice. The project owner must enable Phone in Authentication > Sign-in method, allow India (+91) in the SMS region policy, and add kb-customer-nexus-migration-staging.onrender.com under Authorized domains in Firebase Console.',
        'auth/unauthorized-domain': 'This website domain is not authorised for Firebase Phone Authentication.',
        'auth/invalid-phone-number': 'Firebase rejected this mobile number. Check the 10 digits and try again.',
        'auth/too-many-requests': 'Firebase temporarily limited SMS requests. Please wait before trying again.',
        'auth/quota-exceeded': 'The Firebase SMS quota has been reached. Please contact the project administrator.',
        'auth/captcha-check-failed': 'The security check failed. Refresh the page and try again.',
        'auth/network-request-failed': 'Network error while contacting Firebase. Check your internet connection.',
      };
      setOtpError(messages[code] || 'Firebase could not send the verification SMS. ' + (code || 'Please check Firebase Authentication settings.'));
    } finally {
      setOtpSending(false);
    }
  };

  const verifyCustomerOtp = async () => {
    if (!otpConfirmation || otpVerifying) return;
    if (!/^[0-9]{6}$/.test(otpCode.trim())) { setOtpError('Enter the 6-digit code sent by SMS.'); return; }
    setOtpVerifying(true);
    setOtpError('');
    try {
      const credential = await otpConfirmation.confirm(otpCode.trim());
      if (registerMode) {
        await updateProfile(credential.user, { displayName: [firstName.trim(), lastName.trim()].filter(Boolean).join(' ') });
      }
      setFirebaseUser(credential.user);
      const verifiedMobile = (credential.user.phoneNumber || '').replace(/^\+91/, '').replace(/\D/g, '').slice(-10);
      if (verifiedMobile) {
        setPhone(verifiedMobile);
        setBookingPhone(verifiedMobile);
        setRenewPhone(verifiedMobile);
        setComplaintPhone(verifiedMobile);
      }
      setOtpConfirmation(null);
      setOtpCode('');
      setOtpError('');
      const resumeBooking = resumeBookingAfterSignIn;
      setResumeBookingAfterSignIn(false);
      setModal(resumeBooking ? 'booking' : null);
      toast(resumeBooking
        ? 'Your mobile number is verified. Continue completing your booking.'
        : 'Your mobile number is verified with Firebase.');
    } catch (error) {
      const code = typeof error === 'object' && error && 'code' in error ? String((error as {code?:unknown}).code) : '';
      setOtpError(code === 'auth/invalid-verification-code' || code === 'auth/code-expired'
        ? 'That code is incorrect or expired. Request a new code and try again.'
        : 'Firebase could not verify this code. Please try again.');
    } finally {
      setOtpVerifying(false);
    }
  };

  const signOutCustomer = async () => {
    try {
      await signOut(customerAuth);
      // Immediately close the signed-in UI; onAuthStateChanged clears customer-specific state.
      setResumeBookingAfterSignIn(false);
      setFirebaseUser(null);
      setModal(null);
      toast('You have signed out.');
    } catch {
      toast('K&B could not complete sign out. Please try again.');
    }
  };

  const requireVerifiedCustomer = (submittedPhone?: string) => {
    const verifiedNumber = firebaseUser?.phoneNumber || '';
    const verifiedMobile = verifiedNumber.startsWith('+91')
      ? verifiedNumber.slice(3).replace(/\D/g, '').slice(-10)
      : '';
    if (!firebaseUser || !/^\d{10}$/.test(verifiedMobile)) {
      setModal('login');
      toast('Sign in and verify an Indian mobile number with Firebase SMS OTP before continuing.');
      return false;
    }
    if (submittedPhone && submittedPhone.replace(/\D/g, '').slice(-10) !== verifiedMobile) {
      toast('Use the same mobile number that you verified with Firebase OTP.');
      return false;
    }
    return true;
  };

  const sendAdvisorMessage = async (suggestedMessage?: string) => {
    const message = (suggestedMessage ?? advisorInput).trim();
    if (!message || advisorLoading) return;
    const nextMessages = [...advisorMessages, { role: 'user' as const, content: message }];
    setAdvisorMessages(nextMessages);
    setAdvisorInput('');
    setAdvisorLoading(true);
    try {
      const response = await api.post('/api/ai/assist', {
        mode: 'customer',
        message
      });
      const reply = typeof response.data?.answer === 'string'
        ? response.data.answer
        : 'I could not prepare a recommendation just now. Please try again.';
      setAdvisorMessages(current => [...current, { role: 'assistant', content: reply }]);
    } catch (error) {
      const selfHostedModelOffline = error instanceof Error && /not connected|self-hosted AI model/i.test(error.message);
      setAdvisorMessages(current => [...current, {
        role: 'assistant',
        content: selfHostedModelOffline
          ? 'K&B’s own AI model server is not connected yet. K&B AI does not use an OpenAI API key; please contact K&B support until its private model server is online.'
          : 'The plan advisor is temporarily unavailable. Please try again in a moment.'
      }]);
    } finally {
      setAdvisorLoading(false);
    }
  };

  const openPlan = (plan: Plan) => {
    setSelectedPlan(plan);
    setBookingStep(1);
    setBookingTermsAccepted(false);
    setBookingRequestSubmitted(false);
    if (!firebaseUser?.phoneNumber?.startsWith('+91')) {
      setResumeBookingAfterSignIn(true);
      setModal('login');
      toast('Sign in with your verified +91 mobile number to continue booking this plan.');
      return;
    }
    setResumeBookingAfterSignIn(false);
    setModal('booking');
  };

  const submitPlanChangeRequest = async () => {
    if (!requireVerifiedCustomer(renewPhone)) return;
    if (!/^[0-9]{10}$/.test(renewPhone)) {
      setRenewMessage('Enter a valid 10-digit mobile number.');
      return;
    }
    if (planSource !== 'management-nexus' || !portalPlans.some(plan => plan.id === renewPlanId)) {
      setRenewMessage('The live K&B plan catalogue is unavailable. Please try again shortly.');
      return;
    }
    setRenewSubmitting(true);
    setRenewMessage('');
    try {
      const response = await api.post('/api/portal/plan-change-requests', { phone: renewPhone, planId: renewPlanId });
      if (response.data?.accepted !== true) throw new Error('K&B could not accept the request just now. Please try again.');
      setRenewSubmitted(true);
      setRenewMessage('If this mobile number matches an active K&B connection, the plan-change request has been received for review. K&B will contact you to verify the account and confirm the next steps. No plan has been changed and no payment has been collected.');
    } catch (error) {
      setRenewMessage(error instanceof Error ? error.message : 'Could not submit the plan-change request. Please try again.');
    } finally {
      setRenewSubmitting(false);
    }
  };

  const submitConnectionRequest = async () => {
    if (!requireVerifiedCustomer(bookingPhone)) return;
    if (planSource !== 'management-nexus' || !portalPlans.some(plan => plan.id === selectedPlan.id)) {
      toast('The live K&B plan catalogue is not available yet. Please wait for plans to load before submitting.');
      return;
    }
    if (!bookingTermsAccepted) {
      toast('Please review and acknowledge the K&B terms first.');
      return;
    }
    setBookingSubmitting(true);
    try {
      await api.post('/api/portal/connection-requests', {
        name: bookingFullName.trim(),
        phone: bookingPhone,
        state: bookingState.trim(),
        city: bookingCity.trim(),
        pincode: bookingPincode,
        address: bookingAddress.trim(),
        planId: selectedPlan.id,
        notes: bookingMessage.trim(),
      });
      setBookingRequestSubmitted(true);
      setPortalFeedsRefreshKey(value => value + 1);
      setBookingTermsAccepted(false);
      toast('Your request has been sent to K&B for review.');
    } catch (error) {
      toast(error instanceof Error ? error.message : 'Could not submit your request. Please try again.');
    } finally {
      setBookingSubmitting(false);
    }
  };

  const trackConnectionRequest = async () => {
    if (!requireVerifiedCustomer()) return;
    setRequestListLoading(true);
    setRequestListError('');
    try {
      const response = await api.get('/api/portal/connection-requests/my');
      setCustomerRequests(Array.isArray(response.data?.items) ? response.data.items as RequestTrackResult[] : []);
    } catch (error) {
      setRequestListError(error instanceof Error ? error.message : 'Your connection requests could not be loaded. Please refresh.');
    } finally {
      setRequestListLoading(false);
    }
  };

  const lookupCustomerInvoice = async () => {
    if (!requireVerifiedCustomer()) return;
    setInvoiceListLoading(true);
    setInvoiceListError('');
    try {
      const response = await api.get('/api/portal/invoices/my');
      const items = Array.isArray(response.data?.items) ? response.data.items as CustomerInvoice[] : [];
      setCustomerInvoices(items);
      setCustomerInvoice(current => current && items.some(item => item.invoiceNumber === current.invoiceNumber) ? current : (items[0] || null));
    } catch (error) {
      setInvoiceListError(error instanceof Error ? error.message : 'Your invoices could not be loaded. Please refresh.');
    } finally {
      setInvoiceListLoading(false);
    }
  };

  const lookupCustomerNotifications = async () => {
    if (!requireVerifiedCustomer()) return;
    setNoticeLoading(true);
    setNoticeLookupError('');
    try {
      const response = await api.get('/api/portal/notifications/my');
      setCustomerNotices(Array.isArray(response.data?.items) ? response.data.items as CustomerNotice[] : []);
    } catch (error) {
      setNoticeLookupError(error instanceof Error ? error.message : 'Your updates could not be loaded. Please refresh.');
    } finally {
      setNoticeLoading(false);
    }
  };

  useEffect(() => {
    if (!firebaseUser) {
      setCustomerRequests([]);
      setCustomerInvoices([]);
      setCustomerInvoice(null);
      setCustomerNotices([]);
      setRequestListError('');
      setInvoiceListError('');
      setNoticeLookupError('');
      setRequestListLoading(false);
      setInvoiceListLoading(false);
      setNoticeLoading(false);
      return;
    }
    let active = true;
    setRequestListLoading(true);
    setInvoiceListLoading(true);
    setNoticeLoading(true);
    const loadFeeds = async () => {
      const [requests, invoices, notices] = await Promise.allSettled([
        api.get('/api/portal/connection-requests/my'),
        api.get('/api/portal/invoices/my'),
        api.get('/api/portal/notifications/my'),
      ]);
      if (!active) return;
      if (requests.status === 'fulfilled') {
        setCustomerRequests(Array.isArray(requests.value.data?.items) ? requests.value.data.items as RequestTrackResult[] : []);
        setRequestListError('');
      } else {
        setRequestListError(requests.reason instanceof Error ? requests.reason.message : 'Your requests could not be loaded.');
      }
      if (invoices.status === 'fulfilled') {
        const items = Array.isArray(invoices.value.data?.items) ? invoices.value.data.items as CustomerInvoice[] : [];
        setCustomerInvoices(items);
        setCustomerInvoice(items[0] || null);
        setInvoiceListError('');
      } else {
        setInvoiceListError(invoices.reason instanceof Error ? invoices.reason.message : 'Your invoices could not be loaded.');
      }
      if (notices.status === 'fulfilled') {
        setCustomerNotices(Array.isArray(notices.value.data?.items) ? notices.value.data.items as CustomerNotice[] : []);
        setNoticeLookupError('');
      } else {
        setNoticeLookupError(notices.reason instanceof Error ? notices.reason.message : 'Your updates could not be loaded.');
      }
      setRequestListLoading(false);
      setInvoiceListLoading(false);
      setNoticeLoading(false);
    };
    void loadFeeds();
    return () => { active = false; };
  }, [firebaseUser?.uid, firebaseUser?.phoneNumber, portalFeedsRefreshKey]);

  const readFileAsBase64 = (file: File) => new Promise<string>((resolve, reject) => {
    const reader = new FileReader();
    reader.onload = () => {
      const value = typeof reader.result === 'string' ? reader.result : '';
      const comma = value.indexOf(',');
      if (comma < 0) reject(new Error('The selected photo could not be read.'));
      else resolve(value.slice(comma + 1));
    };
    reader.onerror = () => reject(new Error('The selected photo could not be read.'));
    reader.readAsDataURL(file);
  });

  const submitComplaint = async () => {
    if (!requireVerifiedCustomer(complaintPhone)) return;
    if (!/^\d{10}$/.test(complaintPhone)) {
      toast('Enter the registered 10-digit mobile number.');
      return;
    }
    if (!complaintText.trim()) {
      toast('Please describe your issue.');
      return;
    }
    if (!complaintPhoto) {
      toast('Please attach a router or modem photo.');
      return;
    }
    if (!['image/jpeg', 'image/png', 'image/webp'].includes(complaintPhoto.type) || complaintPhoto.size > 2 * 1024 * 1024) {
      toast('Choose a JPG, PNG or WebP photo up to 2 MB.');
      return;
    }
    setComplaintSubmitting(true);
    setComplaintMessage('');
    try {
      const dataBase64 = await readFileAsBase64(complaintPhoto);
      const response = await api.post('/api/portal/complaints', {
        phone: complaintPhone,
        subject: complaintType,
        details: complaintText.trim(),
        fileName: complaintPhoto.name,
        mimeType: complaintPhoto.type,
        dataBase64
      });
      setComplaintMessage(String(response.data?.message || 'Your support request was submitted.'));
      setComplaintSent(true);
      setComplaintTrackError('');
      api.get('/api/portal/complaints/my').then(result => {
        setComplaintTickets(Array.isArray(result.data?.tickets) ? result.data.tickets : []);
      }).catch(() => setComplaintTrackError('Your complaint was submitted, but the ticket list could not refresh. Open Support again to retry.'));
    } catch (error) {
      toast(error instanceof Error ? error.message : 'Your support request could not be submitted. Please try again.');
    } finally {
      setComplaintSubmitting(false);
    }
  };


  const loadCustomerComplaints = async () => {
    if (!requireVerifiedCustomer()) return;
    setComplaintTrackLoading(true);
    setComplaintTrackError('');
    try {
      const response = await api.get('/api/portal/complaints/my');
      setComplaintTickets(Array.isArray(response.data?.tickets) ? response.data.tickets : []);
    } catch (error) {
      setComplaintTrackError(error instanceof Error ? error.message : 'Your support tickets could not be loaded. Please try again.');
    } finally {
      setComplaintTrackLoading(false);
    }
  };

  useEffect(() => {
    if (!firebaseUser) {
      setComplaintTickets([]);
      setComplaintTrackError('');
      return;
    }
    let active = true;
    setComplaintTrackLoading(true);
    api.get('/api/portal/complaints/my')
      .then(response => {
        if (active) setComplaintTickets(Array.isArray(response.data?.tickets) ? response.data.tickets : []);
      })
      .catch(error => {
        if (active) setComplaintTrackError(error instanceof Error ? error.message : 'Your support tickets could not be loaded. Please refresh.');
      })
      .finally(() => { if (active) setComplaintTrackLoading(false); });
    return () => { active = false; };
  }, [firebaseUser?.uid, firebaseUser?.phoneNumber]);

  const navItems: { label: Tab; icon: typeof Home }[] = [
    { label: 'Home', icon: Home },
    { label: 'My Connection', icon: Router },
    { label: 'Explore', icon: Compass },
    { label: 'Support', icon: Headphones },
    { label: 'Account', icon: UserRound },
  ];

  const HomeScreen = () => (
    <div className="screen-stack">
      {planSource === 'unavailable' && <div className="integration-notice" role="status"><ShieldCheck size={16} /><span>Live K&amp;B plans could not be loaded. We are not showing cached or sample prices. Please refresh or contact K&amp;B before submitting a connection request.</span></div>}
      <section className="welcome-row network-welcome">
        <div>
          <span className="eyebrow">{todayLabel} · K&amp;B NETWORK</span>
          <h1>{customerGreeting} <span>✦</span></h1>
          <p>Your gateway to K&amp;B connectivity, service and support.</p>
        </div>
        <div className="welcome-art network-welcome-art" aria-hidden="true">
          <div className="orbit orbit-one" /><div className="orbit orbit-two" />
          <Wifi size={58} /><span className="art-dot d1" /><span className="art-dot d2" />
        </div>
      </section>
      <section className="hero-card network-hero">
        <div className="hero-copy">
          <span className="hero-label"><i /> K&amp;B NET SERVICE · CONNECTIVITY NETWORK</span>
          <h2>Connection is more than speed.<br /><span>It is the network behind you.</span></h2>
          <p>Explore K&amp;B services, network references and customer support in one place.</p>
          <div className="network-hero-actions">
            <button className="white-button" onClick={() => setTab('Explore')}>Explore connections <ChevronRight size={17} /></button>
            <button className="network-outline-button" onClick={() => setModal(firebaseUser ? 'booking' : 'login')}>Request a connection <ArrowUpRight size={16} /></button>
          </div>
        </div>
        <div className="hero-visual network-hero-visual" aria-label="K&B network connection visual">
          <div className="network-orbit network-orbit-a" /><div className="network-orbit network-orbit-b" />
          <div className="network-core"><Wifi size={40} /><span>K&amp;B NETWORK</span></div>
          <span className="network-node node-one"><Router size={17} /></span>
          <span className="network-node node-two"><Globe size={17} /></span>
          <span className="network-node node-three"><Signal size={17} /></span>
          <div className="speed-chip"><Zap size={14} /> {featuredPlan?.speed || 'Fiber broadband'}</div>
        </div>
        <div className="network-hero-gridline" aria-hidden="true" />
      </section>
      <figure className="network-hero-award-photo">
        <div className="network-hero-award-image">
          <img src="/media/kb-awards-original.webp" alt="Original K&B recognition and award photograph supplied by K&B" loading="eager" fetchPriority="high" />
          <span className="network-hero-award-tag"><Award size={14} /> ORIGINAL K&amp;B PHOTOGRAPH</span>
        </div>
        <figcaption><span>RECOGNITION &amp; MILESTONES</span><strong>Original K&amp;B award photograph</strong></figcaption>
      </figure>
      <section className="network-proof-strip" aria-label="K&B network overview">
        <div><span className="proof-icon"><Wifi size={18} /></span><span><b>Multi-network services</b><small>Broadband and connectivity</small></span></div>
        <div><span className="proof-icon"><Building2 size={18} /></span><span><b>Institutional references</b><small>Selected projects and locations</small></span></div>
        <div><span className="proof-icon"><Award size={18} /></span><span><b>Original recognition</b><small>Photos shared by K&amp;B</small></span></div>
      </section>
      <section className="network-partner-panel" aria-labelledby="network-partner-title">
        <div className="network-section-heading">
          <div><span className="eyebrow">THE K&amp;B NETWORK ECOSYSTEM</span><h2 id="network-partner-title">Connected through established service networks.</h2><p>Explore the network providers represented in K&amp;B's service portfolio.</p></div>
          <span className="network-count">04 <small>provider logos</small></span>
        </div>
        <div className="network-partner-visual"><img src="/media/kb-network-partners.webp" alt="Original provider logos for BSNL, One Broadband, RailTel and Tikona" loading="lazy" /></div>
        <div className="network-partner-names"><span>BSNL</span><span>One Broadband</span><span>RailTel</span><span>Tikona</span></div>
      </section>
      <section className="network-connections-panel" aria-labelledby="institution-connections-title">
        <div className="network-section-heading">
          <div><span className="eyebrow">SELECTED CONNECTIVITY REFERENCES</span><h2 id="institution-connections-title">A network footprint across key institutions and infrastructure.</h2><p>Original project and location photographs supplied by K&amp;B are presented as visual references.</p></div>
          <span className="network-count">11 <small>references</small></span>
        </div>
        {portalContent.institutionImages.length > 0 ? (
          <div className="network-photo-grid">
            {portalContent.institutionImages.map((image, index) => (
              <figure className={'network-photo-card' + (/nioh|bank|ugvcl|ipr/i.test(image.src) ? ' network-photo-card--contain' : '')} key={image.path || image.src || index}>
                <div className="network-photo-frame"><img src={image.src} alt={image.alt || 'K&B institutional connectivity reference'} loading="lazy" /></div>
                <figcaption>{image.alt || 'K&amp;B project reference'}</figcaption>
              </figure>
            ))}
          </div>
        ) : (
          <div className="network-reference-grid">
            {[
              ['NIOH', 'Institutional campus', 'institution'],
              ['EPFO', 'Government office', 'institution'],
              ['Railway Station', 'Transport infrastructure', 'transport'],
              ['Bullet Train Project', 'Rail infrastructure', 'transport'],
              ['Bank of India', 'Banking location', 'bank'],
              ['Canara Bank', 'Banking location', 'bank'],
              ['Bank of Baroda', 'Banking location', 'bank'],
              ['Union Bank', 'Banking location', 'bank'],
              ['Airport', 'Transport infrastructure', 'transport'],
              ['UGVCL', 'Power utility', 'utility'],
              ['IPR Ahmedabad', 'Research institution', 'institution'],
            ].map(([name, description, kind]) => (
              <article className={'network-reference-card network-reference-' + kind} key={name}>
                <span className="reference-signal"><span /><span /><span /></span>
                <b>{name}</b><small>{description}</small>
              </article>
            ))}
          </div>
        )}
      </section>
      <section className="network-awards-panel" aria-labelledby="awards-photo-gallery-title">
        <div className="network-awards-copy">
          <span className="eyebrow">K&amp;B ACHIEVEMENTS &amp; RECOGNITION</span>
          <h2 id="awards-photo-gallery-title">The work. The milestones. The recognition.</h2>
          <p>Original K&amp;B award and appreciation photographs, displayed as supplied. Award names and certificate details are not recreated or altered.</p>
          <span className="recognition-caption"><ShieldCheck size={15} /> Original K&amp;B recognition photographs</span>
        </div>
        <div className="network-awards-gallery">
          {portalContent.awardImages.length > 0 ? portalContent.awardImages.map((image, index) => (
            <figure className="network-award-card" key={image.path || image.src || index}>
              <img src={image.src} alt={image.alt || 'Original K&B award and recognition photograph'} loading={index === 0 ? 'eager' : 'lazy'} fetchPriority={index === 0 ? 'high' : 'auto'} />
            </figure>
          )) : (
            <figure className="network-award-card network-award-feature">
              <img src="/media/kb-awards-original.webp" alt="Original K&B NET SERVICE award and recognition display" loading="lazy" />
            </figure>
          )}
        </div>
      </section>
      {portalContent.promo.active && (
        <section className="kb-offer-banner">
          <span className="kb-offer-icon"><Sparkles size={25} /></span>
          <div className="kb-offer-copy"><span>{portalContent.promo.badge}</span><h2>{portalContent.promo.title}</h2><p>{portalContent.promo.body}</p></div>
          <button onClick={() => setTab('Explore')}>{portalContent.promo.cta} <ArrowUpRight size={16} /></button>
        </section>
      )}
      {promoVideoUrl && (
        <section className="promo-video-card" aria-labelledby="discover-video-title">
          <div className="section-heading"><div><span className="eyebrow">DISCOVER K&amp;B</span><h2 id="discover-video-title">A closer look at K&amp;B NET SERVICE</h2></div></div>
          <video controls playsInline preload="metadata" poster="/media/kb-awards-original.webp">
            <source src={promoVideoUrl} type="video/mp4" />
            Your browser does not support HTML video.
          </video>
        </section>
      )}
      <section className="quick-grid">
        <button className="quick-card" onClick={() => { setRenewPhone(''); setRenewPlanId(portalPlans[0]?.id || ''); setRenewSubmitted(false); setRenewMessage(''); setModal('renew'); }}>
          <span className="quick-icon violet">
            <RefreshCw />
          </span>
          <b>Request plan change</b>
          <small>Ask K&amp;B about another plan</small>
          <ChevronRight size={17} />
        </button>
        <button className="quick-card" onClick={() => setModal(firebaseUser ? 'complaint' : 'login')}>
          <span className="quick-icon blue">
            <MessageCircle />
          </span>
          <b>Raise complaint</b>
          <small>We’re here to help</small>
          <ChevronRight size={17} />
        </button>
        <button className="quick-card" onClick={() => setModal(firebaseUser ? 'payments' : 'login')}>
          <span className="quick-icon green">
            <ReceiptText />
          </span>
          <b>Invoices</b>
          <small>After K&amp;B confirms payment</small>
          <ChevronRight size={17} />
        </button>
        <button className="quick-card" onClick={() => openPlan(selectedPlan)}>
          <span className="quick-icon orange">
            <Plus />
          </span>
          <b>New connection</b>
          <small>Bring K&B to your home</small>
          <ChevronRight size={17} />
        </button>
      </section>
      <section className="section-block">
        <div className="section-heading">
          <div>
            <span className="eyebrow">YOUR SUBSCRIPTION</span>
            <h2>Connection overview</h2>
          </div>
          <button className="text-link" onClick={() => setTab('My Connection')}>
            See details <ChevronRight size={16} />
          </button>
        </div>
        <div className="invoice-empty-state">
          <span className="quick-icon blue"><Router size={24} /></span>
          <h3>Your connection details will appear here</h3>
          <p>{customerProfile ? 'Your verified K&B service record is linked. Open My Connection for your current plan and service details.' : firebaseUser ? 'Your mobile number is verified. Your K&B service record will appear after the team confirms and activates the connection.' : 'Verify your mobile number to begin a secure account session. No sample customer ID, plan, renewal date or usage is presented as real account information.'}</p>
          <button className="primary-button" onClick={() => setModal('login')}>Sign in <ChevronRight size={16} /></button>
        </div>
      </section>
      <section className="section-block">
        <div className="section-heading">
          <div>
            <span className="eyebrow">MADE FOR YOUR HOME</span>
            <h2>Popular plans</h2>
          </div>
          <button className="text-link" onClick={() => setTab('Explore')}>
            Explore all <ChevronRight size={16} />
          </button>
        </div>
        <div className="plans-grid">
          {portalPlans.length ? (portalPlans.filter(plan => plan.featured).length ? portalPlans.filter(plan => plan.featured) : portalPlans).slice(0, 3).map(p => (
            <PlanCard key={p.id} plan={p} onSelect={openPlan} />
          )) : <div className="invoice-empty-state"><h3>{planSource === 'loading' ? 'Loading current K&B plans…' : planSource === 'unavailable' ? 'Live plans are temporarily unavailable' : 'No active plans are currently published'}</h3><p>{planSource === 'loading' ? 'Getting the latest plan prices and availability from K&B Management Nexus.' : planSource === 'unavailable' ? 'Plan prices and availability must come directly from K&B Management Nexus. Please try again shortly.' : 'Please contact K&B to confirm when the next plan will be available.'}</p></div>}
        </div>
      </section>
      <section className="promo-banner">
        <div className="promo-icon">
          <Sparkles />
        </div>
        <div>
          <span>THE K&B EXPERIENCE</span>
          <h3>Need a faster connection?</h3>
          <p>Find a plan that fits your streaming, gaming and work.</p>
        </div>
        <div className="promo-actions">
          <button onClick={() => setTab('Explore')}>
            Explore plans <ArrowUpRight size={16} />
          </button>
          <button className="advisor-promo-button" onClick={() => setModal('advisor')}>
            Ask K&B AI <Sparkles size={16} />
          </button>
        </div>
        <div className="promo-photo">
          <img
            src="https://images.unsplash.com/photo-1558494949-ef010cbdcc31?auto=format&fit=crop&w=900&q=85"
            alt="High-speed internet network equipment"
          />
          <span>POWERED BY FIBER</span>
        </div>
      </section>
    </div>
  );

  const ConnectionScreen = () => (
    <div className="screen-stack">
      <div className="page-title">
        <span className="eyebrow">YOUR K&B ACCOUNT</span>
        <h1>My Connection</h1>
        <p>Your verified service details and request updates will appear here.</p>
      </div>
      {customerProfile ? (
        <section className="customer-connection-card">
          <div className="customer-connection-heading"><span className="quick-icon blue"><Router size={24} /></span><div><span className="eyebrow">ACTIVE K&amp;B SERVICE</span><h2>{customerProfile.plan}</h2></div></div>
          <div className="customer-connection-grid">
            <div><small>MONTHLY PLAN</small><b>₹{Number(customerProfile.monthlyFee || 0).toLocaleString('en-IN')}</b></div>
            <div><small>ACCOUNT STATUS</small><b>{customerProfile.status}</b></div>
            {customerProfile.dueDate && <div><small>NEXT DUE DATE</small><b>{customerProfile.dueDate}</b></div>}
          </div>
          <p>{customerProfile.address}</p>
          <button className="text-link" onClick={() => setProfileRefreshKey(value => value + 1)}>Refresh service details <RefreshCw size={14} /></button>
        </section>
      ) : (
        <div className="invoice-empty-state">
          <span className="quick-icon blue"><Router size={24} /></span>
          <h3>{customerProfileLoading ? 'Checking your K&B account…' : 'No active service record is linked yet'}</h3>
          <p>{customerProfileError || (firebaseUser ? 'Your mobile is verified. An active K&B service record will appear here after the team confirms and activates your connection.' : 'Verify your mobile number to begin a secure account session. We will show your real plan, installation address and subscription details only after the service record is confirmed.')}</p>
          {!firebaseUser && <button className="primary-button" onClick={() => setModal('login')}>Verify mobile <ChevronRight size={16} /></button>}
          {firebaseUser && <button className="text-link" onClick={() => setProfileRefreshKey(value => value + 1)}>Refresh account <RefreshCw size={14} /></button>}
        </div>
      )}
      <section className="request-tracker-card" aria-labelledby="request-tracker-title">
        <div className="request-tracker-heading">
          <span className="quick-icon violet"><Ticket size={22} /></span>
          <div>
            <span className="eyebrow">CONNECTION REQUEST</span>
            <h2 id="request-tracker-title">Track your requests</h2>
          </div>
        </div>
        <p>Your bookings and installation progress appear automatically after you sign in with the same mobile number used when booking. No request reference is needed.</p>
        {!firebaseUser ? (
          <div className="request-tracker-signin">
            <p>Sign in with your verified mobile number to see your connection requests.</p>
            <button className="primary-button full" type="button" onClick={() => setModal('login')}>Sign in to view requests <ChevronRight size={16} /></button>
          </div>
        ) : (
          <>
            <button className="text-link" type="button" disabled={requestListLoading} onClick={() => void trackConnectionRequest()}>
              {requestListLoading ? 'Refreshing requests…' : 'Refresh my requests'} <RefreshCw size={14} />
            </button>
            {requestListError && <p className="request-tracker-error" role="alert">{requestListError}</p>}
            {requestListLoading && customerRequests.length === 0 ? <p className="notification-empty-copy">Loading your K&amp;B requests…</p> : null}
            {!requestListLoading && !requestListError && customerRequests.length === 0 ? (
              <p className="notification-empty-copy">No connection requests are linked to this mobile number yet.</p>
            ) : null}
            {customerRequests.map(request => (
              <article className="request-tracker-result" key={request.requestId}>
                <div className="request-tracker-status">
                  <div><small>REQUEST STATUS</small><b>{request.status}</b></div>
                  <span>{request.paymentStatus === 'Paid' ? 'PAYMENT CONFIRMED' : 'IN REVIEW'}</span>
                </div>
                {request.plan && <p><b>Selected plan:</b> {request.plan}</p>}
                <p><b>Submitted:</b> {request.createdAt ? new Date(request.createdAt).toLocaleString('en-IN', { dateStyle: 'medium', timeStyle: 'short' }) : 'Recently'}</p>
                {request.appointmentAt && <p><b>Appointment:</b> {new Date(request.appointmentAt).toLocaleString('en-IN', { dateStyle: 'medium', timeStyle: 'short' })}</p>}
                <ol className="request-tracker-timeline">
                  {request.timeline.map((event, index) => (
                    <li key={event.status + event.at + index}>
                      <span className="request-tracker-dot" />
                      <div><b>{event.status}</b><small>{new Date(event.at).toLocaleString('en-IN', { dateStyle: 'medium', timeStyle: 'short' })}</small></div>
                    </li>
                  ))}
                </ol>
                <div className="request-tracker-footer">
                  <span>{request.invoiceReady ? 'Invoice ready' : request.paymentStatus === 'Paid' ? 'Payment confirmed' : 'Awaiting K&amp;B update'}</span>
                  <small>Payment is handled directly by K&amp;B. No online payment is collected in this portal.</small>
                  <div className="request-tracker-actions">
                    <button type="button" className="text-link" onClick={() => setModal('notifications')}>View updates <ChevronRight size={14} /></button>
                    {request.invoiceReady && <button type="button" className="text-link" onClick={() => setModal('payments')}>Open invoice <ChevronRight size={14} /></button>}
                  </div>
                </div>
              </article>
            ))}
          </>
        )}
      </section>
      <section className="section-block">
        <div className="section-heading">
          <div>
            <span className="eyebrow">NEW TO K&B?</span>
            <h2>Request a new connection</h2>
          </div>
        </div>
        <div className="plan-info-card">
          <span className="plan-info-icon"><ShieldCheck size={18} /></span>
          <div>
            <b>Choose a plan and send a request</b>
            <p>K&B will review availability, contact you directly and confirm the installation details and payment arrangements. No online payment is collected in this portal.</p>
            <button className="text-link" onClick={() => setTab('Explore')}>Explore available plans <ChevronRight size={15} /></button>
          </div>
        </div>
      </section>
    </div>
  );

  const ExploreScreen = () => (
    <div className="screen-stack">
      <div className="page-title">
        <span className="eyebrow">FIND YOUR PERFECT SPEED</span>
        <h1>Explore plans</h1>
        <p>Pick the connection that works for your home.</p>
      </div>
      <div className="search-row">
        <Search size={18} />
        <input
          type="search"
          aria-label="Search internet plans"
          value={search}
          onChange={e => setSearch(e.target.value)}
          placeholder="Search internet plans..."
        />
        <button
          onClick={() =>
            setFilter(
              filter === 'Recommended' ? 'Price: low to high' : 'Recommended'
            )
          }
        >
          <SlidersHorizontal size={17} />
          <span>{filter}</span>
        </button>
      </div>
      <div className="plan-highlight">
        <div>
          <span className="eyebrow">K&B RECOMMENDS</span>
          <h2>Great internet starts here.</h2>
          <p>Reliable fiber plans for work, learning and entertainment.</p>
        </div>
        <div className="highlight-symbol">
          <img
            src="https://images.unsplash.com/photo-1518770660439-4636190af475?auto=format&fit=crop&w=500&q=85"
            alt="Modern network technology"
          />
          <Signal size={25} />
        </div>
      </div>
      <div className="plans-grid explore-plans">
        {visiblePlans.map(p => (
          <PlanCard key={p.id} plan={p} onSelect={openPlan} />
        ))}
        {!visiblePlans.length && <div className="invoice-empty-state"><h3>{portalPlans.length ? 'No plans match your search' : planSource === 'loading' ? 'Loading current K&B plans…' : planSource === 'unavailable' ? 'Live plan catalogue unavailable' : 'No active plans are currently published'}</h3><p>{portalPlans.length ? 'Try another search or clear the current filter.' : planSource === 'loading' ? 'Getting the latest plan prices and availability from K&B Management Nexus.' : planSource === 'unavailable' ? 'The portal will not substitute sample plans or outdated prices. Please refresh or contact K&B for current availability.' : 'Please contact K&B to confirm when the next plan will be available.'}</p></div>}
      </div>
      <div className="plan-info-card">
        <span className="plan-info-icon"><ShieldCheck size={18} /></span>
        <div>
          <b>About K&B Fiber plans</b>
          <p>
            Prices shown are monthly base amounts before applicable taxes.
            Speed and data allowances depend on network availability and fair-use
            terms. K&B will confirm final charges and installation details before
            booking.
          </p>
        </div>
      </div>
      <p className="fine-print">
        *Plan benefits, availability, taxes and fair-use terms are subject to
        confirmation by K&B NET SERVICE.
      </p>
    </div>
  );

  const SupportScreen = () => (
    <div className="screen-stack">
      <div className="page-title">
        <span className="eyebrow">WE’RE WITH YOU</span>
        <h1>Support centre</h1>
        <p>Tell us what’s happening. We’ll help you get back online.</p>
      </div>
      <div className="support-hero">
        <div className="support-orb">
          <Headphones size={34} />
        </div>
        <div>
          <span>NEED A HAND?</span>
          <h2>We’re just a message away.</h2>
          <p>Send a support request with a clear router or modem photo. K&amp;B will review it.</p>
        </div>
      </div>
      <div className="support-actions">
        <button
          onClick={() => {
            setComplaintSent(false);
            setModal('complaint');
          }}
        >
          <span className="quick-icon blue">
            <MessageCircle />
          </span>
          <b>Raise a complaint</b>
          <small>Report a connection issue</small>
          <ChevronRight />
        </button>
        <button onClick={() => setModal('faq')}>
          <span className="quick-icon violet">
            <CircleHelp />
          </span>
          <b>Browse FAQs</b>
          <small>Quick answers and guides</small>
          <ChevronRight />
        </button>
      </div>
      <section className="section-block">
        <div className="section-heading">
          <div>
            <span className="eyebrow">YOUR RECENT REQUESTS</span>
            <h2>Support tickets</h2>
          </div>
          <button className="secondary-button" onClick={() => void loadCustomerComplaints()} disabled={complaintTrackLoading}>
            {complaintTrackLoading ? 'Refreshing…' : 'Refresh'}
          </button>
        </div>
        {!firebaseUser ? (
          <div className="invoice-empty-state">
            <span className="quick-icon violet"><Ticket size={24} /></span>
            <h3>Sign in to view your tickets</h3>
            <p>Your support tickets are private and can only be viewed after signing in with the same mobile number used when the complaint was submitted.</p>
            <button className="primary-button" onClick={() => setModal('login')}>Sign in to continue <ChevronRight size={16} /></button>
          </div>
        ) : complaintTrackLoading && complaintTickets.length === 0 ? (
          <div className="invoice-empty-state"><h3>Loading your support tickets…</h3></div>
        ) : complaintTickets.length === 0 ? (
          <div className="invoice-empty-state">
            <span className="quick-icon violet"><Ticket size={24} /></span>
            <h3>No support tickets yet</h3>
            <p>When you submit a complaint using this verified mobile number, its status will appear here automatically.</p>
          </div>
        ) : (
          <div className="support-ticket-list">
            {complaintTickets.map(ticket => (
              <article className="support-ticket-result" key={ticket.id}>
                <b>{ticket.subject}</b>
                <p>Ticket status: <strong>{ticket.status}</strong></p>
                <small>Submitted: {ticket.createdAt ? new Date(ticket.createdAt).toLocaleString('en-IN') : 'Date unavailable'}</small>
                {ticket.updatedAt && <small>Last updated: {new Date(ticket.updatedAt).toLocaleString('en-IN')}</small>}
                {ticket.resolvedAt && <small>Resolved: {new Date(ticket.resolvedAt).toLocaleString('en-IN')}</small>}
              </article>
            ))}
          </div>
        )}
        {complaintTrackError && <p role="alert">{complaintTrackError}</p>}
      </section>
      <div className="agent-call-card">
        <div className="agent-call-icon"><Phone size={21} /></div>
        <div>
          <b>Contact K&amp;B support</b>
          <small>Call K&amp;B directly or open the official contact page.</small>
        </div>
        <button onClick={() => setModal('callback')}>
          Contact support <ChevronRight size={16} />
        </button>
      </div>
      <div className="contact-strip">
        <div>
          <b>Prefer to talk?</b>
          <small>Customer support: 079-29992999</small>
        </div>
        <a href="tel:07929992999">
          <Phone size={16} /> Call 079-29992999
        </a>
      </div>
    </div>
  );

  const AccountScreen = () => (
    <div className="screen-stack">
      <div className="page-title">
        <span className="eyebrow">YOUR PROFILE</span>
        <h1>Account</h1>
        <p>Manage your profile, payments and preferences.</p>
      </div>
      <section className="appearance-panel">
        <div className="appearance-heading">
          <span className="menu-icon"><Sparkles /></span>
          <div>
            <b>Personalise your portal</b>
            <small>Choose day/night mode and seasonal festival colours.</small>
          </div>
        </div>
        <div className="appearance-controls">
          <button
            className="appearance-toggle"
            onClick={() => setAppearance(appearance === 'light' ? 'dark' : 'light')}
          >
            {appearance === 'light' ? <Moon size={17} /> : <Sun size={17} />}
            {appearance === 'light' ? 'Switch to night mode' : 'Switch to day mode'}
          </button>
          <label className="festival-select-label" htmlFor="festival-theme">Festival theme</label>
          <select
            id="festival-theme"
            value={festival}
            onChange={e => setFestival(e.target.value)}
          >
            <option value="auto">Automatic seasonal theme</option>
            <option value="none">Default K&B theme</option>
            <option value="diwali">Diwali lights</option>
            <option value="holi">Holi colours</option>
            <option value="navratri">Navratri celebration</option>
            <option value="christmas">Christmas sparkle</option>
            <option value="newyear">New Year glow</option>
          </select>
        </div>
      </section>
      <div className="profile-card">
        <div className="profile-avatar">{(customerProfile?.name || firebaseUser?.displayName)?.slice(0, 1).toUpperCase() || 'K'}</div>
        <div>
          <h2>{customerProfile?.name || firebaseUser?.displayName || (firebaseUser ? 'Verified customer' : 'Guest customer')}</h2>
          <p>{firebaseUser?.phoneNumber || 'Customer account not verified'}</p>
          <span className="verified">
            <ShieldCheck size={14} /> {customerProfile ? 'K&B service record linked' : firebaseUser ? 'Mobile verified · service record not linked' : 'Sign-in verification not active'}
          </span>
        </div>
        {firebaseUser
          ? <button className="profile-verify-button" onClick={() => void signOutCustomer()}>Sign out <ChevronRight /></button>
          : <button className="profile-verify-button" onClick={() => setModal('login')}>Sign in <ChevronRight /></button>}
      </div>
      {firebaseUser && (
        <section className="customer-profile-status" aria-live="polite">
          {customerProfileLoading ? <p>Checking your verified K&amp;B service record…</p> : customerProfile ? (
            <>
              <div><b>{customerProfile.plan || 'K&amp;B connection'}</b><span>₹{Number(customerProfile.monthlyFee || 0).toLocaleString('en-IN')} / month</span></div>
              <p>{customerProfile.address}</p>
              <small>Service status: {customerProfile.status}{customerProfile.dueDate ? ' · Due date: ' + customerProfile.dueDate : ''}</small>
            </>
          ) : (
            <p>{customerProfileError || 'Your number is verified. An active K&amp;B service record will appear here once K&amp;B confirms and activates the connection.'}</p>
          )}
          <button type="button" className="text-link" onClick={() => setProfileRefreshKey(value => value + 1)}>Refresh service details <RefreshCw size={14} /></button>
        </section>
      )}
      <div className="account-menu">
        {managementHandoffToken && <button onClick={() => setModal('admin')}>
          <span className="menu-icon"><ShieldCheck /></span>
          <span><b>Admin studio</b><small>Manage plans, offers and images</small></span>
          <ChevronRight />
        </button>}
        <button onClick={() => setModal('payments')}>
          <span className="menu-icon">
            <ReceiptText />
          </span>
          <span>
            <b>Invoices</b>
            <small>Available after K&amp;B confirms payment</small>
          </span>
          <ChevronRight />
        </button>
        <button onClick={() => setModal(firebaseUser ? 'notifications' : 'login')}>
          <span className="menu-icon">
            <Bell />
          </span>
          <span>
            <b>Notifications</b>
            <small>Updates about your connection</small>
          </span>
          <ChevronRight />
        </button>
        <button onClick={() => setModal('faq')}>
          <span className="menu-icon">
            <CircleHelp />
          </span>
          <span>
            <b>Help & FAQs</b>
            <small>Guides and common questions</small>
          </span>
          <ChevronRight />
        </button>
        <button
          onClick={() =>
            toast('Your mobile sign-in is protected by Firebase verification. Contact K&B support for account changes.')
          }
        >
          <span className="menu-icon">
            <LockKeyhole />
          </span>
          <span>
            <b>Privacy & security</b>
            <small>Login and account protection</small>
          </span>
          <ChevronRight />
        </button>
        <a className="account-menu-link" href="https://www.kandbnetservice.in/" target="_blank" rel="noreferrer">
          <span className="menu-icon"><Globe /></span>
          <span><b>K&B official website</b><small>kandbnetservice.in</small></span>
          <ArrowUpRight />
        </a>
      </div>
      <div className="account-footer">
        <span>Version 0.1 · Preview</span>
        <span>Powered by K&B NET SERVICE</span>
      </div>
    </div>
  );

  // Call these screen renderers directly. They are declared inside App;
  // rendering them as component types would remount the whole screen on every
  // keystroke and dismiss the mobile keyboard.
  const renderScreen = () => {
    switch (tab) {
      case 'Home':
        return HomeScreen();
      case 'My Connection':
        return ConnectionScreen();
      case 'Explore':
        return ExploreScreen();
      case 'Support':
        return SupportScreen();
      case 'Account':
        return AccountScreen();
    }
  };

  const ModalView = () => {
    if (!modal) return null;
    const close = () => {
      if (modal === 'booking') setBookingTermsAccepted(false);
      if (modal === 'login') {
        setResumeBookingAfterSignIn(false);
        recaptchaVerifierRef.current?.clear();
        recaptchaVerifierRef.current = null;
        setOtpConfirmation(null);
            setOtpCode('');
        setOtpError('');
      }
      setModal(null);
    };
    return (
      <div
        className="modal-backdrop"
        onMouseDown={e => {
          if (e.target === e.currentTarget) close();
        }}
      >
        <div className="modal-sheet" role="dialog" aria-modal="true" aria-labelledby="modal-title">
          <div className="modal-head">
            <div>
              <span className="eyebrow">K&B NET SERVICE</span>
              <h2 id="modal-title">
                {modal === 'login'
                  ? 'Sign in to your account'
                  : modal === 'renew'
                    ? 'Request a plan change'
                    : modal === 'booking'
                      ? 'Book a new connection'
                      : modal === 'complaint'
                        ? 'Raise a complaint'
                        : modal === 'plan'
                          ? selectedPlan.name
                          : modal === 'notifications'
                            ? 'Notifications'
                            : modal === 'payments'
                              ? 'Payments & bills'
                              : modal === 'advisor'
                                ? 'K&B AI plan advisor'
                                : modal === 'callback'
                                  ? 'Contact K&B support'
                                  : modal === 'terms'
                                    ? 'Terms & booking protocol'
                                    : modal === 'admin'
                                      ? 'Admin studio'
                                      : 'Help centre'}
              </h2>
            </div>
            <button className="icon-btn" onClick={close} aria-label="Close">
              <X />
            </button>
          </div>
          {modal === 'login' && (
            <div className="modal-content">
              <p className="muted">
                {registerMode
                  ? 'Create your K&B customer profile. First and last name are required.'
                  : 'Sign in with your registered mobile number to continue.'}
              </p>
              {registerMode && (
                <>
                  <label htmlFor="customer-first-name">First name <span className="required">*</span></label>
                  <input
                    id="customer-first-name"
                    type="text"
                    autoComplete="given-name"
                    value={firstName}
                    onChange={e => setFirstName(e.target.value.replace(/[^a-zA-Z .'-]/g, '').slice(0, 50))}
                    placeholder="Enter first name"
                    required
                  />
                  <label htmlFor="customer-last-name">Last name <span className="required">*</span></label>
                  <input
                    id="customer-last-name"
                    type="text"
                    autoComplete="family-name"
                    value={lastName}
                    onChange={e => setLastName(e.target.value.replace(/[^a-zA-Z .'-]/g, '').slice(0, 50))}
                    placeholder="Enter last name"
                    required
                  />
                </>
              )}
              <label htmlFor="customer-mobile">Mobile number</label>
              <div className="phone-input">
                <span>🇮🇳 +91</span>
                <input
                  id="customer-mobile"
                  className="phone-number-field"
                  type="tel"
                  inputMode="numeric"
                  autoComplete="tel-national"
                  value={phone}
                  onChange={e =>
                    setPhone(e.target.value.replace(/\D/g, '').slice(0, 10))
                  }
                  placeholder="Enter 10-digit number"
                />
              </div>
              {otpConfirmation ? (
                <>
                  <label htmlFor="customer-otp-code">6-digit SMS verification code</label>
                  <input
                    id="customer-otp-code"
                    type="text"
                    inputMode="numeric"
                    autoComplete="one-time-code"
                    maxLength={6}
                    value={otpCode}
                    onChange={event => setOtpCode(event.target.value.replace(/\D/g, '').slice(0, 6))}
                    placeholder="Enter the code from SMS"
                  />
                  {otpError && <p className="request-tracker-error" role="alert">{otpError}</p>}
                  <button className="primary-button full" disabled={otpVerifying} onClick={() => void verifyCustomerOtp()}>
                    {otpVerifying ? 'Verifying with Firebase…' : 'Verify & sign in'} <ChevronRight />
                  </button>
                  <button className="auth-mode-switch" disabled={otpVerifying} onClick={() => {
                    setOtpConfirmation(null);
                                    setOtpCode('');
                    setOtpError('');
                    recaptchaVerifierRef.current?.clear();
                    recaptchaVerifierRef.current = null;
                  }}>Change mobile number</button>
                </>
              ) : (
                <>
                  <div id="recaptcha-container" className="customer-recaptcha" />
                  {otpError && <p className="request-tracker-error" role="alert">{otpError}</p>}
                  <div className="auth-options">
                    <button disabled={otpSending} onClick={() => void sendCustomerOtp()}>
                      {otpSending ? 'Contacting Firebase…' : 'Send SMS verification code'} <ChevronRight />
                    </button>
                  </div>
                  <button
                    className="auth-mode-switch"
                    onClick={() => {
                      setRegisterMode(!registerMode);
                                        setOtpError('');
                    }}
                  >
                    {registerMode ? 'Already registered? Sign in' : 'New customer? Create an account'}
                  </button>
                </>
              )}
              <p className="fine-print">
                Firebase sends the code by SMS after the security check. Standard SMS charges may apply. Your number is processed by Google Firebase for authentication and abuse prevention.
              </p>
            </div>
          )}
          {modal === 'admin' && (
            <AdminStudio
              managementSessionToken={managementHandoffToken}
              initialContent={portalContent}
              onPublished={content => {
                setPortalContent({ ...content, institutionImages: mergePortalImages(defaultPortalContent.institutionImages, content.institutionImages), awardImages: mergePortalImages(defaultPortalContent.awardImages, content.awardImages) });
                setSelectedPlan(current => content.plans.find(plan => plan.id === current.id) || content.plans[0] || current);
                toast('Customer app content updated.');
              }}
            />
          )}
          {modal === 'advisor' && (
            <div className="modal-content advisor-modal">
              <div className="advisor-intro">
                <span className="advisor-avatar"><Sparkles size={20} /></span>
                <div>
                  <b>K&B AI assistant</b>
                  <small>Plan advice, Wi-Fi help, billing explanations and customer guidance.</small>
                </div>
              </div>
              <div className="advisor-demo-note">
                <b>K&B AI assistant:</b> Get help with plan selection, basic Wi-Fi troubleshooting, billing and invoice explanations, new connections, and general support. It uses the displayed plan catalogue and cannot access live account, router, payment, or ticket records.
              </div>
              <div className="advisor-tools" aria-label="Choose an AI help topic">
                <button type="button" onClick={() => sendAdvisorMessage('Help me choose the best K&B internet plan for my household.')}>Plan advice</button>
                <button type="button" onClick={() => sendAdvisorMessage('Help me troubleshoot my Wi-Fi or internet connection with safe basic checks.')}>Wi-Fi help</button>
                <button type="button" onClick={() => sendAdvisorMessage('Explain the plan price, GST and invoice preview shown in this portal.')}>Billing & invoice</button>
                <button type="button" onClick={() => sendAdvisorMessage('Guide me through requesting a new K&B connection and explain what happens next.')}>New connection</button>
                <button type="button" onClick={() => sendAdvisorMessage('Help me find the right support option for my issue.')}>General support</button>
              </div>
              <div className="advisor-chat" aria-live="polite">
                {advisorMessages.map((item, index) => (
                  <div key={index} className={'advisor-message ' + item.role}>
                    {item.content}
                  </div>
                ))}
                {advisorLoading && <div className="advisor-message assistant">Thinking about the best fit…</div>}
              </div>
              <div className="advisor-compose">
                <input
                  value={advisorInput}
                  onChange={e => setAdvisorInput(e.target.value)}
                  onKeyDown={e => { if (e.key === 'Enter') sendAdvisorMessage(); }}
                  placeholder="e.g. 4 people, streaming and online classes..."
                  aria-label="Message the K&B plan advisor"
                />
                <button onClick={() => void sendAdvisorMessage()} disabled={advisorLoading || !advisorInput.trim()} aria-label="Send message">
                  <ArrowUpRight size={18} />
                </button>
              </div>
              <p className="fine-print">Recommendations are guidance only. K&B must confirm plan availability, final price, taxes and fair-use terms.</p>
            </div>
          )}
          {modal === 'callback' && (
            <div className="modal-content">
              <div className="invoice-empty-state">
                <span className="quick-icon blue"><Phone size={24} /></span>
                <h3>Contact K&amp;B support</h3>
                <p>Automated callback assignment and private calling PINs are not connected in this staging version. Use the official K&amp;B contact page or call the published support number directly.</p>
                <a className="primary-button full" href="https://www.kandbnetservice.in/contact-us" target="_blank" rel="noreferrer">Open official K&amp;B contact page <ArrowUpRight size={16} /></a>
              </div>
            </div>
          )}
          {modal === 'plan' && (
            <div className="modal-content">
              <div className={'modal-plan ' + selectedPlan.color}>
                <span>{selectedPlan.tag || 'K&B FIBER'}</span>
                <strong>
                  {money(selectedPlan.price)}
                  <small> / 30 days</small>
                </strong>
                <div>
                  <b>{selectedPlan.speed}</b>
                  <b>{selectedPlan.data}</b>
                </div>
              </div>
              <div className="plan-about">
                <b>About this plan</b>
                <p>
                  {selectedPlan.id === 'p2'
                    ? 'Designed for larger households, multiple devices and frequent streaming.'
                    : selectedPlan.id === 'p1'
                      ? 'A balanced monthly option for everyday family internet, streaming and online classes.'
                      : 'A practical monthly option for browsing, study and everyday internet use.'}
                </p>
              </div>
              <ul className="feature-list">
                {selectedPlan.features.map(f => (
                  <li key={f}>
                    <CheckCircle2 size={16} />
                    {f}
                  </li>
                ))}
              </ul>
              <button
                className="primary-button full"
                onClick={() => openPlan(selectedPlan)}
              >
                Select this plan <ChevronRight />
              </button>
              <p className="fine-print">
                Availability and final charges are confirmed by K&B NET SERVICE.
              </p>
            </div>
          )}
          {modal === 'renew' && (
            <div className="modal-content plan-change-request">
              {renewSubmitted ? (
                <div className="invoice-empty-state" role="status">
                  <span className="quick-icon green"><CheckCircle2 size={24} /></span>
                  <h3>Request received for review</h3>
                  <p>{renewMessage}</p>
                  <button className="primary-button full" onClick={() => setModal(null)}>Done</button>
                </div>
              ) : (
                <>
                  <div className="invoice-empty-state">
                    <span className="quick-icon blue"><RefreshCw size={24} /></span>
                    <h3>Choose a plan to request</h3>
                    <p>This sends a plan-change request only. K&amp;B will verify the existing connection and confirm availability and charges before making any change.</p>
                  </div>
                  <label htmlFor="renew-phone">Registered mobile number</label>
                  <div className="phone-input">
                    <span>🇮🇳 +91</span>
                    <input id="renew-phone" className="phone-number-field" type="tel" inputMode="numeric" autoComplete="tel-national" value={renewPhone} onChange={event => setRenewPhone(event.target.value.replace(/[^0-9]/g, '').slice(0, 10))} placeholder="10-digit mobile number" />
                  </div>
                  <label htmlFor="renew-plan">Requested plan</label>
                  <select id="renew-plan" value={renewPlanId} onChange={event => setRenewPlanId(event.target.value)} disabled={!portalPlans.length}>
                    <option value="">Choose a live K&amp;B plan</option>
                    {portalPlans.map(plan => <option key={plan.id} value={plan.id}>{plan.name} · {plan.speed} · {money(plan.price)}</option>)}
                  </select>
                  {!portalPlans.length && <p className="request-tracker-error">Live plan options are unavailable. No sample plan or price is being shown.</p>}
                  {renewMessage && <p className="request-tracker-error" role="alert">{renewMessage}</p>}
                  <div className="payment-timing-card">
                    <b>No online payment</b>
                    <p>An authorised K&amp;B administrator will contact you to verify the account, confirm the plan and explain payment arrangements. This request does not change your current service.</p>
                  </div>
                  <button className="primary-button full" type="button" disabled={renewSubmitting || !portalPlans.length || !renewPlanId} onClick={() => void submitPlanChangeRequest()}>
                    {renewSubmitting ? 'Sending request…' : 'Send plan-change request'} <ChevronRight size={16} />
                  </button>
                </>
              )}
            </div>
          )}
          {modal === 'terms' && (
            <div className="modal-content terms-content">
              <div className="terms-source-note">
                <ShieldCheck size={18} />
                <div>
                  <b>K&B service information</b>
                  <p>This is an informational summary for the staging portal, not an approved legal policy. Confirm current terms directly with K&amp;B before accepting a service agreement.</p>
                  <a href="https://www.kandbnetservice.in/contact-us" target="_blank" rel="noreferrer">
                    Official website and booking page <ArrowUpRight size={14} />
                  </a>
                </div>
              </div>
              <nav className="policy-jump-links" aria-label="Policy sections">
                <a href="#privacy-policy">Privacy</a>
                <a href="#refund-cancellation">Refunds & cancellation</a>
                <a href="#terms-of-use">Terms of use</a>
                <a href="#data-security">Data security</a>
              </nav>
              <section className="policy-section" id="privacy-policy">
                <h3>1. Privacy Policy</h3>
                <p className="policy-intro">How we collect and use your information</p>
                <h4>Information We Collect</h4>
                <p>The portal may collect your name, verified mobile number, installation address, selected plan, connection and appointment requests, support messages, and any router or modem photos you choose to submit with a complaint.</p>
                <h4>Phone Verification and Account Access</h4>
                <p>Customer sign-in uses SMS one-time-password verification through Google Firebase. Your verified mobile number is used to associate your connection requests, support tickets, appointment updates and confirmed invoices. These records are shown after sign-in with the same verified mobile number; a separate support-ticket reference number is not required.</p>
                <h4>How We Use It</h4>
                <p>Information is used to review coverage and connection requests, contact customers, arrange installation, provide service and support, respond to complaints, and manage billing. Where needed, relevant service details may be shared with the network provider handling the requested connection. K&amp;B works with providers including RailWire, RailTel, BSNL, Tikona, One Broadband and Air Fibre.</p>
                <h4>Payments and Invoices</h4>
                <p>This portal does not collect online payments. An authorised K&amp;B administrator records and confirms payments received through the business's payment process. The related invoice becomes available in your signed-in account after confirmation.</p>
                <h4>Policy Updates</h4>
                <p>For the current privacy notice and any policy updates, check the official K&amp;B website or request the latest written policy from K&amp;B support.</p>
              </section>
              <section className="policy-section" id="refund-cancellation">
                <h3>2. Refund &amp; Cancellation</h3>
                <p className="policy-intro">Our fair cancellation and refund process</p>
                <h4>Service Cancellation</h4>
                <p>Customers may cancel services according to their subscription plan terms. Written or email notice is required for cancellation requests.</p>
                <h4>Refund Process</h4>
                <p>Refund eligibility, amount and timing depend on the applicable service agreement and law. Contact K&amp;B for written confirmation of the current refund process before making a payment.</p>
                <h4>No Liability for Outages</h4>
                <p>Temporary interruptions may occur because of maintenance, technical issues or third-party network conditions. Contact K&amp;B support for information about a specific interruption and its resolution.</p>
              </section>
              <section className="policy-section" id="terms-of-use">
                <h3>3. Terms of Use</h3>
                <p className="policy-intro">Rules and conditions for using our services</p>
                <h4>As-Is Services</h4>
                <p>Service availability, speed and performance depend on the selected plan, coverage, network conditions and applicable fair-use terms. K&amp;B will confirm the relevant service details before activation.</p>
                <h4>User Responsibility</h4>
                <p>You are responsible for the legal use of your internet connection. Misuse including illegal downloads, network attacks, or reselling bandwidth without authorization is strictly prohibited.</p>
                <h4>External Links</h4>
                <p>We may link to external websites not controlled by K&amp;B Net Service. Inclusion of any links does not imply endorsement; we are not responsible for the content or availability of those sites.</p>
              </section>
              <section className="policy-section" id="data-security">
                <h3>4. Data Security</h3>
                <p className="policy-intro">How we protect your personal data</p>
                <h4>Security Measures</h4>
                <p>This portal uses HTTPS and SMS OTP sign-in. Private customer feeds require a verified mobile identity, and campaign controls require an administrator session. Do not share OTPs or passwords. For details about storage, access controls and other data-security measures, request the current K&amp;B privacy and security notice.</p>
                <h4>Data Retention</h4>
                <p>For questions about access, correction or deletion of personal information, contact K&amp;B. Requests may be subject to applicable law and records that must be retained for service or legal reasons.</p>
                <h4>No Third-Party Selling</h4>
                <p>Ask K&amp;B for the current privacy notice describing any service partners or other parties that may process information submitted through this portal.</p>
              </section>
              <h3>Connection booking process</h3>
              <ol className="booking-protocol-list">
                <li><b>Submit your details</b><span>Provide your full name, mobile number, and complete installation address.</span></li>
                <li><b>OTP check</b><span>Sign in with Firebase SMS OTP. Your verified mobile number is securely linked to your request.</span></li>
                <li><b>Coverage and plan confirmation</b><span>K&amp;B checks availability and confirms the plan, charges and installation schedule.</span></li>
                <li><b>Installation and activation</b><span>Your connection becomes active after K&amp;B confirms installation and activation.</span></li>
              </ol>
              <p className="terms-disclaimer">This page is an informational summary, not a legal service agreement or an approved privacy/refund policy. Connection requests submitted through this form are saved in the K&amp;B request queue for administrator review. Booking submission requires Firebase phone OTP sign-in, and the verified mobile number is locked to the request. K&amp;B will confirm coverage, final charges and installation details before activation. No payment is collected in this portal.</p>
              <button className="primary-button full" onClick={close}>Close policies <CheckCircle2 size={16} /></button>
            </div>
          )}
          {modal === 'booking' && (
            <div className="modal-content">
              {bookingRequestSubmitted ? (
                <div className="submitted-state">
                  <span><CheckCircle2 size={38} /></span>
                  <h3>Request sent to K&amp;B</h3>
                  <p>Your connection request has been saved in K&amp;B Management Nexus for administrator review.</p>
                  <p className="fine-print">This is a connection request, not an active customer account or invoice. K&amp;B will confirm coverage, installation details and final charges before activation. No payment has been collected.</p>
                  <button className="primary-button full" onClick={() => { setModal(null); setBookingRequestSubmitted(false); }}>Done</button>
                </div>
              ) : (
                <>
              <div className="stepper">
                <span className="active">1</span>
                <i />
                <span className={bookingStep > 1 ? 'active' : ''}>2</span>
              </div>
              {bookingStep === 1 ? (
                <>
                  <p className="muted">Enter your contact and installation details to continue with your selected plan.</p>
                  <label>Full name <span className="required">*</span></label>
                  <input value={bookingFullName} onChange={e => setBookingFullName(e.target.value.slice(0, 100))} placeholder="Enter your full name" autoComplete="name" />
                  <label htmlFor="booking-mobile">Mobile number <span className="required">*</span></label>
                  <div className="phone-input">
                    <span>🇮🇳 +91</span>
                    <input id="booking-mobile" className="phone-number-field" type="tel" inputMode="numeric" autoComplete="tel-national" value={firebaseUser?.phoneNumber?.startsWith('+91') ? firebaseUser.phoneNumber.slice(3).replace(/\D/g, '').slice(-10) : ''} readOnly aria-readonly="true" aria-describedby="booking-mobile-verified" placeholder="Sign in to verify your mobile number" />
                  </div>
                  <div className="booking-otp-panel">
                    <div className="otp-panel-heading">
                      <span className="otp-preview-icon"><ShieldCheck size={17} /></span>
                      <div><b>Verified mobile number</b><small>Firebase SMS OTP · Locked for this booking</small></div>
                    </div>
                    <p className="otp-panel-copy" id="booking-mobile-verified">Your booking is tied to the mobile number verified with Firebase OTP. This number cannot be edited in the booking form. Never share an OTP or password with anyone.</p>
                  </div>
                  <label>State <span className="required">*</span></label>
                  <input value={bookingState} onChange={e => setBookingState(e.target.value)} placeholder="Enter state" autoComplete="address-level1" />
                  <label>City <span className="required">*</span></label>
                  <input value={bookingCity} onChange={e => setBookingCity(e.target.value)} placeholder="Enter city" autoComplete="address-level2" />
                  <label>PIN code <span className="required">*</span></label>
                  <input inputMode="numeric" maxLength={6} value={bookingPincode} onChange={e => setBookingPincode(e.target.value.replace(/\D/g, '').slice(0, 6))} placeholder="6-digit PIN code" autoComplete="postal-code" />
                  <label>Full address <span className="required">*</span></label>
                  <textarea value={bookingAddress} onChange={e => setBookingAddress(e.target.value)} placeholder="House / flat number, building, street, area or landmark" autoComplete="street-address" />
                  <label>Additional requirements <span className="muted-inline">(optional)</span></label>
                  <textarea value={bookingMessage} onChange={e => setBookingMessage(e.target.value)} placeholder="Any installation preference or additional information?" />
                  <button className="primary-button full" onClick={() => {
                    if (!bookingFullName.trim() || !/^\d{10}$/.test(bookingPhone) || !bookingState.trim() || !bookingCity.trim() || !/^\d{6}$/.test(bookingPincode) || bookingAddress.trim().length < 8) {
                      toast('Please complete all required booking fields.');
                      return;
                    }
                    setBookingStep(3);
                  }}>Continue to review request <ChevronRight /></button>
                </>
              ) : (
                <>
                  <div className="success-note">
                    <CheckCircle2 /> Review your connection request before sending it to K&amp;B.
                  </div>
                  <div className="booking-review-card">
                    <span>CUSTOMER</span>
                    <b>{bookingFullName} · +91 {bookingPhone}</b>
                    <span>INSTALLATION ADDRESS</span>
                    <b>{bookingAddress}, {bookingCity}, {bookingState} - {bookingPincode}</b>
                    {bookingMessage.trim() && <><span>ADDITIONAL REQUIREMENTS</span><b>{bookingMessage}</b></>}
                    <span>SELECTED PLAN</span>
                    <b>{selectedPlan.name} · {selectedPlan.speed} · {money(selectedPlan.price)} / 30 days</b>
                  </div>
                                    <p className="fine-print">Submitting this form sends a connection request to K&amp;B Management Nexus for review. K&amp;B must confirm coverage, final charges and installation details before service activation.</p>
                  <label className="terms-check">
                    <input
                      type="checkbox"
                      checked={bookingTermsAccepted}
                      onChange={e => setBookingTermsAccepted(e.target.checked)}
                    />
                    <span>I have reviewed the official K&B booking terms and conditions.</span>
                  </label>
                  <button type="button" className="terms-inline-link" onClick={() => setModal('terms')}>
                    Read K&B privacy, refund, terms & data security policies <ArrowUpRight size={14} />
                  </button>
                  <div className="booking-office-followup">
                    <b>No online payment or checkout</b>
                    <p>Your request will be sent to K&amp;B for review. An administrator will call you directly to confirm coverage, final charges, installation details and payment arrangements. No payment is collected in this portal.</p>
                    <div className="booking-plan-reference"><span>Selected plan</span><b>{selectedPlan.name} · {selectedPlan.speed}</b><strong>{money(selectedPlan.price)} / {selectedPlan.validity}</strong></div>
                  </div>
                  <button
                    className="primary-button full"
                    disabled={bookingSubmitting}
                    onClick={() => {
                      if (!bookingTermsAccepted) {
                        toast('Please review and acknowledge the K&B terms first.');
                        return;
                      }
                      void submitConnectionRequest();
                    }}
                  >
                    {bookingSubmitting ? 'Sending request…' : 'Submit connection request'} <ChevronRight />
                  </button>
                  <p className="fine-print">Submitting sends a pending connection request to K&amp;B Management Nexus. An authorised K&amp;B administrator will call you directly to discuss payment after reviewing your request. No payment is collected in this portal.</p>
                </>
              )}
                </>
              )}
            </div>
          )}
          {modal === 'complaint' && (
            <div className="modal-content">
              {complaintSent ? (
                <div className="submitted-state">
                  <span><CheckCircle2 size={38} /></span>
                  <h3>Support request received</h3>
                  <p>{complaintMessage}</p>
                  <p className="fine-print">You can view this ticket anytime from Support after signing in with the same mobile number used for this complaint. No reference number or tracking code is needed.</p>
                  <p className="fine-print">K&B may contact you to verify the account before taking action. This confirmation does not mean the issue has been resolved.</p>
                  <button className="primary-button full" onClick={close}>Done</button>
                </div>
              ) : (
                <>
                  <p className="muted">Enter the mobile number registered with K&B, describe the issue and attach a clear router or modem photo. Requests are matched to active accounts by the management system.</p>
                  <label>Registered mobile number <span className="required">*</span></label>
                  <div className="phone-input">
                    <span>🇮🇳 +91</span>
                    <input className="phone-number-field" type="tel" inputMode="numeric" value={complaintPhone} onChange={e => setComplaintPhone(e.target.value.replace(/\D/g, '').slice(0, 10))} placeholder="10-digit mobile number" readOnly={!!firebaseUser} aria-describedby="complaint-phone-help" />
                  <small id="complaint-phone-help">Tickets are linked to this verified mobile number and can only be viewed after signing in with it.</small>
                  </div>
                  <label>Issue category</label>
                  <select value={complaintType} onChange={e => setComplaintType(e.target.value)}>
                    {['No internet','Slow internet','Frequent disconnection','Router / modem issue','Wi-Fi issue','IPTV issue','Billing','Other'].map(x => <option key={x}>{x}</option>)}
                  </select>
                  <label>Describe your issue</label>
                  <textarea value={complaintText} onChange={e => setComplaintText(e.target.value)} placeholder="Tell us what is happening..." maxLength={1500} />
                  <label>Router / modem photo <span className="required">*</span></label>
                  <label className="upload-box">
                    <Camera size={23} />
                    <b>{photoName || 'Add a router or modem photo'}</b>
                    <small>JPG, PNG or WebP · Maximum 2 MB</small>
                    <input type="file" accept="image/jpeg,image/png,image/webp" onChange={e => {
                      const file = e.target.files?.[0] || null;
                      if (file && (!['image/jpeg','image/png','image/webp'].includes(file.type) || file.size > 2 * 1024 * 1024)) {
                        toast('Choose a JPG, PNG or WebP photo up to 2 MB.');
                        e.target.value = '';
                        setComplaintPhoto(null);
                        setPhotoName('');
                        return;
                      }
                      setComplaintPhoto(file);
                      setPhotoName(file?.name || '');
                    }} />
                    <span className="upload-action"><Upload size={15} /> Choose photo</span>
                  </label>
                  <button className="primary-button full" disabled={complaintSubmitting} onClick={() => void submitComplaint()}>
                    {complaintSubmitting ? 'Sending support request…' : 'Submit complaint'} <ChevronRight />
                  </button>
                  <p className="fine-print">Your photo is uploaded securely to K&B Management Nexus only when the server accepts the request. A generic confirmation is used to protect customer account privacy.</p>
                </>
              )}
            </div>
          )}
          {modal === 'notifications' && (
            <div className="modal-content notification-lookup">
              {!firebaseUser ? (
                <div className="invoice-empty-state">
                  <span className="quick-icon blue"><LockKeyhole size={24} /></span>
                  <h3>Sign in to view your updates</h3>
                  <p>Your notifications are private and available only after mobile OTP verification.</p>
                  <button className="primary-button full" type="button" onClick={() => setModal('login')}>Sign in <ChevronRight size={16} /></button>
                </div>
              ) : (
                <>
                  <div className="invoice-empty-state">
                    <span className="quick-icon blue"><Bell size={24} /></span>
                    <h3>Your K&amp;B updates</h3>
                    <p>All notifications for your verified K&amp;B mobile number appear here automatically.</p>
                  </div>
                  <button className="text-link" type="button" disabled={noticeLoading} onClick={() => void lookupCustomerNotifications()}>
                    {noticeLoading ? 'Refreshing updates…' : 'Refresh updates'} <RefreshCw size={14} />
                  </button>
                  {noticeLookupError && <p className="request-tracker-error" role="alert">{noticeLookupError}</p>}
                  {customerNotices.length > 0 ? (
                    <div className="customer-notice-list" aria-live="polite">
                      {customerNotices.map(item => (
                        <article className="customer-notice-item" key={item.id}>
                          <span className="customer-notice-icon"><Bell size={16} /></span>
                          <div><b>{item.title}</b><p>{item.message}</p><small>{item.createdAt ? new Date(item.createdAt).toLocaleString('en-IN', { dateStyle: 'medium', timeStyle: 'short' }) : 'Recently'}</small></div>
                        </article>
                      ))}
                    </div>
                  ) : (!noticeLookupError && !noticeLoading) ? <p className="notification-empty-copy">No K&amp;B updates have been issued for this account yet.</p> : null}
                </>
              )}
            </div>
          )}
          {modal === 'payments' && (
            <div className="modal-content invoice-lookup">
              {!firebaseUser ? (
                <div className="invoice-empty-state">
                  <span className="quick-icon green"><LockKeyhole size={24} /></span>
                  <h3>Sign in to view your invoices</h3>
                  <p>Invoices are private and available only after mobile OTP verification.</p>
                  <button className="primary-button full" type="button" onClick={() => setModal('login')}>Sign in <ChevronRight size={16} /></button>
                </div>
              ) : (
                <>
                <div className="invoice-empty-state">
                  <span className="quick-icon green"><ReceiptText size={24} /></span>
                  <h3>Your K&amp;B invoices</h3>
                  <p>Invoices appear here automatically after an authorised K&amp;B administrator confirms your payment. No online payment is collected here.</p>
                </div>
                <button className="text-link" type="button" disabled={invoiceListLoading} onClick={() => void lookupCustomerInvoice()}>
                  {invoiceListLoading ? 'Refreshing invoices…' : 'Refresh invoices'} <RefreshCw size={14} />
                </button>
                {invoiceListError && <p className="request-tracker-error" role="alert">{invoiceListError}</p>}
                {customerInvoices.length > 0 && (
                  <div className="customer-notice-list">
                    {customerInvoices.map(item => (
                      <button className="customer-notice-item invoice-select-item" type="button" key={item.invoiceNumber} onClick={() => setCustomerInvoice(item)} aria-pressed={customerInvoice?.invoiceNumber === item.invoiceNumber}>
                        <span className="customer-notice-icon"><ReceiptText size={16} /></span>
                        <span><b>{item.planName || 'Internet service'}</b><small>{item.issuedAt ? new Date(item.issuedAt).toLocaleDateString('en-IN') : 'Issued'} · {item.invoiceNumber}</small></span>
                        <b>{money(item.paidAmount)}</b>
                      </button>
                    ))}
                  </div>
                )}
                {!invoiceListLoading && !invoiceListError && customerInvoices.length === 0 ? <p className="notification-empty-copy">No confirmed invoices are available for this mobile number yet.</p> : null}
                {customerInvoice && (
                  <div className="customer-invoice print-invoice" aria-live="polite">
                    <div className="customer-invoice-head">
                      <div><span className="eyebrow">K&amp;B NET SERVICE</span><h3>Payment receipt &amp; invoice</h3><p className="customer-invoice-business-meta">B-8/10 Gokul Galaxy Residency, Kathwada, Ahmedabad 382430 · GSTIN: 24AHHPC7437K1ZA</p></div>
                      <span className="paid-stamp">PAID</span>
                    </div>
                    <div className="customer-invoice-meta"><span>Invoice reference</span><b>{customerInvoice.invoiceNumber}</b><span>Issued</span><b>{customerInvoice.issuedAt ? new Date(customerInvoice.issuedAt).toLocaleDateString('en-IN') : '—'}</b></div>
                    <div className="customer-invoice-party"><b>{customerInvoice.customerName}</b><span>{customerInvoice.customerPhone}</span><span>{customerInvoice.customerAddress}</span></div>
                    <div className="customer-invoice-line"><span>{customerInvoice.planName || 'Internet service'}{customerInvoice.period ? ' · ' + customerInvoice.period : ''}</span><b>{money(customerInvoice.amount)}</b></div>
                    <div className="customer-invoice-total"><span>Amount received</span><b>{money(customerInvoice.paidAmount)}</b></div>
                    <p className="customer-invoice-note">Payment has been recorded and confirmed by K&amp;B. Keep this invoice reference for your records.</p>
                    <button className="primary-button full no-print" type="button" onClick={() => window.print()}><ReceiptText size={16} /> Print / Save as PDF</button>
                  </div>
                )}
                <div className="payment-timing-card">
                  <b>When will my invoice be ready?</b>
                  <p>Your invoice is created only after an administrator records and confirms that your payment has been received in Management Nexus.</p>
                </div>
  
                </>
              )}
            </div>
          )}
          {modal === 'faq' && (
            <div className="modal-content faq-list">
              {[
                'How can I renew my internet plan?',
                'What should I do if my internet is not working?',
                'How do I track a complaint?',
                'Can I change my current plan?',
              ].map((q, i) => (
                <button
                  key={q}
                  className="faq-item"
                  onClick={() => setFaqOpen(faqOpen === i ? -1 : i)}
                >
                  <b>{q}</b>
                  <ChevronRight className={faqOpen === i ? 'rotated' : ''} />
                  {faqOpen === i && (
                    <p>
                      {
                        [
                          'Contact K&B using the details in this portal. The team will verify your account, confirm the renewal amount and discuss payment directly. This portal does not collect online payments.',
                          'Check that your router is powered on and cables are connected. If the issue continues, raise a complaint with a router photo.',
                          'Open Support tickets after signing in with the same verified mobile number used when you submitted the complaint. Your ticket status appears there automatically; no ticket reference number or separate lookup is needed.',
                          'Explore available plans and submit a plan-change request. K&B will confirm availability.',
                        ][i]
                      }
                    </p>
                  )}
                </button>
              ))}
            </div>
          )}
        </div>
      </div>
    );
  };

  return (
    <LanguageLayer language={language}>
    <div className={'app-shell theme-' + appearance + (activeFestival !== 'none' ? ' festival-' + activeFestival : '')}>
      {activeFestival !== 'none' && (
        <div className={'festival-decoration festival-decoration-' + activeFestival} aria-live="polite">
          <span>✦</span>
          <b>{activeFestival === 'diwali' ? 'Diwali celebration' : activeFestival === 'holi' ? 'Holi celebration' : activeFestival === 'navratri' ? 'Navratri celebration' : activeFestival === 'christmas' ? 'Christmas celebration' : 'New Year celebration'}</b>
          <small>{activeFestival === 'diwali' ? 'Wishing you light and happiness' : activeFestival === 'holi' ? 'Wishing you a colourful celebration' : activeFestival === 'navratri' ? 'Wishing you a joyful Navratri' : activeFestival === 'christmas' ? 'Wishing you a joyful Christmas' : 'Wishing you a happy New Year'}</small>
          <span>✧</span>
        </div>
      )}
      <SiteHeader language={language} onLanguageChange={next => { setLanguage(next); window.localStorage.setItem('kb-customer-language', next); document.documentElement.lang = next; }} appearance={appearance} onToggleAppearance={() => setAppearance(current => current === 'light' ? 'dark' : 'light')} onOpenNotifications={() => setModal('notifications')} onGoHome={() => setTab('Home')} onGoAccount={() => setTab('Account')} />
      <main className="main-layout">
        <aside className="desktop-nav" aria-label="Customer navigation">
          <div className="nav-caption">CUSTOMER MENU</div>
          {navItems.map(({ label, icon: Icon }) => (
            <button
              key={label}
              className={tab === label ? 'selected' : ''}
              onClick={() => setTab(label)}
            >
              <Icon size={19} />
              {label}
              {tab === label && <span />}
            </button>
          ))}
          <div className="sidebar-help">
            <div className="help-orb">
              <Headphones />
            </div>
            <b>Need help?</b>
            <p>Our support team is ready.</p>
            <button onClick={() => setTab('Support')}>
              Get support <ArrowUpRight size={14} />
            </button>
          </div>
          <div className="sidebar-foot">
            K&B NET SERVICE
            <br />
            K&B Customer Nexus
          </div>
        </aside>
        <div className="content-area">
          <div className="mobile-greeting">
            <span>YOUR CONNECTION, YOUR WAY</span>
            <button onClick={() => setTab('Account')}>
              <UserRound size={15} /> My account
            </button>
          </div>
          {renderScreen()}
        </div>
      </main>
      <nav className="bottom-nav" aria-label="Customer navigation">
        {navItems.map(({ label, icon: Icon }) => (
          <button
            key={label}
            className={tab === label ? 'active' : ''}
            onClick={() => setTab(label)}
          >
            <Icon size={20} />
            <span>{label === 'My Connection' ? 'Connection' : label}</span>
          </button>
        ))}
      </nav>
      <button
        className="advisor-fab"
        onClick={() => setModal('advisor')}
        aria-label="Open K&B AI plan advisor"
        title="Ask K&B AI plan advisor"
      >
        <Sparkles size={22} />
      </button>
      {portalContent.promo.active && !floatingOfferDismissed && (tab === 'Home' || tab === 'Explore') && (
        <aside className="kb-floating-offer" aria-label="K&B promotional offer">
          <button className="kb-floating-offer-close" type="button" onClick={() => setFloatingOfferDismissed(true)} aria-label="Dismiss promotion">
            <X size={16} />
          </button>
          <span className="kb-floating-offer-kicker"><Sparkles size={12} /> {portalContent.promo.badge}</span>
          <b>{portalContent.promo.title}</b>
          <p>{portalContent.promo.body}</p>
          <button className="kb-floating-offer-cta" type="button" onClick={() => { setFloatingOfferDismissed(true); setTab('Explore'); }}>
            {portalContent.promo.cta} <ArrowUpRight size={15} />
          </button>
        </aside>
      )}
      {ModalView()}
      {notice && (
        <div className="toast">
          <CheckCircle2 size={17} />
          {notice}
        </div>
      )}
      <footer className="site-footer">
        <span>© 2026 K&B NET SERVICE</span>
        <button className="footer-terms-link" onClick={() => setModal('terms')}>
          Terms & booking <ArrowUpRight size={13} />
        </button>
        <a
          href="https://www.kandbnetservice.in/"
          target="_blank"
          rel="noreferrer"
        >
          Official website <ArrowUpRight size={13} />
        </a>
        <span>Customer portal preview</span>
      </footer>
    </div>
    </LanguageLayer>
  );
}

export default App;
