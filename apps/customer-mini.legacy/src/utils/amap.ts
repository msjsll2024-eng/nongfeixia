const AMapWX = require('../libs/amap-wx').AMapWX;

const AMAP_KEY = '6c28d39151019cb447852879b6d60ff5';

interface StaticMapOptions {
  longitude: number;
  latitude: number;
  zoom?: number;
  size?: string;
  markers?: string;
}

export const getAmapKey = () => AMAP_KEY;

export const getAmapLocationLabel = (longitude: number, latitude: number) => {
  return new Promise<string>((resolve, reject) => {
    const amap = new AMapWX({ key: AMAP_KEY });
    amap.getRegeo({
      location: `${longitude},${latitude}`,
      success: (data: any[]) => {
        const result = data?.[0];
        const addressComponent = result?.regeocodeData?.addressComponent;
        const city = Array.isArray(addressComponent?.city)
          ? addressComponent?.city?.[0]
          : addressComponent?.city;
        const province = addressComponent?.province || addressComponent?.provice || '';
        const district = addressComponent?.district || '';
        const township = addressComponent?.township || '';
        const cityText = city || province || '';
        const label = [cityText, district || township].filter(Boolean).join(' · ') || result?.name || '当前位置';
        resolve(label);
      },
      fail: (error: unknown) => reject(error),
    });
  });
};

export const getAmapStaticMapUrl = ({
  longitude,
  latitude,
  zoom = 13,
  size = '750*980',
  markers,
}: StaticMapOptions) => {
  return new Promise<string>((resolve, reject) => {
    const amap = new AMapWX({ key: AMAP_KEY });
    amap.getStaticmap({
      location: `${longitude},${latitude}`,
      zoom,
      size,
      scale: 2,
      markers: markers || `mid,0x19B56B,A:${longitude},${latitude}`,
      success: (data: { url: string }) => resolve(data.url),
      fail: (error: unknown) => reject(error),
    });
  });
};
