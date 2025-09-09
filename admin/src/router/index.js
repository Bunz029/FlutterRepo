import { createRouter, createWebHistory } from 'vue-router'
import Dashboard from '../views/Dashboard.vue'
import MapEditor from '../views/MapEditor.vue'
import BuildingList from '../views/BuildingList.vue'

const routes = [
  {
    path: '/',
    name: 'Dashboard',
    component: Dashboard
  },
  {
    path: '/maps',
    name: 'Maps',
    component: MapEditor
  },
  {
    path: '/buildings',
    name: 'Buildings',
    component: BuildingList
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

export default router 