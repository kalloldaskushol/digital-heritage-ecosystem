import { bilingualIncludes } from '@/lib/i18n/translate';
// Static interface examples, never users, submitted applications or authorization policy.
export const pilotAreas = { Sylhet: ["Sylhet Sadar", "Jaintiapur"], Moulvibazar: ["Kulaura"] } as const;
export type PilotDistrict = keyof typeof pilotAreas;
export type ExampleScope = Readonly<{ district: PilotDistrict; upazila: string }>;
export const permissionChoices = ["Review contributions", "Maintain heritage records", "Review media", "Review verification", "Manage publication visibility", "Manage tags"] as const;
export type ExamplePermission = typeof permissionChoices[number];
export type ExampleAccess = "Active" | "Suspended";
export type RequestExample = Readonly<{ id: string; name: string; background: string; motivation: string; scope: ExampleScope; purpose: "ILLUSTRATIVE_ACCESS_REQUEST_ONLY" }>;
export type AdministratorExample = Readonly<{ id: string; name: string; scope: ExampleScope; permissions: readonly ExamplePermission[]; access: ExampleAccess; purpose: "ILLUSTRATIVE_ADMINISTRATOR_ONLY" }>;
export const accessRequestExamples: readonly RequestExample[] = [
  { id: "applicant-a", name: "Example Applicant A", background: "Local heritage enthusiast", motivation: "Interested in helping document local heritage.", scope: { district: "Sylhet", upazila: "Sylhet Sadar" }, purpose: "ILLUSTRATIVE_ACCESS_REQUEST_ONLY" },
  { id: "applicant-b", name: "Example Applicant B", background: "Community volunteer", motivation: "Interested in supporting community heritage contributions.", scope: { district: "Sylhet", upazila: "Jaintiapur" }, purpose: "ILLUSTRATIVE_ACCESS_REQUEST_ONLY" },
  { id: "applicant-c", name: "Example Applicant C", background: "Heritage researcher", motivation: "Interested in researching local heritage places.", scope: { district: "Moulvibazar", upazila: "Kulaura" }, purpose: "ILLUSTRATIVE_ACCESS_REQUEST_ONLY" },
];
export const administratorExamples: readonly AdministratorExample[] = accessRequestExamples.map((request, index) => ({ id: `administrator-${String.fromCharCode(97 + index)}`, name: `Example Administrator ${String.fromCharCode(65 + index)}`, scope: { ...request.scope }, permissions: ["Review contributions", "Maintain heritage records"], access: index === 2 ? "Suspended" : "Active", purpose: "ILLUSTRATIVE_ADMINISTRATOR_ONLY" }));
export const scopeLabel = (scope: ExampleScope) => `Sylhet Division · ${scope.district} District · ${scope.upazila}`;
export const requestHref = (id: string) => `/super-admin/requests/${encodeURIComponent(id)}`;
export const administratorHref = (id: string) => `/super-admin/administrators/${encodeURIComponent(id)}`;
export const findRequestExample = (id: string) => accessRequestExamples.find((entry) => entry.id === id);
export const findAdministratorExample = (id: string) => administratorExamples.find((entry) => entry.id === id);
export type AccessFilters = { search: string; district: "All" | PilotDistrict };
export function filterAccessExamples<T extends RequestExample | AdministratorExample>(entries: readonly T[], filters: AccessFilters): readonly T[] {
  const query = filters.search.trim().toLocaleLowerCase();
  return entries.filter((entry) => (filters.district === "All" || entry.scope.district === filters.district) && (!query || [entry.name, scopeLabel(entry.scope), ...("background" in entry ? [entry.background, entry.motivation] : [entry.access])].some((value) => bilingualIncludes(value, query))));
}
export type AccessFields = { district: PilotDistrict | ""; upazila: string; permissions: ExamplePermission[]; access: ExampleAccess; notes: string };
export type RequestFields = AccessFields & { decision: "" | "approve" | "reject" };
export const emptyRequestFields = (): RequestFields => ({ decision: "", district: "", upazila: "", permissions: [], access: "Active", notes: "" });
export const administratorFields = (entry: AdministratorExample): AccessFields => ({ ...entry.scope, permissions: [...entry.permissions], access: entry.access, notes: "" });
export type AccessErrors = Partial<Record<"decision" | "district" | "upazila" | "permissions" | "access", string>>;
export function validateScope(fields: AccessFields): AccessErrors {
  if (!Object.hasOwn(pilotAreas, fields.district)) return { district: "Choose a pilot district." };
  return (pilotAreas[fields.district as PilotDistrict] as readonly string[]).includes(fields.upazila) ? {} : { upazila: "Choose an upazila within the selected district." };
}
export function accessErrors(fields: AccessFields): AccessErrors {
  return { ...validateScope(fields), ...(!fields.permissions.every((value) => permissionChoices.includes(value)) ? { permissions: "Choose only the listed example permissions." } : {}), ...(!["Active", "Suspended"].includes(fields.access) ? { access: "Choose an example access status." } : {}) };
}
export function requestErrors(fields: RequestFields): AccessErrors {
  if (fields.decision === "reject") return {};
  if (fields.decision !== "approve") return { decision: "Choose a proposed decision." };
  return accessErrors(fields);
}
export function changeDistrict<T extends AccessFields>(fields: T, district: PilotDistrict | ""): T {
  const compatible = district && (pilotAreas[district] as readonly string[]).includes(fields.upazila);
  return { ...fields, district, upazila: compatible ? fields.upazila : "" };
}
export type AccessChange = Readonly<{ field: "scope" | "permissions" | "access"; label: string; current: string; proposed: string }>;
export function administratorChanges(entry: AdministratorExample, fields: AccessFields): readonly AccessChange[] {
  const changes: AccessChange[] = [];
  if (fields.district !== entry.scope.district || fields.upazila !== entry.scope.upazila) changes.push({ field: "scope", label: "Geographic scope", current: scopeLabel(entry.scope), proposed: scopeLabel({ district: fields.district as PilotDistrict, upazila: fields.upazila }) });
  const selected = permissionChoices.filter((permission) => fields.permissions.includes(permission));
  const baseline = permissionChoices.filter((permission) => entry.permissions.includes(permission));
  if (JSON.stringify(selected) !== JSON.stringify(baseline)) changes.push({ field: "permissions", label: "Permissions", current: baseline.join("\n") || "None selected", proposed: selected.join("\n") || "None selected" });
  if (fields.access !== entry.access) changes.push({ field: "access", label: "Access status", current: entry.access, proposed: fields.access });
  return changes;
}
export type AccessPreview = Readonly<{ kind: "request"; name: string; decision: "approve" | "reject"; scope?: ExampleScope; permissions?: readonly ExamplePermission[]; notes: string; purpose: "LOCAL_ACCESS_PREVIEW_ONLY" }> | Readonly<{ kind: "administrator"; name: string; changes: readonly AccessChange[]; added: readonly ExamplePermission[]; removed: readonly ExamplePermission[]; notes: string; purpose: "LOCAL_ACCESS_PREVIEW_ONLY" }>;
export function createRequestPreview(entry: RequestExample, fields: RequestFields): AccessPreview {
  if (Object.keys(requestErrors(fields)).length) throw new Error("An explicit valid proposal is required.");
  return { kind: "request", name: entry.name, decision: fields.decision as "approve" | "reject", ...(fields.decision === "approve" ? { scope: { district: fields.district as PilotDistrict, upazila: fields.upazila }, permissions: permissionChoices.filter((value) => fields.permissions.includes(value)) } : {}), notes: fields.notes, purpose: "LOCAL_ACCESS_PREVIEW_ONLY" };
}
export function createAdministratorPreview(entry: AdministratorExample, fields: AccessFields): AccessPreview {
  if (Object.keys(accessErrors(fields)).length) throw new Error("A valid pilot scope is required.");
  const changes = administratorChanges(entry, fields);
  if (!changes.length) throw new Error("No changes to preview.");
  return { kind: "administrator", name: entry.name, changes, added: permissionChoices.filter((value) => fields.permissions.includes(value) && !entry.permissions.includes(value)), removed: permissionChoices.filter((value) => entry.permissions.includes(value) && !fields.permissions.includes(value)), notes: fields.notes, purpose: "LOCAL_ACCESS_PREVIEW_ONLY" };
}
