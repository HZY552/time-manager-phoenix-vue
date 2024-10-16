<template>
  <div class="charts-wrapper">
    <div class="chart-controls">
      <button @click="toggleChartType" class="toggle-button">
        {{ chartType === 'bar' ? 'Ligne' : 'Barre' }}
      </button>
      <div class="week-navigation">
        <button @click="previousWeek" class="nav-button">
          <ChevronLeft size={12} />
        </button>
        <span class="week-display">Semaine du {{ formatDate(currentWeekStart) }}</span>
        <button @click="nextWeek" class="nav-button">
          <ChevronRight size={12} />
        </button>
      </div>
      <div class="placeholder"></div> <!-- Élément placeholder pour équilibrer la mise en page -->
    </div>
    <div class="charts-container">
      <div class="main-chart">
        <component :is="chartComponent" :key="chartKey" :options="chartOptions" :data="chartData" />
      </div>
      <div class="pie-chart">
        <Pie :options="pieChartOptions" :data="pieChartData" />
      </div>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { onMounted, ref, computed } from 'vue'
import { Bar, Line, Pie } from 'vue-chartjs'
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
} from 'chart.js'
import axios from "axios";
import { ElMessage } from "element-plus";
import { ChevronLeft, ChevronRight} from 'lucide-vue-next';
import { useCookies } from "vue3-cookies";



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
)

const chartType = ref('bar')
const chartComponent = computed(() => chartType.value === 'bar' ? Bar : Line)
const { cookies } = useCookies();
const user_id = ref<string | null>(null);

const toggleChartType = () => {
  chartType.value = chartType.value === 'bar' ? 'line' : 'bar'
  chartKey.value += 1;
}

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
      borderColor: '#309cef',
      data: [7, 7, 7, 7, 7],
      ...(chartType.value === 'line' ? { fill: false } : {})
    },
    {
      label: 'Temps de travail réel',
      backgroundColor: '#ef7330',
      borderColor: '#ef7330',
      data: getCurrentWeekData(),
      ...(chartType.value === 'line' ? { fill: false } : {})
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

const pieChartData = computed(() => {
  const totalHours = getCurrentWeekData().reduce((sum, hours) => sum + hours, 0);
  const percentage = (totalHours / 35) * 100;
  return {
    labels: ['Réalisé', 'Restant'],
    datasets: [{
      data: [percentage, Math.max(0, 100 - percentage)],
      backgroundColor: ['#4CAF50', '#FFA07A']
    }]
  };
});

const pieChartOptions = {
  responsive: true,
  maintainAspectRatio: false,
  plugins: {
    tooltip: {
      callbacks: {
        label: function(context) {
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
    if (!user_id.value) {
      user_id.value = cookies.get("id");
      if (!user_id.value) {
        throw new Error("User ID not found in cookies");
      }
    }
    const res = await axios.get(`http://localhost:4000/api/workingtimes/${user_id.value}`);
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
.charts-wrapper {
  width: 95%;
  margin: 20px auto;
}

.chart-controls {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}

.toggle-button {
  background-color: #4CAF50;
  border: none;
  color: white;
  padding: 10px 20px;
  text-align: center;
  text-decoration: none;
  display: inline-block;
  font-size: 16px;
  margin: 4px 2px;
  cursor: pointer;
  border-radius: 4px;
}

.week-navigation {
  display: flex;
  align-items: center;
  justify-content: center;
  flex-grow: 1; /* Permet à la navigation de prendre l'espace disponible */
}

.nav-button {
  padding: 4px;
  width: 40px;
  height: 40px;
  display: flex;
  justify-content: center;
  align-items: center;
  background: none;
  border: none;
  cursor: pointer;
}

.nav-button:hover {
  background-color: #f0f0f0;
  border-radius: 50%;
}

.week-display {
  margin: 0 15px;
  font-weight: bold;
}

.placeholder {
  width: 100px; /* Ajustez cette valeur pour qu'elle corresponde à la largeur du bouton de basculement */
}

.charts-container {
  display: flex;
  justify-content: space-between;
  height: 500px;
}

.main-chart {
  width: 65%;
  height: 100%;
}

.pie-chart {
  width: 30%;
  height: 100%;
}
</style>