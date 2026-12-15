<template>
  <el-dialog v-model="visible" width="860px" title="选择作业位置" :close-on-click-modal="false" @opened="initMap">
    <div style="margin-bottom:10px; display:flex; gap:8px; align-items:center; flex-wrap:wrap;">
      <el-radio-group v-model="mode" size="small">
        <el-radio-button value="point">📍 标记点</el-radio-button>
        <el-radio-button value="polygon">🔲 框选区域</el-radio-button>
      </el-radio-group>
      <el-button size="small" @click="addPoint">添加标记点</el-button>
      <el-button size="small" @click="addPolygon">添加区域</el-button>
      <el-button v-if="drawing" size="small" type="success" @click="finishPolygon">完成绘制</el-button>
      <el-button size="small" type="danger" plain @click="clearAll">清空全部</el-button>
      <el-button size="small" @click="useCurrentLocation">定位我</el-button>
      <el-button size="small" @click="toggleLayer">{{ isSatellite ? '🗺️ 普通图' : '🛰️ 卫星图' }}</el-button>
      <span style="color:var(--text-sub); font-size:12px;">
        已选标记点 {{ markers.length }} 个，区域 {{ polygons.length }} 个
        <span v-if="drawing" style="color:#e6a23c; margin-left:8px;">（绘制中：点击地图添加顶点）</span>
      </span>
    </div>
    <div ref="mapRef" style="width:100%; height:440px; border-radius:8px; overflow:hidden;"></div>
    <div style="margin-top:8px;">
      <el-divider content-position="left" style="margin:8px 0;">已标记的点</el-divider>
      <div v-if="markers.length === 0" style="color:var(--text-sub); font-size:12px;">暂无标记点</div>
      <div v-else style="display:flex; flex-wrap:wrap; gap:6px;">
        <el-tag v-for="(m, i) in markers" :key="'m'+i" closable @close="removeMarker(i)">
          点{{ i + 1 }}: {{ m.lng.toFixed(5) }}, {{ m.lat.toFixed(5) }}
        </el-tag>
      </div>
      <el-divider content-position="left" style="margin:8px 0;">已框选的区域</el-divider>
      <div v-if="polygons.length === 0" style="color:var(--text-sub); font-size:12px;">暂无区域</div>
      <div v-else style="display:flex; flex-wrap:wrap; gap:6px;">
        <el-tag v-for="(p, i) in polygons" :key="'p'+i" type="warning" closable @close="removePolygon(i)">
          区域{{ i + 1 }}: {{ p.length }} 个顶点
        </el-tag>
      </div>
    </div>
    <template #footer>
      <el-button @click="visible=false">取消</el-button>
      <el-button type="primary" :disabled="markers.length === 0 && polygons.length === 0" @click="confirm">确认选择</el-button>
    </template>
  </el-dialog>
</template>

<script setup lang="ts">
import { nextTick, ref, watch } from 'vue';
import { ElMessage } from 'element-plus';

const props = defineProps<{
  modelValue: boolean;
  initMarkers?: string;
  initPolygons?: string;
}>();
const emit = defineEmits<{
  (e: 'update:modelValue', v: boolean): void;
  (e: 'confirm', data: { markers: string; polygons: string; address: string }): void;
}>();

const visible = ref(false);
const mapRef = ref<HTMLDivElement>();
let map: any = null;
const mode = ref<'point' | 'polygon'>('point');
const isSatellite = ref(true);
const drawing = ref(false);
const markers = ref<{ lng: number; lat: number; address?: string }[]>([]);
const polygons = ref<number[][][]>([]);
const overlayMap = new Map<string, any>();
const drawPath = ref<number[][]>([]);
let drawPolyline: any = null;
let drawPolygon: any = null;
let clickListener: any = null;
let mapLoadPromise: Promise<any> | null = null;

watch(() => props.modelValue, (v) => { visible.value = v; });
watch(visible, (v) => { emit('update:modelValue', v); });

function clearDrawPreview() {
  if (drawPolyline) { try { drawPolyline.setMap(null); } catch {} drawPolyline = null; }
  if (drawPolygon) { try { drawPolygon.setMap(null); } catch {} drawPolygon = null; }
}

function clearMapState() {
  const maps = (window as any).qq?.maps;
  if (clickListener && maps?.event) {
    try { maps.event.removeListener(clickListener); } catch {}
    clickListener = null;
  }
  overlayMap.forEach((o) => {
    try { o.setMap(null); } catch {}
  });
  overlayMap.clear();
  clearDrawPreview();
  map = null;
  if (mapRef.value) mapRef.value.innerHTML = '';
}

function ensureMapSdk(): Promise<any> {
  const getMaps = () => {
    const maps = (window as any).qq?.maps;
    if (
      maps
      && typeof maps.Map === 'function'
      && typeof maps.LatLng === 'function'
      && typeof maps.Marker === 'function'
      && maps.event
    ) {
      return maps;
    }
    return null;
  };
  const readyMaps = getMaps();
  if (readyMaps) return Promise.resolve(readyMaps);
  if (mapLoadPromise) return mapLoadPromise;
  mapLoadPromise = new Promise((resolve, reject) => {
    const existed = document.querySelector('script[data-tencent-map-sdk="1"], script[src*="map.qq.com/api/js"]') as HTMLScriptElement | null;
    const finish = () => {
      const maps = getMaps();
      if (maps) resolve(maps);
    };
    const fail = () => reject(new Error('腾讯地图脚本加载失败'));
    const timer = window.setTimeout(() => {
      window.clearInterval(pollTimer);
      reject(new Error('腾讯地图加载超时'));
    }, 10000);
    const pollTimer = window.setInterval(() => {
      const maps = getMaps();
      if (!maps) return;
      window.clearTimeout(timer);
      window.clearInterval(pollTimer);
      resolve(maps);
    }, 120);
    if (existed) {
      existed.addEventListener('load', finish, { once: true });
      existed.addEventListener('error', () => {
        window.clearTimeout(timer);
        window.clearInterval(pollTimer);
        fail();
      }, { once: true });
    }
  }).finally(() => {
    if (!getMaps()) mapLoadPromise = null;
  });
  return mapLoadPromise;
}

async function initMap() {
  await nextTick();
  if (!mapRef.value) return;
  let maps: any;
  try {
    maps = await ensureMapSdk();
  } catch {
    ElMessage.error('腾讯地图加载失败，请检查网络或 TENCENT_MAP_KEY');
    return;
  }
  clearMapState();
  map = new maps.Map(mapRef.value, {
    center: new maps.LatLng(18.252, 109.508),
    zoom: 14,
    mapTypeId: isSatellite.value ? maps.MapTypeId.HYBRID : maps.MapTypeId.ROADMAP,
  });

  markers.value = [];
  polygons.value = [];
  drawing.value = false;
  drawPath.value = [];
  if (props.initMarkers) {
    try {
      const arr = JSON.parse(props.initMarkers);
      if (Array.isArray(arr)) markers.value = arr;
    } catch {}
  }
  if (props.initPolygons) {
    try {
      const arr = JSON.parse(props.initPolygons);
      if (Array.isArray(arr)) polygons.value = arr;
    } catch {}
  }
  renderOverlays();

  clickListener = maps.event.addListener(map, 'click', (e: any) => {
    const lat = e.latLng.getLat();
    const lng = e.latLng.getLng();
    if (drawing.value && mode.value === 'polygon') {
      drawPath.value.push([Number(lng.toFixed(7)), Number(lat.toFixed(7))]);
      updateDrawPreview();
    } else if (mode.value === 'point') {
      addMarkerAt(lng, lat);
    }
  });
}

function renderOverlays() {
  if (!map) return;
  const maps = (window as any).qq.maps;
  overlayMap.forEach((o) => {
    try { o.setMap(null); } catch {}
  });
  overlayMap.clear();

  markers.value.forEach((m, i) => {
    const marker = new maps.Marker({
      position: new maps.LatLng(m.lat, m.lng),
      map,
      title: '点' + (i + 1),
    });
    const label = new maps.InfoWindow({
      map,
      position: new maps.LatLng(m.lat, m.lng),
      content: `<div style="background:#409eff;color:#fff;padding:2px 6px;border-radius:10px;font-size:12px;white-space:nowrap;">点${i + 1}</div>`,
      offset: new maps.Size(0, -10),
    });
    overlayMap.set('marker-' + i, marker);
    overlayMap.set('label-' + i, label);
  });

  polygons.value.forEach((poly, i) => {
    const path = poly.map((p) => new maps.LatLng(p[1], p[0]));
    const polygon = new maps.Polygon({
      path,
      map,
      strokeColor: '#FF3333',
      strokeWeight: 2,
      fillColor: '#FF3333',
      fillOpacity: 0.25,
      clickable: false,
    });
    overlayMap.set('polygon-' + i, polygon);
  });

  if (markers.value.length > 0 || polygons.value.length > 0) {
    const bounds = new maps.LatLngBounds();
    markers.value.forEach((m) => bounds.extend(new maps.LatLng(m.lat, m.lng)));
    polygons.value.forEach((poly) => {
      poly.forEach((p) => bounds.extend(new maps.LatLng(p[1], p[0])));
    });
    map.fitBounds(bounds);
  }
}

function updateDrawPreview() {
  if (!map) return;
  const maps = (window as any).qq.maps;
  clearDrawPreview();
  if (drawPath.value.length >= 1) {
    const path = drawPath.value.map((p) => new maps.LatLng(p[1], p[0]));
    drawPolyline = new maps.Polyline({
      path,
      map,
      strokeColor: '#1890ff',
      strokeWeight: 2,
      strokeStyle: 'solid',
      clickable: false,
    });
    if (drawPath.value.length >= 3) {
      drawPolygon = new maps.Polygon({
        path,
        map,
        strokeColor: '#1890ff',
        strokeWeight: 2,
        fillColor: '#1890ff',
        fillOpacity: 0.15,
        clickable: false,
      });
    }
  }
}

function addPoint() {
  mode.value = 'point';
  drawing.value = false;
  ElMessage.info('请在地图上点击添加标记点');
}

function addPolygon() {
  mode.value = 'polygon';
  drawing.value = true;
  drawPath.value = [];
  updateDrawPreview();
  ElMessage.info('请在地图上依次点击顶点，完成后点击「完成绘制」');
}

function finishPolygon() {
  if (drawPath.value.length < 3) {
    ElMessage.warning('至少需要 3 个顶点才能构成区域');
    return;
  }
  polygons.value.push([...drawPath.value]);
  drawPath.value = [];
  drawing.value = false;
  clearDrawPreview();
  renderOverlays();
  ElMessage.success('区域已添加');
}

function addMarkerAt(lng: number, lat: number) {
  markers.value.push({ lng: Number(lng.toFixed(7)), lat: Number(lat.toFixed(7)) });
  renderOverlays();
}

function removeMarker(i: number) {
  markers.value.splice(i, 1);
  renderOverlays();
}

function removePolygon(i: number) {
  polygons.value.splice(i, 1);
  renderOverlays();
}

function clearAll() {
  markers.value = [];
  polygons.value = [];
  drawPath.value = [];
  drawing.value = false;
  clearDrawPreview();
  renderOverlays();
}

function useCurrentLocation() {
  if (navigator.geolocation) {
    navigator.geolocation.getCurrentPosition(
      (pos) => {
        if (!map) return;
        const maps = (window as any).qq.maps;
        map.setCenter(new maps.LatLng(pos.coords.latitude, pos.coords.longitude));
        map.setZoom(16);
        ElMessage.success('已定位到当前位置');
      },
      () => { ElMessage.warning('定位失败，可手动点击地图选点'); },
      { enableHighAccuracy: true, timeout: 8000 },
    );
  } else {
    ElMessage.warning('浏览器不支持定位');
  }
}

function toggleLayer() {
  if (!map) return;
  const maps = (window as any).qq.maps;
  isSatellite.value = !isSatellite.value;
  map.setMapTypeId(isSatellite.value ? maps.MapTypeId.HYBRID : maps.MapTypeId.ROADMAP);
}

async function reverseGeocode(lng: number, lat: number): Promise<string> {
  return new Promise((resolve) => {
    const maps = (window as any).qq.maps;
    if (!maps) {
      resolve('');
      return;
    }
    const geocoder = new maps.Geocoder({
      complete: (result: any) => {
        resolve(result?.detail?.address || '');
      },
      error: () => resolve(''),
    });
    geocoder.getAddress(new maps.LatLng(lat, lng));
  });
}

async function confirm() {
  if (markers.value.length === 0 && polygons.value.length === 0) {
    ElMessage.warning('请至少添加一个标记点或框选一个区域');
    return;
  }
  let address = '';
  if (markers.value.length > 0) {
    address = await reverseGeocode(markers.value[0].lng, markers.value[0].lat);
  } else if (polygons.value.length > 0 && polygons.value[0].length > 0) {
    address = await reverseGeocode(polygons.value[0][0][0], polygons.value[0][0][1]);
  }
  emit('confirm', {
    markers: JSON.stringify(markers.value),
    polygons: JSON.stringify(polygons.value),
    address,
  });
  visible.value = false;
}
</script>
