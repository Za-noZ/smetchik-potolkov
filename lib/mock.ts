import { Project } from './types';

export const mockProjects: Project[] = [
  {
    id: '1',
    title: 'вартира на енина 15',
    address: 'ул. енина, 15, кв. 42',
    phone: '+7 900 123-45-67',
    clientName: 'ван етров',
    createdAt: new Date().toISOString(),
    photoUri: 'https://placehold.co/800x600/png',
    overlays: [
      { id: 'o1', kind: 'sofit', x: 0.2, y: 0.3, confidence: 0.95, value: '4' },
      { id: 'o2', kind: 'chandelier', x: 0.5, y: 0.5, confidence: 0.9, value: '1' },
      { id: 'o3', kind: 'curtain', x: 0.8, y: 0.2, confidence: 0.8, value: '3.2' },
    ],
    rooms: [
      {
        id: 'r1', name: 'остиная', ceilingType: 'matte', angles: 4, extraWorks: [],
        walls: [
          {
            id: 'w1', length: 4, baguetteType: 'shadow', hasCurtain: true,
            niche: {
              anchor: 'left-wall', offsetStart: 0, length: 4,
              lengthSource: 'default', profile: 'simple', profileSource: 'default',
            },
          },
          { id: 'w2', length: 3, baguetteType: 'regular', hasCurtain: false },
          { id: 'w3', length: 4, baguetteType: 'floating', hasCurtain: false },
          { id: 'w4', length: 3, baguetteType: 'regular', hasCurtain: false },
        ],
      },
    ],
  },
];