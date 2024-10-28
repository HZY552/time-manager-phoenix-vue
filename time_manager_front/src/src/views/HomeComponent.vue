<template>
  <div class="d-flex flex-column justify-content-center align-items-center gap-3 mt-2 w-100">
    <div class="d-flex flex-row justify-content-between align-items-center gap-2 w-50" style="margin: 0 auto;">
      <el-button @click="set_time(true)" type="success" size="large" style="margin: 0 auto;" v-if="start_show">Start Work</el-button>

      <div class="d-flex flex-column justify-content-center align-items-center gap-4 w-100" v-if="!start_show">
        <el-text tag="b" class="fs-5" type="success">{{ formatElapsedTime(elapsedTime) }}</el-text>
        <el-button type="danger" size="large" style="margin: 0 auto;" @click="stopTimer">End Work</el-button>
      </div>
    </div>
    <el-text type="success" v-if="start_time">Start At: {{ formatDate(start_time) }}</el-text>
    <UserChartComponent></UserChartComponent>
  </div>
</template>

<script lang="ts" setup>
import UserChartComponent from "@/components/UserChartComponent.vue";
import axios from "axios";
import { onMounted, ref } from "vue";
import { ElMessage } from "element-plus";
import { useCookies } from "vue3-cookies";

interface Clock {
  id: number;
  status: boolean;
  time: string;
}

interface UserInfo {
  role: string;
  user_id: number;
}

const userInfo = ref<UserInfo | null>(null);
const start_show = ref<boolean>(true);
const start_time = ref<string | null>(null);
const elapsedTime = ref<number>(0);
const currentClockId = ref<number | null>(null);
let startTime: number | null = null;
let timer: number | undefined;
const { cookies } = useCookies();

// Fonction pour obtenir l'offset en millisecondes pour la France
const getFranceOffset = (): number => {
  // Offset de base en millisecondes (1 heure = 3600000 ms)
  const baseOffset = 3600000;
  const now = new Date();
  // Vérifier si on est en heure d'été
  const stdTimezoneOffset = Math.max(
    new Date(now.getFullYear(), 0, 1).getTimezoneOffset(),
    new Date(now.getFullYear(), 6, 1).getTimezoneOffset()
  );
  const isDST = now.getTimezoneOffset() < stdTimezoneOffset;
  // Retourner 2 heures en ms si heure d'été, 1 heure sinon
  return baseOffset * (isDST ? 2 : 1);
};

// Fonction pour convertir le temps UTC en temps local français
const convertToLocalTime = (utcTimeString: string): number => {
  const date = new Date(utcTimeString);
  const franceOffset = getFranceOffset();
  return date.getTime() + franceOffset;
};

const startTimer = (): void => {
  if (startTime !== null) {
    // Mise à jour initiale immédiate
    elapsedTime.value = Date.now() - startTime;
    
    timer = window.setInterval(() => {
      elapsedTime.value = Date.now() - startTime;
    }, 1000);
  }
};

const getClockById = async (clockId: number): Promise<Clock> => {
  try {
    const response = await axios.get(
      `http://localhost:4000/api/clocks_id/${clockId}`,
      { withCredentials: true }
    );
    return response.data.data;
  } catch (error) {
    console.error("Error getting clock by ID:", error);
    throw error;
  }
};

const stopTimer = async (): Promise<void> => {
  if (timer !== undefined && currentClockId.value) {
    clearInterval(timer);
    timer = undefined;

    try {
      const clockData = await getClockById(currentClockId.value);
      if (!clockData || !clockData.status) {
        throw new Error("No active clock found");
      }
      
      const startTimeFromClock = clockData.time;
      const endTime = new Date().toISOString();
      
      await set_time(false);
      await set_working_time(startTimeFromClock, endTime, clockData.id);
    } catch (error) {
      console.error("Error in stop timer process:", error);
      ElMessage.error("Failed to complete the stop timer process");
    }
  }
};

const set_working_time = async (start: string, end: string, clockId: number): Promise<void> => {
  try {
    if (userInfo.value?.user_id) {
      await axios.post(
        `http://localhost:4000/api/workingtimes/${userInfo.value.user_id}`,
        {
          working_time: {
            start,
            end,
            clock_id: clockId
          },
        },
        { withCredentials: true }
      );

      elapsedTime.value = 0;
      start_show.value = true;
      startTime = null;
      currentClockId.value = null;
      start_time.value = null;
      
      cookies.remove("is_start");
      cookies.remove("clock_id");
      
      ElMessage.success("Working time saved successfully!");
    }
  } catch (e) {
    console.error("Error saving working time:", e);
    ElMessage.error("Failed to save working time.");
  }
};

const get_user_info = async () => {
  try {
    const response = await axios.get('http://localhost:4000/api/check_user', {
      withCredentials: true,
    });

    userInfo.value = {
      role: response.data.role,
      user_id: response.data.user_id
    };
    
    checkWorkStatus();
  } catch (err) {
    console.error("Error getting user info:", err);
    ElMessage.error("Failed to get user information");
  }
};

const checkWorkStatus = async () => {
  const isStarted = cookies.get("is_start");
  const savedClockId = cookies.get("clock_id");
  
  if (isStarted === "true" && savedClockId) {
    try {
      const clockData = await getClockById(parseInt(savedClockId));
      if (clockData && clockData.status) {
        start_show.value = false;
        currentClockId.value = clockData.id;
        start_time.value = clockData.time;
        startTime = convertToLocalTime(clockData.time);
        startTimer();
      } else {
        cookies.remove("is_start");
        cookies.remove("clock_id");
      }
    } catch (error) {
      console.error("Error checking work status:", error);
    }
  }
};

const set_time = async (is_start: boolean): Promise<void> => {
  try {
    if (!userInfo.value?.user_id) {
      throw new Error("No user ID available");
    }

    const currentTime = new Date().toISOString();

    const response = await axios.post(
      `http://localhost:4000/api/clocks/${userInfo.value.user_id}`,
      {
        clock: {
          time: currentTime,
          status: is_start,
        },
      },
      { withCredentials: true }
    );

    if (is_start && response.data.id) {
      currentClockId.value = response.data.id;
      const clockData = await getClockById(response.data.id);
      start_time.value = clockData.time;
      
      cookies.set("clock_id", response.data.id.toString());
      cookies.set("is_start", "true");
      
      start_show.value = false;
      startTime = convertToLocalTime(clockData.time);
      startTimer();
    }

    ElMessage.success(is_start ? 'Start Time set successfully!' : 'End Time set successfully!');
  } catch (error) {
    console.error("Error setting time:", error);
    ElMessage.error("Failed to set time");
  }
};

const formatDate = (dateString: string | null) => {
  if (!dateString) {
    return 'Invalid date';
  }

  const date = new Date(dateString);
  const franceOffset = getFranceOffset();
  const localDate = new Date(date.getTime() + franceOffset);

  if (isNaN(localDate.getTime())) {
    return 'Invalid date';
  }

  const day = localDate.getDate().toString().padStart(2, '0');
  const month = (localDate.getMonth() + 1).toString().padStart(2, '0');
  const year = localDate.getFullYear();
  const hours = localDate.getHours().toString().padStart(2, '0');
  const minutes = localDate.getMinutes().toString().padStart(2, '0');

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