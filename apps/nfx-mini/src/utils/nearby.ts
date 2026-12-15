import { request } from '@/utils/request';

export interface LatLng {
  latitude: number;
  longitude: number;
}

export const MY_MARKER_ID = 0;

const CALLOUT_BASE = {
  display: 'ALWAYS' as const,
  padding: 6,
  borderRadius: 6,
  fontSize: 10,
  color: '#183d2c',
  bgColor: '#fff',
};

export function haversineKm(from: LatLng, to: LatLng): number {
  const R = 6371;
  const dLat = ((to.latitude - from.latitude) * Math.PI) / 180;
  const dLng = ((to.longitude - from.longitude) * Math.PI) / 180;
  const lat1 = (from.latitude * Math.PI) / 180;
  const lat2 = (to.latitude * Math.PI) / 180;
  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(lat1) * Math.cos(lat2) * Math.sin(dLng / 2) ** 2;
  return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

export function formatDistance(km: number): string {
  if (!Number.isFinite(km)) return '';
  return km < 1 ? `${Math.round(km * 1000)}米` : `${km.toFixed(1)}公里`;
}

/**
 * 构建附近飞手地图标记：第一个为农户自身位置（若有），其后为各飞手，
 * 飞手气泡文案为其名称 + 与农户之间的距离。
 */
export function buildNearbyMarkers(pilots: any[], myLoc: LatLng | null): any[] {
  const markers: any[] = [];
  if (myLoc && Number.isFinite(myLoc.latitude) && Number.isFinite(myLoc.longitude)) {
    markers.push({
      id: MY_MARKER_ID,
      latitude: myLoc.latitude,
      longitude: myLoc.longitude,
      width: 32,
      height: 32,
      callout: { content: '我的位置', ...CALLOUT_BASE, color: '#0f4d2e', bgColor: '#eaf6ef' },
    });
  }
  pilots
    .filter((p) => Number(p.latitude) && Number(p.longitude))
    .forEach((p, i) => {
      const pos: LatLng = { latitude: Number(p.latitude), longitude: Number(p.longitude) };
      const dist = myLoc ? ` - ${formatDistance(haversineKm(myLoc, pos))}` : '';
      markers.push({
        id: i + 1,
        latitude: pos.latitude,
        longitude: pos.longitude,
        width: 36,
        height: 36,
        callout: { content: `${p.name || '飞手'}${dist}`, ...CALLOUT_BASE },
      });
    });
  return markers;
}

/** 按标记 id 取回对应飞手（不含农户自身标记）。 */
export function pilotByMarkerId(pilots: any[], markerId: number): any | null {
  if (markerId === MY_MARKER_ID) return null;
  const idx = markerId - 1;
  const list = pilots.filter((p) => Number(p.latitude) && Number(p.longitude));
  return list[idx] || null;
}

/** 拉取附近飞手坐标列表。 */
export async function fetchNearbyPilots(
  myLoc: LatLng | null,
  radius = 50,
): Promise<any[]> {
  const params: any = { type: 'daily', radius };
  if (myLoc) {
    params.lat = myLoc.latitude;
    params.lng = myLoc.longitude;
  }
  try {
    const res = await request<any>({
      url: '/mini/pilots/coordinates/nearby',
      method: 'GET',
      data: params,
      silent: true,
      loading: false,
    });
    if (res?.code === 0 && Array.isArray(res.data?.list)) return res.data.list;
  } catch {
    /* ignore */
  }
  return [];
}
