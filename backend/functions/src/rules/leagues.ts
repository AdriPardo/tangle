/**
 * Weekly leagues: groups of up to [GROUP_SIZE] players in the same division.
 * League points are the sum of the scores of the week's rounds.
 */

export const DIVISIONS = [
  'bronze',
  'silver',
  'gold',
  'sapphire',
  'ruby',
  'diamond',
] as const;

export const TOP_DIVISION = DIVISIONS.length - 1;
export const GROUP_SIZE = 30;

export type Outcome = 'up' | 'stay' | 'down';

export interface Member {
  uid: string;
  points: number;
  /** Milliseconds when the member last scored. Earlier wins a tie. */
  updatedAt: number;
}

export interface Placement {
  uid: string;
  rank: number;
  points: number;
  outcome: Outcome;
  division: number;
  nextDivision: number;
  rewardCoins: number;
}

export function clampDivision(value: unknown): number {
  if (typeof value !== 'number' || !Number.isInteger(value)) {
    return 0;
  }
  return Math.min(Math.max(value, 0), TOP_DIVISION);
}

/** How many of a group of [size] move up from [division]. */
export function promotedCount(size: number, division: number): number {
  if (division >= TOP_DIVISION || size < 2) {
    return 0;
  }
  return Math.max(1, Math.floor(size / 5));
}

/** How many of a group of [size] move down from [division]. */
export function demotedCount(size: number, division: number): number {
  if (division <= 0 || size < 10) {
    return 0;
  }
  return Math.floor(size / 6);
}

/** Coins for finishing [rank] (1-based) in [division]. Higher divisions pay more. */
export function rewardFor(rank: number, division: number, outcome: Outcome): number {
  let base = 0;
  if (rank === 1) base = 400;
  else if (rank === 2) base = 300;
  else if (rank === 3) base = 200;
  else if (rank <= 10) base = 80;
  else base = 30;
  if (outcome === 'up') base += 150;
  const scaled = base * (1 + division * 0.5);
  return Math.round(scaled / 10) * 10;
}

/** Final standings of one group. */
export function settleGroup(members: Member[], division: number): Placement[] {
  const ranked = [...members]
    .filter((m) => m.points > 0)
    .sort((a, b) => b.points - a.points || a.updatedAt - b.updatedAt);
  const size = ranked.length;
  const up = promotedCount(size, division);
  const down = demotedCount(size, division);
  return ranked.map((member, index) => {
    const rank = index + 1;
    let outcome: Outcome = 'stay';
    if (rank <= up) outcome = 'up';
    else if (rank > size - down) outcome = 'down';
    const nextDivision =
      outcome === 'up' ? division + 1 : outcome === 'down' ? division - 1 : division;
    return {
      uid: member.uid,
      rank,
      points: member.points,
      outcome,
      division,
      nextDivision,
      rewardCoins: rewardFor(rank, division, outcome),
    };
  });
}
