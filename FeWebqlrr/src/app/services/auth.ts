import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';

export interface LoginRequest {
  email: string;
  password: string;
}

export interface UserDto {
  id: number;
  username?: string;
  fullName: string;
  email: string;
  roleCode?: string;   // để check phân quyền
}

export interface LoginResponse {
  token: string;
  user: UserDto;
}

@Injectable({
  providedIn: 'root'
})
export class Auth {
  private apiUrl = 'http://localhost:8080/v1/auth/login';

  constructor(private http: HttpClient) {}

  /** gọi API login */
  login(request: LoginRequest): Observable<LoginResponse> {
    return this.http.post<LoginResponse>(this.apiUrl, request);
  }

  /** lưu token + user vào localStorage */
  saveAuth(res: LoginResponse) {
    localStorage.setItem('access_token', res.token);
    localStorage.setItem('user', JSON.stringify(res.user));
  }

  /** lấy token hiện tại */
  getToken(): string | null {
    return localStorage.getItem('access_token');
  }

  /** lấy thông tin user hiện tại */
  getCurrentUser(): UserDto | null {
    const userJson = localStorage.getItem('user');
    return userJson ? JSON.parse(userJson) as UserDto : null;
  }

  /** lấy role hiện tại */
  getRole(): string {
    const user = this.getCurrentUser();
    return user?.roleCode || '';
  }

  /** kiểm tra đã đăng nhập chưa */
  isLoggedIn(): boolean {
    return !!this.getToken();
  }

  /** đăng xuất */
  logout() {
    localStorage.removeItem('access_token');
    localStorage.removeItem('user');
  }
}
