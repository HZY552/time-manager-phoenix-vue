import { createRouter, createWebHistory } from 'vue-router';
import Home from '../views/HomeComponent.vue';
import User from '../views/UserComponent.vue';
import CreateUser from '../views/CreateUserComponent.vue';
import UpdateUser from '../views/UpdateUserComponent.vue';
import Login from '../views/LoginComponent.vue';
import CreateWorkingTime from '../views/CreateWorkingTimeComponent.vue';
import GetWorkingTime from '../views/WorkingTimeComponent.vue';
import UpdateWorkingTime from '../views/UpdateWorkingTimeComponent.vue';
import DeleteUser from '../views/DeleteUserComponent.vue';


const routes = [
    {
        path: '/',
        name: 'Home',
        component: Home
    },
    {
        path: '/users',
        name: 'User',
        component: User
    },
    {
        path: '/user/create',
        name: 'CreateUser',
        component: CreateUser
    },
    {
        path: '/user/update',
        name: 'UpdateUser',
        component: UpdateUser
    },
    {
        path: '/user/delete',
        name: 'DeleteUser',
        component: DeleteUser
    },
    {
        path: '/login',
        name: 'Login',
        component: Login
    },

    {
        path: '/workingtime/create',
        name: 'CreateWorkingTime',
        component: CreateWorkingTime
    },

    {
        path: '/workingtimes',
        name: 'GetWorkingTime',
        component: GetWorkingTime
    },

    {
        path: '/workingtime/update/:id',
        name: 'UpdateWorkingTime',
        component: UpdateWorkingTime
    }
      


];

const router = createRouter({
    history: createWebHistory(process.env.BASE_URL),
    routes
});

export default router;
