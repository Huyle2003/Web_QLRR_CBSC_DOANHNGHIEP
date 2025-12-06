
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Router } from '@angular/router';
import { forkJoin } from 'rxjs';

type Severity = 'LOW' | 'MEDIUM' | 'HIGH';

interface CatalogItem {
  id: number;
  name: string;
}

@Component({
  standalone: true,
  selector: 'app-report',
  imports: [CommonModule, FormsModule],
  templateUrl: './report.component.html'
})
export class ReportComponent implements OnInit {
  categories: CatalogItem[] = [];
  locations: CatalogItem[] = [];

  model = {
    title: '',
    description: '',
    severity: 'MEDIUM' as Severity,
    categoryId: '',
    locationId: ''
  };

  mediaFiles: File[] = [];
  private readonly API = 'http://localhost:8080/v1';

  constructor(private http: HttpClient, private router: Router) {}

  ngOnInit(): void {
    this.loadCatalogs();
  }

  /** Gọi API lấy danh mục (có token) */
  private loadCatalogs() {
    const token = localStorage.getItem('access_token');
    if (!token) {
      alert('Vui lòng đăng nhập trước khi tạo báo cáo!');
      this.router.navigate(['/login']);
      return;
    }

    const headers = new HttpHeaders({ Authorization: `Bearer ${token}` });

    forkJoin({
      cats: this.http.get<CatalogItem[]>(`${this.API}/catalog/categories`, { headers }),
      locs: this.http.get<CatalogItem[]>(`${this.API}/catalog/locations`, { headers })
    }).subscribe({
      next: ({ cats, locs }) => {
        this.categories = cats;
        this.locations = locs;
      },
      error: err => {
        console.error('Không tải được danh mục:', err);
        if (err.status === 403 || err.status === 401) {
          alert('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.');
          this.router.navigate(['/login']);
        }
      }
    });
  }

  /** Gắn files khi người dùng chọn */
  onFiles(files: FileList | null) {
    this.mediaFiles = files ? Array.from(files) : [];
  }

  /** Gửi dữ liệu lên backend */
  submit() {
    if (!this.model.title || !this.model.categoryId || !this.model.locationId) {
      alert('Vui lòng điền đủ các trường bắt buộc (*)');
      return;
    }

    const token = localStorage.getItem('access_token');
    if (!token) {
      alert('Chưa đăng nhập!');
      this.router.navigate(['/login']);
      return;
    }

    const formData = new FormData();
    formData.append('data', new Blob([JSON.stringify(this.model)], { type: 'application/json' }));
    this.mediaFiles.forEach(file => formData.append('files', file));

    const headers = new HttpHeaders({ Authorization: `Bearer ${token}` });

    this.http.post(`${this.API}/incidents`, formData, { headers }).subscribe({
      next: () => {
        alert('✅ Báo cáo sự cố thành công!');
        this.reset();
        this.router.navigate(['/incidents']);
      },
      error: err => {
        console.error('Gửi báo cáo lỗi:', err);
        alert('❌ Không gửi được báo cáo, vui lòng thử lại.');
      }
    });
  }

  /** Gợi ý mức độ rủi ro bằng AI */
suggestSeverity() {
  if (!this.model.title && !this.model.description) {
    alert('Vui lòng nhập tiêu đề hoặc mô tả trước khi gợi ý.');
    return;
  }

  const token = localStorage.getItem('access_token');
  if (!token) {
    alert('Chưa đăng nhập!');
    this.router.navigate(['/login']);
    return;
  }

  const headers = new HttpHeaders({ Authorization: `Bearer ${token}` });

  this.http.post<{ severity: string }>(
    `${this.API}/ai/predict-severity`,
    { title: this.model.title, description: this.model.description },
    { headers }
  ).subscribe({
    next: (res) => {
      this.model.severity = res.severity as Severity;
      alert(`🤖 AI gợi ý mức độ: ${res.severity}`);
    },
    error: (err) => {
      console.error('AI gợi ý lỗi:', err);
      alert('❌ Không thể gợi ý mức độ. Vui lòng thử lại.');
    }
  });
}


  /** Reset form sau khi gửi */
  reset() {
    this.model = {
      title: '',
      description: '',
      severity: 'MEDIUM',
      categoryId: '',
      locationId: ''
    };
    this.mediaFiles = [];
  }
}
