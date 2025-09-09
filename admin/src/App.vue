<template>
  <div class="admin-app">
    <nav class="navbar">
      <div class="navbar-brand">
        <h1>ISU-E Campus Map Admin</h1>
      </div>
      <div class="navbar-menu">
        <router-link to="/" class="nav-item">Dashboard</router-link>
        <router-link to="/maps" class="nav-item">Maps</router-link>
        <router-link to="/buildings" class="nav-item">Buildings</router-link>
      </div>
    </nav>

    <main class="main-content">
      <router-view></router-view>
    </main>
  </div>
</template>

<script>
export default {
  name: 'App'
}
</script>

<style>
.admin-app {
  min-height: 100vh;
  display: flex;
  flex-direction: column;
}

.navbar {
  background: #2c3e50;
  padding: 1rem 2rem;
  display: flex;
  justify-content: space-between;
  align-items: center;
  color: white;
}

.navbar-brand h1 {
  margin: 0;
  font-size: 1.5rem;
}

.navbar-menu {
  display: flex;
  gap: 1rem;
}

.nav-item {
  color: white;
  text-decoration: none;
  padding: 0.5rem 1rem;
  border-radius: 4px;
  transition: background-color 0.3s;
}

.nav-item:hover {
  background: rgba(255, 255, 255, 0.1);
}

.main-content {
  flex: 1;
  padding: 2rem;
  background: #f5f5f5;
}
</style> 