import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router, RouterLink } from '@angular/router';
import { FormsModule } from '@angular/forms';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { FilterPipe } from '../../shared/filter.pipe';
import Swal from 'sweetalert2';
import { RealtimeService } from '../../core/realtime.service';

interface SupportResponse {
  id: number;
  incidentId: number;
  incidentCode: string;
  title: string;
  requesterName: string;
  message: string;
  status: string;
  createdAt: string;
}

@Component({
  standalone: true,
  selector: 'app-support',
  imports: [CommonModule, RouterLink, FormsModule, FilterPipe],
  templateUrl: './support.component.html'
})
export class SupportComponent implements OnInit {

  search = '';
  filterStatus = '';
  supports: SupportResponse[] = [];

  constructor(
    private http: HttpClient,
    private rt: RealtimeService,
    private router: Router       // 🔥 Quan trọng: phải inject Router
  ) {}

  ngOnInit(): void {
    this.loadSupports();

    // Kết nối WebSocket
    this.rt.connect(() => localStorage.getItem("access_token") || "");

    setTimeout(() => {
      this.rt.subscribeTopic("/topic/support/manager", msg =>
        this.onRealtime(msg)
      );
    }, 500);
  }

  // ================================
  // 📌 Load danh sách hỗ trợ
  // ================================
  public loadSupports() {
    const query = this.filterStatus ? `?status=${this.filterStatus}` : "";
    this.http.get<SupportResponse[]>(
      `http://localhost:8080/v1/support/requests${query}`,
      { headers: this.authHeaders() }
    ).subscribe({
      next: res => this.supports = res,
      error: err => console.error("Lỗi load hỗ trợ:", err)
    });
  }

  // ================================
  // 📌 Realtime khi có request mới
  // ================================
  private onRealtime(msg: any) {
    if (!msg || msg.type !== "NEW_SUPPORT_REQUEST") return;

    Swal.fire({
      icon: "info",
      title: "Yêu cầu hỗ trợ mới!",
      html: `
        <b>Mã sự cố:</b> ${msg.incidentCode}<br>
        <b>Nội dung:</b> ${msg.message}
      `,
      showConfirmButton: true,
      confirmButtonText: "Xem ngay"
    }).then(res => {
      if (res.isConfirmed) {
        this.router.navigate(['/departmen-incident', msg.incidentId]);
      }
    });

    this.loadSupports();
  }

  // ================================
  // 📌 Điều hướng đúng cách (fix RouterLink lỗi)
  // ================================
  openDetail(incidentId: number, supportId: number) {
  this.router.navigate(
    ['/departmen-incident', incidentId],
    { queryParams: { supportId: supportId } }
  );
}


  // ================================
  // 📌 Duyệt yêu cầu
  // ================================
  approve(id: number) {
    Swal.fire({
      title: "Xác nhận duyệt hỗ trợ?",
      icon: "question",
      showCancelButton: true,
      confirmButtonText: "Duyệt",
      cancelButtonText: "Hủy"
    }).then(res => {
      if (!res.isConfirmed) return;

      this.http.post(
        `http://localhost:8080/v1/support/${id}/approve`,
        {},
        { headers: this.authHeaders() }
      ).subscribe({
        next: () => {
          Swal.fire("Đã duyệt!", "Yêu cầu hỗ trợ đã được duyệt.", "success");
          this.loadSupports();
        },
        error: err =>
          Swal.fire("Lỗi", err.error?.message || "Không duyệt được", "error")
      });
    });
  }

  reject(id: number) {
  Swal.fire({
    title: "Từ chối yêu cầu hỗ trợ?",
    icon: "warning",
    input: "textarea",
    inputPlaceholder: "Lý do từ chối...",
    showCancelButton: true,
    confirmButtonText: "Từ chối",
    cancelButtonText: "Hủy"
  }).then(res => {
    if (!res.isConfirmed) return;

    this.http.post(
      `http://localhost:8080/v1/support/${id}/reject`,
      { reason: res.value || "" },
      { headers: this.authHeaders() }
    ).subscribe({
      next: () => {
        Swal.fire("Đã từ chối!", "Yêu cầu hỗ trợ đã bị từ chối.", "success");
        this.loadSupports();
      },
      error: err =>
        Swal.fire("Lỗi", err.error?.message || "Không thể từ chối.", "error")
    });
  });
}


  private authHeaders(): HttpHeaders {
    const token = localStorage.getItem("access_token") || "";
    return new HttpHeaders(token ? { Authorization: `Bearer ${token}` } : {});
  }
}
