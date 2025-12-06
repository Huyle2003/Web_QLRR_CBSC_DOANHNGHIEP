// src/app/pages/TaskIncident/task-incident.component.ts
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ActivatedRoute } from '@angular/router';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { forkJoin, of } from 'rxjs';
import { catchError, switchMap } from 'rxjs/operators';
import { SeverityBadgeComponent } from '../../shared/severity-badge.component';
import { StatusBadgeComponent } from '../../shared/status-badge.component';
import Swal from 'sweetalert2';

type Severity = 'LOW' | 'MEDIUM' | 'HIGH';
type Status   = 'NEW' | 'ASSIGNED_TO_DEPT' | 'AWAITING_ACCEPTANCE' | 'IN_PROGRESS' | 'RESOLVED' | 'CLOSED' | 'REJECTED';

interface IncidentMedia { id: number; name: string; file_url: string; }
interface IncidentDetail {
  id: number; incidentCode: string; title: string; description?: string;
  severity: Severity; status: Status; categoryId: number | null; locationId: number | null;
  createdAt: string; media?: IncidentMedia[];
}
interface OperatorUser { id: number; fullName?: string; email?: string; role?: { code: string; name?: string }; }
interface CatalogItem { id: number; name: string; }
interface LogItem { message: string; type: string; createdAt: string; note: string | null; }
interface CommentItem { id: number; authorName?: string; text?: string; fileUrl?: string | null; createdAt: string; }

const API = 'http://localhost:8080/v1';

@Component({
  standalone: true,
  selector: 'app-incident-detail',
  imports: [CommonModule, FormsModule, SeverityBadgeComponent, StatusBadgeComponent],
  templateUrl: './task-incident.component.html'
})
export class TasksIncidentComponent implements OnInit {
  id!: number;
  it: IncidentDetail | null = null;
  categoryMap = new Map<number, string>();
  locationMap = new Map<number, string>();
  logs: LogItem[] = [];
  comments: CommentItem[] = [];

  // form & state
  assigneeId = '';
  dueAt = '';
  note = '';
  cmtText = '';
  cmtFile?: File | null;

  loading = true;
  errorMsg = '';
  operators: OperatorUser[] = [];
  form: Record<number, { assigneeId: number | null; dueAt: string; note: string }> = {};
  selectedImage: string | null = null;

  // Sweet state
  addingComment = false;
  completing = false;

  constructor(
    private route: ActivatedRoute,
    private http: HttpClient,
    private router: Router
  ) {}

  ngOnInit(): void {
    const raw = this.route.snapshot.paramMap.get('id') || location.pathname.split('/').pop() || '0';
    this.id = Number(raw);
    const headers = this.authHeaders();

    const getOperators$ = this.http.get<OperatorUser[]>(`${API}/catalog/operators`, { headers, withCredentials: true })
      .pipe(catchError(() => of([] as OperatorUser[])));

    forkJoin({
      cats: this.http.get<CatalogItem[]>(`${API}/catalog/categories`, { headers, withCredentials: true }),
      locs: this.http.get<CatalogItem[]>(`${API}/catalog/locations`, { headers, withCredentials: true }),
      inc:  this.http.get<IncidentDetail>(`${API}/incidents/${this.id}`, { headers, withCredentials: true })
              .pipe(catchError(() => of(null as any))),
      logs: this.http.get<LogItem[]>(`${API}/incidents/${this.id}/logs`, { headers, withCredentials: true })
              .pipe(catchError(() => of([] as LogItem[]))),
      cmts: this.http.get<CommentItem[]>(`${API}/incidents/${this.id}/comments`, { headers, withCredentials: true })
              .pipe(catchError(() => of([] as CommentItem[]))),
      media:this.http.get<IncidentMedia[]>(`${API}/incidents/${this.id}/media`, { headers, withCredentials: true })
              .pipe(catchError(() => of([] as IncidentMedia[]))),
      ops:  getOperators$
    }).subscribe({
      next: ({ cats, locs, inc, logs, cmts, media, ops }) => {
        this.categoryMap = new Map(cats.map(c => [c.id, c.name]));
        this.locationMap = new Map(locs.map(l => [l.id, l.name]));
        if (inc) inc.media = media;
        this.it = inc ?? null;
        this.logs = logs.sort((a, b) => a.createdAt.localeCompare(b.createdAt));
        this.comments = cmts;
        this.operators = ops;
        if (this.it) this.form[this.it.id] = { assigneeId: null, dueAt: '', note: '' };
        this.loading = false;
      },
      error: err => {
        console.error('Không tải được chi tiết sự cố:', err);
        this.errorMsg = 'Không tải được dữ liệu sự cố.';
        this.loading = false;
      }
    });
  }

  row(id: number) {
    if (!this.form[id]) this.form[id] = { assigneeId: null, dueAt: '', note: '' };
    return this.form[id];
  }
  catName(id?: number | null) { return id ? (this.categoryMap.get(id) ?? `#${id}`) : '—'; }
  locName(id?: number | null) { return id ? (this.locationMap.get(id) ?? `#${id}`) : '—'; }

  authHeaders() {
    const token = localStorage.getItem('access_token') || '';
    return new HttpHeaders(token ? { Authorization: `Bearer ${token}` } : {});
  }

  onCmtFile(files: FileList | null) {
    this.cmtFile = files?.item(0) ?? null;
  }

  /** ✅ Thêm ghi chú bằng SweetAlert2 */
  onAddComment() {
    if (!this.it) return;

    if (!this.cmtText && !this.cmtFile) {
      Swal.fire({
        icon: 'warning',
        title: 'Thiếu nội dung',
        text: 'Vui lòng nhập nội dung hoặc chọn tệp đính kèm.'
      });
      return;
    }

    const fd = new FormData();
    if (this.cmtText) fd.append('content', this.cmtText);
    if (this.cmtFile) fd.append('file', this.cmtFile);

    const headers = this.authHeaders();
    this.addingComment = true;

    Swal.fire({
      title: 'Đang gửi ghi chú...',
      allowOutsideClick: false,
      allowEscapeKey: false,
      didOpen: () => Swal.showLoading()
    });

    this.http.post<CommentItem>(`${API}/incidents/${this.it.id}/comments`, fd, { headers, withCredentials: true })
      .pipe(
        switchMap(() =>
          this.http.get<CommentItem[]>(`${API}/incidents/${this.it!.id}/comments`, { headers, withCredentials: true })
        )
      )
      .subscribe({
        next: (cmts) => {
          this.comments = cmts;
          this.cmtText = '';
          this.cmtFile = null;
          this.addingComment = false;

          Swal.fire({
            icon: 'success',
            title: 'Đã thêm ghi chú!',
            timer: 1400,
            showConfirmButton: false
          });
        },
        error: (err) => {
          console.error('Thêm ghi chú lỗi:', err);
          this.addingComment = false;
          Swal.fire({
            icon: 'error',
            title: 'Không thêm được ghi chú',
            text: this.humanizeError(err)
          });
        }
      });
  }

  /** ✅ Hoàn thành sự cố bằng SweetAlert2 */
  onComplete() {
    if (!this.it) return;
    if (this.isCompleted()) return;

    Swal.fire({
      title: 'Xác nhận hoàn thành?',
      html: `
        <div style="text-align:left">
          <div><b>Mã:</b> ${this.it.incidentCode}</div>
          <div><b>Tiêu đề:</b> ${this.escapeHtml(this.it.title)}</div>
        </div>
      `,
      icon: 'question',
      showCancelButton: true,
      confirmButtonText: 'Hoàn thành',
      cancelButtonText: 'Hủy'
    }).then(res => {
      if (!res.isConfirmed) return;

      const payload = { status: 'RESOLVED' };
      const headers = this.authHeaders();
      this.completing = true;

      Swal.fire({
        title: 'Đang cập nhật trạng thái...',
        allowOutsideClick: false,
        allowEscapeKey: false,
        didOpen: () => Swal.showLoading()
      });

      this.http.patch(`${API}/incidents/${this.it!.id}/status`, payload, { headers, withCredentials: true })
        .subscribe({
          next: () => {
            this.completing = false;
            this.it!.status = 'RESOLVED';
            Swal.fire({
              icon: 'success',
              title: 'Đã hoàn thành sự cố!',
              timer: 1300,
              showConfirmButton: false
            }).then(() => this.router.navigate(['/tasks']));
          },
          error: (err) => {
            console.error('Cập nhật trạng thái lỗi', err);
            this.completing = false;
            Swal.fire({
              icon: 'error',
              title: 'Không thể hoàn thành sự cố',
              text: this.humanizeError(err)
            });
          }
        });
    });
  }

  openPreview(url: string) {
    this.selectedImage = `http://localhost:8080${url.startsWith('/') ? url : '/' + url}`;
  }
  closePreview() { this.selectedImage = null; }

  isCompleted() {
    return this.it?.status === 'RESOLVED';
  }

  openSupportDialog() {
  Swal.fire({
    title: 'Yêu cầu hỗ trợ',
    input: 'textarea',
    inputPlaceholder: 'Nhập lý do cần hỗ trợ...',
    showCancelButton: true,
    confirmButtonText: 'Gửi yêu cầu',
  }).then(res => {
    if (!res.isConfirmed || !res.value) return;

    const headers = this.authHeaders();
    this.http.post(`${API}/support/${this.id}/request-support`,
      { message: res.value }, { headers }
    )
    .subscribe(() => {
      Swal.fire('Đã gửi yêu cầu!', 'Quản lý sẽ xem xét.', 'success');
    });
  });
}


  // helpers
  private humanizeError(err: any): string {
    return err?.error?.message || err?.message || 'Vui lòng thử lại.';
  }
  private escapeHtml(s: string) {
    return (s ?? '').replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c] as string));
  }
}
