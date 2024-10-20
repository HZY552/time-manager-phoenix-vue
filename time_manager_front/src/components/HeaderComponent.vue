<template>
  <header class="p-4" :class="{ 'dark-mode': isDarkMode }">
    <nav class="d-flex flex-row justify-content-around align-items-center gap-2 w-100">
      <el-menu
          :default-active="activeIndex"
          class="el-menu-demo w-100"
          mode="horizontal"
          :ellipsis="false"
          @select="handleSelect"
          :background-color="isDarkMode ? '#333' : '#fff'"
          :text-color="isDarkMode ? '#fff' : '#303133'"
          :active-text-color="isDarkMode ? '#409EFF' : '#409EFF'"
      >
        <el-menu-item index="0">
          <router-link to="/">
            <el-text class="fs-5 fw-bold" type="info">Time Manager</el-text>
          </router-link>
        </el-menu-item >
        <el-sub-menu index="1" v-if="user_role === 'admin' || user_role === 'manager'">
          <template #title>USER</template>
          <router-link to="/user/create">
            <el-menu-item index="1-1">Create User</el-menu-item>
          </router-link>
          <router-link to="/user/update">
            <el-menu-item index="1-2">Update User</el-menu-item>
          </router-link>
          <router-link to="/users">
            <el-menu-item index="1-3">Get User</el-menu-item>
          </router-link>
          <router-link to="/user/delete">
            <el-menu-item index="1-4">Delete User</el-menu-item>
          </router-link>
        </el-sub-menu>
        <el-sub-menu index="2" v-if="user_role === 'admin' || user_role === 'manager'">
          <template #title>WorkingTimes</template>
          <router-link to="/workingtimes">
            <el-menu-item index="2-1">Show Working Time</el-menu-item>
          </router-link>
          <router-link to="/workingtime/create">
            <el-menu-item index="2-2">Add Working Time</el-menu-item>
          </router-link>
          
          
          
        </el-sub-menu>
        <el-sub-menu index="3" v-if="user_role === 'admin' || user_role === 'manager'">
          <template #title>ClockManager</template>
          <router-link to="/clockmanager/create">
            <el-menu-item index="3-1">Clock Manager</el-menu-item>
          </router-link>
        </el-sub-menu>
        <el-sub-menu index="4" v-if="user_role === 'admin' || user_role === 'manager'">
          <template #title>Chart Manager</template>
          <router-link to="/chartmanager/create">
            <el-menu-item index="4-1">Chart Manager</el-menu-item>
          </router-link>
        </el-sub-menu>
        <router-link to="/login" v-if="!user_load">
          <el-menu-item index="5-1">Login</el-menu-item>
        </router-link>
        <router-link to="/user/profile" v-else>
          <el-menu-item index="5-1">{{ user_load.user_name }}</el-menu-item>
        </router-link>
        <router-link to="/user/create" v-if="!user_load">
          <el-menu-item index="5-1">Register</el-menu-item>
        </router-link>
        <el-button   class="logout-button" type="danger" size="large" @click="logout">
          Logout
        </el-button>
      </el-menu>
    </nav>
  </header>
</template>


<script lang="ts" setup>
import {onMounted, ref} from 'vue';
import {useCookies} from "vue3-cookies";
import axios from "axios";
import {ElMessage} from "element-plus";


const activeIndex = ref('1');
const cookies = useCookies();
const isDarkMode = ref(false);



interface User {
  id: number;
  role: string;
  email: string;
  first_name: string;
  last_name: string;
  user_name: string;
}




const handleSelect = (key: string, keyPath: string[]) => {
  console.log(key, keyPath)
};

const user_role = ref<string | null>(null);
const token = ref<string | null>(null);
const user_load = ref<User | null>(null);
const user_id = ref<number | null>(null);

onMounted(async () => {
  user_role.value = cookies.cookies.get('role');
  token.value = cookies.cookies.get('token');
  user_id.value = cookies.cookies.get('id');

  if (user_role.value === undefined || token.value === undefined) {
    window.location.href = "/login";
  }

  isDarkMode.value = localStorage.getItem('darkMode') === 'true';
  updateTheme();
  await get_user_info();
})

const get_user_info = async () => {
  await axios.get('http://localhost:4000/api/users/' + user_id.value).then((res) => {
    user_load.value = res.data.data;
  }).catch(() => {
    ElMessage.error('Not Found User ! ')
  })
}


const updateTheme = () => {
  if (isDarkMode.value) {
    document.documentElement.classList.add('dark-mode');
  } else {
    document.documentElement.classList.remove('dark-mode');
  }
};

const logout = () => {
  cookies.cookies.remove('token');
  cookies.cookies.remove('id');
  cookies.cookies.remove('role');

  window.location.href = "/login";
}

</script>

<style scoped>
.el-menu--horizontal > .el-menu-item:nth-child(1) {
  margin-right: auto;
}

/* Styles pour le mode sombre */
.dark-mode .el-menu {
  background-color: #333 !important;
  color: #fff !important;
}

.dark-mode .el-menu-item,
.dark-mode .el-sub-menu__title {
  color: #fff !important;
}

.dark-mode .el-menu-item:hover,
.dark-mode .el-menu-item:focus,
.dark-mode .el-sub-menu__title:hover {
  background-color: #555 !important;
}

.dark-mode .el-menu-item.is-active {
  color: #409EFF !important;
}

.logout-button {
  height: calc(60px - 2px); /* Correspond à la taille réduite de la nav */
  line-height: calc(60px - 2px); /* Pour centrer verticalement le texte */
  background-color: #ff4d4f; /* Couleur du bouton de déconnexion */
  color: white; /* Texte en blanc */
  border-radius: 5px; /* Optionnel : arrondi des coins */
}

.logout-button:hover {
  background-color: #e64545; /* Changement de couleur au survol */
}

</style>