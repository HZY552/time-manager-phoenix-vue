<template>
  <div class="chart-controls">
    <button @click="previousWeek" class="nav-button">
      <ChevronLeft size={24} />
    </button>
    <span class="week-display">Semaine du {{ formatDate(currentWeekStart) }}</span>
    <button @click="nextWeek" class="nav-button">
      <ChevronRight size={24} />
    </button>
  </div>
  <div class="chart-container">
    <Bar :key="chartKey" :options="chartOptions" :data="chartData" />
  </div>
</template>

<script lang="ts" setup>
import { onMounted, ref, computed } from 'vue'
import { Bar } from 'vue-chartjs'
import { 
  Chart as ChartJS, 
  Title, 
  Tooltip, 
  Legend, 
  BarElement,
  CategoryScale, 
  LinearScale 
} from 'chart.js'
import axios from "axios";
import { ElMessage } from "element-plus";
import { ChevronLeft, ChevronRight } from 'lucide-vue-next';

ChartJS.register(
  Title, 
  Tooltip, 
  Legend, 
  BarElement,
  CategoryScale, 
  LinearScale
);

const chartKey = ref(0);
const currentWeekStart = ref(getMonday(new Date()));
const workingTimeData = ref([]);

const weekDates = computed(() => getWeekDates(currentWeekStart.value));

const chartData = computed(() => ({
  labels: weekDates.value,
  datasets: [
    {
      label: 'Temps de travail standard (7h)',
      backgroundColor: '#309cef',
      data: [7, 7, 7, 7, 7]
    },
    {
      label: 'Temps de travail réel',
      backgroundColor: '#ef7330',
      data: getCurrentWeekData()
    }
  ]
}));

const chartOptions = ref({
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
        label: function(context) {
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
});

function getMonday(d) {
  d = new Date(d);
  const day = d.getDay();
  const diff = d.getDate() - day + (day === 0 ? -6 : 1);
  return new Date(d.setDate(diff));
}

function formatDate(date) {
  return date.toLocaleDateString('fr-FR', { year: 'numeric', month: 'long', day: 'numeric' });
}

function formatShortDate(date) {
  return date.toLocaleDateString('fr-FR', { day: '2-digit', month: '2-digit' });
}

function getWeekDates(startDate) {
  const dates = [];
  for (let i = 0; i < 5; i++) {
    const date = new Date(startDate);
    date.setDate(date.getDate() + i);
    dates.push(formatShortDate(date));
  }
  return dates;
}

function getCurrentWeekData() {
  const weekStart = new Date(currentWeekStart.value);
  const weekEnd = new Date(weekStart);
  weekEnd.setDate(weekEnd.getDate() + 4); // Only consider 5 working days

  return [0, 1, 2, 3, 4].map(dayOffset => {
    const currentDate = new Date(weekStart);
    currentDate.setDate(currentDate.getDate() + dayOffset);
    const dayData = workingTimeData.value.find(d => {
      const dataDate = new Date(d.start);
      return dataDate.toDateString() === currentDate.toDateString();
    });

    if (dayData) {
      const start = new Date(dayData.start);
      const end = new Date(dayData.end);
      return (end - start) / (1000 * 60 * 60);
    }
    return 0;
  });
}

async function fetchWorkingTimeData() {
  try {
    const res = await axios.get('http://localhost:4000/api/workingtimes');
    workingTimeData.value = res.data.data;
    chartKey.value += 1;
  } catch (error) {
    ElMessage.error(error?.message || 'Erreur lors de la récupération des données de temps de travail');
  }
}

function previousWeek() {
  currentWeekStart.value = new Date(currentWeekStart.value.setDate(currentWeekStart.value.getDate() - 7));
  chartKey.value += 1;
}

function nextWeek() {
  currentWeekStart.value = new Date(currentWeekStart.value.setDate(currentWeekStart.value.getDate() + 7));
  chartKey.value += 1;
}

onMounted(async () => {
  await fetchWorkingTimeData();
});
</script>

<style scoped>
.chart-controls {
  display: flex;
  justify-content: center;
  align-items: center;
  margin-bottom: 20px;
}

.nav-button {
  padding: 4px;
  width: 40px;
  height: 40px;
  display: flex;
  justify-content: center;
  align-items: center;
}
.nav-button:hover {
  background-color: #f0f0f0;
  border-radius: 50%;
}

.week-display {
  margin: 0 15px;
  font-weight: bold;
}

.chart-container {
  width: 80%;
  height: 400px;
  margin: 20px auto;
}
</style>