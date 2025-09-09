# ISU-E Map Admin Panel

This is the admin panel for managing the ISU-E Campus Map system. It provides a user-friendly interface for managing maps and buildings.

## Features

- Dashboard with key statistics
- Map management (add, edit, delete maps)
- Building management (add, edit, delete buildings)
- Image upload support
- Responsive design

## Prerequisites

- Node.js (v14 or higher)
- npm (v6 or higher)
- Laravel backend running on http://localhost:8000 (or configure VUE_APP_API_URL)

## Installation

1. Install dependencies:
   ```bash
   npm install
   ```

2. Create a `.env` file in the root directory:
   ```
   VUE_APP_API_URL=http://localhost:8000
   ```

3. Start the development server:
   ```bash
   npm run serve
   ```

4. Build for production:
   ```bash
   npm run build
   ```

## Project Structure

```
src/
├── App.vue              # Main application component
├── main.js             # Application entry point
├── router/             # Vue Router configuration
│   └── index.js
└── views/              # Page components
    ├── Dashboard.vue   # Dashboard view
    ├── MapEditor.vue   # Map management view
    └── BuildingList.vue # Building management view
```

## API Integration

The admin panel communicates with the Laravel backend through the following endpoints:

- Maps:
  - GET /api/maps - List all maps
  - POST /api/maps - Create a new map
  - PUT /api/maps/{id} - Update a map
  - DELETE /api/maps/{id} - Delete a map

- Buildings:
  - GET /api/buildings - List all buildings
  - POST /api/buildings - Create a new building
  - PUT /api/buildings/{id} - Update a building
  - DELETE /api/buildings/{id} - Delete a building

- File Upload:
  - POST /api/upload - Upload images for maps and buildings

## Development

- Run linter:
  ```bash
  npm run lint
  ```

- Build for production:
  ```bash
  npm run build
  ```

## Contributing

1. Fork the repository
2. Create your feature branch
3. Commit your changes
4. Push to the branch
5. Create a new Pull Request 