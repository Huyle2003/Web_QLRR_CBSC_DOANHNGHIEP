// src/app/shared/severity-badge.component.ts
import { Component, Input } from '@angular/core';
import { CommonModule } from '@angular/common';

/** Khớp ENUM backend: LOW | MEDIUM | HIGH */
export type Severity = 'LOW' | 'MEDIUM' | 'HIGH';

@Component({
  selector: 'app-severity-badge',
  standalone: true,
  imports: [CommonModule],
  template: `<span class="badge" [ngClass]="cls">{{ text }}</span>`
})
export class SeverityBadgeComponent {
  @Input() value: Severity = 'MEDIUM';

  get text() {
    switch (this.value) {
      case 'LOW': return 'Thấp';
      case 'MEDIUM': return 'Trung bình';
      case 'HIGH': return 'Cao';
      default: return this.value;
    }
  }

  get cls() {
    switch (this.value) {
      case 'LOW': return 'bg-success';
      case 'MEDIUM': return 'bg-warning text-dark';
      case 'HIGH': return 'bg-danger';
      default: return 'bg-secondary';
    }
  }
}
