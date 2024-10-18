<script lang="ts">
import { reactive, ref, onMounted } from "vue";
import { ElMessage, FormInstance, FormRules } from 'element-plus';
import axios from "axios";
import { useRoute } from 'vue-router';

interface WorkingTime {
  id: number;
  start: string;
  end: string;
  user_id: number;
}

export default {
  setup() {
    const route = useRoute();
    const workingtimeId = route.params.id; // Récupérer l'ID depuis les paramètres de la route

    const ruleWorkingTimeFormRef = ref<FormInstance | null>(null);

    const ruleWorkingTimeData = reactive<WorkingTime>({
      start: "",
      end: "",
      user_id: 0, // Initialisé à 0, car `user_id` est un nombre
    });

    const rulesWorkingTimeForm = reactive<FormRules>({
      start: [{ required: true, message: "Please enter a start time" }],
      end: [{ required: false, message: "Please enter an end time" }]
    });

    const update_working_time = async (formEl: FormInstance | null) => {
      if (!formEl) {
        ElMessage.warning("Please complete the form!");
        return;
      }

      await formEl.validate((valid) => {
        if (valid) {
          axios
            .put("http://localhost:4000/api/workingtimes/" + workingtimeId, {
              workingtime: {
                start: ruleWorkingTimeData.start,
                end: ruleWorkingTimeData.end,
              },
            })
            .then(() => {
              ElMessage.success("Update successful!");
            })
            .catch((error) => {
              ElMessage.error(
                error.response?.data?.message || "Update failed!"
              );
            });
        } else {
          ElMessage.error("Please complete the form!");
        }
      });
    };

    // Charger les données du working time au montage du composant
    onMounted(() => {
      console.log("ID:", workingtimeId);
      // Logique supplémentaire pour récupérer les données associées à cet ID
      axios.get(`http://localhost:4000/api/workingtimes/${workingtimeId}`)
        .then((response) => {
          ruleWorkingTimeData.start = response.data.start;
          ruleWorkingTimeData.end = response.data.end;
          ruleWorkingTimeData.user_id = response.data.user_id;
        })
        .catch((error) => {
          ElMessage.error("Failed to fetch working time data");
        });
    });

    return {
      ruleWorkingTimeData,
      ruleWorkingTimeFormRef,
      update_working_time,
      rulesWorkingTimeForm,
      workingtimeId,
    };
  },
};
</script>

<template>
  <div class="d-flex flex-column justify-content-center align-items-center gap-3 p-4">
    <el-text class="fs-4 fw-bold">Update a Working Time</el-text>

    <div class="w-75 overflow-auto" v-if="workingtimeId">
      <el-form
        size="large"
        :model="ruleWorkingTimeData"
        :rules="rulesWorkingTimeForm"
        ref="ruleWorkingTimeFormRef"
        class="d-flex flex-column justify-content-center align-items-center gap-3 w-100"
      >
        <div class="d-flex flex-row justify-content-center align-items-center gap-3 w-100">
          <el-form-item prop="start" class="w-50">
            <el-text>Start</el-text>
            <el-input v-model="ruleWorkingTimeData.start"></el-input>
          </el-form-item>
          <el-form-item prop="end" class="w-50">
            <el-text>End</el-text>
            <el-input v-model="ruleWorkingTimeData.end"></el-input>
          </el-form-item>
        </div>

        <el-button type="primary" size="large" @click="update_working_time(ruleWorkingTimeFormRef)">
          Update
        </el-button>
      </el-form>
    </div>
  </div>
</template>
