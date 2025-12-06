import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink, RouterModule } from '@angular/router'; // 🟢 thêm RouterModule ở đây
import { HttpClient } from '@angular/common/http';
import { StatusBadgeComponent } from '../../shared/status-badge.component';
import { SeverityBadgeComponent } from '../../shared/severity-badge.component';

interface IncidentResponse {
  id: number;
  incidentCode: string;
  title: string;
  severity: 'LOW' | 'MEDIUM' | 'HIGH';
  status: 'NEW' | 'IN_PROGRESS' | 'RESOLVED' | 'REJECTED' | 'CLOSED';
  createdAt: string;
}

@Component({
  standalone: true,
  selector: 'app-dashboard',
  // 🟢 Thêm RouterModule vào imports
  imports: [CommonModule, RouterModule, RouterLink, StatusBadgeComponent, SeverityBadgeComponent],
  templateUrl: './dashboard.component.html'
})
export class DashboardComponent implements OnInit {
  total = 0;
  newCount = 0;
  inProgressCount = 0;
  resolvedCount = 0;
  rejectedCount = 0;
  recentIncidents: IncidentResponse[] = [];
  roleCode: string | null = null;

  constructor(private http: HttpClient) {}

  ngOnInit(): void {
    this.roleCode = localStorage.getItem('role');
    this.loadIncidents();
  }

  private loadIncidents() {
    this.http.get<IncidentResponse[]>('http://localhost:8080/v1/incidents/all')
      .subscribe({
        next: data => {
          this.recentIncidents = data.slice(0, 10);
          this.total = data.length;
          this.newCount = data.filter(i => i.status === 'NEW').length;
          this.inProgressCount = data.filter(i => i.status === 'IN_PROGRESS').length;
          this.resolvedCount = data.filter(i => i.status === 'RESOLVED' || i.status === 'CLOSED').length;
          this.rejectedCount = data.filter(i => i.status === 'REJECTED').length;
        },
        error: err => console.error('Không thể tải dữ liệu sự cố:', err)
      });
  }
}
