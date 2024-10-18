<script lang="ts" setup>
import { onMounted, ref, reactive } from "vue";
import axios from "axios";
import { ElMessageBox, ElMessage, FormRules, FormInstance } from "element-plus";
import router from "../router";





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

interface WorkingTime {
  id: number;
  start: string; 
  end: string;   
  user_id: number;
}


const ruleFindFormRef = ref<FormInstance | null>(null);
const select_user_id = ref<number | null>(null);
const request_url = ref<string | null>(null);
const workingtimes = ref<WorkingTime[]>([]);
const filteredWorkingtimes = ref<WorkingTime[]>([]);
const users = ref<User[]>([]); // To store users list
const ruleFindData = reactive<FindData>({
  request_user_name: "",
});

const rulesFindForm = reactive<FormRules<FindData>>({
  request_user_name: [{ required: false, message: "Please enter a username" }],
});






const deleteWorkingtime = async (workingtimeId: number) => {
  try {
    await ElMessageBox.confirm(
      "Are you sure you want to delete this working time?",
      "Delete Confirmation",
      {
        confirmButtonText: "Delete",
        cancelButtonText: "Cancel",
        type: "warning",
      }
    );

    // Si l'utilisateur confirme la suppression, envoyer la requête de suppression
    await axios.delete(`http://localhost:4000/api/workingtimes/${workingtimeId}`);
    ElMessage.success("Working time deleted successfully!");

  } catch (error) {
    if (error !== "cancel") {
      ElMessage.error("Failed to delete working time.");
    } else {
      ElMessage.info("Deletion canceled.");
    }
  }
};



const get_working_times = async () => {
  await axios
    .get("http://localhost:4000/api/workingtimes")
    .then((res) => {
      workingtimes.value = res.data.data;
      console.log(workingtimes.value)
      ElMessage.success("Working times found!");
    })
    .catch(() => {
      ElMessage.error("Working times not found!");
    });
};

// Function to filter workingtimes by user ID
const filterWorkingtimesByUserID = () => {
    
  if (select_user_id.value !== null) {
    filteredWorkingtimes.value = workingtimes.value.filter(
      (wt) => wt.user_id == select_user_id.value
    );
    
  }
};

const select_user = (user_id: number) => {

  select_user_id.value = user_id;
  filterWorkingtimesByUserID(); // Filter the workingtimes based on the user ID
  ElMessage.success("User selected and working times filtered!");
};


const navigateToUpdate = (id: number) => {
  
  router.push({ name: 'UpdateWorkingTime', params: { id } });
};



// Function to handle form submission and find users by username
const submitForm = async (formEl: FormInstance | undefined) => {
  if (!formEl) {
    ElMessage.warning("Please complete the form !");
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
            // Assuming the API returns an array of users
            if (users.value.length === 1) {
              select_user(users.value[0].id); // If there's only one user, auto-select
            } else if (users.value.length > 1) {
              ElMessage.success("Multiple users found, please select one.");
            } else {
              ElMessage.warning("User not found!");
            }
          })
          .catch(() => {
            ElMessage.error("Error fetching user data");
          });
      }
    } else {
      ElMessage.error("Please complete the form !");
    }
  });
};



// On component mount, fetch all working times
onMounted(async () => {
  await get_working_times();
  
  
});




</script>

<template>
  <div class="p-4 d-flex flex-column justify-content-center align-items-center gap-2">
    

    <!-- User Search Form -->
    <el-card shadow="hover" class="w-75" v-if="!select_user_id">
      <el-form
        ref="ruleFindFormRef"
        :model="ruleFindData"
        :rules="rulesFindForm"
        class="d-flex flex-column justify-content-start align-items-start gap-3 w-100"
        size="large"
      >
        <el-text class="fs-6 fw-bold">Find Working Times by user</el-text>
        <div class="d-flex flex-row justify-content-between align-items-end gap-3 w-100">
          <el-form-item prop="request_user_name" style="width: 80%">
            <el-text>Enter the User name : </el-text>
            <el-input v-model="ruleFindData.request_user_name" type="text" clearable autocomplete="off"></el-input>
          </el-form-item>
          <el-form-item>
            <el-button type="primary" size="large" @click="submitForm(ruleFindFormRef)">Get</el-button>
          </el-form-item>
        </div>
      </el-form>
    </el-card>

 
    <!-- Display Filtered Working Times -->
    <div v-if="filteredWorkingtimes.length > 0" class="overflow-auto w-100" style="height: 55vh;">
      <el-card v-for="workingtime in filteredWorkingtimes" :key="workingtime.id" class="p-4 w-100" shadow="hover">
        <div class="d-flex flex-row justify-content-between align-items-center gap-2">
          <el-text>ID : {{ workingtime.id }}</el-text>
          <el-text>Start Time : {{ workingtime.start }}</el-text>
          <el-text>End Time : {{ workingtime.end }}</el-text>
          <el-button type="danger" @click="deleteWorkingtime(workingtime.id)">
            <i class="bi bi-trash"></i> <!-- Bootstrap trash icon -->
          </el-button>

          <el-button type="warning" @click="navigateToUpdate(workingtime.id)">
            <i class="bi bi-pencil"></i>
          </el-button>



        </div>
      </el-card>
    </div>

    <div v-if="workingtimes.length > 0 && filteredWorkingtimes.length < 0 " class="overflow-auto w-100" style="height: 55vh;">
      <el-card v-for="workingtime in workingtimes" :key="workingtime.id" class="p-4 w-100" shadow="hover">
        <div class="d-flex flex-row justify-content-between align-items-center gap-2">
          <el-text>ID : {{ workingtime.id }}</el-text>
          <el-text>Start Time : {{ workingtime.start }}</el-text>
          <el-text>End Time : {{ workingtime.end }}</el-text>
        </div>
      </el-card>
    </div>


    <div v-else>
      <el-text class="fs-3 fw-bold">No Working Times Found!</el-text>
    </div>
  </div>


  


</template>




