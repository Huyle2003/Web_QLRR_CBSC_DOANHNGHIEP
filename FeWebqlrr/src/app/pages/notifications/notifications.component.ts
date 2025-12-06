// src/app/pages/notifications/notifications.component.ts
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { RouterModule } from '@angular/router'; 

const API = 'http://localhost:8080/v1';

interface NotificationItem {
  id: number;
  title: string;
  body: string;
  type: string;
  read: boolean;
  createdAt: string;
  payload?: {
    incidentId?: number;
    incidentCode?: string;
    title?: string;
    severity?: string;
    reporterId?: number;
    reporterName?: string;
  };
}



@Component({
  standalone: true,
  selector: 'app-notifications',
  imports: [CommonModule,RouterModule],
  templateUrl: './notifications.component.html'
})
export class NotificationsComponent implements OnInit {
  loading = true;
  meId: number | null = null;
  meName = '';
  meRole = ''; // vai trò người dùng hiện tại
  notifications: NotificationItem[] = [];

  constructor(private http: HttpClient) {}

  ngOnInit(): void {
    this.loadMeAndData();
  }
  translateType(type: string): string {
  switch (type) {
    case 'INCIDENT_CREATED':
      return 'Sự cố mới được tạo';
    case 'INCIDENT_UPDATED':
      return 'Sự cố được cập nhật hoặc có bình luận mới';
    case 'INCIDENT_ASSIGNED':
      return 'Sự cố được phân công';
    case 'INCIDENT_RESOLVED':
      return 'Sự cố đã được xử lý xong';
    case 'INCIDENT_CLOSED':
      return 'Sự cố đã được đóng';
    case 'INCIDENT_REJECTED':
      return 'Sự cố bị từ chối';
    default:
      return 'Thông báo hệ thống';
  }
}




  private authHeaders() {
    const token = localStorage.getItem('access_token') || '';
    return new HttpHeaders(token ? { Authorization: `Bearer ${token}` } : {});
  }

  /** Lấy user hiện tại + thông báo */
  private loadMeAndData() {
    const headers = this.authHeaders();
    this.http.get<any>(`${API}/auth/me`, { headers }).subscribe({
      next: me => {
        this.meId = Number(me.id);
        this.meName = me.fullName ?? me.email ?? `User #${me.id}`;
         this.meRole = me.role?.code ?? '';
        this.loadNotifications();
      },
      error: err => {
        console.error('Không lấy được thông tin user:', err);
        this.loading = false;
      }
    });
  }

  private loadNotifications() {
  if (!this.meId) { this.loading = false; return; }
  const headers = this.authHeaders();

  this.http.get<any[]>(`${API}/notifications/me`, { headers }).subscribe({
   next: list => {
  let notifications = (list || []).map(n => {
    const p = n.payload || {};
    let title = '';
    let body = '';

    switch (n.type) {
      case 'INCIDENT_CREATED':
        title = `🆕 Sự cố mới: ${p.title || 'Chưa có tiêu đề'}`;
        body = `Mã: ${p.incidentCode || '?'} • Người báo: ${p.reporterName || 'Ẩn danh'}`;
        break;

      case 'INCIDENT_ASSIGNED_DEPT':
      title = `🏢 Sự cố đã được chuyển cho bộ phận xử lý`;
      body = `Quản lý đã chuyển sự cố đến bộ phận phụ trách. Mã: ${p.incidentCode || '?'} (${p.title || ''})`;
      break;

      case 'INCIDENT_ASSIGNED_OPERATOR':
      title = `👷 Sự cố đã được giao cho người xử lý`;
      body = `Bộ phận đã phân công người xử lý. Mã: ${p.incidentCode || '?'} (${p.title || ''})`;
      break;


      case 'INCIDENT_UPDATED':
        title = `✏️ Sự cố được cập nhật`;
        body = `Trạng thái: ${p.status || 'Đang xử lý'} • Mã: ${p.incidentCode || '?'}`;
        break;

      case 'INCIDENT_RESOLVED':
        title = `✅ Sự cố đã được xử lý`;
        body = `Mã: ${p.incidentCode || '?'} • ${p.title || ''}`;
        break;

      case 'INCIDENT_REJECTED':
        title = `❌ Sự cố bị từ chối`;
        body = `Mã: ${p.incidentCode || '?'} • ${p.title || ''}`;
        break;

      case 'INCIDENT_CLOSED':
        title = `🔒 Sự cố đã được đóng`;
        body = `Mã: ${p.incidentCode || '?'} • ${p.title || ''}`;
        break;

      default:
        title = `🔔 Thông báo hệ thống`;
        body = p.message || 'Cập nhật mới trong hệ thống';
    }

    return {
      id: n.id,
      type: n.type,
      read: n.read,
      createdAt: n.createdAt,
      payload: p,
      title,
      body,
    } as NotificationItem;
  });

  // ✅ Lọc thông báo nếu user là STAFF
 if (this.meRole === 'STAFF') {
  notifications = notifications.filter(n =>
    ['INCIDENT_REJECTED', 'INCIDENT_ASSIGNED_DEPT', 'INCIDENT_ASSIGNED_OPERATOR', 'INCIDENT_RESOLVED'].includes(n.type)
  );
}

  this.notifications = notifications.sort((a, b) =>
    b.createdAt.localeCompare(a.createdAt)
  );

  this.loading = false;
},

    error: err => {
      console.error('Không lấy được thông báo:', err);
      this.loading = false;
    }
  });
}


  /** Đánh dấu 1 thông báo đọc/không đọc (toggle) */
  toggleRead(n: NotificationItem) {
    const headers = this.authHeaders();
    const newRead = !n.read;
    // PATCH /v1/notifications/:id body { read: boolean }
    this.http.patch(`${API}/notifications/${n.id}`, { read: newRead }, { headers }).subscribe({
      next: () => n.read = newRead,
      error: err => console.error('Không cập nhật trạng thái đọc:', err)
    });
  }

  /** Đánh dấu tất cả đã đọc */
  markAll() {
    if (!this.meId) return;
    const headers = this.authHeaders();

    // Ưu tiên endpoint mark-all-read; nếu không có, gọi tuần tự từng thông báo
    this.http.post(`${API}/notifications/mark-all-read`, {}, { headers }).subscribe({
      next: () => this.notifications.forEach(n => n.read = true),
      error: _ => {
        // fallback: gọi PATCH từng cái (ít đẹp nhưng chắc chắn)
        const calls = this.notifications.filter(n => !n.read);
        calls.forEach(n => {
          this.http.patch(`${API}/notifications/${n.id}`, { read: true }, { headers })
            .subscribe({ next: () => n.read = true });
        });
      }
    });
  }

  get myNotifications() {
    return this.notifications;
  }
}
