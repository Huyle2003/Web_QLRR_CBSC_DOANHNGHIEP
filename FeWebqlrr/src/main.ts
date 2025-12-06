import './polyfills';
import { bootstrapApplication } from '@angular/platform-browser';
import { App } from './app/app';
import { appConfig } from './app/app.config';
import 'bootstrap/dist/js/bootstrap.bundle.min.js';
import 'admin-lte/dist/js/adminlte.min.js';

import * as jQuery from 'jquery';
(window as any).$ = (window as any).jQuery = jQuery;

bootstrapApplication(App, appConfig).catch(err => console.error(err));
