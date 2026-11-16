import { cultureVaultRecords, foodVaultRecords, highlightRecords, nearbyRecords, placeVaultRecords, prithimpashaMonumentRecord, shahJalalMonumentRecord, aliAmjadKeaneBridgeRecord, irabatiPanthashalaRecord, sylhetiDhamailRecord } from '@/lib/heritage-data';
import { accessRequestExamples, administratorExamples } from '@/lib/super-admin-preview';
import { translateText, type Locale } from './translate';

/** Display projections keyed by stable IDs; canonical fixtures and storage stay unchanged. */
const fixtures = [...highlightRecords, ...nearbyRecords, ...placeVaultRecords, ...foodVaultRecords, ...cultureVaultRecords,
  prithimpashaMonumentRecord, shahJalalMonumentRecord, aliAmjadKeaneBridgeRecord, irabatiPanthashalaRecord, sylhetiDhamailRecord,
  ...accessRequestExamples, ...administratorExamples];
const immutableFields = new Set(['id','registryId','coordinateValue','coordinates','src','href','url','sourceUrl','licenseUrl','licenseName','creator','rightsStatus','verificationStatus','googlePlaceId','purpose']);
function project(value: unknown, locale: Locale, key = ''): unknown {
  if (immutableFields.has(key)) return value;
  if (typeof value === 'string') return translateText(value, locale);
  if (Array.isArray(value)) return value.map((item) => project(item, locale));
  if (value && typeof value === 'object') return Object.fromEntries(Object.entries(value).map(([name,item]) => [name, project(item,locale,name)]));
  return value;
}
export const heritageContentById = Object.fromEntries(fixtures.map((record) => [record.id, { en: record, bn: project(record,'bn') as typeof record }]));
export function getLocalizedHeritageContent(id: string, locale: Locale) { return heritageContentById[id]?.[locale]; }
