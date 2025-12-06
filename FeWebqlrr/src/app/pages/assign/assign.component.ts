import { Component, OnInit, OnDestroy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router, RouterLink } from '@angular/router';
import { HttpClient, HttpHeaders, HttpParams } from '@angular/common/http';
import { forkJoin, of, Subscription, interval } from 'rxjs';
import { catchError, switchMap } from 'rxjs/operators';
import { SeverityBadgeComponent } from '../../shared/severity-badge.component';
import { StatusBadgeComponent } from '../../shared/status-badge.component';
import { RealtimeService } from '../../core/realtime.service';
import Swal from 'sweetalert2';

type Severity = 'LOW' | 'MEDIUM' | 'HIGH';
type Status   = 'NEW' | 'ASSIGNED_TO_DEPT' | 'AWAITING_ACCEPTANCE' | 'IN_PROGRESS' | 'RESOLVED' | 'CLOSED' | 'REJECTED';

interface IncidentItem {
  id: number;
  incidentCode: string;
  title: string;
  severity: Severity;
  status: Status;
  categoryId: number | null;
  locationId: number | null;
  createdAt: string;
}

interface OperatorUser {
  id: number;
  fullName?: string;
  email?: string;
  role?: { code: string; name?: string };
}

interface MeResponse {
  id: number;
  username: string;
  fullName: string;
  email: string;
  roleCode: string | null;
  departmentId: number | null;
  departmentName: string | null;
}

interface DeptAssignSlim {
  incidentId: number;
  departmentId: number;
  departmentName?: string;
  assignedAt?: string;
}

const API = 'http://localhost:8080/v1';

@Component({
  standalone: true,
  selector: 'app-assign',
  imports: [CommonModule, FormsModule, RouterLink, SeverityBadgeComponent, StatusBadgeComponent],
  templateUrl: './assign.component.html'
})
export class AssignComponent implements OnInit, OnDestroy {
  loading = true;

  incidents: IncidentItem[] = [];
  displayIncidents: IncidentItem[] = [];

  operators: OperatorUser[] = [];
  form: Record<number, { assigneeId: number | null; dueAt: string; note: string }> = {};

  me: MeResponse | null = null;
  closingIds = new Set<number>();

  // cảnh báo
  currentDeptId: number | null = null;
  alertMinutes: number = 1;
  pollMs: number = 20000;
  overdueIds = new Set<number>();
  private pollSub?: Subscription;

  // highlight dòng mới giao
  flashing = new Set<number>();

  // đánh dấu đã kết nối ws
  private wsReady = false;

  constructor(
    private http: HttpClient,
    private rt: RealtimeService,
    private router: Router
  ) {}
ngOnInit(): void {
    const headers = this.authHeaders();

    const me$ = this.http.get<MeResponse>(`${API}/auth/me`, { headers })
      .pipe(catchError(err => { console.error('Lỗi /auth/me:', err); return of(null as any); }));

    const inc$ = this.http.get<IncidentItem[]>(`${API}/incidents`, { headers })
      .pipe(catchError(err => { console.error('Lỗi /incidents:', err); return of([] as IncidentItem[]); }));

    const ops$ = this.http.get<OperatorUser[]>(`${API}/catalog/operators`, { headers })
      .pipe(catchError(() => of([] as OperatorUser[])));

    forkJoin({ me: me$, incs: inc$, ops: ops$ }).subscribe({
      next: async ({ me, incs, ops }) => {
        this.me = me;
        this.incidents = incs;
        this.operators = ops;

        // init form
        this.incidents.forEach(i => {
          this.form[i.id] = { assigneeId: null, dueAt: '', note: '' };
        });

        await this.filterIncidentsByDepartment();

        // ===== Realtime =====
        if (this.me?.departmentId) {
          this.rt.connect(() => localStorage.getItem('access_token') || '', () => {});
          this.wsReady = true;

          const deptTopicAssign = `/topic/departments/${this.me.departmentId}/assignments`;
          setTimeout(() => this.rt.subscribeTopic(deptTopicAssign, (msg: any) => this.onDeptRealtimeAssign(msg)), 200);

          const deptTopicAlerts = `/topic/departments/${this.me.departmentId}/alerts`;
          setTimeout(() => this.rt.subscribeTopic(deptTopicAlerts, (msg: any) => this.onDeptRealtimeAlert(msg)), 250);
        }

        // polling fallback
        if (this.me?.departmentId) {
          this.currentDeptId = this.me.departmentId;
          this.startPollingAlerts();
        }

        this.loading = false;
      },
      error: err => {
        console.error('Lỗi load dữ liệu tổng:', err);
        this.loading = false;
      }
    });
  }
  ngOnDestroy(): void {
    this.pollSub?.unsubscribe();
  }

  /** Nhận message realtime khi sự cố được giao cho phòng ban */
  private onDeptRealtimeAssign(msg: any) {
    if (!msg || msg.type !== 'INCIDENT_ASSIGNED_TO_DEPT' || !msg.data) return;

    const d = msg.data as {
      incidentId: number;
      incidentCode: string;
      title: string;
      severity: Severity;
      status: Status;
      departmentId: number;
      department?: string;
      createdAt?: string;
      categoryId?: number | null;
      locationId?: number | null;
    };

    if (!this.me?.departmentId || d.departmentId !== this.me.departmentId) return;

    const existed = this.incidents.find(x => x.id === d.incidentId);
    if (!existed) {
      const item: IncidentItem = {
        id: d.incidentId,
        incidentCode: d.incidentCode,
        title: d.title,
        severity: d.severity,
        status: d.status ?? 'ASSIGNED_TO_DEPT',
        categoryId: d.categoryId ?? null,
        locationId: d.locationId ?? null,
        createdAt: d.createdAt ?? new Date().toISOString()
      };
      this.incidents.unshift(item);
    } else {
      existed.status = d.status ?? 'ASSIGNED_TO_DEPT';
    }

    // lọc + sắp xếp
    this.filterIncidentsByDepartment().then(() => this.sortIncidents());

    // highlight dòng
    this.flashing.add(d.incidentId);
    setTimeout(() => this.flashing.delete(d.incidentId), 6000);

    // popup
    Swal.fire({
      title: '📥 Sự cố mới được giao!',
      html: `
        <div style="text-align:left">
          <div><b>Mã:</b> ${d.incidentCode}</div>
          <div><b>Tiêu đề:</b> ${this.escapeHtml(d.title)}</div>
          <div><b>Mức độ:</b> <span style="font-weight:700">${d.severity}</span></div>
          ${d.department ? `<div><b>Bộ phận:</b> ${this.escapeHtml(d.department)}</div>` : ''}
        </div>
      `,
      icon: 'info',
      showCancelButton: true,
      confirmButtonText: 'Xem chi tiết',
      cancelButtonText: 'Đóng',
      confirmButtonColor: '#0d6efd',
      allowOutsideClick: true
    }).then(res => {
      if (res.isConfirmed) {
        this.router.navigate(['/incident', d.incidentId]);
      }
    });
  }

  /** Nhận message realtime cảnh báo quá hạn nhận việc */
  private onDeptRealtimeAlert(msg: any) {
    if (!msg || !msg.type || !msg.data) return;

    // Hỗ trợ 3 dạng:
    // 1) ALERT_SNAPSHOT { ids: number[] }  → replace toàn bộ set
    // 2) ALERT_ADD     { incidentId }      → add vào set
    // 3) ALERT_REMOVE  { incidentId }      → remove khỏi set
    if (msg.type === 'ALERT_SNAPSHOT') {
      const ids: number[] = Array.isArray(msg.data?.ids) ? msg.data.ids : [];
      this.overdueIds = new Set(ids);
      if (ids.length > 0) {
        this.toastWarn(`Có ${ids.length} sự cố chưa được nhận việc > ${this.alertMinutes} phút.`);
      }
      return;
    }

    if (msg.type === 'ALERT_ADD') {
      const id = Number(msg.data?.incidentId);
      if (!Number.isNaN(id)) {
        this.overdueIds.add(id);
        const inc = this.displayIncidents.find(x => x.id === id);
        const code = inc?.incidentCode ? ` (${inc.incidentCode})` : '';
        this.toastWarn(`Sự cố${code} chưa được nhận việc > ${this.alertMinutes} phút.`);
      }
      return;
    }

    if (msg.type === 'ALERT_REMOVE') {
      const id = Number(msg.data?.incidentId);
      if (!Number.isNaN(id)) this.overdueIds.delete(id);
      return;
    }
  }

  private toastWarn(text: string) {
    Swal.fire({
      toast: true,
      icon: 'warning',
      title: text,
      position: 'top-end',
      timer: 3500,
      showConfirmButton: false
    });
  }

  // ===== Lọc theo phòng ban (FE) =====
  private async filterIncidentsByDepartment(): Promise<void> {
    const role = (this.me?.roleCode || '').toUpperCase();
    if (role === 'ADMIN' || role === 'MANAGER') {
      this.displayIncidents = [...this.incidents];
      this.sortIncidents();
      return;
    }

    const deptId = this.me?.departmentId;
    if (!deptId) {
      this.displayIncidents = [];
      return;
    }

    const latestMap = await this.fetchLatestDeptByIncident(this.incidents.map(i => i.id));
    this.displayIncidents = this.incidents.filter(inc => {
    const assigns = latestMap.get(inc.id) as DeptAssignSlim[] | undefined;
    return assigns?.some(a => a.departmentId === deptId);
  });

    this.sortIncidents();
  }

  private async fetchLatestDeptByIncident(incidentIds: number[]): Promise<Map<number, DeptAssignSlim[]>> {
  const headers = this.authHeaders();
  const map = new Map<number, DeptAssignSlim[]>();
  if (incidentIds.length === 0) return map;

  const chunk = <T>(arr: T[], size: number) => {
    const out: T[][] = [];
    for (let i = 0; i < arr.length; i += size) out.push(arr.slice(i, i + size));
    return out;
  };

  const chunks = chunk(incidentIds, 100);
  for (const ids of chunks) {
    const params = new HttpParams().set('ids', ids.join(','));
    const resp = await this.http.get<Record<string, DeptAssignSlim[]>>(
      `${API}/department-assignments/list-by-incidents`,
      { headers, params }
    ).pipe(catchError(err => {
      console.error('Lỗi lấy latest dept by incidents:', err);
      return of({} as Record<string, DeptAssignSlim[]>);
    })).toPromise();

    if (resp) {
      for (const key of Object.keys(resp)) {
        const arr = resp[key] || [];
        const incId = Number(key);

        if (!Number.isNaN(incId) && arr.length > 0) {
          // 🔹 KHÔNG chỉ lấy phần tử đầu tiên nữa — mà lưu toàn bộ
          const deptList: DeptAssignSlim[] = arr.map(a => ({
            incidentId: incId,
            departmentId: Number(a.departmentId),
            departmentName: a.departmentName,
            assignedAt: a.assignedAt
          }));

          map.set(incId, deptList);
        }
      }
    }
  }

  return map;
}


  // ===== Cảnh báo quá hạn (fallback polling, có thể tắt nếu chỉ dùng realtime) =====
  private startPollingAlerts() {
    if (!this.currentDeptId) return;
    const headers = this.authHeaders();
    const url = `${API}/alerts/department/${this.currentDeptId}`;

    const call$ = () =>
      this.http.get<any[]>(url, { headers })
        .pipe(catchError(err => { console.warn('Lấy cảnh báo quá hạn lỗi:', err); return of([]); }));

    call$().subscribe(list => this.updateOverdueSet(list));

    this.pollSub = interval(this.pollMs)
      .pipe(switchMap(call$))
      .subscribe(list => this.updateOverdueSet(list));
  }

  private updateOverdueSet(list: any[]) {
    const next = new Set<number>();
    for (const row of list) {
      const raw = (row.incidentId ?? row.incident?.id ?? row.id);
      const id = typeof raw === 'number' ? raw : Number(raw);
      if (!Number.isNaN(id)) next.add(id);
    }
    this.overdueIds = next;
  }

  isOverdue(inc: IncidentItem): boolean {
    return inc.status === 'AWAITING_ACCEPTANCE' && this.overdueIds.has(inc.id);
  }

  // ===== Actions =====
  row(id: number) {
    if (!this.form[id]) this.form[id] = { assigneeId: null, dueAt: '', note: '' };
    return this.form[id];
  }

  assign(incidentId: number) {
    const f = this.row(incidentId);
    if (!f.assigneeId) {
      Swal.fire({ icon: 'warning', title: 'Thiếu thông tin', text: 'Vui lòng chọn người xử lý!' });
      return;
    }

    const headers = this.authHeaders();
    const body = { assigneeId: f.assigneeId, dueAt: f.dueAt, note: f.note };

    Swal.fire({ title: 'Đang phân công...', allowOutsideClick: false, didOpen: () => Swal.showLoading() });

    this.http.post(`${API}/incidents/${incidentId}/assign`, body, { headers })
      .subscribe({
        next: async () => {
          const idx = this.incidents.findIndex(x => x.id === incidentId);
          if (idx >= 0) this.incidents[idx].status = 'AWAITING_ACCEPTANCE';
          await this.filterIncidentsByDepartment();
          Swal.fire({ icon: 'success', title: 'Đã phân công!', timer: 1200, showConfirmButton: false });
        },
        error: err => {
          console.error('Phân công lỗi:', err);
          Swal.fire({ icon: 'error', title: 'Không thể phân công', text: this.humanizeError(err) });
        }
      });
  }

  /** ✅ Đóng sự cố (SweetAlert2) */
  closeIncident(inc: IncidentItem) {
    if (inc.status !== 'RESOLVED') return;

    Swal.fire({
      title: 'Xác nhận đóng sự cố?',
      html: `
        <div style="text-align:left">
          <div><b>Mã:</b> ${this.escapeHtml(inc.incidentCode)}</div>
          <div><b>Tiêu đề:</b> ${this.escapeHtml(inc.title)}</div>
        </div>
      `,
      icon: 'question',
      showCancelButton: true,
      confirmButtonText: 'Đóng sự cố',
      cancelButtonText: 'Hủy',
      confirmButtonColor: '#198754'
    }).then(res => {
      if (!res.isConfirmed) return;

      const headers = this.authHeaders();
      const payload = { status: 'CLOSED' };

      this.closingIds.add(inc.id);

      Swal.fire({ title: 'Đang cập nhật...', allowOutsideClick: false, didOpen: () => Swal.showLoading() });

      this.http.patch(`${API}/incidents/${inc.id}/status`, payload, { headers })
        .subscribe({
          next: () => {
            inc.status = 'CLOSED';
            this.closingIds.delete(inc.id);
            Swal.fire({ icon: 'success', title: 'Đã đóng sự cố!', timer: 1200, showConfirmButton: false });
          },
          error: err => {
            console.error('Đóng sự cố lỗi:', err);
            this.closingIds.delete(inc.id);
            Swal.fire({ icon: 'error', title: 'Không thể đóng sự cố', text: this.humanizeError(err) });
          }
        });
    });
  }

  // ===== Utils =====
  private sortIncidents(): void {
    this.displayIncidents.sort((a, b) => {
      const byStatus = this.statusRank(b.status) - this.statusRank(a.status);
      if (byStatus !== 0) return byStatus;
      return new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime();
    });
  }

  private statusRank(s: Status): number {
    switch (s) {
      case 'NEW': return 90;
      case 'AWAITING_ACCEPTANCE': return 80;
      case 'ASSIGNED_TO_DEPT': return 70;
      case 'IN_PROGRESS': return 50;
      case 'RESOLVED': return 20;
      case 'CLOSED': return 10;
      case 'REJECTED': return 0;
      default: return 0;
    }
  }

  private authHeaders(): HttpHeaders {
    const token = localStorage.getItem('access_token') || '';
    return new HttpHeaders(token ? { Authorization: `Bearer ${token}` } : {});
  }

  private escapeHtml(s: string) {
    return (s ?? '').replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c] as string));
  }

  private humanizeError(err: any): string {
    return err?.error?.message || err?.message || 'Vui lòng thử lại.';
  }
}
