export interface Notification {
  id: string;
  type: 'INCIDENT_CREATED' | 'INCIDENT_ASSIGNED' | 'STATUS';
  toUserId: string;
  title: string;
  body?: string;
  createdAt: string; // ISO
  read: boolean;
}
