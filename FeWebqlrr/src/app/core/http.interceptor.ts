import { HttpInterceptorFn } from '@angular/common/http';
import { inject } from '@angular/core';
import { Router } from '@angular/router';
import { catchError, throwError } from 'rxjs';

const AUTH_TOKEN_KEY = 'access_token';
const API_BASE = 'http://localhost:8080/';

export const authInterceptor: HttpInterceptorFn = (req, next) => {
  const router = inject(Router);
  const token = localStorage.getItem(AUTH_TOKEN_KEY);

  // --- Chuẩn hoá URL: thêm /v1/ nếu gọi vào API gốc ---
  let url = req.url;

  // Chỉ thao tác khi request trỏ tới http://localhost:8080/
  if (url.startsWith(API_BASE)) {
    // Không can thiệp các endpoint không phải REST API
    const isUploads = url.startsWith(API_BASE + 'uploads/');
    const isWs      = url.startsWith(API_BASE + 'ws');
    const isV1      = url.startsWith(API_BASE + 'v1/');
    const isSwagger = url.startsWith(API_BASE + 'v3/') || url.startsWith(API_BASE + 'swagger-ui');

    if (!isUploads && !isWs && !isV1 && !isSwagger) {
      url = url.replace(API_BASE, API_BASE + 'v1/');
    }
  }

  const headers: Record<string, string> = {};
  if (token) headers['Authorization'] = `Bearer ${token}`;

  const cloned = req.clone({ url, setHeaders: headers });

  return next(cloned).pipe(
    catchError((err) => {
      if (err.status === 401) {
        // Token hết hạn hoặc invalid
        try { localStorage.removeItem(AUTH_TOKEN_KEY); } catch {}
        router.navigateByUrl('/login');
      }
      return throwError(() => err);
    })
  );
};
