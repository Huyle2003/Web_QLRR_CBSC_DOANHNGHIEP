import { CanActivateFn, Router } from '@angular/router';
import { inject } from '@angular/core';

const AUTH_TOKEN_KEY = 'access_token';

export const authGuard: CanActivateFn = () => {
  const router = inject(Router);
  const token = localStorage.getItem(AUTH_TOKEN_KEY);
  if (!token) { router.navigateByUrl('/login'); return false; }
  return true;
};

export const guestGuard: CanActivateFn = () => {
  const router = inject(Router);
  const token = localStorage.getItem(AUTH_TOKEN_KEY);
  if (token) { router.navigateByUrl('/dashboard'); return false; }
  return true;
};
