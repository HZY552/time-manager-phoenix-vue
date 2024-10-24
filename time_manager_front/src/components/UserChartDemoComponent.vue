<template>
  <div class="chart-container">
    <Bar :key="chartKey" :options="chartOptions" :data="chartData" />
  </div>
</template>

<script lang="ts" setup>
import {onMounted, ref} from 'vue'
import { Bar } from 'vue-chartjs'
import { Chart as ChartJS, Title, Tooltip, Legend, BarElement, CategoryScale, LinearScale } from 'chart.js'
import axios from "axios";
import {ElMessage} from "element-plus";

ChartJS.register(Title, Tooltip, Legend, BarElement, CategoryScale, LinearScale)

const chartKey = ref(0);

const chartData = ref({
  labels: ["User"],
  datasets: [
    {
      label: 'Users',
      backgroundColor: '#f87979',
      data: [0]
    }
  ]
})

const get_user_info = async () => {
  try {
    const res = await axios.get('http://localhost:4000/api/users',{
      withCredentials: true
    })
    const userCount = res.data.data.length;

    chartData.value = {
      labels: ["9h30 - 12h30","13h30 - 15h30","15h30 - 17h30"],
      datasets: [
        {
          label: 'Users',
          backgroundColor: '#309cef',
          data: [userCount,10,20]
        },
        {
          label: 'Working Time',
          backgroundColor: '#ef7330',
          data: [userCount,2,5]
        },
        {
          label: 'Clocks',
          backgroundColor: '#43ef30',
          data: [userCount,7,6]
        }
      ]
    }

    chartKey.value += 1;

  } catch (error) {
    ElMessage.error(error?.message || 'Error fetching user data')
  }
}

onMounted(async () =>{
  await get_user_info();
})

const chartOptions = ref({
  responsive: true,
  maintainAspectRatio: true,
  scales: {
    y: {
      beginAtZero: true
    }
  }
})
</script>

<style scoped>
.chart-container {
  width: 100%;
  margin: 0 auto;
}
</style>
