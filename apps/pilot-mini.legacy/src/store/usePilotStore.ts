import { create } from 'zustand';
import { pilotTasks } from '@/data/mock';
import { PilotTask } from '@/types';

interface PilotState {
  tasks: PilotTask[];
  currentTaskId: string;
  setCurrentTask: (taskId: string) => void;
}

export const usePilotStore = create<PilotState>()(set => ({
  tasks: pilotTasks,
  currentTaskId: pilotTasks[0]?.id || '',
  setCurrentTask: taskId => set({ currentTaskId: taskId }),
}));
