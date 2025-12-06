// src/app/layouts/shell.component.ts
import { AfterViewInit, Component, OnDestroy, OnInit, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RouterOutlet, RouterLink, Router } from '@angular/router';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { RealtimeService } from '../core/realtime.service';

declare const $: any;

type Role = 'ADMIN' | 'MANAGER' | 'STAFF' | 'EMPLOYEE' | 'OPERATOR';
const API_BASE = 'http://localhost:8080/v1';
const AUTH_TOKEN_KEY = 'access_token';

@Component({
  selector: 'app-shell',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterOutlet, RouterLink],
  templateUrl: './shell.component.html'
})
export class ShellComponent implements OnInit, AfterViewInit, OnDestroy {
  private _role = signal<Role>('EMPLOYEE');
  get roleValue(): Role { return this._role(); }

  userName = '';
  unreadCount = 0;

  private refreshTimer?: any;

  constructor(
    private router: Router,
    private http: HttpClient,
    private rt: RealtimeService
  ) {}

  ngOnInit() {
    const token = localStorage.getItem(AUTH_TOKEN_KEY);
    if (!token) { this.router.navigateByUrl('/login'); return; }

    // 1) load thông tin + count ban đầu
    this.loadUserInfo();
    this.fetchUnreadCount();

    // 2) Kết nối WS & subscribe 2 kênh:
    //    - item mới: /user/queue/notifications
    //    - tổng unread: /user/queue/notifications-count
    this.rt.connect(() => localStorage.getItem(AUTH_TOKEN_KEY) || '', () => { /* ignore default */ });

    setTimeout(() => {
      // item mới -> +1
      this.rt.subscribeTopic('/user/queue/notifications', (m: any) => {
        if (!m) return;
        if (m.type === 'NOTI_NEW') {
          this.unreadCount++;
        } else if (m.type === 'NOTI_PATCHED') {
          // optional: có thể tự điều chỉnh theo id nếu muốn
        }
      });
      // tổng unread -> set
      this.rt.subscribeTopic('/user/queue/notifications-count', (m: any) => {
        if (m && typeof m.unread === 'number') this.unreadCount = m.unread;
      });
    }, 200);

    // (tuỳ chọn) fallback refresh mỗi 30s
    this.refreshTimer = setInterval(() => this.fetchUnreadCount(), 30000);
  }

  ngOnDestroy(): void {
    if (this.refreshTimer) { clearInterval(this.refreshTimer); this.refreshTimer = undefined; }
    this.rt.disconnect();
  }

  private loadUserInfo() {
    const token = localStorage.getItem(AUTH_TOKEN_KEY) || '';
    this.http.get<any>(`${API_BASE}/auth/me`, {
      headers: new HttpHeaders(token ? { Authorization: `Bearer ${token}` } : {})
    }).subscribe({
      next: res => {
        this._role.set((res.roleCode as Role) ?? 'EMPLOYEE');
        this.userName = res.fullName ?? res.email ?? 'Người dùng';
      },
      error: _ => this.router.navigateByUrl('/login')
    });
  }

  private fetchUnreadCount() {
    const token = localStorage.getItem(AUTH_TOKEN_KEY) || '';
    this.http.get<{ unread: number }>(`${API_BASE}/notifications/count-unread`, {
      headers: new HttpHeaders(token ? { Authorization: `Bearer ${token}` } : {})
    }).subscribe({
      next: res => this.unreadCount = res?.unread ?? 0
    });
  }

  logout() {
    try { localStorage.removeItem(AUTH_TOKEN_KEY); } catch {}
    if (this.refreshTimer) { clearInterval(this.refreshTimer); this.refreshTimer = undefined; }
    this.rt.disconnect();
    this.router.navigateByUrl('/login');
  }

  roleName(r: Role) {
    return ({
      ADMIN: 'Quản trị viên',
      MANAGER: 'Quản lý',
      STAFF: 'Nhân viên',
      EMPLOYEE: 'Nhân viên',
      OPERATOR: 'Bộ phận xử lý'
    } as const)[r] ?? 'Người dùng';
  }

  ngAfterViewInit(): void {
    try {
      if ($?.fn?.overlayScrollbars) {
        $('.sidebar').overlayScrollbars({});
      }
    } catch {}
  }
}