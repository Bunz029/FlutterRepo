<template>
  <div class="building-manager">
    <div class="map-container">
      <img 
        :src="mapImage" 
        ref="mapImage" 
        @click="handleMapClick"
        class="campus-map"
      />
      <div 
        v-for="building in buildings" 
        :key="building.id"
        class="building-marker"
        :style="{
          left: building.x_position + 'px',
          top: building.y_position + 'px'
        }"
        @click="selectBuilding(building)"
      >
        <img :src="building.image_url" :alt="building.name" />
      </div>
    </div>

    <div class="building-form">
      <h2>{{ isEditing ? 'Edit Building' : 'Add New Building' }}</h2>
      <form @submit.prevent="submitBuilding">
        <div class="form-group">
          <label>Building Name</label>
          <input v-model="form.name" type="text" required>
        </div>

        <div class="form-group">
          <label>Description</label>
          <textarea v-model="form.description"></textarea>
        </div>

        <div class="form-group">
          <label>Building Image</label>
          <input type="file" @change="handleImageUpload" accept="image/*">
        </div>

        <div class="form-group">
          <label>Services (comma-separated)</label>
          <input v-model="form.servicesInput" type="text">
        </div>

        <div class="form-group">
          <label>Position</label>
          <p>Click on the map to set position</p>
          <p>X: {{ form.x_position }}, Y: {{ form.y_position }}</p>
        </div>

        <div class="form-actions">
          <button type="submit">{{ isEditing ? 'Update' : 'Add' }} Building</button>
          <button type="button" @click="resetForm" v-if="isEditing">Cancel</button>
        </div>
      </form>
    </div>
  </div>
</template>

<script>
import axios from 'axios';

export default {
  data() {
    return {
      buildings: [],
      mapImage: '/storage/maps/campus-map.png',
      isEditing: false,
      form: {
        id: null,
        name: '',
        description: '',
        x_position: 0,
        y_position: 0,
        image: null,
        servicesInput: '',
        services: []
      }
    };
  },

  async created() {
    await this.fetchBuildings();
  },

  methods: {
    async fetchBuildings() {
      try {
        const response = await axios.get('/api/buildings');
        this.buildings = response.data;
      } catch (error) {
        console.error('Error fetching buildings:', error);
      }
    },

    handleMapClick(event) {
      const rect = this.$refs.mapImage.getBoundingClientRect();
      this.form.x_position = Math.round(event.clientX - rect.left);
      this.form.y_position = Math.round(event.clientY - rect.top);
    },

    handleImageUpload(event) {
      this.form.image = event.target.files[0];
    },

    selectBuilding(building) {
      this.isEditing = true;
      this.form = {
        id: building.id,
        name: building.name,
        description: building.description,
        x_position: building.x_position,
        y_position: building.y_position,
        servicesInput: building.services ? building.services.join(', ') : '',
        services: building.services || []
      };
    },

    resetForm() {
      this.isEditing = false;
      this.form = {
        id: null,
        name: '',
        description: '',
        x_position: 0,
        y_position: 0,
        image: null,
        servicesInput: '',
        services: []
      };
    },

    async submitBuilding() {
      try {
        const formData = new FormData();
        formData.append('name', this.form.name);
        formData.append('description', this.form.description);
        formData.append('x_position', this.form.x_position);
        formData.append('y_position', this.form.y_position);
        if (this.form.image) {
          formData.append('image', this.form.image);
        }
        
        // Convert services string to array
        const services = this.form.servicesInput
          .split(',')
          .map(s => s.trim())
          .filter(s => s);
        formData.append('services', JSON.stringify(services));

        if (this.isEditing) {
          await axios.put(`/api/buildings/${this.form.id}`, formData);
        } else {
          await axios.post('/api/buildings', formData);
        }

        await this.fetchBuildings();
        this.resetForm();
      } catch (error) {
        console.error('Error saving building:', error);
      }
    }
  }
};
</script>

<style scoped>
.building-manager {
  display: flex;
  gap: 2rem;
  padding: 2rem;
}

.map-container {
  position: relative;
  flex: 1;
}

.campus-map {
  width: 100%;
  height: auto;
}

.building-marker {
  position: absolute;
  width: 40px;
  height: 40px;
  transform: translate(-50%, -50%);
  cursor: pointer;
}

.building-marker img {
  width: 100%;
  height: 100%;
  object-fit: contain;
}

.building-form {
  width: 400px;
  padding: 1rem;
  background: #f5f5f5;
  border-radius: 8px;
}

.form-group {
  margin-bottom: 1rem;
}

.form-group label {
  display: block;
  margin-bottom: 0.5rem;
}

.form-group input,
.form-group textarea {
  width: 100%;
  padding: 0.5rem;
  border: 1px solid #ddd;
  border-radius: 4px;
}

.form-actions {
  display: flex;
  gap: 1rem;
  margin-top: 1rem;
}

button {
  padding: 0.5rem 1rem;
  border: none;
  border-radius: 4px;
  background: #4CAF50;
  color: white;
  cursor: pointer;
}

button[type="button"] {
  background: #f44336;
}
</style> 