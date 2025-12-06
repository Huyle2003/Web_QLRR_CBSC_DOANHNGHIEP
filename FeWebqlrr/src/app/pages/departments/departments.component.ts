import { RealtimeService } from '../../core/realtime.service';
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RouterLink, Router } from '@angular/router';
import { HttpClient, HttpHeaders, HttpParams } from '@angular/common/http';
import { forkJoin, of } from 'rxjs';
import { catchError } from 'rxjs/operators';
import { SeverityBadgeComponent } from '../../shared/severity-badge.component';
import { StatusBadgeComponent } from '../../shared/status-badge.component';
import Swal from 'sweetalert2';

type Severity = 'LOW' | 'MEDIUM' | 'HIGH';
type Status   = 'NEW' | 'ASSIGNED_TO_DEPT' | 'AWAITING_ACCEPTANCE' | 'IN_PROGRESS' | 'RESOLVED' | 'CLOSED' | 'REJECTED';

interface DeptSlim { id: number; name: string; }

interface IncidentItem {
  id: number;
  incidentCode: string;
  title: string;
  severity: Severity;
  status: Status;
  categoryId: number | null;
  locationId: number | null;
  createdAt: string;
  assignedDepartments?: DeptSlim[];
}

interface Department {
  id: number;
  name: string;
  description?: string;
  managerId?: number;
  managerName?: string;
}

type AssignListMap = Record<number, { incidentId: number; departmentId: number; departmentName: string; assignedAt: string }[]>;
type LatestAssignMap = Record<number, { incidentId: number; departmentId: number; departmentName: string }>;

const API = 'http://localhost:8080/v1';

@Component({
  standalone: true,
  selector: 'departments-assign',
  imports: [CommonModule, FormsModule, RouterLink, SeverityBadgeComponent, StatusBadgeComponent],
  templateUrl: './departments.component.html'
})
export class AssignDepartment implements OnInit {
  loading = true;
  incidents: IncidentItem[] = [];
  departments: Department[] = [];
  departmentsMap: Record<number, string> = {};
  rejectingIds = new Set<number>();
  private alertQueue: any[] = [];
  private alertActive = false;

  form: Record<number, { departmentId: number | null; note: string }> = {};

  constructor(private http: HttpClient, private rt: RealtimeService, private router: Router) {}

  canReject(inc: IncidentItem): boolean {
    return inc.status === 'NEW'
        || inc.status === 'ASSIGNED_TO_DEPT'
        || inc.status === 'AWAITING_ACCEPTANCE';
  }

  ngOnInit(): void {
    this.rt.connect(() => localStorage.getItem('access_token') || '', undefined);
    this.loadData();

    const handle = (msg: any) => {
      if (!msg || msg.type !== 'INCIDENT_CREATED') return;
      const d = msg.data;
      const exists = this.incidents.some(x => x.id === d.id);
      if (!exists) {
        const item: IncidentItem = {
          id: d.id,
          incidentCode: d.incidentCode,
          title: d.title,
          severity: d.severity,
          status: d.status,
          categoryId: d.categoryId ?? null,
          locationId: d.locationId ?? null,
          createdAt: d.createdAt,
          assignedDepartments: []
        };
        this.incidents.unshift(item);
        this.sortIncidents();
        this.showIncidentAlert(d);
      }
    };

    setTimeout(() => this.rt.subscribeTopic('/topic/incidents', handle), 200);
  }

  // Hiển thị cảnh báo realtime xếp hàng
  private async showIncidentAlert(data: any) {
    this.alertQueue.push(data);
    if (this.alertActive) return;
    this.alertActive = true;

    while (this.alertQueue.length > 0) {
      const d = this.alertQueue.shift();
      await Swal.fire({
        title: '🚨 Có sự cố mới!',
        html: `
          <b>${d.incidentCode}</b> - ${d.title}<br>
          Mức độ: <span style="color:red;font-weight:bold">${d.severity}</span>
        `,
        icon: 'warning',
        background: '#ffeaea',
        color: '#b30000',
        showConfirmButton: true,
        confirmButtonText: 'Xem ngay',
        confirmButtonColor: '#d33',
        allowOutsideClick: false,
        allowEscapeKey: false,
        allowEnterKey: true,
        backdrop: `rgba(0,0,0,0.6)`
      }).then(result => {
        if (result.isConfirmed) {
          this.router.navigate(['/departmen-incident', d.id]);
        }
      });
    }

    this.alertActive = false;
  }

  private loadData() {
    const headers = this.authHeaders();
    forkJoin({
      incs: this.http.get<IncidentItem[]>(`${API}/incidents`, { headers })
        .pipe(catchError(err => { console.error('Lỗi incidents:', err); return of([] as IncidentItem[]); })),
      depts: this.http.get<Department[]>(`${API}/departments`, { headers })
        .pipe(catchError(err => { console.error('Lỗi departments:', err); return of([] as Department[]); }))
    }).subscribe({
      next: ({ incs, depts }) => {
        this.incidents = incs;
        this.sortIncidents();
        this.departments = depts;

        this.departmentsMap = {};
        for (const d of depts) this.departmentsMap[d.id] = d.name;

        for (const i of this.incidents) {
          this.form[i.id] = { departmentId: null, note: '' };
          i.assignedDepartments = i.assignedDepartments ?? [];
        }

        const ids = this.incidents.map(i => i.id);
        if (ids.length === 0) { this.loading = false; return; }

        const params = new HttpParams().set('incidentIds', ids.join(','));
        this.http.get<AssignListMap>(`${API}/department-assignments/list-by-incidents`, { headers, params })
          .pipe(catchError(err => { console.warn('list-by-incidents lỗi:', err); return of(null as unknown as AssignListMap); }))
          .subscribe(listMap => {
            if (listMap) {
              for (const inc of this.incidents) {
                const arr = listMap[inc.id];
                if (arr?.length) {
                  arr.sort((a, b) => new Date(b.assignedAt).getTime() - new Date(a.assignedAt).getTime());
                  const seen = new Set<number>();
                  const uniques: DeptSlim[] = [];
                  for (const x of arr) {
                    if (!seen.has(x.departmentId)) {
                      seen.add(x.departmentId);
                      uniques.push({
                        id: x.departmentId,
                        name: x.departmentName || this.departmentsMap[x.departmentId],
                      });
                    }
                  }
                  inc.assignedDepartments = uniques;
                }
              }
              this.loading = false;
            } else {
              this.http.get<LatestAssignMap>(`${API}/department-assignments/latest`, { headers, params })
                .pipe(catchError(err => { console.error('latest cũng lỗi:', err); return of({} as LatestAssignMap); }))
                .subscribe(latestMap => {
                  for (const inc of this.incidents) {
                    const m = latestMap[inc.id];
                    if (m) {
                      inc.assignedDepartments = [{
                        id: m.departmentId,
                        name: m.departmentName || this.departmentsMap[m.departmentId]
                      }];
                    }
                  }
                  this.loading = false;
                });
            }
          });
      },
      error: err => { console.error('Lỗi load:', err); this.loading = false; }
    });
  }

  // ✅ Từ chối sự cố có popup lý do và thông báo đẹp
  rejectIncident(inc: IncidentItem) {
    if (!this.canReject(inc)) return;

    Swal.fire({
      title: `Từ chối sự cố ${inc.incidentCode}`,
      input: 'text',
      inputLabel: 'Nhập lý do từ chối (không bắt buộc)',
      inputPlaceholder: 'Ví dụ: Thông tin không chính xác...',
      showCancelButton: true,
      confirmButtonText: 'Xác nhận từ chối',
      cancelButtonText: 'Hủy',
      confirmButtonColor: '#d33'
    }).then(result => {
      if (!result.isConfirmed) return;
      const reason = result.value || '';
      this.rejectIncidentConfirmed(inc, reason);
    });
  }

  private rejectIncidentConfirmed(inc: IncidentItem, reason: string) {
    const headers = this.authHeaders();
    const payload: any = { status: 'REJECTED', note: reason };

    this.rejectingIds.add(inc.id);
    this.http.patch(`${API}/incidents/${inc.id}/status`, payload, { headers })
      .subscribe({
        next: () => {
          inc.status = 'REJECTED';
          this.rejectingIds.delete(inc.id);
          this.sortIncidents();

          Swal.fire({
            title: '❌ Đã từ chối sự cố',
            html: `
              Mã: <b>${inc.incidentCode}</b><br>
              Lý do: <i>${reason || 'Không có lý do'}</i>
            `,
            icon: 'error',
            confirmButtonText: 'Đóng',
            confirmButtonColor: '#d33',
            background: '#fff5f5',
            color: '#b30000',
            showClass: { popup: 'animate__animated animate__fadeInDown' },
            hideClass: { popup: 'animate__animated animate__fadeOutUp' }
          });
        },
        error: err => {
          console.error('Từ chối sự cố lỗi:', err);
          this.rejectingIds.delete(inc.id);
          Swal.fire({
            title: 'Lỗi!',
            text: 'Không thể từ chối sự cố. Vui lòng thử lại.',
            icon: 'error',
            confirmButtonColor: '#d33'
          });
        }
      });
  }

  assignToDept(incident: IncidentItem) {
    const f = this.form[incident.id];
    if (!f?.departmentId) {
      Swal.fire('Thiếu thông tin', 'Vui lòng chọn bộ phận xử lý!', 'warning');
      return;
    }

    const headers = this.authHeaders();
    const body = { incidentId: incident.id, departmentId: f.departmentId, note: f.note ?? '' };

    this.http.post(`${API}/department-assignments`, body, { headers })
      .subscribe({
        next: () => {
          const dname = this.departmentsMap[f.departmentId!] || 'Đã phân công';
          incident.assignedDepartments = incident.assignedDepartments || [];
          if (!incident.assignedDepartments.some(x => x.id === f.departmentId)) {
            incident.assignedDepartments.unshift({ id: f.departmentId!, name: dname });
          }
          incident.status = 'ASSIGNED_TO_DEPT';
          Swal.fire('✅ Thành công', 'Đã chuyển sự cố cho bộ phận xử lý!', 'success');
        },
        error: err => {
          console.error('Phân công bộ phận lỗi:', err);
          Swal.fire('Lỗi', 'Không thể phân công. Kiểm tra quyền hoặc backend.', 'error');
        }
      });
  }

  trackByDept = (_: number, d: DeptSlim) => d.id;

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

  private sortIncidents(): void {
    this.incidents.sort((a, b) => {
      const byStatus = this.statusRank(b.status) - this.statusRank(a.status);
      if (byStatus !== 0) return byStatus;
      return new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime();
    });
  }

  private authHeaders() {
    const token = localStorage.getItem('access_token') || '';
    return new HttpHeaders(token ? { Authorization: `Bearer ${token}` } : {});
  }
}
