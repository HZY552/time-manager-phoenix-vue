

<script lang="ts" setup>
import { reactive, ref } from 'vue'
import { ElMessage, FormInstance, FormRules } from 'element-plus'
import axios from "axios";


// Define the interface for the form
interface RuleForm {
  start_time: string, 
  end_time: string,   
}



// Define references and reactive properties
const ruleFormRef = ref<FormInstance | null>(null);
const post_loading = ref<boolean>(false);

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
const submitForm = async (formEl: FormInstance | null, userID: number) => {
  if (!formEl) {
    ElMessage.warning("Please complete the form!");
    return;
  }

  // Validate the form before submitting
  await formEl.validate(async (valid) => {
    if (valid) {
      post_loading.value = true;
      try {
        // Utilisation d'axios pour l'envoi de la requete POST
        await axios.post(`http://localhost:4000/api/workingtimes/${userID}`, {
          user: {
            start: ruleForm.start_time,
            end: ruleForm.end_time,
            user_id: userID 
          }
        },
            {
              withCredentials: true
            });
        ElMessage.success("Form submitted successfully!");
      } catch (err) {
        ElMessage.error(err.response.data.message);
        post_loading.value = false;
      }
    } else {
      ElMessage.error("Please complete the form correctly!");
    }
  });
};
</script>

<template>
    <div>
        <el-text class="fs-4 fw-bold">Add My Working Time</el-text>
        <el-form ref="ruleFormRef" :model="ruleForm" :rules="rules" size="large" class="w-75">
        <div class="d-flex flex-row justify-content-between align-items-end gap-3 w-100">
            
            <el-form-item prop="first_name" style="width: 45%">
                <el-text>Start time</el-text>
                <el-input v-model="ruleForm.start_time" autocomplete="off" clearable ></el-input>
            </el-form-item>
            <el-form-item prop="last_name" class="w-50" style="width: 45%">
                <el-text>End Time</el-text>
                <el-input v-model="ruleForm.end_time" autocomplete="off" clearable ></el-input>
            </el-form-item>
        </div>
        
        
        <el-form-item class="w-100">
            <el-button :loading="post_loading" @click="submitForm(ruleFormRef, userID)" type="primary" class="w-100">Let's Go</el-button>
        </el-form-item>
        </el-form>
        
    </div>
</template>


