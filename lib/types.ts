export type BaguetteType = 'regular' | 'shadow' | 'floating';
export type NicheAnchor = 'left-wall' | 'nearest-wall' | 'manual';
export type NicheProfile = 'simple' | string;

export interface Niche {
  anchor: NicheAnchor;
  anchorWallId?: string;
  offsetStart: number;
  length: number;
  lengthSource: 'drawing' | 'default';
  profile: NicheProfile;
  profileSource: 'default' | 'drawing' | 'manual';
}

export interface Wall {
  id: string;
  length: number;
  baguetteType: BaguetteType;
  hasCurtain: boolean;
  niche?: Niche;
}

export interface ExtraWork {
  id: string;
  title: string;
  quantity: number;
  price: number;
}

export interface Room {
  id: string;
  name: string;
  ceilingType: 'matte' | 'glossy' | 'satin';
  walls: Wall[];
  angles: number;
  extraWorks: ExtraWork[];
}

export interface PhotoOverlay {
  id: string;
  kind: 'sofit' | 'chandelier' | 'curtain' | 'text' | 'niche' | 'other';
  x: number;
  y: number;
  width?: number;
  height?: number;
  value?: string;
  confidence: number;
}

export interface Project {
  id: string;
  title: string;
  address: string;
  phone: string;
  clientName: string;
  createdAt: string;
  rooms: Room[];
  photoUri?: string;
  overlays: PhotoOverlay[];
  comment?: string;
}

export type ElementKind =
  | 'baguette-regular'
  | 'baguette-shadow'
  | 'baguette-floating'
  | 'curtain'
  | 'niche'
  | 'sofit'
  | 'chandelier'
  | 'extra-work';

export interface LearnedPattern {
  id: string;
  sourceType: 'symbol' | 'text';
  pattern: string;
  elementKind: ElementKind;
  meta?: Record<string, string | number>;
  createdAt: string;
}