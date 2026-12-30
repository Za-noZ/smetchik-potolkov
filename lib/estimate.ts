import { Room, Wall } from './types';

export interface EstimateLine {
  title: string;
  unit: string;
  quantity: number;
  price: number;
  total: number;
}

const PRICES = {
  ceilingPerSqm: 650,
  shadowBaguettePerM: 350,
  floatingBaguettePerM: 420,
  anglePrice: 150,
  nicheProfilePerM: 500,
};

export function calcWall(wall: Wall) {
  const total = wall.length;
  const niche = wall.hasCurtain && wall.niche ? wall.niche : null;
  let outsideLength = total;
  let insideLength = 0;

  if (niche) {
    const start = Math.max(0, Math.min(niche.offsetStart, total));
    const end = Math.max(start, Math.min(niche.offsetStart + niche.length, total));
    insideLength = end - start;
    outsideLength = total - insideLength;
  }

  let shadowM = 0, floatingM = 0;
  if (wall.baguetteType === 'shadow') shadowM = outsideLength;
  else if (wall.baguetteType === 'floating') floatingM = outsideLength;

  const nicheProfile =
    niche && niche.profile !== 'simple'
      ? { title: `рофиль ниши: ${niche.profile}`, length: insideLength }
      : null;

  return {
    total, insideNiche: insideLength, outsideNiche: outsideLength,
    galtelOutside: outsideLength, shadowM, floatingM,
    baseBaguetteM: total, rubberM: total, nicheProfile,
  };
}

export function calcRoomEstimate(room: Room): EstimateLine[] {
  const lines: EstimateLine[] = [];
  const perimeter = room.walls.reduce((s, w) => s + w.length, 0);
  const area = perimeter * 2.5;
  lines.push({
    title: `олотно (${room.ceilingType})`, unit: 'м²', quantity: area,
    price: PRICES.ceilingPerSqm, total: area * PRICES.ceilingPerSqm,
  });

  let shadowM = 0, floatingM = 0;
  const profileLines: EstimateLine[] = [];
  for (const w of room.walls) {
    const c = calcWall(w);
    if (w.baguetteType === 'shadow') shadowM += c.shadowM;
    else if (w.baguetteType === 'floating') floatingM += c.floatingM;
    if (c.nicheProfile) profileLines.push({
      title: c.nicheProfile.title, unit: 'м', quantity: c.nicheProfile.length,
      price: PRICES.nicheProfilePerM, total: c.nicheProfile.length * PRICES.nicheProfilePerM,
    });
  }

  if (shadowM > 0) lines.push({
    title: 'агет теневой (монтаж)', unit: 'м', quantity: shadowM,
    price: PRICES.shadowBaguettePerM, total: shadowM * PRICES.shadowBaguettePerM,
  });
  if (floatingM > 0) lines.push({
    title: 'агет парящий (монтаж)', unit: 'м', quantity: floatingM,
    price: PRICES.floatingBaguettePerM, total: floatingM * PRICES.floatingBaguettePerM,
  });
  lines.push(...profileLines);

  if (room.angles > 0) lines.push({
    title: 'глы (стыки)', unit: 'шт', quantity: room.angles,
    price: PRICES.anglePrice, total: room.angles * PRICES.anglePrice,
  });

  for (const e of room.extraWorks) lines.push({
    title: `оп. услуга: ${e.title}`, unit: 'шт', quantity: e.quantity,
    price: e.price, total: e.quantity * e.price,
  });

  return lines;
}

export function calcProjectEstimate(rooms: Room[]): EstimateLine[] {
  return rooms.flatMap(calcRoomEstimate);
}

export function calcTotal(lines: EstimateLine[]): number {
  return lines.reduce((s, l) => s + l.total, 0);
}