import { Routes } from '@angular/router';
import { Login } from './login/login';
import { ShellComponent } from './layout/shell.component';
import { DashboardComponent } from './pages/dashboard/dashboard.component';
import { IncidentsComponent } from './pages/incidents/incidents.component';
import { DepartmenIncidentDetailComponent } from './pages/department-incident-detail/department-incident-detail.component';
import { ReportComponent } from './pages/report/report.component';
import { AssignDepartment } from './pages/departments/departments.component';
import { AssignComponent } from './pages/assign/assign.component';
import { IncidentDetailComponent } from './pages/incident-detail/incident-detail.component';
import { TasksComponent } from './pages/tasks/tasks.component';
import { TasksIncidentComponent } from './pages/TaskIncident/task-incident.component';
import { NotificationsComponent } from './pages/notifications/notifications.component';
import { SupportComponent } from './pages/support/support.component';

import { IncidentNewComponent} from './pages/dashboard/Incident-New/IncidentNew.component';
import { IncidentListComponent } from './pages/dashboard/Incident-List/IncidentList.component';
import { IncidentProcessingComponent } from './pages/dashboard/Incident-Processing/IncidentProcessing.component';
import { IncidentRejectedComponent } from './pages/dashboard/Incident-Rejected/IncidentRejected.component';
import { IncidentCompletedComponent } from './pages/dashboard/Incident-Completed/IncidentCompleted.component';

import { inject } from '@angular/core';
import { CanActivateFn, Router } from '@angular/router';
import { guestGuard } from './core/auth.guard';
import { roleGuard } from './guards/role-guard';

export const authGuard: CanActivateFn = () => {
  const router = inject(Router);
  const token = localStorage.getItem('access_token');
  if (!token) {
    router.navigateByUrl('/login');
    return false;
  }
  return true;
};

export const routes: Routes = [
  { path: 'login', component: Login, canActivate: [guestGuard] },
{
  path: '',
  component: ShellComponent,
  canActivate: [authGuard],
  children: [
   { path: 'dashboard', component: DashboardComponent },
   { path: 'incidents', component: IncidentsComponent },
    { path: 'report', component: ReportComponent},
    { path: 'departmen-incident/:id', component: DepartmenIncidentDetailComponent},
    { path: 'departments', component: AssignDepartment, canActivate: [roleGuard],data: { roles: ['ADMIN','MANAGER'] }},

    { path: 'support', component: SupportComponent, canActivate: [roleGuard],data: { roles: ['ADMIN','MANAGER'] }},

    { path: 'assign', component: AssignComponent , canActivate: [roleGuard],data: { roles: ['ADMIN','MANAGER','DEPT_MANAGER'] }},
    { path: 'incident/:id', component: IncidentDetailComponent },
    { path: 'tasks', component: TasksComponent , canActivate: [roleGuard],data: { roles: ['ADMIN','MANAGER','DEPT_MANAGER','TECH'] }},
    { path: 'task-incident/:id', component: TasksIncidentComponent },
    { path: 'notifications', component: NotificationsComponent },
    { path: '', pathMatch: 'full', redirectTo: 'all' },
    { path: 'all', component: IncidentListComponent },          // tổng danh sách sự cố
    { path: 'processing', component: IncidentProcessingComponent }, // đang xử lý
    { path: 'completed', component: IncidentCompletedComponent },   // đã hoàn thành
    { path: 'new', component: IncidentNewComponent },               // sự cố mới
    { path: 'rejected', component: IncidentRejectedComponent },     // bị từ chối

    { path: '', pathMatch: 'full', redirectTo: 'dashboard' }

  ]
},
  { path: '**', redirectTo: '' }
];
