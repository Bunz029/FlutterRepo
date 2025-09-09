<template>
  <div class="map-editor">
    <div class="header">
      <h1>Map Management</h1>
      <button class="btn-primary" @click="showAddMapModal = true">
        Add New Map
      </button>
    </div>

    <div class="maps-grid">
      <div v-for="map in maps" :key="map.id" class="map-card">
        <div class="map-preview">
          <img :src="map.image_path" :alt="map.name">
          <div class="map-status" :class="{ active: map.is_active }">
            {{ map.is_active ? 'Active' : 'Inactive' }}
          </div>
        </div>
        
        <div class="map-info">
          <h3>{{ map.name }}</h3>
          <p>Dimensions: {{ map.width }}x{{ map.height }}</p>
        </div>
        
        <div class="map-actions">
          <button class="btn-secondary" @click="editMap(map)">
            Edit
          </button>
          <button 
            class="btn-danger" 
            @click="deleteMap(map.id)"
            :disabled="map.is_active"
          >
            Delete
          </button>
        </div>
      </div>
    </div>

    <!-- Add/Edit Map Modal -->
    <div v-if="showAddMapModal" class="modal">
      <div class="modal-content">
        <h2>{{ editingMap ? 'Edit Map' : 'Add New Map' }}</h2>
        
        <form @submit.prevent="saveMap">
          <div class="form-group">
            <label>Map Name</label>
            <input 
              type="text" 
              v-model="mapForm.name" 
              required
              placeholder="Enter map name"
            >
          </div>

          <div class="form-group">
            <label>Map Image</label>
            <input 
              type="file" 
              @change="handleImageUpload" 
              accept="image/*"
              :required="!editingMap"
            >
          </div>

          <div class="form-group">
            <label>Dimensions</label>
            <div class="dimensions-input">
              <input 
                type="number" 
                v-model="mapForm.width" 
                required
                placeholder="Width"
              >
              <span>x</span>
              <input 
                type="number" 
                v-model="mapForm.height" 
                required
                placeholder="Height"
              >
            </div>
          </div>

          <div class="form-group">
            <label class="checkbox-label">
              <input 
                type="checkbox" 
                v-model="mapForm.is_active"
              >
              Set as Active Map
            </label>
          </div>

          <div class="modal-actions">
            <button type="button" class="btn-secondary" @click="closeModal">
              Cancel
            </button>
            <button type="submit" class="btn-primary">
              {{ editingMap ? 'Update' : 'Create' }}
            </button>
          </div>
        </form>
      </div>
    </div>
  </div>
</template>

<script>
import axios from 'axios'

export default {
  name: 'MapEditor',
  data() {
    return {
      maps: [],
      showAddMapModal: false,
      editingMap: null,
      mapForm: {
        name: '',
        image_path: '',
        width: '',
        height: '',
        is_active: false
      }
    }
  },
  async created() {
    await this.fetchMaps()
  },
  methods: {
    async fetchMaps() {
      try {
        const response = await axios.get('/api/maps')
        this.maps = response.data
      } catch (error) {
        console.error('Error fetching maps:', error)
      }
    },
    editMap(map) {
      this.editingMap = map
      this.mapForm = { ...map }
      this.showAddMapModal = true
    },
    async deleteMap(id) {
      if (!confirm('Are you sure you want to delete this map?')) return

      try {
        await axios.delete(`/api/maps/${id}`)
        await this.fetchMaps()
      } catch (error) {
        console.error('Error deleting map:', error)
      }
    },
    async handleImageUpload(event) {
      const file = event.target.files[0]
      if (!file) return

      const formData = new FormData()
      formData.append('image', file)

      try {
        const response = await axios.post('/api/upload', formData, {
          headers: {
            'Content-Type': 'multipart/form-data'
          }
        })
        this.mapForm.image_path = response.data.path
      } catch (error) {
        console.error('Error uploading image:', error)
      }
    },
    async saveMap() {
      try {
        if (this.editingMap) {
          await axios.put(`/api/maps/${this.editingMap.id}`, this.mapForm)
        } else {
          await axios.post('/api/maps', this.mapForm)
        }
        await this.fetchMaps()
        this.closeModal()
      } catch (error) {
        console.error('Error saving map:', error)
      }
    },
    closeModal() {
      this.showAddMapModal = false
      this.editingMap = null
      this.mapForm = {
        name: '',
        image_path: '',
        width: '',
        height: '',
        is_active: false
      }
    }
  }
}
</script>

<style scoped>
.map-editor {
  max-width: 1200px;
  margin: 0 auto;
  padding: 2rem;
}

.header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 2rem;
}

.maps-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: 2rem;
}

.map-card {
  background: white;
  border-radius: 8px;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
  overflow: hidden;
}

.map-preview {
  position: relative;
  height: 200px;
  overflow: hidden;
}

.map-preview img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.map-status {
  position: absolute;
  top: 1rem;
  right: 1rem;
  padding: 0.5rem 1rem;
  border-radius: 20px;
  background: rgba(0, 0, 0, 0.5);
  color: white;
  font-size: 0.875rem;
}

.map-status.active {
  background: #28a745;
}

.map-info {
  padding: 1rem;
}

.map-info h3 {
  margin: 0 0 0.5rem;
  color: #2c3e50;
}

.map-info p {
  margin: 0;
  color: #666;
  font-size: 0.875rem;
}

.map-actions {
  padding: 1rem;
  display: flex;
  gap: 1rem;
  border-top: 1px solid #eee;
}

.btn-primary {
  background: #3498db;
  color: white;
  border: none;
  padding: 0.75rem 1.5rem;
  border-radius: 4px;
  cursor: pointer;
  font-weight: 500;
}

.btn-secondary {
  background: #f8f9fa;
  color: #2c3e50;
  border: 1px solid #dee2e6;
  padding: 0.75rem 1.5rem;
  border-radius: 4px;
  cursor: pointer;
  font-weight: 500;
}

.btn-danger {
  background: #dc3545;
  color: white;
  border: none;
  padding: 0.75rem 1.5rem;
  border-radius: 4px;
  cursor: pointer;
  font-weight: 500;
}

.btn-danger:disabled {
  background: #dc354580;
  cursor: not-allowed;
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
  padding: 2rem;
  border-radius: 8px;
  width: 100%;
  max-width: 500px;
}

.form-group {
  margin-bottom: 1.5rem;
}

.form-group label {
  display: block;
  margin-bottom: 0.5rem;
  color: #2c3e50;
  font-weight: 500;
}

.form-group input[type="text"],
.form-group input[type="number"] {
  width: 100%;
  padding: 0.75rem;
  border: 1px solid #dee2e6;
  border-radius: 4px;
}

.dimensions-input {
  display: flex;
  align-items: center;
  gap: 0.5rem;
}

.dimensions-input input {
  width: 100px;
}

.checkbox-label {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  cursor: pointer;
}

.modal-actions {
  display: flex;
  justify-content: flex-end;
  gap: 1rem;
  margin-top: 2rem;
}
</style> 