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
        </div>
      </el-card>
    </div>
  </div>
  <div v-else>
    <el-text class="fs-3 fw-bold">No User Found !</el-text>
  </div>
</template>
<script lang="ts" setup>
import {onMounted, ref} from "vue";
import axios from "axios";
import {ElMessage} from "element-plus";

interface User {
  id: number,
  first_name: string,
  last_name: string,
  user_name: string,
  password: string,
  email: string
}

const users = ref<User[]>([]);

const get_users = async () => {
  await axios.get("http://localhost:4000/api/users")
      .then((res) => {
        users.value = res.data.data;
        ElMessage.success("Users found!");
      }).catch(() => {
        ElMessage.error("Users not found!");
      })
}

onMounted(async () => {
  await get_users();
  console.log(users.value)
})
</script>