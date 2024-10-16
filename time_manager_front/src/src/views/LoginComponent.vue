<template>
  <div class="d-flex flex-column justify-content-center align-items-center gap-3 w-100">
    <el-form :model="ruleForm" :rules="rules" ref="ruleFormRef" size="large" class="w-75">
      <el-form-item prop="email">
        <el-text>Email : </el-text>
        <el-input v-model="ruleForm.email"></el-input>
      </el-form-item>
      <el-form-item prop="email">
        <el-text>Password : </el-text>
        <el-input type="password" v-model="ruleForm.password"></el-input>
      </el-form-item>
      <el-form-item class="w-100">
        <el-button :disabled="is_loading" class="w-100" type="primary" size="large" @click="submitForm(ruleFormRef)">Login</el-button>
      </el-form-item>
    </el-form>
  </div>
</template>
<script lang="ts" setup>
import { ref } from 'vue';
import axios from "axios";
import { useCookies } from "vue3-cookies";

import {reactive} from "vue";
import {ElMessage, FormInstance, FormRules} from 'element-plus';

const { cookies } = useCookies();

interface Request {
  email: string;
  password: string;
}

const ruleFormRef = ref<FormInstance | null>(null);
const is_loading = ref<boolean>(false);
const token = ref<string | null>(null);
const user_role = ref<string | null>(null);

const ruleForm = reactive<Request>({
  email: "",
  password: ""
})

const rules = reactive<FormRules<Request>>({
  email: [{ required: true, message: "Please enter a valid email address" }],
  password: [{ required: true, message: "Please enter a valid password" }]
})

const submitForm = async (formEl: FormInstance | undefined) => {
  if (!formEl) {
    ElMessage.warning("Please complete the form !")
    return;
  }

  await formEl.validate((valid) => {
    if (valid) {
      is_loading.value = true;
      axios.post('http://localhost:4000/api/login',{
        email : ruleForm.email,
        password : ruleForm.password
      }).then((res) => {
        ElMessage.success("Login successful!");
        is_loading.value = false;
        token.value = res.data.token;
        cookies.set("token", token.value);
        // get user role function
        set_user_role(res.data.user_id);
        window.location.href = "/";
      }).catch((err) => {
        ElMessage.error(err.data);
        is_loading.value = false;
      })
    }
  });
}

  const set_user_role = async (user_id : number) => {
    axios.get('http://localhost:4000/api/users/' + user_id)
        .then((res) => {
          user_role.value = res.data.data.role;
          cookies.set("role", user_role.value);
          cookies.set('id', res.data.data.id);
          ElMessage.success("User roles found!");
        })
        .catch((error) => {
          ElMessage.error(error.response.data.message)
        })
  }


</script>