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
          <el-text>Password Confirmation</el-text>
          <el-input v-model="ruleForm.password_confirmation" type="password" autocomplete="off" clearable></el-input>
        </el-form-item>
      </div>
      <!-- Nouvelle case à cocher pour le rôle manager (visible uniquement pour les admins) -->
      <div v-if="isAdmin" class="d-flex flex-row justify-content-start align-items-center gap-3 mb-3">
        <el-checkbox v-model="ruleForm.is_manager">Make this user a manager</el-checkbox>
      </div>
      <div class="d-flex flex-row justify-content-center align-items-center gap-3">
        <el-form-item prop="manager_id" class="w-100">
          <el-text>Manager</el-text>
          <el-select
            v-model="ruleForm.manager_id"
            class="w-100"
            placeholder="Select a manager"
            clearable
            :loading="loading_managers"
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
      </div>
      <el-form-item class="w-100">
        <el-button :loading="post_loading" @click="submitForm(ruleFormRef)" type="primary" class="w-100">Create</el-button>
      </el-form-item>
    </el-form>
  </div>
</template>

<script lang="ts" setup>
import { reactive, ref, onMounted, computed } from 'vue'
import { ElMessage, FormInstance, FormRules } from 'element-plus'
import axios from "axios";
import { useCookies } from "vue3-cookies";
import { useRouter } from 'vue-router';

interface RuleForm {
  id: number,
  first_name: string,
  last_name: string,
  user_name: string,
  password: string,
  password_confirmation: string,
  email: string,
  manager_id: number | null,
  is_manager: boolean  // Nouvelle propriété
}

const ruleFormRef = ref<FormInstance | null>(null);
const post_loading = ref<boolean>(false);
const loading_managers = ref<boolean>(false);
const managers = ref<Array<any>>([]);
const cookies = useCookies();
const router = useRouter();

// Computed property pour vérifier si l'utilisateur est admin
const isAdmin = computed(() => {
  return cookies.cookies.get('role') === 'admin';
});

const api = axios.create({
  baseURL: 'http://localhost:4000/api',
  withCredentials: true,
  headers: {
    'Content-Type': 'application/json'
  }
});

const ruleForm = reactive<RuleForm>({
  id: 0,
  first_name: '',
  last_name: '',
  user_name: '',
  password: '',
  password_confirmation: '',
  email: '',
  manager_id: null,
  is_manager: false  // Initialisation de la nouvelle propriété
});

const fetchManagers = async () => {
  loading_managers.value = true;
  try {
    const response = await api.get("/users");
    if (response.data && response.data.data) {
      managers.value = response.data.data.filter((user: any) => 
        user.role === "manager" || user.role === "admin"
      );

      const role = cookies.cookies.get('role');
      const userId = cookies.cookies.get('userId');
      
      if ((role === "manager" || role === "admin") && userId) {
        const parsedId = parseInt(userId);
        if (!isNaN(parsedId)) {
          ruleForm.manager_id = parsedId;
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

onMounted(() => {
  fetchManagers();
});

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
  password: [
    { required: true, message: "Please enter password"},
    { min: 6, message: "Password must be at least 6 characters long"}
  ],
  password_confirmation: [
    { required: true, message: "Please enter password confirmation"},
    { validator: validatePasswordConfirmation, trigger: 'blur' }
  ],
  email: [
    { required: true, message: "Please enter email" },
    { type: 'email', message: "Please enter a valid email address"}
  ],
  manager_id: [{ required: true, message: 'Please select a manager' }]
});

const submitForm = async (formEl: FormInstance | undefined) => {
  if (!formEl) {
    ElMessage.warning("Form not initialized");
    return;
  }

  try {
    const valid = await formEl.validate();
    if (valid) {
      post_loading.value = true;
      // eslint-disable-next-line no-unused-vars
      const response = await api.post("/users", {
        user: {
          email: ruleForm.email,
          password: ruleForm.password,
          first_name: ruleForm.first_name,
          last_name: ruleForm.last_name,
          user_name: ruleForm.user_name,
          role: ruleForm.is_manager ? "manager" : "user",  // Modification ici
          manager_id: ruleForm.manager_id
        }
      });
      
      ElMessage.success("User created successfully!");
      formEl.resetFields();
    }
  } catch (err: any) {
    if (err.response?.status === 401) {
      ElMessage.error("Session expired. Please login again.");
      router.push('/login');
    } else {
      ElMessage.error(err.response?.data?.message || "Error creating user");
    }
  } finally {
    post_loading.value = false;
  }
};
</script>