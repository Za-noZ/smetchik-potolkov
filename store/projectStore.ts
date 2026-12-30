import { create } from 'zustand';
import { Project, Room, PhotoOverlay } from '../lib/types';
import { mockProjects } from '../lib/mock';

interface ProjectState {
  projects: Project[];
  currentProject: Project | null;
  selectProject: (id: string) => void;
  clearCurrent: () => void;
  updateOverlay: (overlayId: string, patch: Partial<PhotoOverlay>) => void;
  updateRoom: (roomId: string, patch: Partial<Room>) => void;
}

export const useProjectStore = create<ProjectState>((set, get) => ({
  projects: mockProjects,
  currentProject: null,
  selectProject: (id) => {
    const p = get().projects.find(x => x.id === id) || null;
    set({ currentProject: p });
  },
  clearCurrent: () => set({ currentProject: null }),
  updateOverlay: (overlayId, patch) => {
    const cur = get().currentProject;
    if (!cur) return;
    set({ currentProject: { ...cur, overlays: cur.overlays.map(o => o.id === overlayId ? { ...o, ...patch } : o) } });
  },
  updateRoom: (roomId, patch) => {
    const cur = get().currentProject;
    if (!cur) return;
    set({ currentProject: { ...cur, rooms: cur.rooms.map(r => r.id === roomId ? { ...r, ...patch } : r) } });
  },
}));