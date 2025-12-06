// src/app/pages/incidents/incidents.component.ts
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { FormsModule } from '@angular/forms';
import { HttpClient } from '@angular/common/http';
import { SeverityBadgeComponent } from '../../shared/severity-badge.component';
import { StatusBadgeComponent } from '../../shared/status-badge.component';
import { FilterPipe } from '../../shared/filter.pipe';

interface IncidentResponse {
  id: number;
  incidentCode: string;
  title: string;
  severity: 'LOW' | 'MEDIUM' | 'HIGH';
  status: 'NEW' | 'IN_PROGRESS' | 'RESOLVED';
  categoryId: number;
  locationId: number;
  createdAt: string;
}


interface CatalogItem { id: number; name: string; }

@Component({
  standalone: true,
  selector: 'app-incidents',
  imports: [CommonModule, RouterLink, FormsModule, SeverityBadgeComponent, StatusBadgeComponent,FilterPipe],
  templateUrl: './incidents.component.html'
})
export class IncidentsComponent implements OnInit {
  search = '';
  incidents: IncidentResponse[] = [];
  categories: CatalogItem[] = [];
  locations: CatalogItem[] = [];

  private categoryMap = new Map<number, string>();
  private locationMap = new Map<number, string>();

  constructor(private http: HttpClient) {}

  ngOnInit(): void {
    // Gọi đồng thời 2 API danh mục & 1 API danh sách sự cố
    this.loadCatalogs();
    this.loadIncidents();
  }

  /** Gọi API để lấy danh sách Category và Location thật từ database */
  private loadCatalogs() {
    // Lấy loại rủi ro
    this.http.get<CatalogItem[]>('http://localhost:8080/v1/catalog/categories')
      .subscribe({
        next: cats => {
          this.categories = cats;
          this.categoryMap = new Map(cats.map(c => [c.id, c.name]));
        },
        error: err => console.error('Không tải được danh mục loại rủi ro:', err)
      });

    // Lấy địa điểm
    this.http.get<CatalogItem[]>('http://localhost:8080/v1/catalog/locations')
      .subscribe({
        next: locs => {
          this.locations = locs;
          this.locationMap = new Map(locs.map(l => [l.id, l.name]));
        },
        error: err => console.error('Không tải được danh mục địa điểm:', err)
      });
  }

  /** Lấy danh sách sự cố của nhân viên hiện tại */
  private loadIncidents() {
    this.http.get<IncidentResponse[]>('http://localhost:8080/v1/incidents/mine')
      .subscribe({
        next: res => {
          this.incidents = res;
        },
        error: err => console.error('Không tải được danh sách sự cố:', err)
      });
  }

  /** Hàm hiển thị tên loại/địa điểm theo ID */
  catName(id?: number) {
    return id ? this.categoryMap.get(id) ?? '—' : '—';
  }

  locName(id?: number) {
    return id ? this.locationMap.get(id) ?? '—' : '—';
  }
}
