import { Component } from '@angular/core';
import { FormBuilder, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import { Auth, LoginRequest } from '../services/auth';

@Component({
  selector: 'app-login',
  standalone: true,
  imports: [CommonModule, ReactiveFormsModule],
  templateUrl: './login.html',
  styleUrls: ['./login.scss']
})
export class Login {
  loading = false;
  currentYear = new Date().getFullYear();
  serverError: string | null = null;

  form!: FormGroup;

  constructor(
    private fb: FormBuilder,
    private router: Router,
    private authService: Auth
  ) {
    this.form = this.fb.group({
      email: ['', [Validators.required, Validators.email]],
      password: ['', [Validators.required]],
      remember: [true]
    });
  }

  submit() {
    if (this.form.invalid) {
      this.form.markAllAsTouched();
      return;
    }
    this.loading = true;

    const request: LoginRequest = {
      email: this.form.value.email,
      password: this.form.value.password
    };

this.authService.login(request).subscribe({
  next: (res) => {
    this.loading = false;
    this.serverError = null;

    // ✅ Lưu token + user vào localStorage
    localStorage.setItem('access_token', res.token);
    localStorage.setItem('user', JSON.stringify(res.user));

    this.router.navigate(['/dashboard']);
  },
  error: () => {
    this.loading = false;
    this.serverError = 'Sai email hoặc mật khẩu';
  }
});


    
  }

  get f() { return this.form.controls; }
}
