import { bn, type MessageKey } from './messages';

export type Locale = 'en' | 'bn';
export type TranslationValues = Readonly<Record<string, string | number>>;
const catalog: Readonly<Record<string, string>> = bn;
const normalize = (value: string) => value.replace(/\s+/g, ' ').trim();
const patterns = Object.entries(bn).filter(([key]) => /\{\d+\}/.test(key)).map(([key, value]) => {
  const parts = key.split(/(\{\d+\})/);
  const names: string[] = [];
  const expression = parts.map((part) => {
    if (/^\{\d+\}$/.test(part)) { names.push(part); return '(.*?)'; }
    return part.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  }).join('');
  return { regex: new RegExp(`^${expression}$`, 's'), names, value };
});

/** Display-only translation. Never use this to rewrite identifiers or stored values. */
export function translateText(value: string, locale: Locale): string {
  if (locale === 'en' || !value || !/[A-Za-z]/.test(value)) return value;
  const key = normalize(value);
  let translated = catalog[key];
  if (!translated) {
    for (const pattern of patterns) {
      const match = key.match(pattern.regex);
      if (match) {
        translated = pattern.value;
        pattern.names.forEach((name, index) => { translated = translated.replaceAll(name, translateText(match[index + 1], locale)); });
        break;
      }
    }
  }
  if (!translated) {
    // Compound display labels and multiline permission lists retain their separators.
    for (const separator of ['\n', ' / ', ' · ', ' • ', ' | ']) {
      if (value.includes(separator)) return value.split(separator).map((part) => translateText(part, locale)).join(separator);
    }
    return value;
  }
  const leading = value.match(/^\s*/)?.[0] ?? '';
  const trailing = value.match(/\s*$/)?.[0] ?? '';
  return leading + translated + trailing;
}

export function t(key: MessageKey, locale: Locale, values: TranslationValues = {}): string {
  return Object.entries(values).reduce((text, [name, value]) => text.replaceAll(`{${name}}`, String(value)), locale === 'bn' ? bn[key] : key);
}

/** Search is bilingual even when the current interface is English. */
export function bilingualIncludes(value: unknown, query: string): boolean {
  if (typeof value !== 'string') return false;
  const normalized = query.trim().toLocaleLowerCase();
  return value.toLocaleLowerCase().includes(normalized) || translateText(value, 'bn').toLocaleLowerCase().includes(normalized);
}
