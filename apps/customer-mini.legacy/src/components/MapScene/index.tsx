import React, { useMemo, useState } from 'react';
import { View, Text, Map, Image } from '@tarojs/components';
import { MapResource, MapViewState } from '@/types';
import markerPlatform from '@/assets/map/marker-platform.png';
import markerSocial from '@/assets/map/marker-social.png';
import styles from './index.module.scss';

interface Props {
  resources: MapResource[];
  mapView?: MapViewState;
  userLocation?: {
    latitude: number;
    longitude: number;
  } | null;
}

const defaultMapView: MapViewState = {
  centerLng: 109.61486,
  centerLat: 18.31474,
  zoom: 13,
  tileUrl: '',
  locationLabel: '三亚市海棠区藤桥东侧地块',
  keyReady: false,
};

const markerIconMap = {
  platformPilot: markerPlatform,
  socialPilot: markerSocial,
};

const MapScene: React.FC<Props> = ({ resources, mapView, userLocation }) => {
  const currentMapView = mapView || defaultMapView;
  const [selectedPilotId, setSelectedPilotId] = useState('');

  const markers = useMemo(
    () =>
      resources.map((resource, index) => ({
        id: index + 1,
        latitude: resource.latitude,
        longitude: resource.longitude,
        width: 34,
        height: 44,
        anchor: { x: 0.5, y: 1 },
        iconPath: markerIconMap[resource.type],
      })),
    [resources],
  );

  const selectedPilot = useMemo(
    () => resources.find(item => item.id === selectedPilotId),
    [resources, selectedPilotId],
  );

  const markerIdMap = useMemo(
    () =>
      resources.reduce<Record<number, string>>((acc, item, index) => {
        acc[index + 1] = item.id;
        return acc;
      }, {}),
    [resources],
  );

  return (
    <View className={styles.mapShell}>
      <Map
        id='customerHomeMap'
        className={styles.mapNative}
        longitude={userLocation?.longitude || currentMapView.centerLng}
        latitude={userLocation?.latitude || currentMapView.centerLat}
        scale={currentMapView.zoom}
        markers={markers}
        enableScroll
        enableZoom
        showLocation
        onError={() => undefined}
        onMarkerTap={event => setSelectedPilotId(markerIdMap[event.detail.markerId] || '')}
        onTap={() => setSelectedPilotId('')}
      />

      {selectedPilot ? (
        <View className={styles.popupCard}>
          <Image className={styles.popupAvatar} src={selectedPilot.avatar} mode='aspectFill' />
          <View className={styles.popupContent}>
            <View className={styles.popupRow}>
              <Text className={styles.popupName}>{selectedPilot.name}</Text>
              {selectedPilot.certified ? <Text className={styles.certBadge}>平台认证</Text> : null}
            </View>
            <Text className={styles.popupMeta}>
              {selectedPilot.age}岁 · {selectedPilot.experienceYears}年经验 · 评分 {selectedPilot.rating}
            </Text>
            <Text className={styles.popupMeta}>{selectedPilot.organization}</Text>
            <Text className={styles.popupDesc}>{selectedPilot.subtitle}</Text>
          </View>
        </View>
      ) : null}
    </View>
  );
};

export default MapScene;
