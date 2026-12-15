export type TaskStatus = 'idle' | 'pending_survey' | 'pending_prepare' | 'working';

export interface PilotTask {
  id: string;
  orderCode: string;
  serviceType: string;
  locationName: string;
  acreage: string;
  crop: string;
  droneName: string;
  cameraStatus: string;
  status: TaskStatus;
}

export interface TelemetryMetric {
  speed: string;
  height: string;
  battery: string;
  progress: string;
  eta: string;
}
