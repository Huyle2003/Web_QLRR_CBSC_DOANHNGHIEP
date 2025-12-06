// src/app/shared/status-badge.component.ts
import { Component, Input } from '@angular/core';
import { CommonModule } from '@angular/common';

/** Khớp ENUM backend: NEW | IN_PROGRESS | RESOLVED */
export type Status   = 'NEW' | 'ASSIGNED_TO_DEPT' | 'AWAITING_ACCEPTANCE' | 'IN_PROGRESS' | 'RESOLVED' | 'CLOSED' | 'REJECTED';

@Component({
  selector: 'app-status-badge',
  standalone: true,
  imports: [CommonModule],
  template: `<span class="badge" [ngClass]="cls">{{ text }}</span>`
})
export class StatusBadgeComponent {
  @Input() value: Status | string = 'NEW';

  get text() {
    switch (this.value) {
      case 'NEW': return 'Mới';
      case 'ASSIGNED_TO_DEPT': return 'Đã chuyển bộ phận';
      case 'AWAITING_ACCEPTANCE': return 'Chờ người xử lý nhận việc';
      case 'IN_PROGRESS': return 'Đang xử lý';
      case 'RESOLVED': return 'Đã xử lý xong';
      case 'CLOSED': return 'Đã đóng';
      case 'REJECTED': return 'Từ chối / Không hợp lệ';
      default: return this.value;
    }
  }

  get cls() {
     switch (this.value) {
      case 'NEW': return 'bg-info text-dark';
      case 'ASSIGNED_TO_DEPT': return 'bg-secondary';
      case 'AWAITING_ACCEPTANCE': return 'bg-warning text-dark';
      case 'IN_PROGRESS': return 'bg-primary';
      case 'RESOLVED': return 'bg-success';
      case 'CLOSED': return 'bg-dark';
      case 'REJECTED': return 'bg-danger';
      default: return 'bg-light text-muted';
    }
  }
}
