export interface Category { id: string; name: string; }
export interface Location { id: string; name: string; }
export type Severity = 'LOW' | 'MEDIUM' | 'HIGH';
export type Status = 'OPEN' | 'IN_PROGRESS' | 'RESOLVED';
export interface Incident {
  id: string;
  title: string;
  categoryId: string;
  locationId: string;
  severity: Severity;
  status: Status;
  createdAt: string; // ISO string
  assigneeId: string | null;
  dueAt: string | null; // ISO string or null
  note: string | null;
}
