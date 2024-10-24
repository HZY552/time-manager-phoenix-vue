import { createApp } from 'vue'
import App from './App.vue'
import router from "@/src/router";
import 'bootstrap/dist/css/bootstrap.min.css';
import 'bootstrap';
import ElementPlus from 'element-plus';
import 'element-plus/dist/index.css';
import '@/assets/css/style.css';
import axios from 'axios';

createApp(App)
    .use(router)
    .use(ElementPlus)
    .mount('#app');

// axios.defaults.withCredentials = true;
