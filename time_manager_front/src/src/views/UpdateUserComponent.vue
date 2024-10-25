<template>
  <div class="d-flex flex-column justify-content-center align-items-center gap-3 p-4">
    <el-text class="fs-4 fw-bold">Update User</el-text>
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
    <el-card v-else shadow="hover" class="w-75">
      <el-text class="fs-5 w-100 text-center fw-bold">Selected User ID : {{select_user_id}}</el-text>
    </el-card>
    <div class="w-75 overflow-auto" v-if="users.length > 0 && !select_user_id" style="max-height: 400px;">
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
    <div class="w-75 overflow-auto" v-if="select_user_id">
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
        <el-form-item prop="manager_id" class="w-100">
          <el-text>Manager</el-text>
          <el-select
            v-model="ruleUserData.manager_id"
            class="w-100"
            placeholder="Select a manager"
            clearable
          >
            <el-option
              v-for="manager in managers"
              :key="manager.id"
              :label="`${manager.first_name} ${manager.last_name}`"
              :value="manager.id"
            >
            </el-option>
          </el-select>
        </el-form-item>
        <el-form-item prop="password" class="w-100">
          <el-text>Password</el-text>
          <el-input v-model="ruleUserData.password" type="password" disabled></el-input>
        </el-form-item>
        <div class="d-flex flex-row justify-content-center gap-3">
          <el-button type="primary" size="large" @click="update_user(ruleUserFormRef)">Update</el-button>
          <el-button type="default" size="large" @click="cancelEdit">Cancel</el-button>
        </div>
      </el-form>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { reactive, ref, onMounted } from "vue";
import { ElMessage, FormInstance, FormRules } from 'element-plus'
import axios from "axios";
import { useCookies } from "vue3-cookies";
import { useRouter } from 'vue-router';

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
  email: string,
  manager_id: number | null
}

const ruleFindFormRef = ref<FormInstance | null>(null);
const ruleUserFormRef = ref<FormInstance | null>(null);
const users = ref<User[]>([]);
const managers = ref<Array<any>>([]);
const select_user_id = ref<number | null>(null);
const loading_managers = ref<boolean>(false);
const { cookies } = useCookies();
const router = useRouter();

const api = axios.create({
  baseURL: 'http://localhost:4000/api',
  withCredentials: true,
  headers: {
    'Content-Type': 'application/json'
  }
});

const ruleFindData = reactive<FindData>({
  request_email: "",
  request_user_name: ""
});

const ruleUserData = reactive<User>({
  id: 0,
  first_name: "",
  last_name: "",
  user_name: "",
  email: "",
  password: "",
  manager_id: null
});

const rulesFindForm = reactive<FormRules<FindData>>({
  request_email: [{ required: false }],
  request_user_name: [{ required: false }],
});

const rulesUserForm = reactive<FormRules<User>>({
  email: [{ required: true, message: "Email is required" }],
  user_name: [{ required: true, message: "Username is required" }],
  first_name: [{ required: true, message: "First name is required" }],
  last_name: [{ required: true, message: "Last name is required" }],
  manager_id: [{ required: true, message: "Please select a manager" }]
});

const fetchManagers = async () => {
  loading_managers.value = true;
  try {
    const response = await api.get("/users");
    if (response.data?.data) {
      managers.value = response.data.data.filter((user: any) => 
        user.role === "manager" || user.role === "admin"
      );

      const role = cookies.get('role');
      const userId = cookies.get('userId');
      
      if ((role === "manager" || role === "admin") && userId) {
        const parsedId = parseInt(userId);
        if (!isNaN(parsedId)) {
          ruleUserData.manager_id = parsedId;
        }
      }
    }
  } catch (err: any) {
    if (err.response?.status === 401) {
      ElMessage.error("Session expired. Please login again.");
      router.push('/login');
    } else {
      ElMessage.error("Error loading managers: " + (err.response?.data?.message || err.message));
    }
  } finally {
    loading_managers.value = false;
  }
};

const submitForm = async (formEl: FormInstance | undefined) => {
  if (!formEl) return;

  try {
    await formEl.validate();
    const params = new URLSearchParams();
    
    if (ruleFindData.request_email) {
      params.append('email', ruleFindData.request_email);
    }
    if (ruleFindData.request_user_name) {
      params.append('username', ruleFindData.request_user_name);
    }

    const response = await api.get(`/users?${params.toString()}`);
    users.value = response.data.data;
  } catch (error: any) {
    ElMessage.error(error.response?.data?.message || 'An error occurred while fetching users');
  }
};

const select_user = async (user_id: number) => {
  try {
    select_user_id.value = user_id;
    const response = await api.get(`/users/${user_id}`);
    const userData = response.data.data;
    Object.assign(ruleUserData, userData);
  } catch (error: any) {
    ElMessage.error(error.response?.data?.message || 'Error fetching user details');
  }
};

const update_user = async (formEl: FormInstance | undefined) => {
  if (!formEl) return;

  try {
    await formEl.validate();
    await api.put(`/users/${select_user_id.value}`, {
      user: {
        email: ruleUserData.email,
        last_name: ruleUserData.last_name,
        user_name: ruleUserData.user_name,
        first_name: ruleUserData.first_name,
        manager_id: ruleUserData.manager_id
      }
    });
    
    ElMessage.success('User updated successfully');
    resetForm();
  } catch (error: any) {
    ElMessage.error(error.response?.data?.message || 'Error updating user');
  }
};

const cancelEdit = () => {
  resetForm();
};

const resetForm = () => {
  select_user_id.value = null;
  users.value = [];
  ruleFindData.request_email = "";
  ruleFindData.request_user_name = "";
  Object.assign(ruleUserData, {
    id: 0,
    first_name: "",
    last_name: "",
    user_name: "",
    email: "",
    password: "",
    manager_id: null
  });
};

onMounted(() => {
  fetchManagers();
});
</script>