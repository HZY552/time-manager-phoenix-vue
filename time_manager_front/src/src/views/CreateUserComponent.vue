<template>
  <div class="d-flex flex-column justify-content-center align-items-center gap-3">
    <el-text class="fs-4 fw-bold">Create User</el-text>
    <el-form ref="ruleFormRef" :model="ruleForm" :rules="rules" size="large" class="w-75">
      <div class="d-flex flex-row justify-content-center align-items-center gap-3">
        <el-form-item prop="first_name" class="w-50">
          <el-text>First Name</el-text>
          <el-input v-model="ruleForm.first_name" autocomplete="off" clearable></el-input>
        </el-form-item>
        <el-form-item prop="last_name" class="w-50">
          <el-text>Last Name</el-text>
          <el-input v-model="ruleForm.last_name" autocomplete="off" clearable></el-input>
        </el-form-item>
      </div>
      <div class="d-flex flex-row justify-content-center align-items-center gap-3">
        <el-form-item prop="user_name" class="w-50">
          <el-text>User Name</el-text>
          <el-input v-model="ruleForm.user_name" autocomplete="off" clearable></el-input>
        </el-form-item>
        <el-form-item prop="email" class="w-50">
          <el-text>Email</el-text>
          <el-input v-model="ruleForm.email" autocomplete="off" clearable></el-input>
        </el-form-item>
      </div>
      <div class="d-flex flex-row justify-content-center align-items-center gap-3">
        <el-form-item prop="password" class="w-50">
          <el-text>Password</el-text>
          <el-input v-model="ruleForm.password" type="password" autocomplete="off" clearable></el-input>
        </el-form-item>
        <el-form-item prop="password_confirmation" class="w-50">
          <el-text>Password</el-text>
          <el-input v-model="ruleForm.password_confirmation" type="password" autocomplete="off" clearable></el-input>
        </el-form-item>
      </div>
      <el-form-item class="w-100">
        <el-button :loading="post_loading" @click="submitForm(ruleFormRef)" type="primary" class="w-100">Create</el-button>
      </el-form-item>
    </el-form>
  </div>
</template>
<script lang="ts" setup>

import { reactive, ref } from 'vue'
import {ElMessage, FormInstance, FormRules} from 'element-plus'
import axios from "axios";

interface RuleForm {
  id: number,
  first_name: string,
  last_name: string,
  user_name: string,
  password: string,
  password_confirmation: string,
  email: string
}

const ruleFormRef = ref<FormInstance | null>(null);
const post_loading = ref<boolean>(false);

const ruleForm = reactive<RuleForm>({
  id : 0,
  first_name: '',
  last_name: '',
  user_name: '',
  password: '',
  password_confirmation: '',
  email: ''
})

const validatePasswordConfirmation = (rule: any, value: string, callback: any) => {
  if (value === '') {
    callback(new Error('Please enter the password confirmation'));
  } else if (value !== ruleForm.password) {
    callback(new Error('Passwords do not match'));
  } else {
    callback();
  }
};


const rules = reactive<FormRules<RuleForm>>({
  first_name: [{ required: true, message: 'First Name is required' }],
  last_name: [{ required: true, message: 'Last Name is required' }],
  user_name: [{ required: true, message: "Please enter user name"}],
  password: [{ required: true, message: "Please enter password"}],
  password_confirmation: [{ required: true, message: "Please enter password"},
    { validator: validatePasswordConfirmation, trigger: 'blur' }],
  email: [{ required: true, message: "Please enter email" }]
})

const submitForm = async (formEl: FormInstance | undefined) => {
  if (!formEl) {
    ElMessage.warning("Please complete the form !")
    return;
  }

  await formEl.validate((valid) => {
    if (valid) {
      post_loading.value = true;
      axios.post("http://localhost:4000/api/users", {
        user : {
          email : ruleForm.email,
          password : ruleForm.password,
          first_name : ruleForm.first_name,
          last_name : ruleForm.last_name,
          user_name : ruleForm.user_name,
          role : "user"
        }
      },{
        withCredentials: true
      }).then(() => {
        ElMessage.success("submit!");
        post_loading.value = false;
      }).catch(err => {
        ElMessage.error(err.response.data.message);
        post_loading.value = false;
        console.log(err)
      })
    } else {
      ElMessage.error("Please complete the form !")
    }
  });
};
</script>