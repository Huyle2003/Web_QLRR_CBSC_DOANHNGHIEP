import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { HttpClient } from '@angular/common/http';
import { StatusBadgeComponent } from '../../../shared/status-badge.component';
import { SeverityBadgeComponent } from '../../../shared/severity-badge.component';
import type { Status } from '../../../shared/status-badge.component';
import { FilterPipe } from '../../../shared/filter.pipe';
import { FormsModule } from '@angular/forms';

interface IncidentResponse {
  id: number;
  incidentCode: string;
  title: string;
  severity: 'LOW' | 'MEDIUM' | 'HIGH';
  status: Status;
  createdAt: string;
  categoryId: number;
  locationId: number;
}

@Component({
  standalone: true,
  selector: 'app-incident-processing',
  imports: [CommonModule, RouterLink, StatusBadgeComponent, SeverityBadgeComponent,FilterPipe,FormsModule],
  templateUrl: './IncidentRejected.component.html'
})
export class IncidentRejectedComponent implements OnInit {
  incidents: IncidentResponse[] = [];
  search = '';
  roleCode: string | null = null;
  // Define Status enum or import it from the appropriate file
    Status = {
      NEW: 'NEW',
      IN_PROGRESS: 'IN_PROGRESS',
      RESOLVED: 'RESOLVED',
      CLOSED: 'CLOSED',
        REJECTED: 'REJECTED'
    };

  constructor(private http: HttpClient) {}

  ngOnInit(): void {
    this.roleCode = localStorage.getItem('role');
    this.loadIncidents();
  }

  loadIncidents(): void {
    this.http.get<IncidentResponse[]>('http://localhost:8080/v1/incidents')
      .subscribe({
        next: data => {
          // lọc sự cố có trạng thái NEW
          this.incidents = data.filter(i => i.status === 'REJECTED');
        },
        error: err => {
          console.error('Không thể tải dữ liệu sự cố:', err);
        }
      });
  }

  // Ví dụ xử lý hiển thị tên loại và địa điểm
  catName(id: number) {
    // Nếu có danh sách categories trong app thì map qua
    return id ? `Loại #${id}` : '';
  }

  locName(id: number) {
    return id ? `Vị trí #${id}` : '';
  }
}
