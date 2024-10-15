<script lang="ts" setup>
import { reactive, ref } from 'vue'
import { ElMessage, FormInstance, FormRules } from 'element-plus'
import axios from "axios";

// Define the interface for the form
interface RuleForm {
  start_time: string, 
  end_time: string,   
}

interface FindData {
  request_user_name: string;
}

interface User {
  id: number;
  first_name: string;
  last_name: string;
  user_name: string;
  email: string;
}

// Define references and reactive properties
const ruleFormRef = ref<FormInstance | null>(null);
const userID = ref<number | null>(null); // Define userID
const request_url = ref<string | null>(null);
const users = ref<User[]>([]); // To store users list
const post_loading = ref<boolean>(false);
const ruleFindData = reactive<FindData>({
  request_user_name: "",
});

// Initialisation du ruleform
const ruleForm = reactive<RuleForm>({
  start_time: '',
  end_time: ''
});

// Definir les regles de validations 
const rules = reactive<FormRules<RuleForm>>({
  start_time: [{ required: true, message: 'Start time is required' }],
  end_time: [{ required: true, message: 'End time is required' }],
});

// Function to handle form submission
const submitForm = async (formEl: FormInstance | undefined) => {
  if (!formEl) {
    ElMessage.warning("Please complete the form!");
    return;
  }

  await formEl.validate((valid) => {
    if (valid) {
      if (ruleFindData.request_user_name) {
        request_url.value =
          "http://localhost:4000/api/users/?username=" +
          ruleFindData.request_user_name;

        axios.get(request_url.value)
          .then((res) => {
            console.log("Users response:", res.data);
            users.value = res.data.data;
            
            if (users.value.length === 1) {
              userID.value = users.value[0].id; // If there's only one user, auto-select
            } else if (users.value.length > 1) {
              ElMessage.success("Multiple users found, please select one.");
            } else {
              ElMessage.warning("User not found!");
            }
            post_loading.value = true;
           
            try {
              // Utilisation d'axios pour l'envoi de la requete POST
              if (userID.value !== null) {
                axios.post(`http://localhost:4000/api/workingtimes/${userID.value}`, {
                  workingtime: {
                    start: ruleForm.start_time,
                    end: ruleForm.end_time,
                  
                  }
                }).then(() => {
                  ElMessage.success("Form submitted successfully!");
                  post_loading.value = false;
                }).catch((err) => {
                  ElMessage.error(err.response.data.message);
                  post_loading.value = false;
                });
              }
            } catch (err) {
              ElMessage.error("An error occurred while submitting the form.");
            }
          })
          .catch(() => {
            ElMessage.error("Error fetching user data");
          });
      }
    } else {
      ElMessage.error("Please complete the form!");
    }
  });
};
</script>



<template>
  <div class="d-flex flex-column justify-content-center align-items-center gap-3">
    <el-text class="fs-4 fw-bold">Add My Working Time</el-text>
    <el-form ref="ruleFormRef" :model="ruleForm" :rules="rules" size="large" class="w-75">
      <div class="d-flex flex-row justify-content-between align-items-end gap-3 w-100">
        <el-form-item prop="start_time" style="width: 45%">
          <el-text>Start time</el-text>
          <el-input v-model="ruleForm.start_time" autocomplete="off" clearable></el-input>
        </el-form-item>
        <el-form-item prop="end_time" style="width: 45%">
          <el-text>End Time</el-text>
          <el-input v-model="ruleForm.end_time" autocomplete="off" clearable></el-input>
        </el-form-item>
      </div>
      <div class="d-flex flex-row justify-content-between align-items-end gap-3 w-100">
        <el-form-item prop="user_name" style="width: 100%">
          <el-text>Username</el-text>
          <el-input v-model="ruleFindData.request_user_name" autocomplete="off" clearable></el-input>
        </el-form-item>
      </div>
      <el-form-item class="w-100">
        <el-button :loading="post_loading" @click="submitForm(ruleFormRef)" type="primary" class="w-100">Let's Go</el-button>
      </el-form-item>
    </el-form>
  </div>
</template>
