import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ActivatedRoute } from '@angular/router';
import { FormsModule } from '@angular/forms';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { forkJoin, of } from 'rxjs';
import { catchError, switchMap } from 'rxjs/operators';
import Swal from 'sweetalert2';

import { SeverityBadgeComponent } from '../../shared/severity-badge.component';
import { StatusBadgeComponent } from '../../shared/status-badge.component';

type Severity = 'LOW' | 'MEDIUM' | 'HIGH';
type Status = 'NEW' | 'IN_PROGRESS' | 'RESOLVED';

interface IncidentMedia { id: number; name: string; file_url: string; }
interface IncidentDetail {
  id: number;
  incidentCode: string;
  title: string;
  description?: string;
  severity: Severity;
  status: Status;
  categoryId: number | null;
  locationId: number | null;
  createdAt: string;
  media?: IncidentMedia[];
}
interface OperatorUser { id: number; fullName?: string; email?: string; }
interface CatalogItem { id: number; name: string; }
interface LogItem { message: string; type: string; createdAt: string; note: string | null; }
interface CommentItem { id: number; authorName?: string; text?: string; media?: string | null; createdAt: string; }

const API = 'http://localhost:8080/v1';

@Component({
  standalone: true,
  selector: 'app-incident-detail',
  imports: [CommonModule, FormsModule, SeverityBadgeComponent, StatusBadgeComponent],
  templateUrl: './incident-detail.component.html'
})
export class IncidentDetailComponent implements OnInit {

  id!: number;
  it: IncidentDetail | null = null;
  categoryMap = new Map<number, string>();
  locationMap = new Map<number, string>();
  logs: LogItem[] = [];
  comments: CommentItem[] = [];
  operators: OperatorUser[] = [];
  minDateTime: string = '';

  form: Record<number, { assigneeIds: number[]; dueAt: string; note: string }> = {};

  selectedImage: string | null = null;
  cmtText = '';
  cmtFile?: File | null;
  loading = true;
  errorMsg = '';

  constructor(private route: ActivatedRoute, private http: HttpClient) {}

  ngOnInit(): void {
    const now = new Date();
    now.setMinutes(now.getMinutes() - now.getTimezoneOffset());
    this.minDateTime = now.toISOString().slice(0, 16);

    const raw = this.route.snapshot.paramMap.get('id') || location.pathname.split('/').pop() || '0';
    this.id = Number(raw);

    const headers = this.authHeaders();

    const getOperators$ = this.http.get<OperatorUser[]>(`${API}/catalog/operators`, { headers })
      .pipe(catchError(() => of([])));

    forkJoin({
      cats: this.http.get<CatalogItem[]>(`${API}/catalog/categories`, { headers }),
      locs: this.http.get<CatalogItem[]>(`${API}/catalog/locations`, { headers }),
      inc: this.http.get<IncidentDetail>(`${API}/incidents/${this.id}`, { headers })
              .pipe(catchError(() => of(null as any))),
      logs: this.http.get<LogItem[]>(`${API}/incidents/${this.id}/logs`, { headers })
              .pipe(catchError(() => of([]))),
      cmts: this.http.get<CommentItem[]>(`${API}/incidents/${this.id}/comments`, { headers })
              .pipe(catchError(() => of([]))),
      media: this.http.get<IncidentMedia[]>(`${API}/incidents/${this.id}/media`, { headers })
              .pipe(catchError(() => of([]))),
      ops: getOperators$
    }).subscribe({
      next: ({ cats, locs, inc, logs, cmts, media, ops }) => {
        this.categoryMap = new Map(cats.map(c => [c.id, c.name]));
        this.locationMap = new Map(locs.map(l => [l.id, l.name]));

        if (inc) inc.media = media;

        this.it = inc ?? null;
        this.logs = logs.sort((a, b) => a.createdAt.localeCompare(b.createdAt));
        this.comments = cmts;
        this.operators = ops;

        if (this.it)
          this.form[this.it.id] = { assigneeIds: [], dueAt: '', note: '' };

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
    if (!this.form[id]) this.form[id] = { assigneeIds: [], dueAt: '', note: '' };
    return this.form[id];
  }

  catName(id?: number | null) {
    return id ? (this.categoryMap.get(id) ?? `#${id}`) : '—';
  }
  locName(id?: number | null) {
    return id ? (this.locationMap.get(id) ?? `#${id}`) : '—';
  }

  authHeaders() {
    const token = localStorage.getItem('access_token') || '';
    return new HttpHeaders(token ? { Authorization: `Bearer ${token}` } : {});
  }

  // ===========================================================
  //                PHÂN CÔNG NHIỀU NGƯỜI
  // ===========================================================
  assign(incidentId: number) {
    if (!incidentId || !this.form[incidentId]) return;

    const { assigneeIds, dueAt, note } = this.form[incidentId];

    if (!assigneeIds || assigneeIds.length === 0) {
      Swal.fire('Thiếu thông tin', 'Vui lòng chọn ít nhất 1 người xử lý!', 'warning');
      return;
    }
    if (!dueAt) {
      Swal.fire('Thiếu hạn xử lý', 'Vui lòng nhập hạn xử lý!', 'warning');
      return;
    }

    const names = assigneeIds
      .map(id => {
        const u = this.operators.find(o => o.id === id);
        return u?.fullName || u?.email || ('User #' + id);
      })
      .join(', ');

    const body = {
      assigneeIds,
      dueAt: dueAt + ':00',
      note
    };

    Swal.fire({
      title: 'Xác nhận phân công?',
      html: `
        <b>${this.it?.incidentCode}</b> - ${this.it?.title}<br>
        Giao cho: <b>${names}</b><br>
        Hạn xử lý: <b>${dueAt}</b>
      `,
      icon: 'question',
      showCancelButton: true,
      confirmButtonText: 'Xác nhận',
      cancelButtonText: 'Hủy'
    }).then(res => {
      if (!res.isConfirmed) return;

      Swal.fire({
        title: 'Đang phân công...',
        allowOutsideClick: false,
        didOpen: () => Swal.showLoading()
      });

      this.http.post(`${API}/incidents/${incidentId}/assign`, body, { headers: this.authHeaders() })
        .subscribe({
          next: () => {
            Swal.fire({
              icon: 'success',
              title: 'Phân công thành công!',
              timer: 1500,
              showConfirmButton: false
            });

            if (this.it) this.it.status = 'IN_PROGRESS';
            this.form[incidentId] = { assigneeIds: [], dueAt: '', note: '' };

            this.http.get<LogItem[]>(`${API}/incidents/${incidentId}/logs`, { headers: this.authHeaders() })
              .subscribe(logs => this.logs = logs.sort((a, b) => a.createdAt.localeCompare(b.createdAt)));
          },
          error: err => {
            console.error(err);
            Swal.fire('Lỗi', 'Không thể phân công. Vui lòng thử lại.', 'error');
          }
        });
    });
  }
  // ✅ Thêm ghi chú
  commentAdd() {
    if (!this.it) return;
    if (!this.cmtText && !this.cmtFile) {
      Swal.fire('Thiếu nội dung', 'Vui lòng nhập ghi chú hoặc chọn tệp.', 'warning');
      return;
    }

    const headers = this.authHeaders();
    const fd = new FormData();
    if (this.cmtText) fd.append('content', this.cmtText);
    if (this.cmtFile) fd.append('file', this.cmtFile);

    this.http.post(`${API}/incidents/${this.it.id}/comments`, fd, { headers, withCredentials: true })
      .pipe(
        switchMap(() => this.http.get<CommentItem[]>(`${API}/incidents/${this.it!.id}/comments`, { headers, withCredentials: true }))
      )
      .subscribe({
        next: cmts => { this.comments = cmts; this.cmtText = ''; this.cmtFile = null; },
        error: err => {
          console.error('Thêm ghi chú lỗi:', err);
          Swal.fire('Lỗi', 'Không thể thêm ghi chú. Kiểm tra lại backend.', 'error');
        }
      });
  }


  validateDueAt(incidentId: number) {
    const selected = this.form[incidentId]?.dueAt;
    if (!selected) return;
  
    const selectedTime = new Date(selected);
    const now = new Date();
  
    if (selectedTime < now) {
      Swal.fire({
        title: '⏰ Hạn xử lý không hợp lệ!',
        text: 'Thời gian không được nhỏ hơn hiện tại.',
        icon: 'warning'
      });
      this.form[incidentId].dueAt = this.minDateTime;
    }
  }

  onCmtFile(files: FileList | null) {
    this.cmtFile = files?.item(0) ?? null;
  }
  openPreview(url: string) {
    this.selectedImage = `http://localhost:8080${url.startsWith('/') ? url : '/' + url}`;
  }
  closePreview() { this.selectedImage = null; }
}
