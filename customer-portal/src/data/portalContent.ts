import { heroImages, plans, type Plan } from './catalog';

export type PortalPlan = Plan & {
  active?: boolean;
  featured?: boolean;
  offerLabel?: string;
};

export type PortalImage = {
  src: string;
  path?: string;
  alt?: string;
};

export type PortalContent = {
  plans: PortalPlan[];
  heroImages: PortalImage[];
  institutionImages: PortalImage[];
  awardImages: PortalImage[];
  promo: {
    active: boolean;
    badge: string;
    title: string;
    body: string;
    cta: string;
    videoUrl?: string;
  };
};

export const mergePortalImages = (defaults: PortalImage[], incoming: unknown): PortalImage[] => {
  const uploaded = Array.isArray(incoming)
    ? incoming.filter((item): item is PortalImage => Boolean(item && typeof item === 'object' && typeof (item as PortalImage).src === 'string' && (item as PortalImage).src.trim()))
    : [];
  const seen = new Set<string>();
  return [...defaults, ...uploaded].filter(image => {
    const key = image.path ? 'path:' + image.path : 'src:' + image.src;
    if (seen.has(key)) return false;
    seen.add(key);
    return true;
  });
};

export const defaultPortalContent: PortalContent = {
  plans: plans.map((plan, index) => ({
    ...plan,
    active: true,
    featured: index > 0,
    offerLabel: ''
  })),
  heroImages: heroImages.map((src, index) => ({
    src,
    alt: ['Fiber broadband connection', 'Modern data network', 'Connected home technology', 'Digital connectivity'][index] || 'K&B broadband'
  })),
  institutionImages: [
    { src: '/media/institutions/nioh.webp', alt: 'National Institute of Occupational Health (NIOH)' },
    { src: '/media/institutions/epfo.webp', alt: 'Employees Provident Fund Organisation (EPFO)' },
    { src: '/media/institutions/railway-station.webp', alt: 'Railway station and train' },
    { src: '/media/institutions/bullet-train-project.webp', alt: 'Bullet train project and rail infrastructure' },
    { src: '/media/institutions/bank-of-india.webp', alt: 'Bank of India' },
    { src: '/media/institutions/canara-bank.webp', alt: 'Canara Bank' },
    { src: '/media/institutions/bank-of-baroda.webp', alt: 'Bank of Baroda' },
    { src: '/media/institutions/union-bank.webp', alt: 'Union Bank' },
    { src: '/media/institutions/airport.webp', alt: 'Airport and aviation infrastructure' },
    { src: '/media/institutions/ugvcl.webp', alt: 'UGVCL power utility' },
    { src: '/media/institutions/ipr-ahmedabad.webp', alt: 'Institute for Plasma Research, Ahmedabad' },
  ],
  awardImages: [
    { src: '/media/kb-awards-original.webp', alt: 'Original K&B award and recognition photograph' },
  ],
  promo: {
    active: true,
    badge: 'K&B CUSTOMER EXCLUSIVE',
    title: 'A better connection starts at home',
    body: 'Explore plans designed for everyday browsing, streaming, learning and work.',
    cta: 'Explore plans',
    videoUrl: ''
  }
};
