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
        <el-button type="primary" size="large" @click="update_user(ruleUserFormRef)">Update</el-button>
      </el-form>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { reactive, ref, onMounted } from "vue";
import { ElMessage, FormInstance, FormRules } from 'element-plus'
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
  email: string,
  manager_id: number | null
}

const ruleFindFormRef = ref<FormInstance | null>(null);
const ruleUserFormRef = ref<FormInstance | null>(null);
const users = ref<User[]>([]);
const managers = ref<Array<any>>([]);
const request_url = ref<string>(null);
const select_user_id = ref<number>(null);

const ruleFindData = reactive<FindData>({
  request_email: "",
  request_user_name: ""
})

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
  request_email: [{ required: false, message: "Please enter anything" }],
  request_user_name: [{ required: false, message: "Please enter anything" }],
})

const rulesUserForm = reactive<FormRules<User>>({
  email: [{ required: true, message: "Please enter anything" }],
  first_name: [{ required: false, message: "Please enter anything" }],
  last_name: [{ required: false, message: "Please enter anything" }],
  user_name: [{ required: false, message: "Please enter anything" }],
  password: [{ required: false, message: "Please enter anything" }],
  manager_id: [{ required: true, message: "Please select a manager" }]
})

const fetchManagers = async () => {
  try {
    const response = await axios.get("http://localhost:4000/api/users/");
    managers.value = response.data.data.filter((user: any) => 
      user.role === "manager" || user.role === "admin"
    );
  } catch (err) {
    console.error(err);
    ElMessage.error("Error loading managers");
  }
};

onMounted(() => {
  fetchManagers();
});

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

const select_user = (user_id: number) => {
  select_user_id.value = user_id
  axios.get(`http://localhost:4000/api/users/${user_id}`)
    .then((res) => {
      ruleUserData.first_name = res.data.data.first_name;
      ruleUserData.last_name = res.data.data.last_name;
      ruleUserData.user_name = res.data.data.user_name;
      ruleUserData.password = res.data.data.password;
      ruleUserData.email = res.data.data.email;
      ruleUserData.manager_id = res.data.data.manager_id;
    }).catch((error) => {
      ElMessage.error(error.data)
    })
  axios.get(`http://localhost:4000/api/users/${user_id}`,{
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

const update_user = async (formEl: FormInstance | undefined) => {
  if (!formEl) {
    ElMessage.warning("Please complete the form !")
    return;
  }

  await formEl.validate((valid) => {
    if (valid) {
      axios.put("http://localhost:4000/api/users/" + select_user_id.value, {
        user: {
          email: ruleUserData.email,
          last_name: ruleUserData.last_name,
          user_name: ruleUserData.user_name,
          password: ruleUserData.password,
          first_name: ruleUserData.first_name,
          manager_id: ruleUserData.manager_id
        }
      },{
        withCredentials: true
      }).then(() => {
        ElMessage.success('Update success !');
        select_user_id.value = null;
        users.value = [];
        ruleFindData.request_email = "";
        ruleFindData.request_user_name = "";
      }).catch((error) => {
        ElMessage.error(error.data)
      })
    } else {
      ElMessage.error("Please complete the form !")
    }
  });
}
</script>