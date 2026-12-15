export type ResourceType = 'platformPilot' | 'socialPilot';

export type OrderStatus =
  | 'pending_quote'
  | 'pending_pickup'
  | 'platform_guarantee'
  | 'pending_supplement'
  | 'pending_confirm'
  | 'pending_start'
  | 'working'
  | 'pending_acceptance'
  | 'completed';

export interface MapResource {
  id: string;
  type: ResourceType;
  name: string;
  latitude: number;
  longitude: number;
  subtitle: string;
  tags: string[];
  age: number;
  experienceYears: number;
  organization: string;
  avatar: string;
  certified: boolean;
  rating: string;
}

export interface MapViewState {
  centerLng: number;
  centerLat: number;
  zoom: number;
  tileUrl: string;
  locationLabel: string;
  keyReady: boolean;
}

export interface PublishForm {
  locationId: string;
  locationName: string;
  crop: string;
  acreage: string;
  serviceType: string;
  price?: string;
  note?: string;
}

export interface DemandOrder extends PublishForm {
  id: string;
  createdAt: string;
  updatedAt: string;
  status: OrderStatus;
  pilotName?: string;
  selectedQuotePrice?: string;
  quotesCount: number;
  canEdit: boolean;
}

export interface QuoteItem {
  id: string;
  pilotName: string;
  typeLabel: string;
  distance: string;
  score: string;
  price: string;
  arrivalHint: string;
  tags: string[];
}
