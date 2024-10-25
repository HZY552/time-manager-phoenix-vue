<script lang="ts" setup>
import { onMounted, ref, reactive, computed } from "vue";
import axios from "axios";
import { ElMessage, FormRules, FormInstance } from "element-plus";
import dayjs from 'dayjs';

interface FindData {
  request_user_name: string;
}

interface User {
  id: number;
  first_name: string;
  last_name: string;
  user_name: string;
  email: string;
  manager_id: number;
}

interface WorkingTime {
  id: number;
  start: string;
  end: string;
  user_id: number;
  user?: User;
}

interface WorkingTimePeriod {
  id: number;
  start: string;
  end: string;
}

interface DayGroup {
  date: string;
  users: {
    [key: number]: {
      user?: User;
      periods: WorkingTimePeriod[];
      totalDuration: string;
      isManaged: boolean;
    }
  }
}

interface EditForm {
  id: number;
  start: string;
  end: string;
}

const currentUserId = ref<number>(1);
const ruleFindFormRef = ref<FormInstance | null>(null);
const select_user_id = ref<number | null>(null);
const request_url = ref<string | null>(null);
const workingtimes = ref<WorkingTime[]>([]);
const users = ref<User[]>([]);
const tableLoading = ref(false);
const editDialogVisible = ref(false);
const editForm = ref<EditForm>({
  id: 0,
  start: '',
  end: ''
});

const ruleFindData = reactive<FindData>({
  request_user_name: "",
});

const rulesFindForm = reactive<FormRules<FindData>>({
  request_user_name: [{ required: false, message: "Please enter a username" }],
});

const formatHour = (dateString: string) => {
  return dayjs(dateString).format('HH:mm');
};

const formatDateOnly = (dateString: string) => {
  return dayjs(dateString).format('DD/MM/YYYY');
};

const formatForInput = (dateString: string) => {
  return dayjs(dateString).format('YYYY-MM-DDTHH:mm');
};

const calculateTotalDuration = (periods: WorkingTimePeriod[]) => {
  const totalMinutes = periods.reduce((total, period) => {
    const startDate = dayjs(period.start);
    const endDate = dayjs(period.end);
    return total + endDate.diff(startDate, 'minute');
  }, 0);
  
  const hours = Math.floor(totalMinutes / 60);
  const minutes = totalMinutes % 60;
  return `${hours}h${minutes.toString().padStart(2, '0')}`;
};

const groupedWorkingtimes = computed(() => {
  if (!workingtimes.value) return [];
  
  const workingTimesToUse = select_user_id.value 
    ? workingtimes.value.filter(wt => wt.user_id === select_user_id.value)
    : workingtimes.value;

  // Group first by date, then by user
  const grouped: { [key: string]: DayGroup } = {};

  workingTimesToUse.forEach(wt => {
    const date = formatDateOnly(wt.start);
    if (!grouped[date]) {
      grouped[date] = {
        date,
        users: {}
      };
    }
    
    if (!grouped[date].users[wt.user_id]) {
      grouped[date].users[wt.user_id] = {
        user: wt.user,
        periods: [],
        totalDuration: '',
        isManaged: wt.user?.manager_id === currentUserId.value
      };
    }
    
    grouped[date].users[wt.user_id].periods.push({
      id: wt.id,
      start: wt.start,
      end: wt.end
    });
  });

  // Calculate total duration for each user's periods
  Object.values(grouped).forEach(dayGroup => {
    Object.values(dayGroup.users).forEach(userGroup => {
      userGroup.periods.sort((a, b) => dayjs(a.start).valueOf() - dayjs(b.start).valueOf());
      userGroup.totalDuration = calculateTotalDuration(userGroup.periods);
    });
  });

  // Convert to array and sort by date (most recent first)
  return Object.values(grouped)
    .sort((a, b) => dayjs(b.date, 'DD/MM/YYYY').valueOf() - dayjs(a.date, 'DD/MM/YYYY').valueOf());
});

const fetchAllUsers = async () => {
  try {
    const response = await axios.get('http://localhost:4000/api/users', {
      withCredentials: true
    });
    return response.data.data;
  } catch (error) {
    console.error('Error fetching users:', error);
    return [];
  }
};

const get_working_times = async () => {
  tableLoading.value = true;
  try {
    // First, fetch all users
    const allUsers = await fetchAllUsers();
    const usersMap = new Map(allUsers.map((user: User) => [user.id, user]));

    // Then fetch working times
    const res = await axios.get("http://localhost:4000/api/workingtimes", {
      withCredentials: true
    });
    const workingTimesData = res.data.data;
    
    // Associate each working time with its user
    const workingTimesWithUsers = workingTimesData.map((wt: WorkingTime) => ({
      ...wt,
      user: usersMap.get(wt.user_id)
    }));
    
    workingtimes.value = workingTimesWithUsers;
    ElMessage.success("Working times loaded successfully!");
  } catch (error) {
    ElMessage.error("Failed to load working times!");
  } finally {
    tableLoading.value = false;
  }
};

const handleEdit = (workingTime: WorkingTimePeriod) => {
  editForm.value = {
    id: workingTime.id,
    start: formatForInput(workingTime.start),
    end: formatForInput(workingTime.end)
  };
  editDialogVisible.value = true;
};

const updateWorkingTime = async () => {
  try {
    await axios.put(
      `http://localhost:4000/api/workingtimes/${editForm.value.id}`,
      {
        working_time: {
          start: editForm.value.start,
          end: editForm.value.end
        }
      },
      {
        withCredentials: true
      }
    );
    ElMessage.success("Working time updated successfully!");
    editDialogVisible.value = false;
    await get_working_times();
  } catch (error) {
    ElMessage.error("Failed to update working time!");
  }
};

const select_user = (user_id: number) => {
  select_user_id.value = user_id;
  ElMessage.success("User selected and working times filtered!");
};

const submitForm = async (formEl: FormInstance | undefined) => {
  if (!formEl) {
    ElMessage.warning("Please complete the form!");
    return;
  }

  await formEl.validate((valid) => {
    if (valid && ruleFindData.request_user_name) {
      request_url.value = "http://localhost:4000/api/users/?username=" + ruleFindData.request_user_name;
      
      axios.get(request_url.value, {
        withCredentials: true
      })
        .then((res) => {
          users.value = res.data.data;
          if (users.value.length === 1) {
            select_user(users.value[0].id);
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
  });
};

onMounted(async () => {
  await get_working_times();
});
</script>

<template>
  <div class="p-4">
    <!-- User Search Form -->
    <el-card shadow="hover" class="mb-4" v-if="!select_user_id">
      <el-form
        ref="ruleFindFormRef"
        :model="ruleFindData"
        :rules="rulesFindForm"
        class="d-flex flex-column gap-3"
        size="large"
      >
        <el-text class="fs-6 fw-bold">Find Working Times by user</el-text>
        <div class="d-flex align-items-end gap-3">
          <el-form-item prop="request_user_name" class="flex-grow-1">
            <el-text>Enter the User name: </el-text>
            <el-input v-model="ruleFindData.request_user_name" type="text" clearable autocomplete="off" />
          </el-form-item>
          <el-form-item>
            <el-button type="primary" @click="submitForm(ruleFindFormRef)">Search</el-button>
          </el-form-item>
        </div>
      </el-form>
    </el-card>

    <!-- Working Times Table -->
    <el-card shadow="hover">
      <template #header>
        <div class="d-flex justify-content-between align-items-center">
          <span class="fs-5 fw-bold">Working Times</span>
          <el-button type="primary" @click="get_working_times">Refresh</el-button>
        </div>
      </template>

      <!-- Day Groups -->
      <div v-for="dayGroup in groupedWorkingtimes" :key="dayGroup.date" class="mb-4">
        <h3 class="day-header">{{ dayGroup.date }}</h3>
        
        <!-- User Table for each day -->
        <el-table 
          :data="Object.values(dayGroup.users)"
          style="width: 100%"
          :loading="tableLoading"
          stripe
          border
        >
          <el-table-column label="User" min-width="200">
            <template #default="{ row }">
              <div :class="{ 'managed-user': row.isManaged }">
                {{ row.user?.user_name || `User ID: ${row.user?.id}` }}
              </div>
            </template>
          </el-table-column>
          <template v-for="index in 3" :key="index">
            <el-table-column :label="`Start ${index}`" min-width="160">
              <template #default="{ row }">
                {{ row.periods[index - 1] ? formatHour(row.periods[index - 1].start) : '-' }}
              </template>
            </el-table-column>
            <el-table-column :label="`End ${index}`" min-width="160">
              <template #default="{ row }">
                {{ row.periods[index - 1] ? formatHour(row.periods[index - 1].end) : '-' }}
              </template>
            </el-table-column>
            <el-table-column :label="`Actions ${index}`" width="100">
              <template #default="{ row }">
                <el-button 
                  v-if="row.periods && row.periods[index - 1]"
                  type="primary" 
                  size="small" 
                  @click="handleEdit(row.periods[index - 1])"
                >
                  Edit
                </el-button>
              </template>
            </el-table-column>
          </template>
          <el-table-column label="Total Duration" width="120">
            <template #default="{ row }">
              {{ row.totalDuration }}
            </template>
          </el-table-column>
        </el-table>
      </div>
    </el-card>

    <!-- Edit Dialog -->
    <el-dialog
      v-model="editDialogVisible"
      title="Edit Working Time"
      width="500px"
    >
      <el-form :model="editForm">
        <el-form-item label="Start Time">
          <el-date-picker
            v-model="editForm.start"
            type="datetime"
            format="DD/MM/YYYY HH:mm"
            value-format="YYYY-MM-DDTHH:mm"
          />
        </el-form-item>
        <el-form-item label="End Time">
          <el-date-picker
            v-model="editForm.end"
            type="datetime"
            format="DD/MM/YYYY HH:mm"
            value-format="YYYY-MM-DDTHH:mm"
          />
        </el-form-item>
      </el-form>
      <template #footer>
        <span class="dialog-footer">
          <el-button @click="editDialogVisible = false">Cancel</el-button>
          <el-button type="primary" @click="updateWorkingTime">
            Confirm
          </el-button>
        </span>
      </template>
    </el-dialog>
  </div>
</template>

<style scoped>
.managed-user {
  color: #409EFF;
  font-weight: bold;
}

.day-header {
  margin: 1rem 0;
  padding: 0.5rem;
  background-color: #f5f7fa;
  border-radius: 4px;
  font-weight: bold;
}
</style>