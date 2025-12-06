// src/app/core/realtime.service.ts
import { Injectable } from '@angular/core';
import { Client, IMessage, StompSubscription } from '@stomp/stompjs';
import SockJS from 'sockjs-client';

const WS_URL = 'http://localhost:8080/ws';
const AUTH_TOKEN_KEY = 'access_token';

@Injectable({ providedIn: 'root' })
export class RealtimeService {
  private client?: Client;
  private notiSub?: StompSubscription;
  private extraSubs: StompSubscription[] = [];
   private topicSubs: StompSubscription[] = []; 

  /**
   * Kết nối và lắng nghe /user/queue/notifications
   * onMessage: callback nhận nội dung notification (đã parse JSON nếu có)
   */
  connect(getTokenOrOnMessage: (() => string) | ((msg: any) => void), onMessageOpt?: (msg: any) => void) {
  let getToken: () => string;
  let onMessage: (msg: any) => void;

  // Xử lý trường hợp gọi 1 hoặc 2 tham số
  if (onMessageOpt) {
    getToken = getTokenOrOnMessage as () => string;
    onMessage = onMessageOpt;
  } else {
    getToken = () => localStorage.getItem(AUTH_TOKEN_KEY) || '';
    onMessage = getTokenOrOnMessage as (msg: any) => void;
  }

  if (this.client?.connected) return;

  this.client = new Client({
    webSocketFactory: () => new SockJS(WS_URL),
    reconnectDelay: 5000,
    heartbeatIncoming: 10000,
    heartbeatOutgoing: 10000,
    beforeConnect: () => {
      const token = getToken();
      this.client!.connectHeaders = token ? { Authorization: `Bearer ${token}` } : {};
    },
    debug: () => {}
  });

  this.client.onConnect = () => {
    try { this.notiSub?.unsubscribe(); } catch {}
    this.notiSub = this.client!.subscribe('/user/queue/notifications', (m: IMessage) => {
      try { onMessage(JSON.parse(m.body)); }
      catch { onMessage(m.body); }
    });
  };

  this.client.activate();
}


  /**
   * Subscribe thêm vào một topic sự cố cụ thể (tuỳ bạn dùng)
   * @returns function để huỷ subscribe
   */
  subscribeIncident(incidentId: number, cb: (msg: any) => void): () => void {
    if (!this.client?.connected) {
      console.warn('[WS] Chưa kết nối, gọi RealtimeService.connect() trước.');
      return () => {};
    }
    const sub = this.client.subscribe(`/topic/incidents/${incidentId}`, (m) => {
      try { cb(JSON.parse(m.body)); }
      catch { cb(m.body); }
    });
    this.extraSubs.push(sub);
    return () => {
      try { sub.unsubscribe(); } catch {}
      this.extraSubs = this.extraSubs.filter(s => s !== sub);
    };
  }

  /**
   * Gửi message lên server (nếu bạn có endpoint @MessageMapping)
   */
  send(destination: string, body: any) {
    if (!this.client?.connected) return;
    this.client.publish({
      destination,
      body: typeof body === 'string' ? body : JSON.stringify(body)
    });
  }

  subscribeTopic(topic: string, handler: (msg: any) => void): () => void {
    if (!this.client?.connected) {
      console.warn('[WS] Chưa kết nối, gọi connect() trước.');
      return () => {};
    }
    const sub = this.client.subscribe(topic, (m: IMessage) => {
      try { handler(JSON.parse(m.body)); } catch { handler(m.body); }
    });
    this.topicSubs.push(sub);
    return () => {
      try { sub.unsubscribe(); } catch {}
      this.topicSubs = this.topicSubs.filter(s => s !== sub);
    };
  }

  /**
   * Ngắt kết nối & dọn dẹp
   */
  disconnect() {
    try { this.notiSub?.unsubscribe(); } catch {}
    for (const s of this.extraSubs) { try { s.unsubscribe(); } catch {} }
    for (const s of this.topicSubs) { try { s.unsubscribe(); } catch {} }
    this.extraSubs = [];
    this.topicSubs = [];
    try { this.client?.deactivate(); } catch {}
    this.client = undefined;
    this.notiSub = undefined;
  }
}
