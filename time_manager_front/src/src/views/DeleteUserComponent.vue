<template>
  <div class="p-4 d-flex flex-column justify-content-center align-items-center gap-3">
    <el-text class="fs-4 fw-bold">Found a user</el-text>
    <el-card shadow="hover" class="w-75" v-if="!select_user_id">
      <el-form ref="ruleFindFormRef" :model="ruleFindData" :rules="rulesFindForm" class="d-flex flex-column justify-content-start align-items-start gap-3 w-100" size="large">
        <el-text class="fs-6 fw-bold">Find the user you want to modify (email, username)</el-text>
        <div class="d-flex flex-row justify-content-between align-items-end gap-3 w-100">
          <el-form-item prop="request_email" style="width: 45%">
            <el-text>User Email : </el-text>
            <el-input v-model="ruleFindData.request_email" type="text" clearable autocomplete="off"></el-input>
          </el-form-item>
          <el-form-item prop="request_user_name" style="width: 45%">
            <el-text>User Name : </el-text>
            <el-input v-model="ruleFindData.request_user_name" type="text" clearable autocomplete="off"></el-input>
          </el-form-item>
          <el-form-item>
            <el-button type="primary" size="large" @click="submitForm(ruleFindFormRef)">Get</el-button>
          </el-form-item>
        </div>
      </el-form>
    </el-card>
    <div class="w-75 overflow-auto" v-if="users.length > 0 && !select_user_id" style="max-height: 400px;">
      <el-card v-for="user in users" :key="user.id" class="p-4 w-100" shadow="hover">
        <div class="d-flex flex-row justify-content-between align-items-center gap-2">
          <el-text>ID : {{user.id}}</el-text>
          <el-text>Last Name : {{user.last_name}}</el-text>
          <el-text>First Name : {{user.first_name}}</el-text>
          <el-text>User Name : {{user.user_name}}</el-text>
          <el-text>Email : {{user.email}}</el-text>
          <el-button type="danger" size="large" @click="delete_user(user.id)">Delete</el-button>
        </div>
      </el-card>
    </div>
  </div>
</template>
<script lang="ts" setup>

import {reactive, ref} from "vue";
import {ElMessage, FormInstance, FormRules} from "element-plus";
import axios from "axios";

interface FindData {
  request_email: string,
  request_user_name: string
}

interface User {
  id: number,
  first_name: string,
  last_name: string,
  user_name: string,
  password: string,
  email: string
}

const ruleFindFormRef = ref<FormInstance | null>(null);

const users = ref<User[]>([]);

const request_url = ref<string>(null);

const ruleFindData = reactive<FindData>({
  request_email: "",
  request_user_name: ""
})

const rulesFindForm = reactive<FormRules<FindData>>({
  request_email: [{ required: false, message: "Please enter anything" }],
  request_user_name: [{ required: false, message: "Please enter anything" }],
})

const submitForm = async (formEl: FormInstance | undefined) => {
  if (!formEl) {
    ElMessage.warning("Please complete the form !")
    return;
  }

  await formEl.validate((valid) => {
    if (valid) {
      if (ruleFindData.request_email) {
        request_url.value = "http://localhost:4000/api/users/?email=" + ruleFindData.request_email;
      }

      if (ruleFindData.request_user_name) {
        request_url.value = "http://localhost:4000/api/users/?username=" + ruleFindData.request_user_name;
      }

      if (ruleFindData.request_email && ruleFindData.request_user_name) {
        request_url.value = "http://localhost:4000/api/users/?email=" + ruleFindData.request_email + "&username=" + ruleFindData.request_user_name;
      }

      axios.get(request_url.value,{
        withCredentials: true
      }).then((res) => {
        users.value = res.data.data;
      }).catch((error) => {
        ElMessage.error(error.data)
      })
    } else {
      ElMessage.error("Please complete the form !")
    }
  });
};

const delete_user = async (user_id : number) => {
  if (!user_id) {
    ElMessage.error('Not found User Id ! ');
  }

  axios.delete('http://localhost:4000/api/users/' + user_id,{
    withCredentials: true
  }).then(() => {
    ElMessage.success("User Deleted Successfully!");
  }).catch((error) => {
    ElMessage.error(error.response.data.message)
  })
}

</script>