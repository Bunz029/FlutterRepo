<template>
  <div class="map-editor">
    <div class="toolbar">
      <button @click="uploadMap" class="btn btn-primary">Upload New Map</button>
      <button @click="toggleBuildingMode" :class="['btn', buildingMode ? 'btn-danger' : 'btn-success']">
        {{ buildingMode ? 'Cancel' : 'Add Building' }}
      </button>
    </div>

    <div class="map-container" @click="handleMapClick" @mousemove="handleMouseMove">
      <img :src="currentMap.image_url" :style="mapStyle" ref="mapImage" />
      
      <!-- Building markers -->
      <div v-for="building in buildings" 
           :key="building.id" 
           class="building-marker"
           :style="getBuildingStyle(building)"
           @click.stop="selectBuilding(building)">
        <img v-if="building.image_path" :src="building.image_url" :alt="building.name" />
        <div v-else class="default-marker">{{ building.name }}</div>
      </div>

      <!-- Preview marker when adding new building -->
      <div v-if="buildingMode && previewPosition" 
           class="building-marker preview"
           :style="getPreviewStyle()">
        <div class="default-marker">New Building</div>
      </div>
    </div>

    <!-- Building Form Modal -->
    <div v-if="showBuildingForm" class="modal">
      <div class="modal-content">
        <h2>{{ editingBuilding ? 'Edit Building' : 'Add New Building' }}</h2>
        <form @submit.prevent="saveBuilding">
          <div class="form-group">
            <label>Name:</label>
            <input v-model="buildingForm.name" required />
          </div>
          
          <div class="form-group">
            <label>Description:</label>
            <textarea v-model="buildingForm.description"></textarea>
          </div>
          
          <div class="form-group">
            <label>Building Image:</label>
            <input type="file" @change="handleBuildingImage" accept="image/*" />
          </div>
          
          <div class="form-group">
            <label>Size:</label>
            <div class="size-inputs">
              <input type="number" v-model="buildingForm.width" placeholder="Width" />
              <input type="number" v-model="buildingForm.height" placeholder="Height" />
            </div>
          </div>
          
          <div class="form-actions">
            <button type="button" @click="closeBuildingForm" class="btn btn-secondary">Cancel</button>
            <button type="submit" class="btn btn-primary">Save</button>
          </div>
        </form>
      </div>
    </div>
  </div>
</template>

<script>
import axios from 'axios';

export default {
  name: 'MapEditor',
  data() {
    return {
      currentMap: null,
      buildings: [],
      buildingMode: false,
      previewPosition: null,
      showBuildingForm: false,
      editingBuilding: null,
      buildingForm: {
        name: '',
        description: '',
        x_coordinate: 0,
        y_coordinate: 0,
        width: 20,
        height: 40,
        image: null
      }
    };
  },
  computed: {
    mapStyle() {
      return {
        width: '100%',
        height: 'auto'
      };
    }
  },
  methods: {
    async loadMap() {
      try {
        const response = await axios.get('/api/maps/active');
        this.currentMap = response.data;
        await this.loadBuildings();
      } catch (error) {
        console.error('Error loading map:', error);
      }
    },
    async loadBuildings() {
      try {
        const response = await axios.get(`/api/maps/${this.currentMap.id}/buildings`);
        this.buildings = response.data;
      } catch (error) {
        console.error('Error loading buildings:', error);
      }
    },
    handleMapClick(event) {
      if (!this.buildingMode) return;
      
      const rect = this.$refs.mapImage.getBoundingClientRect();
      const x = event.clientX - rect.left;
      const y = event.clientY - rect.top;
      
      this.buildingForm.x_coordinate = x;
      this.buildingForm.y_coordinate = y;
      this.showBuildingForm = true;
    },
    handleMouseMove(event) {
      if (!this.buildingMode) return;
      
      const rect = this.$refs.mapImage.getBoundingClientRect();
      this.previewPosition = {
        x: event.clientX - rect.left,
        y: event.clientY - rect.top
      };
    },
    getBuildingStyle(building) {
      return {
        left: `${building.x_coordinate}px`,
        top: `${building.y_coordinate}px`,
        width: `${building.width}px`,
        height: `${building.height}px`
      };
    },
    getPreviewStyle() {
      return {
        left: `${this.previewPosition.x}px`,
        top: `${this.previewPosition.y}px`,
        width: `${this.buildingForm.width}px`,
        height: `${this.buildingForm.height}px`
      };
    },
    async saveBuilding() {
      try {
        const formData = new FormData();
        Object.keys(this.buildingForm).forEach(key => {
          if (this.buildingForm[key] !== null) {
            formData.append(key, this.buildingForm[key]);
          }
        });
        
        if (this.editingBuilding) {
          await axios.put(`/api/buildings/${this.editingBuilding.id}`, formData);
        } else {
          formData.append('map_id', this.currentMap.id);
          await axios.post('/api/buildings', formData);
        }
        
        await this.loadBuildings();
        this.closeBuildingForm();
      } catch (error) {
        console.error('Error saving building:', error);
      }
    },
    handleBuildingImage(event) {
      this.buildingForm.image = event.target.files[0];
    },
    selectBuilding(building) {
      this.editingBuilding = building;
      this.buildingForm = { ...building };
      this.showBuildingForm = true;
    },
    closeBuildingForm() {
      this.showBuildingForm = false;
      this.editingBuilding = null;
      this.buildingForm = {
        name: '',
        description: '',
        x_coordinate: 0,
        y_coordinate: 0,
        width: 20,
        height: 40,
        image: null
      };
    },
    toggleBuildingMode() {
      this.buildingMode = !this.buildingMode;
      if (!this.buildingMode) {
        this.previewPosition = null;
      }
    },
    async uploadMap() {
      // Implement map upload logic
    }
  },
  mounted() {
    this.loadMap();
  }
};
</script>

<style scoped>
.map-editor {
  padding: 20px;
}

.toolbar {
  margin-bottom: 20px;
}

.map-container {
  position: relative;
  border: 1px solid #ccc;
  overflow: hidden;
}

.building-marker {
  position: absolute;
  cursor: pointer;
  transition: all 0.3s ease;
}

.building-marker:hover {
  transform: scale(1.1);
}

.default-marker {
  background: rgba(0, 0, 255, 0.5);
  color: white;
  padding: 5px;
  border-radius: 4px;
  text-align: center;
}

.preview {
  opacity: 0.5;
}

.modal {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.5);
  display: flex;
  align-items: center;
  justify-content: center;
}

.modal-content {
  background: white;
  padding: 20px;
  border-radius: 8px;
  width: 500px;
}

.form-group {
  margin-bottom: 15px;
}

.form-group label {
  display: block;
  margin-bottom: 5px;
}

.form-group input,
.form-group textarea {
  width: 100%;
  padding: 8px;
  border: 1px solid #ddd;
  border-radius: 4px;
}

.size-inputs {
  display: flex;
  gap: 10px;
}

.form-actions {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
  margin-top: 20px;
}

.btn {
  padding: 8px 16px;
  border: none;
  border-radius: 4px;
  cursor: pointer;
}

.btn-primary {
  background: #007bff;
  color: white;
}

.btn-secondary {
  background: #6c757d;
  color: white;
}

.btn-success {
  background: #28a745;
  color: white;
}

.btn-danger {
  background: #dc3545;
  color: white;
}
</style> 