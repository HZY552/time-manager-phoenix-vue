<template>
  <div v-if="users.length > 0" class="p-4 d-flex flex-column justify-content-center align-items-center gap-2">
    <el-text class="fs-3 fw-bold mb-3">List Users</el-text>
    <div class="overflow-auto w-100" style="height: 55vh;">
      <el-card v-for="user in users" :key="user.id" class="p-4 w-100" shadow="hover">
        <div class="d-flex flex-row justify-content-between align-items-center gap-2">
          <el-text>ID : {{user.id}}</el-text>
          <el-text>Last Name : {{user.last_name}}</el-text>
          <el-text>First Name : {{user.first_name}}</el-text>
          <el-text>User Name : {{user.user_name}}</el-text>
          <el-text>Email : {{user.email}}</el-text>
          <el-button type="primary" size="large" @click="get_working_time_by_user(user.id)">Show Working Time</el-button>
        </div>
      </el-card>
    </div>
    <el-drawer v-model="show_working_time" direction="rtl" persistent size="50%">
      <template #header>
        <el-text class="fs-4 fw-bold mb-2">List Working Times</el-text>
      </template>
      <template #default>
        <div class="d-flex flex-row justify-content-end align-items-center gap-2 w-100">
          <el-button type="success" size="large" @click="get_graphs">Show graphs</el-button>
        </div>
        <el-card shadow="hover" v-for="working_time in list_working_times" :key="working_time.id" class="w-100 mt-2">
          <div class="d-flex flex-row justify-content-between align-items-center gap-2 w-75">
            <el-text>ID : {{ working_time.id }}</el-text>
            <el-text>Start : {{ formatDate(working_time.start) }}</el-text>
            <el-text>End : {{ formatDate(working_time.end) }}</el-text>
          </div>
        </el-card>
        <el-drawer
            v-model="show_graph"
            title="Graphs"
            :append-to-body="true"
            :before-close="handleClose"
        >
          <UserChartDemoComponent></UserChartDemoComponent>
        </el-drawer>
      </template>
      <template #footer>
        <div style="flex: auto">
          <el-button>cancel</el-button>
          <el-button type="primary">confirm</el-button>
        </div>
      </template>

    </el-drawer>
  </div>
  <div v-else>
    <el-text class="fs-3 fw-bold">No User Found !</el-text>
  </div>
</template>
<script lang="ts" setup>
import {onMounted, ref} from "vue";
import axios from "axios";
import {ElMessage} from "element-plus";
import UserChartDemoComponent from "@/components/UserChartDemoComponent.vue";

interface User {
  id: number,
  first_name: string,
  last_name: string,
  user_name: string,
  password: string,
  email: string
}

interface WorkingTime {
  id: number,
  start: string,
  end: string
}

const users = ref<User[]>([]);
const show_working_time = ref(false);
const list_working_times = ref<WorkingTime[]>([]);
const select_user_id = ref<number>(null);
const show_graph = ref<boolean>(false);

const get_users = async () => {
  await axios.get("http://localhost:4000/api/users",{
    withCredentials: true
  })
      .then((res) => {
        users.value = res.data.data;
        ElMessage.success("Users found!");
      }).catch(() => {
        ElMessage.error("Users not found!");
      })
}

const get_working_time_by_user = async (id: number) => {
  select_user_id.value = id;
  show_working_time.value = true;
  await axios.get(`http://localhost:4000/api/workingtimes/` + id,{
    withCredentials: true
  }).then((res) => {
    list_working_times.value = res.data.data;
    ElMessage.success("Working times found!");
  }).catch((error) => {
    ElMessage.error(error.response.data.message)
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

const get_graphs = () => {
  show_graph.value = true;
}

onMounted(async () => {
  await get_users();
  console.log(users.value)
})
</script>