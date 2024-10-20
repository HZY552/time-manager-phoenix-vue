<template>
  <div id="app" :class="{ 'dark-mode': isDarkMode }" class="p-2">
    <button @click="toggleDarkMode" class="dark-mode-toggle">
      {{ isDarkMode ? '☀️' : '🌙' }}
    </button>
    <Header></Header>
    <router-view></router-view>
  </div>
</template>

<script lang="ts">
import { Options, Vue } from 'vue-class-component';
import Header from './components/HeaderComponent.vue';

@Options({
  components: {
    Header,
  }
})
export default class App extends Vue {
  isDarkMode = false;

  created() {
    this.isDarkMode = localStorage.getItem('darkMode') === 'true';
    this.updateTheme();
  }

  toggleDarkMode() {
    this.isDarkMode = !this.isDarkMode;
    localStorage.setItem('darkMode', this.isDarkMode.toString());
    this.updateTheme();
  }

  updateTheme() {
    if (this.isDarkMode) {
      document.documentElement.classList.add('dark-mode');
    } else {
      document.documentElement.classList.remove('dark-mode');
    }
  }
}
</script>

<style>
:root {
  --background-color: #ffffff;
  --text-color: #2c3e50;
  --header-background: #f8f9fa;
}

.dark-mode {
  --background-color: #07042f;
  --text-color: #ffffff;
  --header-background: #2c3e50;
}

#app {
  font-family: Avenir, Helvetica, Arial, sans-serif;
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
  text-align: center;
  color: var(--text-color);
  background-color: var(--background-color);
  margin-top: 60px;
  transition: background-color 0.3s, color 0.3s;
}

a {
  text-decoration: none;
  color: inherit;
}

.dark-mode-toggle {
  position: fixed;
  top: 10px;
  right: 10px;
  padding: 5px 10px;
  background: none;
  border: none;
  font-size: 24px;
  cursor: pointer;
  z-index: 1000;
}
</style>