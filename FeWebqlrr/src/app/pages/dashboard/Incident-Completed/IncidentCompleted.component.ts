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
  selector: 'app-incident-completed',
  imports: [CommonModule, RouterLink, StatusBadgeComponent, SeverityBadgeComponent, FilterPipe, FormsModule],
  templateUrl: './IncidentCompleted.component.html'
})
export class IncidentCompletedComponent implements OnInit {
  incidents: IncidentResponse[] = [];
  search = '';
  roleCode: string | null = null;
  Status = {
    NEW: 'NEW',
    IN_PROGRESS: 'IN_PROGRESS',
    RESOLVED: 'RESOLVED',
    CLOSED: 'CLOSED'
  } as const;

  constructor(private http: HttpClient) {}

  ngOnInit(): void {
    this.roleCode = localStorage.getItem('role');
    this.loadIncidents();
  }

  loadIncidents(): void {
    // Fetch all and filter, similar to other components
    this.http.get<IncidentResponse[]>('http://localhost:8080/v1/incidents')
      .subscribe({
        next: data => {
          this.incidents = data.filter(i => i.status === 'RESOLVED' || i.status === 'CLOSED');
        },
        error: err => {
          console.error('Không thể tải dữ liệu sự cố:', err);
        }
      });
  }

  catName(id: number) {
    return id ? `Loại #${id}` : '';
  }

  locName(id: number) {
    return id ? `Vị trí #${id}` : '';
  }
}
