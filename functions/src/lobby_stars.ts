export const LOBBY_MAX_STARS = 5;
export const LOBBY_ROOMS = [
  "main-lobby", "floor2-lobby", "floor3-lobby", "floor4-lobby", "floor5-lobby",
  "dorm", "teachers-office", "classroom-math", "classroom-english",
  "classroom-science", "classroom-korean", "classroom-history", "classroom-social",
] as const;
export type LobbyRoomId = typeof LOBBY_ROOMS[number];
export type LobbyStar = {slot: number; roomId: LobbyRoomId};

export function isLobbyRoom(room: unknown): room is LobbyRoomId {
  return typeof room === "string" && (LOBBY_ROOMS as readonly string[]).includes(room);
}

function validCycle(value: unknown, current: number): value is number {
  return typeof value === "number" && Number.isSafeInteger(value) &&
    value >= 0 && value <= current;
}

function readStar(value: unknown, current: number): LobbyStar | null {
  if (typeof value !== "object" || value === null) return null;
  const {slot, roomId} = value as Record<string, unknown>;
  return validCycle(slot, current) && isLobbyRoom(roomId) ? {slot, roomId} : null;
}

/** Preserve unclaimed stars. Skip cycles elapsed while full; never refill on pickup. */
export function advanceLobbyStars(
  state: Record<string, unknown> | undefined,
  current: number,
  supportsFloor5: boolean,
  random: () => number = Math.random,
): {lastCycle: number; stars: LobbyStar[]} {
  const stored = state && validCycle(state.lastCycle, current);
  const legacy = state && validCycle(state.activeHour, current);
  const last = stored ? state.lastCycle as number :
    legacy ? state.activeHour as number : current - 1;
  const old = legacy && readStar({slot: state.activeSlot, roomId: state.activeRoomId}, last);
  const starts: unknown[] = stored ? (Array.isArray(state.stars) ? state.stars : []) :
    old ? [old] : [];
  const stars: LobbyStar[] = [];
  for (const value of starts) {
    const star = readStar(value, last);
    if (star && stars.length < LOBBY_MAX_STARS &&
      !stars.some((item) => item.slot === star.slot)) stars.push(star);
  }
  const rooms = LOBBY_ROOMS.filter((room) => supportsFloor5 || room !== "floor5-lobby");
  for (let slot = last + 1; slot <= current && stars.length < LOBBY_MAX_STARS; slot++) {
    const available = rooms.filter((room) => !stars.some((star) => star.roomId === room));
    const roomId = available[Math.floor(random() * available.length)];
    stars.push({slot, roomId});
  }
  return {lastCycle: current, stars};
}

export function pickLobbyStar(
  stars: LobbyStar[], room: string, requested: number | null, current: number, legacy: boolean,
): LobbyStar | undefined {
  if (legacy) return stars.find((star) => star.slot === current && star.roomId !== "floor5-lobby");
  return stars.find((star) => star.slot === requested && star.roomId === room);
}
