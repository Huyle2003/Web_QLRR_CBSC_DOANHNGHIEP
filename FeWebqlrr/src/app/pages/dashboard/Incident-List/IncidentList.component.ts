import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { HttpClient } from '@angular/common/http';
import { StatusBadgeComponent } from '../../../shared/status-badge.component';
import { SeverityBadgeComponent } from '../../../shared/severity-badge.component';

import { FilterPipe } from '../../../shared/filter.pipe';
import { FormsModule } from '@angular/forms';

// ✅ Nếu bạn có enum Status riêng trong shared/status-badge.component
import type { Status } from '../../../shared/status-badge.component';

interface IncidentResponse {
  id: number;
  incidentCode: string;
  title: string;
  severity: 'LOW' | 'MEDIUM' | 'HIGH';
  status: Status | string;
  createdAt: string;
  categoryId: number;
  locationId: number;
}

@Component({
  standalone: true,
  selector: 'app-incident-list',
  imports: [
    CommonModule,
    RouterLink,
    StatusBadgeComponent,
    SeverityBadgeComponent,
    FilterPipe,
    FormsModule
  ],
  templateUrl: './IncidentList.component.html'
})
export class IncidentListComponent implements OnInit {
  incidents: IncidentResponse[] = [];
  search = '';
  roleCode: string | null = null;

  constructor(private http: HttpClient) {}

  ngOnInit(): void {
    this.roleCode = localStorage.getItem('role');
    this.loadIncidents();
  }

  // ✅ Trang tổng — hiển thị tất cả sự cố (không lọc)
  loadIncidents(): void {
    this.http.get<IncidentResponse[]>('http://localhost:8080/v1/incidents')
      .subscribe({
        next: data => {
          // lấy tất cả sự cố (không filter)
          this.incidents = data.map(i => ({
            ...i,
            status: i.status as Status
          }));
        },
        error: err => {
          console.error('Không thể tải dữ liệu sự cố:', err);
        }
      });
  }

  // ✅ Hàm hiển thị tạm tên loại và địa điểm
  catName(id: number) {
    return id ? `Loại #${id}` : '';
  }

  locName(id: number) {
    return id ? `Vị trí #${id}` : '';
  }
}
