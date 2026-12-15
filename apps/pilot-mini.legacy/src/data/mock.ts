import { PilotTask, TelemetryMetric } from '@/types';

export const pilotTasks: PilotTask[] = [
  {
    id: 'task-1',
    orderCode: 'NFX20260716001',
    serviceType: '飞防',
    locationName: '三亚市海棠区藤桥东侧地块',
    acreage: '26',
    crop: '水稻',
    droneName: 'DJI T50 · 在线',
    cameraStatus: '在线',
    status: 'pending_prepare',
  },
];

export const telemetry: TelemetryMetric = {
  speed: '12m/s',
  height: '8m',
  battery: '68%',
  progress: '45%',
  eta: '18分钟',
};
