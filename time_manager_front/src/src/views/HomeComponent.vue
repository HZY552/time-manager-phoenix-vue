<template>
  <div class="d-flex flex-column justify-content-center align-items-center gap-3 mt-2 w-100">
    <el-text class="fs-3 fw-bold">TIME MANAGER</el-text>
    <div class="d-flex flex-row justify-content-between align-items-center gap-2 w-50" v-if="role === 'user'" style="margin: 0 auto;">
      <el-button @click="get_current_time" type="success" size="large" style="margin: 0 auto;" v-if="current_date === null">Get Current Time</el-button>
      <el-button @click="set_start_time" type="success" size="large" style="margin: 0 auto;" v-if="start_show && current_date !== null">Start Work</el-button>
      <el-button type="danger" size="large" style="margin: 0 auto;" v-if="!start_show">End Work</el-button>
    </div>
    <el-text type="success" v-if="current_date !== null">Start At : {{ formatDate(current_date.datetime) }}</el-text>
    <UserChartComponent></UserChartComponent>*
  </div>

</template>
<script lang="ts" setup>
import UserChartComponent from "@/components/UserChartComponent.vue";
import axios from "axios";
import {onMounted,ref} from "vue";
import {ElMessage} from "element-plus";
import { useCookies } from "vue3-cookies";

const token = ref<string | null>(null);
const role = ref<string | null>(null);
const cookies = useCookies();
const start_show = ref<boolean>(true);
const user_id = ref<string | null>(null);
const current_date = ref<TimeApi | null>(null);

interface TimeApi {
  utc_offset : string;
  timezone : string;
  day_of_week : string;
  day_of_year : string;
  datetime : string;
  utc_datetime : string;
  unixtime : number;
  raw_offset : number;
  week_number : string;
  dst : boolean;
  abbreviation : string;
  dst_offset : number;
  dst_from : string;
  dst_until : string;
  client_ip : string;
}

const check_user_login = async () => {
  axios.get('http://localhost:8080/login').then((res) => {
    token.value = res.data.data.token;
    ElMessage.success('Login successfully!');
  }).catch((error) => {
    ElMessage.error(error);
    document.location.href = "/login";
  })
}

const check_token_from_cookies = async () => {
  token.value = cookies.cookies.get('token');
  role.value = cookies.cookies.get('role');
  user_id.value = cookies.cookies.get('id');
}

onMounted(async () => {
  await check_token_from_cookies();

  if (token.value){
    ElMessage.success('User Checked');
  }else{
    ElMessage.error('User Checked');
    await check_user_login();
  }

})

const set_start_time = async () => {
  await get_current_time()

  if (current_date.value !== null){
    await axios.post('http://localhost:4000/api/clocks/' + user_id.value, {
      clock : {
        time : current_date.value.datetime,
        status : true
      }
    },{
      headers: {
        'Authorization': 'Bearer YOUR_TOKEN_HERE',
        'Accept': 'application/json'
      }
    }).then(() => {
      ElMessage.success('Start Time');
      start_show.value = false;
    }).catch((error) => {
      ElMessage.error(error);
    })
  }
}

const get_current_time = async () => {
  axios.get('https://worldtimeapi.org/api/timezone/Europe/Paris').then((res) => {
    current_date.value = res.data;
    ElMessage.success('Got Current Time');
  }).catch(() => {
    ElMessage.error('Not Found Date Time Form Api ! ')
  })
}

const formatDate = (dateString: string) => {
  if (!dateString) {
    return 'Invalid date';
  }

  const date = new Date(dateString);

  if (isNaN(date.getTime())) {
    return 'Invalid date';
  }

  const day = date.getDate().toString().padStart(2, '0');
  const month = (date.getMonth() + 1).toString().padStart(2, '0');
  const year = date.getFullYear();
  const hours = date.getHours().toString().padStart(2, '0');
  const minutes = date.getMinutes().toString().padStart(2, '0');

  return `${day}/${month}/${year} ${hours}:${minutes}`;
};

</script>