import { request } from '@/utils/request';
import { useAuthStore } from '@/stores/auth';

export interface PilotLocationPayload {
  latitude: number;
  longitude: number;
  type?: 'daily' | 'working';
  order_id?: string;
  accuracy?: number;
  altitude?: number;
  speed?: number;
  heading?: number;
  source?: string;
  remark?: string;
}

export async function reportPilotLocation(payload: PilotLocationPayload): Promise<boolean> {
  const auth = useAuthStore();
  if (!auth.isLoggedIn || !auth.isPilot) return false;
  try {
    const res = await request<any>({
      url: '/mini/pilots/coordinates/report',
      method: 'POST',
      auth: true,
      silent: true,
      loading: false,
      data: payload,
    });
    return res?.code === 0;
  } catch {
    return false;
  }
}

export function getPilotLocation(): Promise<{ latitude: number; longitude: number; accuracy?: number; altitude?: number; speed?: number; heading?: number } | null> {
  return new Promise((resolve) => {
    uni.getLocation({
      type: 'gcj02',
      isHighAccuracy: true,
      highAccuracyExpireTime: 4000,
      success: (res) => {
        resolve({
          latitude: res.latitude,
          longitude: res.longitude,
          accuracy: res.accuracy,
          altitude: res.altitude,
          speed: res.speed,
          heading: (res as typeof res & { heading?: number }).heading,
        });
      },
      fail: () => resolve(null),
    });
  });
}

export async function reportCurrentPilotLocation(type: 'daily' | 'working' = 'daily', orderId?: string): Promise<boolean> {
  const loc = await getPilotLocation();
  if (!loc) return false;
  return reportPilotLocation({
    ...loc,
    type,
    order_id: orderId,
    source: 'gps',
  });
}
