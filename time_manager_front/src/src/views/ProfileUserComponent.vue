<template>
  <div class="d-flex flex-column justify-content-center align-items-center gap-3 p-4">
    <el-text class="fs-4 fw-bold">User Profile</el-text>
    <div class="w-75 overflow-auto" v-if="users.length > 0" style="max-height: 400px;">
      <el-card v-for="user in users" :key="user.id" class="p-4 w-100" shadow="hover" style="cursor: pointer;" @click="select_user(user.id)">
        <div class="d-flex flex-row justify-content-between align-items-center gap-2">
          <el-text>ID : {{user.id}}</el-text>
          <el-text>Last Name : {{user.last_name}}</el-text>
          <el-text>First Name : {{user.first_name}}</el-text>
          <el-text>User Name : {{user.user_name}}</el-text>
          <el-text>Email : {{user.email}}</el-text>
        </div>
      </el-card>
    </div>
    <div class="w-75 overflow-auto">
      <el-form size="large" :model="ruleUserData" :rules="rulesUserForm" ref="ruleUserFormRef" class="d-flex flex-column justify-content-center align-items-center gap-3 w-100">
        <div class="d-flex flex-row justify-content-center align-items-center gap-3 w-100">
          <el-form-item prop="email" class="w-50">
            <el-text>Email</el-text>
            <el-input v-model="ruleUserData.email" disabled></el-input>
          </el-form-item>
          <el-form-item prop="user_name" class="w-50">
            <el-text>User Name</el-text>
            <el-input v-model="ruleUserData.user_name"></el-input>
          </el-form-item>
        </div>
        <div class="d-flex flex-row justify-content-center align-items-center gap-3 w-100">
          <el-form-item prop="last_name" class="w-50">
            <el-text>Last Name</el-text>
            <el-input v-model="ruleUserData.last_name"></el-input>
          </el-form-item>
          <el-form-item prop="first_name" class="w-50">
            <el-text>First Name</el-text>
            <el-input v-model="ruleUserData.first_name"></el-input>
          </el-form-item>
        </div>
        <el-button type="primary" size="large" @click="update_user(ruleUserFormRef)">Update</el-button>
      </el-form>
    </div>
  </div>
</template>
<script lang="ts" setup>

import {onMounted, reactive, ref} from "vue";
import {ElMessage, FormInstance } from 'element-plus'
import axios from "axios";
import {useCookies} from "vue3-cookies";

interface User {
  id: number,
  first_name: string,
  last_name: string,
  user_name: string,
  password: string,
  email: string
}

const ruleUserFormRef = ref<FormInstance | null>(null);
const users = ref<User[]>([]);

const ruleUserData = reactive<User>({
  first_name: "",
  last_name: "",
  user_name: "",
  email: "",
  password: ""
});

const select_user = () => {
  axios.get(`http://localhost:4000/api/users/` + useCookies().cookies.get('id'),{
    withCredentials: true
  })
      .then((res) => {
        ruleUserData.first_name = res.data.data.first_name;
        ruleUserData.last_name = res.data.data.last_name;
        ruleUserData.user_name = res.data.data.user_name;
        ruleUserData.password = res.data.data.password;
        ruleUserData.email = res.data.data.email;
      }).catch((error) => {
    ElMessage.error(error.data)
  })
}

onMounted(async () => {
  await select_user();
})


const update_user = async (formEl: FormInstance | undefined) => {
  if (!formEl) {
    ElMessage.warning("Please complete the form !")
    return;
  }

  await formEl.validate((valid) => {
    if (valid) {
      axios.put("http://localhost:4000/api/users/" + useCookies().cookies.get('id'),{
        user : {
          email : ruleUserData.email,
          last_name : ruleUserData.last_name,
          user_name : ruleUserData.user_name,
          password: ruleUserData.password,
          first_name: ruleUserData.first_name
        }
      },{
        withCredentials: true
      }).then(() => {
        ElMessage.success('Update success !');
      }).catch((error) => {
        ElMessage.error(error.data)
      })
    } else {
      ElMessage.error("Please complete the form !")
    }
  });
}





</script>