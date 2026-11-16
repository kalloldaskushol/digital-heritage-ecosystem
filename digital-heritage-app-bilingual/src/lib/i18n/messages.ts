import bengali from './bn.json';

export const bn = bengali;
export type MessageKey = keyof typeof bengali;
export const en = Object.fromEntries(Object.keys(bengali).map((key) => [key, key])) as Record<MessageKey, string>;
