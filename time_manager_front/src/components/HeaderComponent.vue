<template>
  <header class="p-4">
    <nav class="d-flex flex-row justify-content-around align-items-center gap-2 w-100">
      <el-menu
          :default-active="activeIndex"
          class="el-menu-demo w-100"
          mode="horizontal"
          :ellipsis="false"
          @select="handleSelect"
      >
        <el-menu-item index="0">
          <router-link to="/">
            <el-text class="fs-5 fw-bold" type="info">Time Manager</el-text>
          </router-link>
        </el-menu-item>
        <el-sub-menu index="1">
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
        <el-sub-menu index="2">
          <template #title>WorkingTimes</template>
          <router-link to="/workingtimes">
            <el-menu-item index="2-1">Show Working Time</el-menu-item>
          </router-link>
          <router-link to="/workingtime/create">
            <el-menu-item index="2-2">Add Working Time</el-menu-item>
          </router-link>
          <router-link to="/workingtime/update">
            <el-menu-item index="2-1">Update Working Time</el-menu-item>
          </router-link>
          <router-link to="/workingtime/delete">
            <el-menu-item index="2-1">Delete Working Time</el-menu-item>
          </router-link>
          
        </el-sub-menu>
        <el-sub-menu index="3">
          <template #title>ClockManager</template>
          <router-link to="/clockmanager/create">
            <el-menu-item index="3-1">Clock Manager</el-menu-item>
          </router-link>
        </el-sub-menu>
        <el-sub-menu index="4">
          <template #title>Chart Manager</template>
          <router-link to="/chartmanager/create">
            <el-menu-item index="4-1">Chart Manager</el-menu-item>
          </router-link>
        </el-sub-menu>
        <el-sub-menu index="5">
          <template #title>Auth Manager</template>
          <router-link to="/login">
            <el-menu-item index="5-1">Login</el-menu-item>
          </router-link>
        </el-sub-menu>
      </el-menu>
    </nav>
  </header>
</template>
<script lang="ts" setup>
import { ref } from 'vue';

const activeIndex = ref('1');

const handleSelect = (key: string, keyPath: string[]) => {
  console.log(key, keyPath)
};
</script>
<style>
.el-menu--horizontal > .el-menu-item:nth-child(1) {
  margin-right: auto;
}
</style>