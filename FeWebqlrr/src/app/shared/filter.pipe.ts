// src/app/shared/filter.pipe.ts
import { Pipe, PipeTransform } from '@angular/core';
@Pipe({ name:'filter', standalone:true })
export class FilterPipe implements PipeTransform {
  transform<T>(value: T[], term: string, fields: (keyof T)[] = []): T[] {
    if (!term) return value;
    const q = term.toLowerCase();
    return value.filter(v => fields.some(f => String(v[f] ?? '').toLowerCase().includes(q)));
  }
}
