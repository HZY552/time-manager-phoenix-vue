<script lang="ts" setup>
import { onMounted, ref, computed } from 'vue';
import { Bar, Line, Pie } from 'vue-chartjs';
import { 
  Chart as ChartJS, 
  Title, 
  Tooltip, 
  Legend, 
  BarElement,
  LineElement,
  PointElement,
  ArcElement,
  CategoryScale, 
  LinearScale 
} from 'chart.js';
import { ElMessage, ElCard, ElTable, ElTableColumn, ElButton } from "element-plus";
import { ChevronLeft, ChevronRight } from 'lucide-vue-next';
import { useCookies } from "vue3-cookies";
import axios from "axios";
import dayjs from 'dayjs';
import weekOfYear from 'dayjs/plugin/weekOfYear';
import isoWeek from 'dayjs/plugin/isoWeek';

dayjs.extend(weekOfYear);
dayjs.extend(isoWeek);

ChartJS.register(
  CategoryScale, 
  LinearScale, 
  BarElement,
  LineElement,
  PointElement,
  ArcElement,
  Title, 
  Tooltip, 
  Legend
);

interface WorkingTime {
  id: number;
  start: string;
  end: string;
  user_id: number;
  user?: User;
}

interface User {
  id: number;
  first_name: string;
  last_name: string;
  user_name: string;
  email: string;
}

interface GroupedWorkingTime {
  date: string;
  user_id: number;
  user?: User;
  periods: WorkingTime[];
  totalDuration: string;
}

const chartType = ref('bar');
const chartComponent = computed(() => chartType.value === 'bar' ? Bar : Line);
const cookies = useCookies();
const chartKey = ref(0);
const currentWeekStart = ref(getMonday(new Date()));
const workingTimeData = ref<WorkingTime[]>([]);
const showTable = ref(false);
const tableLoading = ref(false);
const groupedWorkingtimes = ref<GroupedWorkingTime[]>([]);

// Toggle functions
const toggleChartType = () => {
  chartType.value = chartType.value === 'bar' ? 'line' : 'bar';
  chartKey.value += 1;
};

const toggleView = () => {
  showTable.value = !showTable.value;
};

// Date functions
function getMonday(d: Date) {
  const day = d.getDay();
  const diff = d.getDate() - day + (day === 0 ? -6 : 1);
  return new Date(d.setDate(diff));
}

const formatDate = (date: Date | string) => {
  if (typeof date === 'string') {
    const dateObj = new Date(date);
    return dateObj.toLocaleString('fr-FR', {
      hour: '2-digit',
      minute: '2-digit',
      day: '2-digit',
      month: '2-digit',
      year: 'numeric'
    });
  }
  return date.toLocaleDateString('fr-FR', { year: 'numeric', month: 'long', day: 'numeric' });
};

const formatHour = (dateString: string) => {
  return dayjs(dateString).format('HH:mm');
};


const formatShortDate = (date: Date) => {
  return date.toLocaleDateString('fr-FR', { day: '2-digit', month: '2-digit' });
};

// Week navigation
const previousWeek = () => {
  currentWeekStart.value = new Date(currentWeekStart.value.setDate(currentWeekStart.value.getDate() - 7));
  chartKey.value += 1;
  fetchWorkingTimeData();
};

const nextWeek = () => {
  currentWeekStart.value = new Date(currentWeekStart.value.setDate(currentWeekStart.value.getDate() + 7));
  chartKey.value += 1;
  fetchWorkingTimeData();
};

const calculateDuration = (start: string, end: string): number => {
  const startDate = new Date(start);
  const endDate = new Date(end);
  return (endDate.getTime() - startDate.getTime()) / (1000 * 60 * 60);
};

// Data computation
const weekDates = computed(() => {
  const dates = [];
  for (let i = 0; i < 5; i++) {
    const date = new Date(currentWeekStart.value);
    date.setDate(date.getDate() + i);
    dates.push(formatShortDate(date));
  }
  return dates;
});

const getCurrentWeekData = () => {
  const weekStart = new Date(currentWeekStart.value);
  const weekEnd = new Date(weekStart);
  weekEnd.setDate(weekEnd.getDate() + 4);

  return [0, 1, 2, 3, 4].map(dayOffset => {
    const currentDate = new Date(weekStart);
    currentDate.setDate(currentDate.getDate() + dayOffset);
    const dayData = workingTimeData.value.filter(d => {
      const dataDate = new Date(d.start);
      return dataDate.toDateString() === currentDate.toDateString();
    });

    if (dayData.length > 0) {
      return dayData.reduce((total, period) => {
        return total + calculateDuration(period.start, period.end);
      }, 0);
    }
    return 0;
  });
};

// Chart data
const chartData = computed(() => ({
  labels: weekDates.value,
  datasets: [
    {
      label: 'Temps de travail standard (7h)',
      backgroundColor: '#ef7330',
      borderColor: '#ef7330',
      data: [7, 7, 7, 7, 7],
      ...(chartType.value === 'line' ? { fill: false } : {})
    },
    {
      label: 'Temps de travail réel',
      backgroundColor: '#309cef',
      borderColor: '#309cef',
      data: getCurrentWeekData(),
      ...(chartType.value === 'line' ? { fill: false } : {})
    }
  ]
}));

const chartOptions = computed(() => ({
  responsive: true,
  maintainAspectRatio: false,
  scales: {
    x: {
      title: {
        display: true,
        text: 'Dates de la semaine'
      }
    },
    y: {
      beginAtZero: true,
      title: {
        display: true,
        text: 'Heures de travail'
      },
      suggestedMax: 10
    }
  },
  plugins: {
    tooltip: {
      callbacks: {
        label: function(context: { dataset: { label: string; }; parsed: { y: number | null; }; }) {
          let label = context.dataset.label || '';
          if (label) {
            label += ': ';
          }
          if (context.parsed.y !== null) {
            label += context.parsed.y.toFixed(2) + ' heures';
          }
          return label;
        }
      }
    }
  }
}));

const pieChartData = computed(() => {
  const totalHours = getCurrentWeekData().reduce((sum, hours) => sum + hours, 0);
  const percentage = (totalHours / 35) * 100;
  return {
    labels: ['Réalisé', 'Restant'],
    datasets: [{
      data: [percentage, Math.max(0, 100 - percentage)],
      backgroundColor: ['#309CEF', '#ef7330']
    }]
  };
});

const pieChartOptions = {
  responsive: true,
  maintainAspectRatio: false,
  plugins: {
    tooltip: {
      callbacks: {
        label: function(context: { label: any; parsed: number; }) {
          return `${context.label}: ${context.parsed.toFixed(1)}%`;
        }
      }
    },
    title: {
      display: true,
      text: 'Pourcentage des 35h réalisées'
    }
  }
};

const groupWorkingTimesByDate = (times: WorkingTime[]) => {
  const grouped = times.reduce((acc: { [key: string]: GroupedWorkingTime }, curr) => {
    const date = new Date(curr.start).toLocaleDateString('fr-FR');
    
    if (!acc[date]) {
      acc[date] = {
        date,
        user_id: curr.user_id,
        user: curr.user,
        periods: [],
        totalDuration: '0h'
      };
    }
    
    acc[date].periods.push(curr);
    
    const totalHours = acc[date].periods.reduce((sum, period) => {
      return sum + calculateDuration(period.start, period.end);
    }, 0);
    
    acc[date].totalDuration = `${totalHours.toFixed(2)}h`;
    
    return acc;
  }, {});

  return Object.values(grouped).sort((a, b) => 
    new Date(b.date).getTime() - new Date(a.date).getTime()
  );
};

// API calls
const fetchWorkingTimeData = async () => {
  tableLoading.value = true;
  try {
    const userId = cookies.cookies.get('id');
    const res = await axios.get(`http://localhost:4000/api/workingtimes/${userId}`,{
      withCredentials: true
    });
    workingTimeData.value = res.data.data;
    groupedWorkingtimes.value = groupWorkingTimesByDate(res.data.data);
    chartKey.value += 1;
  } catch (error) {
    ElMessage.error('Erreur lors de la récupération des données de temps de travail');
  } finally {
    tableLoading.value = false;
  }
};

onMounted(async () => {
  await fetchWorkingTimeData();
});
</script>

<template>
  <div class="charts-wrapper">
    <div class="chart-controls">
      <div class="controls-left">
        <button v-if="!showTable" @click="toggleChartType" class="toggle-button">
          {{ chartType === 'bar' ? 'Ligne' : 'Barre' }}
        </button>
      </div>
      
      <div class="week-navigation">
        <button @click="previousWeek" class="nav-button">
          <ChevronLeft/>
        </button>
        <span class="week-display">Semaine du {{ formatDate(currentWeekStart) }}</span>
        <button @click="nextWeek" class="nav-button">
          <ChevronRight/>
        </button>
      </div>
      
      <div class="controls-right">
        <button @click="toggleView" class="toggle-button">
          {{ showTable ? 'Graphiques' : 'Tableau' }}
        </button>
      </div>
    </div>

    <div v-if="!showTable" class="charts-container">
      <div class="main-chart">
        <component :is="chartComponent" :key="chartKey" :options="chartOptions" :data="chartData" />
      </div>
      <div class="pie-chart">
        <Pie :options="pieChartOptions" :data="pieChartData" />
      </div>
    </div>

    <el-card v-else shadow="hover" class="mt-4">
      <template #header>
        <div class="d-flex justify-content-between align-items-center">
          <span class="fs-5 fw-bold">Working Times</span>
          <el-button type="primary" @click="fetchWorkingTimeData">Refresh</el-button>
        </div>
      </template>

      <el-table 
        :data="groupedWorkingtimes"
        style="width: 100%"
        :loading="tableLoading"
        stripe
        border
      >
        <el-table-column label="Date" min-width="120">
          <template #default="{ row }">
            {{ row.date }}
          </template>
        </el-table-column>

        <el-table-column label="User" min-width="200">
          <template #default="{ row }">
            <template v-if="row.user">
              {{ row.user.first_name }} {{ row.user.last_name }}
            </template>
            <template v-else>
              User ID: {{ row.user_id }}
            </template>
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
        </template>

        <el-table-column label="Total Duration" width="120">
          <template #default="{ row }">
            {{ row.totalDuration }}
          </template>
        </el-table-column>
      </el-table>
    </el-card>
  </div>
</template>

<style scoped>
.charts-wrapper {
  padding: 20px;
}

.chart-controls {
  display: grid;
  grid-template-columns: 1fr auto 1fr;
  align-items: center;
  margin-bottom: 20px;
  gap: 20px;
}

.controls-left {
  display: flex;
  justify-content: flex-start;
}

.controls-right {
  display: flex;
  justify-content: flex-end;
}

.week-navigation {
  display: flex;
  align-items: center;
  gap: 10px;
  justify-content: center;
}

.week-display {
  min-width: 200px;
  text-align: center;
}

.toggle-button, .nav-button {
  padding: 8px 16px;
  border: 1px solid #dcdfe6;
  background-color: white;
  border-radius: 4px;
  cursor: pointer;
}

.toggle-button:hover, .nav-button:hover {
  background-color: #f5f7fa;
}

.charts-container {
  display: grid;
  grid-template-columns: 2fr 1fr;
  gap: 20px;
  height: 400px;
}

.main-chart, .pie-chart {
  background-color: white;
  padding: 20px;
  border-radius: 4px;
  box-shadow: 0 2px 12px 0 rgba(0,0,0,0.1);
}
</style>