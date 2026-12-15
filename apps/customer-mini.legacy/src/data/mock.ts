import { DemandOrder, MapResource, MapViewState, QuoteItem } from '@/types';
import { getAmapKey } from '@/utils/amap';

export const mockResources: MapResource[] = [];

export const initialOrders: DemandOrder[] = [];

export const quotesByOrderId: Record<string, QuoteItem[]> = {};

export const cropOptions: string[] = [];
export const serviceOptions: string[] = [];

const AMAP_KEY = getAmapKey();

export const mapViewState: MapViewState = {
  centerLng: 0,
  centerLat: 0,
  zoom: 10,
  tileUrl: '',
  locationLabel: '',
  keyReady: Boolean(AMAP_KEY),
};
