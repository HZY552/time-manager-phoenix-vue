<template>
  <div class="d-flex flex-column justify-content-center align-items-center gap-3 mt-2 w-100">
    <div class="d-flex flex-row justify-content-between align-items-center gap-2 w-50" v-if="role === 'user'" style="margin: 0 auto;">
      <el-button @click="set_time(true)" type="success" size="large" style="margin: 0 auto;" v-if="start_show">Start Work</el-button>

      <div class="d-flex flex-column justify-content-center align-items-center gap-4 w-100" v-if="!start_show">
        <el-text tag="b" class="fs-5" type="success">{{ formatElapsedTime(elapsedTime) }}</el-text>
        <el-button type="danger" size="large" style="margin: 0 auto;" @click="stopTimer">End Work</el-button>
      </div>

    </div>
    <el-text type="success" v-if="current_date !== null">Start At : {{ formatDate(current_date.datetime) }}</el-text>
    <UserChartComponent></UserChartComponent>
  </div>
</template>

<script lang="ts" setup>
import UserChartComponent from "@/components/UserChartComponent.vue";
import axios from "axios";
import { onMounted, ref } from "vue";
import { ElMessage } from "element-plus";
import { useCookies } from "vue3-cookies";

const role = ref<string | null>(null);
const start_show = ref<boolean>(true);
const user_id = ref<string | null>(null);
const current_date = ref<TimeApi | null>(null);
const elapsedTime = ref<number>(0);
let startTime: number | null = null;
let timer: number | undefined;
const { cookies } = useCookies();

interface TimeApi {
  utc_offset: string;
  timezone: string;
  day_of_week: string;
  day_of_year: string;
  datetime: string;
  utc_datetime: string;
  unixtime: number;
  raw_offset: number;
  week_number: string;
  dst: boolean;
  abbreviation: string;
  dst_offset: number;
  dst_from: string;
  dst_until: string;
  client_ip: string;
}

const startTimer = (): void => {
  if (startTime !== null) {
    timer = window.setInterval(() => {
      elapsedTime.value = Date.now() - startTime;
      console.log("Elapsed Time: ", elapsedTime.value);
    }, 1000);
  }
};

const stopTimer = async (): Promise<void> => {
  if (timer !== undefined) {
    clearInterval(timer);
    timer = undefined;
    console.log("Timer Stopped");

    const endTime = new Date().toISOString();
    await set_time(false);
    
    if (startTime) {
      const startTimeFormatted = new Date(startTime).toISOString();
      await set_working_time(startTimeFormatted, endTime);
    }
  }
};

const set_working_time = async (start_time: string, end_time: string): Promise<void> => {
  try {
    if (user_id.value) {
      await axios.post(
        `http://localhost:4000/api/workingtimes/${user_id.value}`,
        {
          working_time: {
            start: start_time,
            end: end_time,
          },
        },
        {
          withCredentials: true,
        }
      );

      elapsedTime.value = 0;
      start_show.value = true;
      startTime = null;
      cookies.remove("is_start"); // Supprimer le cookie quand le travail est terminé
      ElMessage.success("Working time saved successfully!");
    }
  } catch (e) {
    console.log(e);
    ElMessage.error("Failed to save working time.");
  }
};

const get_user_info = async () => {
  try {
    const response = await axios.get('http://localhost:4000/api/check_user', {
      withCredentials: true,
    });

    role.value = response.data.role;
    user_id.value = response.data.user_id;
    
    // Vérifier l'état du cookie après avoir obtenu les informations utilisateur
    checkWorkStatus();
  } catch (err) {
    console.log(err);
  }
};

// Nouvelle fonction pour vérifier l'état du travail
const checkWorkStatus = () => {
  const isStarted = cookies.get("is_start");
  if (isStarted === "true") {
    start_show.value = false;
    startTime = new Date().getTime(); // Réinitialiser le temps de début
    startTimer();
  }
};

const set_time = async (is_start: boolean): Promise<void> => {
  const currentSystemTime = new Date().toISOString();

  cookies.set("is_start", is_start.toString());
  await axios
    .post(
      'http://localhost:4000/api/clocks/' + user_id.value,
      {
        clock: {
          time: currentSystemTime,
          status: is_start,
        },
      },
      {
        withCredentials: true,
      }
    )
    .then(() => {
      ElMessage.success(is_start ? 'Start Time set successfully!' : 'End Time set successfully!');
      if (is_start) {
        start_show.value = false;
        startTime = new Date().getTime();
        startTimer();
      }
    })
    .catch((error) => {
      ElMessage.error(error.message);
    });
};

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

const formatElapsedTime = (milliseconds: number) => {
  const seconds = Math.floor(milliseconds / 1000) % 60;
  const minutes = Math.floor(milliseconds / 1000 / 60) % 60;
  const hours = Math.floor(milliseconds / 1000 / 60 / 60);

  return `${hours.toString().padStart(2, '0')}:${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`;
};

onMounted(async () => {
  await get_user_info();
});
</script>