// src/app/pages/tasks/tasks.component.ts
import { Component, OnDestroy, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { StatusBadgeComponent } from '../../shared/status-badge.component';
import { RealtimeService } from '../../core/realtime.service';
import Swal from 'sweetalert2';

const API = 'http://localhost:8080/v1';

type Status = 'NEW' | 'ASSIGNED_TO_DEPT' | 'AWAITING_ACCEPTANCE' | 'IN_PROGRESS' | 'RESOLVED' | 'CLOSED' | 'REJECTED';

interface AssignmentItem {
  id: number;
  incident: {
    id: number;
    code: string;
    title: string;
    status: Status;
  };
  dueAt?: string | null;
}

interface MeDto {
  id: number;
  username: string;
  fullName: string;
  email: string;
  roleCode: string | null;
  departmentId: number | null;
  departmentName: string | null;
}

@Component({
  standalone: true,
  selector: 'app-tasks',
  imports: [CommonModule, RouterLink, StatusBadgeComponent],
  templateUrl: './tasks.component.html'
})
export class TasksComponent implements OnInit, OnDestroy {
  myAssignments: AssignmentItem[] = [];
  me?: MeDto;
  private unsub?: () => void;

  /** Đang xử lý nhận việc cho các incidentId */
  processingIds = new Set<number>();

  constructor(private http: HttpClient, private rt: RealtimeService) {}

  ngOnInit(): void {
    const headers = this.authHeaders();

    // Load me + assignments
    this.http.get<MeDto>(`${API}/auth/me`, { headers }).subscribe({
      next: (me) => {
        this.me = me;

        this.http.get<AssignmentItem[]>(`${API}/incidents/assignments/me`, { headers })
          .subscribe({
            next: (assignments) => this.myAssignments = assignments,
            error: (err) => console.error('Lấy danh sách nhiệm vụ lỗi:', err)
          });

        // Realtime cho user
        this.rt.connect(() => localStorage.getItem('access_token') || '');
        setTimeout(() => {
          const topic = `/topic/users/${me.id}/tasks`;
          this.unsub = this.rt.subscribeTopic(topic, (msg: any) => this.onRealtime(msg));
        }, 200);
      },
      error: (err) => console.error('Lấy /auth/me lỗi:', err)
    });
  }

  ngOnDestroy(): void {
    try { this.unsub?.(); } catch {}
  }

  private onRealtime(msg: any) {
    if (!msg || !msg.type) return;

    if (msg.type === 'ASSIGNED_TO_OPERATOR' && msg.data) {
      const a = msg.data as {
        assignmentId: number;
        dueAt?: string | null;
        incident: { id: number; code: string; title: string; status: Status; };
      };

      const exist = this.myAssignments.find(x => x.incident.id === a.incident.id);
      if (exist) {
        exist.id = a.assignmentId;
        exist.dueAt = a.dueAt ?? null;
        exist.incident.status = a.incident.status;
      } else {
        this.myAssignments.unshift({
          id: a.assignmentId,
          dueAt: a.dueAt ?? null,
          incident: {
            id: a.incident.id,
            code: a.incident.code,
            title: a.incident.title,
            status: a.incident.status
          }
        });
      }

     Swal.fire({
  title: '🧩 Nhiệm vụ mới!',
  html: `
    <div style="text-align:left; margin-bottom: 10px">
      <div><b>Mã:</b> ${a.incident.code}</div>
      <div><b>Tiêu đề:</b> ${this.escapeHtml(a.incident.title)}</div>
      <div><b>Trạng thái:</b> ${a.incident.status}</div>
      <div><b>Hạn xử lý:</b> ${a.dueAt ?? '-'}</div>
    </div>

    <button id="btn-detail" class="swal2-confirm swal2-styled" style="background:#3085d6">Xem chi tiết</button>
  `,
  showConfirmButton: false,
  allowOutsideClick: true,
  didOpen: () => {
    const btn = document.getElementById('btn-detail');
    if (btn) {
      btn.addEventListener('click', () => {
        Swal.close();
        window.location.href = `/task-incident/${a.incident.id}`;
      });
    }
  }
});

    }

    if (msg.type === 'TASK_ACCEPTED' && msg.data) {
      const d = msg.data as { incidentId: number; status: Status };
      const row = this.myAssignments.find(x => x.incident.id === d.incidentId);
      if (row) row.incident.status = d.status;
    }
  }

  /** Nhận việc với SweetAlert (xác nhận + loading + kết quả) */
  ack(incidentId: number) {
    const row = this.myAssignments.find(x => x.incident.id === incidentId);
    if (!row) return;

    if (row.incident.status !== 'AWAITING_ACCEPTANCE') {
      Swal.fire({
        icon: 'info',
        title: 'Không thể nhận việc',
        text: 'Nhiệm vụ không còn ở trạng thái chờ tiếp nhận.',
        timer: 2500,
        showConfirmButton: false
      });
      return;
    }

    Swal.fire({
      title: 'Nhận việc?',
      html: `
        <div style="text-align:left">
          <div><b>Mã:</b> ${row.incident.code}</div>
          <div><b>Tiêu đề:</b> ${this.escapeHtml(row.incident.title)}</div>
        </div>
      `,
      icon: 'question',
      showCancelButton: true,
      confirmButtonText: 'Nhận việc',
      cancelButtonText: 'Hủy'
    }).then(result => {
      if (!result.isConfirmed) return;

      this.processingIds.add(incidentId);
      Swal.fire({
        title: 'Đang cập nhật...',
        allowOutsideClick: false,
        allowEscapeKey: false,
        didOpen: () => Swal.showLoading()
      });

      const headers = this.authHeaders();
      this.http.post(`${API}/incidents/${incidentId}/accept`, {}, { headers })
        .subscribe({
          next: () => {
            this.processingIds.delete(incidentId);
            if (row) row.incident.status = 'IN_PROGRESS';
            Swal.fire({
              icon: 'success',
              title: 'Đã nhận việc!',
              timer: 1500,
              showConfirmButton: false
            });
          },
          error: (err) => {
            this.processingIds.delete(incidentId);
            Swal.fire({
              icon: 'error',
              title: 'Nhận việc thất bại',
              text: this.humanizeError(err)
            });
          }
        });
    });
  }

  private humanizeError(err: any): string {
    const msg = err?.error?.message || err?.message || '';
    if (!msg) return 'Vui lòng thử lại sau.';
    return String(msg);
  }

  private authHeaders(): HttpHeaders {
    const token = localStorage.getItem('access_token') || '';
    return new HttpHeaders(token ? { Authorization: `Bearer ${token}` } : {});
  }

  private escapeHtml(s: string) {
    return (s ?? '').replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c] as string));
  }
}
