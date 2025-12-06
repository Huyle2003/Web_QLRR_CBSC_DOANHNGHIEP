import { inject } from '@angular/core';
import { CanActivateFn, Router } from '@angular/router';
import { Auth } from '../services/auth';

export const roleGuard: CanActivateFn = (route) => {
  const auth = inject(Auth);
  const router = inject(Router);

  const expectedRoles = route.data['roles'] as Array<string>;
  const userRole = auth.getRole();

  if (!auth.isLoggedIn()) {
    router.navigate(['/login']);
    return false;
  }

  if (expectedRoles.includes(userRole)) {
    return true;
  }

  // Hiển thị cảnh báo
  alert('⚠️ Bạn không đủ quyền truy cập vào trang này!');
  return false;
};
