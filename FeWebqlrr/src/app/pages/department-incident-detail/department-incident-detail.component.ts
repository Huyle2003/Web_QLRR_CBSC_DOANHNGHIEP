import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router } from '@angular/router';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { forkJoin, of } from 'rxjs';
import { catchError } from 'rxjs/operators';
import Swal from 'sweetalert2';

const API = 'http://localhost:8080/v1';

interface CatalogItem { id: number; name: string; }
interface IncidentMedia { id: number; name: string; file_url: string; }

interface IncidentDetail {
  id: string;
  incidentCode: string;
  title: string;
  description: string;
  categoryId: number;
  locationId: number;
  createdAt: string;
  updatedAt: string;
  status: string;
  reporterName: string;
  reporterEmail: string;
  media: IncidentMedia[];

  supportId?: number | null;   // ✔️ ĐÃ SỬA
}

interface LogItem {
  id: string;
  createdAt: string;
  actorName: string;
  action: string;
  oldStatus: string;
  newStatus: string;
  note: string;
}

interface CommentItem {
  id: string;
  createdAt: string;
  authorName: string;
  content: string;
}

interface Department {
  id: number;
  code: string;
  name: string;
  description?: string;
}

@Component({
  standalone: true,
  selector: 'app-incident-detail',
  imports: [CommonModule, FormsModule],
  templateUrl: './department-incident-detail.component.html'
})
export class DepartmenIncidentDetailComponent implements OnInit {
  id!: string;
  it: IncidentDetail | null = null;

  supportId: number | null = null; // ✔️ THÊM

  categoryMap = new Map<number, string>();
  locationMap = new Map<number, string>();
  logs: LogItem[] = [];
  comments: CommentItem[] = [];
  departments: Department[] = [];
  selectedImage: string | null = null;

  form: any = {};
  loading = true;
  errorMsg = '';

  constructor(
    private route: ActivatedRoute,
    private http: HttpClient,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.id = this.route.snapshot.paramMap.get('id') || '';

    // ✔️ Lấy supportId từ query param
    this.supportId = Number(this.route.snapshot.queryParamMap.get("supportId"));

    const headers = new HttpHeaders({ 'Content-Type': 'application/json' });

    const getDepartments$ = this.http.get<Department[]>(`${API}/departments`, { headers, withCredentials: true })
      .pipe(catchError(() => of([] as Department[])));

    forkJoin({
      cats: this.http.get<CatalogItem[]>(`${API}/catalog/categories`, { headers, withCredentials: true }),
      locs: this.http.get<CatalogItem[]>(`${API}/catalog/locations`, { headers, withCredentials: true }),
      inc: this.http.get<IncidentDetail>(`${API}/incidents/${this.id}`, { headers, withCredentials: true })
        .pipe(catchError(() => of(null as any))),
      logs: this.http.get<LogItem[]>(`${API}/incidents/${this.id}/logs`, { headers, withCredentials: true })
        .pipe(catchError(() => of([] as LogItem[]))),
      cmts: this.http.get<CommentItem[]>(`${API}/incidents/${this.id}/comments`, { headers, withCredentials: true })
        .pipe(catchError(() => of([] as CommentItem[]))),
      media: this.http.get<IncidentMedia[]>(`${API}/incidents/${this.id}/media`, { headers, withCredentials: true })
        .pipe(catchError(() => of([] as IncidentMedia[]))),
      deps: getDepartments$
    }).subscribe({
      next: ({ cats, locs, inc, logs, cmts, media, deps }) => {
        this.categoryMap = new Map(cats.map(c => [c.id, c.name]));
        this.locationMap = new Map(locs.map(l => [l.id, l.name]));
        if (inc) inc.media = media;

        this.it = inc ?? null;
        this.logs = logs.sort((a, b) => a.createdAt.localeCompare(b.createdAt));
        this.comments = cmts;
        this.departments = deps;

        if (this.it) {
          this.form[this.it.id] = {
            departmentMap: {},
            note: ''
          };
        }

        this.loading = false;
      },
      error: err => {
        console.error("Load lỗi:", err);
        this.errorMsg = "Không tải được dữ liệu sự cố.";
        this.loading = false;
      }
    });
  }

  // ================================
  // ✔️ Duyệt yêu cầu hỗ trợ
  // ================================
  approveSupport() {
    if (!this.supportId) return;

    Swal.fire({
      title: "Duyệt yêu cầu hỗ trợ?",
      icon: "question",
      showCancelButton: true,
      confirmButtonText: "Duyệt",
      cancelButtonText: "Hủy"
    }).then(res => {
      if (!res.isConfirmed) return;

      this.http.post(`${API}/support/${this.supportId}/approve`, {}, { withCredentials: true })
        .subscribe({
          next: () => Swal.fire("Đã duyệt!", "Yêu cầu hỗ trợ đã được duyệt.", "success"),
          error: err =>
            Swal.fire("Lỗi", err.error?.message || "Không duyệt được", "error")
        });
    });
  }

  // ================================
  // Giao sự cố cho bộ phận
  // ================================
  departmentAssignmen(): void {
    const f = this.form[this.it!.id];
    const selectedIds = Object.keys(f.departmentMap)
      .filter(id => f.departmentMap[id])
      .map(id => Number(id));

    if (selectedIds.length === 0) {
      Swal.fire('Thiếu thông tin', 'Vui lòng chọn ít nhất một bộ phận xử lý!', 'warning');
      return;
    }

    const payload = {
      incidentId: this.it!.id,
      departmentIds: selectedIds,
      userId: 2,
      note: f.note
    };

    const deptNames = this.departments.filter(d => selectedIds.includes(d.id)).map(d => d.name).join(", ");

    Swal.fire({
      title: "Xác nhận giao?",
      html: `
        <b>${this.it!.incidentCode}</b> - ${this.it!.title}<br>
        Bộ phận: <b>${deptNames}</b>
      `,
      showCancelButton: true,
      confirmButtonText: "Giao ngay"
    }).then(result => {
      if (!result.isConfirmed) return;

      this.http.post(`${API}/department-assignments/multi`, payload, { withCredentials: true })
        .subscribe({
          next: () => {
            Swal.fire("Thành công!", "Đã giao sự cố.", "success");
            this.router.navigate(['/departments']);
          },
          error: err => Swal.fire("Lỗi", "Không thể giao sự cố.", "error")
        });
    });
  }

  openPreview(url: string) {
    this.selectedImage = `http://localhost:8080${url.startsWith('/') ? url : '/' + url}`;
  }
  closePreview() {
    this.selectedImage = null;
  }
}
