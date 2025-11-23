# FlowChain - File Reference Guide

## Core Configuration Files

### Root Level
- **docker-compose.yml** - PostgreSQL + Redis containers
- **setup.sh** - Automated setup script
- **.gitignore** - Git ignore rules
- **README.md** - Quick start guide

## Backend Files

### Configuration
- **backend/package.json** - All backend dependencies
- **backend/knexfile.js** - Database connection & migration config
- **backend/.env** - Environment variables (not in git)
- **backend/.env.example** - Environment template
- **backend/.eslintrc.js** - Code linting rules

### Source Code
- **backend/src/app.js** - Main Express server
- **backend/src/config/database.js** - PostgreSQL connection
- **backend/src/config/redis.js** - Redis connection
- **backend/src/utils/responses.js** - Response helpers (successResponse, errorResponse)

### Database
- **backend/migrations/20250101000000_enable_uuid.js** - UUID extension

### Empty Directories (Ready for Week 2+)
- **backend/src/controllers/** - Route handlers
- **backend/src/middleware/** - Auth, validation, etc.
- **backend/src/models/** - Database models
- **backend/src/routes/** - API route definitions
- **backend/src/services/** - Business logic
- **backend/tests/** - Test files
- **backend/seeds/** - Seed data

## Frontend Files

### Configuration
- **frontend/package.json** - All frontend dependencies
- **frontend/vite.config.js** - Vite build config
- **frontend/tailwind.config.js** - Tailwind CSS config
- **frontend/postcss.config.js** - PostCSS config
- **frontend/.env** - Environment variables (not in git)
- **frontend/.env.example** - Environment template
- **frontend/.eslintrc.cjs** - Code linting rules

### Source Code
- **frontend/index.html** - HTML template
- **frontend/src/main.jsx** - React entry point
- **frontend/src/App.jsx** - Main app component with routes
- **frontend/src/index.css** - Global CSS + Tailwind
- **frontend/src/pages/Home.jsx** - Home page component
- **frontend/src/api/client.js** - Axios API client with interceptors

### Empty Directories (Ready for Week 2+)
- **frontend/src/components/** - Reusable components
  - **frontend/src/components/common/** - Buttons, inputs, cards
  - **frontend/src/components/proposal/** - Proposal components
  - **frontend/src/components/delegation/** - Delegation UI
  - **frontend/src/components/voting/** - Voting interface
- **frontend/src/pages/** - More pages (Login, Register, Dashboard, etc.)
- **frontend/src/hooks/** - Custom React hooks
- **frontend/src/context/** - React context (AuthContext, etc.)
- **frontend/src/utils/** - Helper functions

## Key Patterns to Follow

### Backend Response Format
```javascript
// Success
successResponse(res, data, message, statusCode);

// Error
errorResponse(res, code, message, statusCode, details);
```

### Frontend API Calls
```javascript
import apiClient from '@/api/client';

// Automatically adds auth token
const data = await apiClient.get('/endpoint');
```

### Database Migrations
```bash
npm run migrate:make create_users_table
# Edit migration file
npm run migrate:latest
```

### Styling
```jsx
// Use Tailwind utility classes
<button className="btn btn-primary">Click</button>

// Pre-configured utilities in index.css:
// - btn, btn-primary, btn-secondary
// - input
// - card
```

## Next Files to Create (Week 2)

### Backend
1. **migrations/xxxxx_create_users_table.js**
2. **src/models/user.model.js**
3. **src/services/auth.service.js**
4. **src/controllers/auth.controller.js**
5. **src/routes/auth.routes.js**
6. **src/middleware/auth.middleware.js**

### Frontend
1. **src/pages/Login.jsx**
2. **src/pages/Register.jsx**
3. **src/context/AuthContext.jsx**
4. **src/components/common/Input.jsx**
5. **src/components/common/Button.jsx**

## Quick Commands

### Development
```bash
# Backend
cd backend && npm run dev

# Frontend
cd frontend && npm run dev

# Both (use 2 terminals)
```

### Database
```bash
cd backend

# Create migration
npm run migrate:make migration_name

# Run migrations
npm run migrate:latest

# Rollback
npm run migrate:rollback

# Check status
npm run migrate:status
```

### Testing
```bash
# Backend
cd backend && npm test

# Frontend
cd frontend && npm test
```

### Linting
```bash
# Backend
cd backend && npm run lint:fix

# Frontend
cd frontend && npm run lint:fix
```

## Environment Variables

### Backend (.env)
```
NODE_ENV=development
PORT=3001
DB_HOST=localhost
DB_PORT=5432
DB_NAME=flowchain_dev
DB_USER=flowchain_user
DB_PASSWORD=flowchain_dev_password
JWT_SECRET=your_secret_here
CORS_ORIGIN=http://localhost:5173
```

### Frontend (.env)
```
VITE_API_URL=http://localhost:3001/api/v1
VITE_WS_URL=ws://localhost:3001
```

## File Naming Conventions

### Backend
- Controllers: `auth.controller.js`
- Services: `auth.service.js`
- Models: `user.model.js`
- Routes: `auth.routes.js`
- Middleware: `auth.middleware.js`
- Migrations: `YYYYMMDDHHMMSS_description.js`

### Frontend
- Components: `PascalCase.jsx` (e.g., `LoginForm.jsx`)
- Pages: `PascalCase.jsx` (e.g., `Dashboard.jsx`)
- Hooks: `useCamelCase.js` (e.g., `useAuth.js`)
- Utils: `camelCase.js` (e.g., `formatDate.js`)

## Import Paths

### Backend (CommonJS)
```javascript
const express = require('express');
const db = require('./config/database');
```

### Frontend (ES Modules)
```javascript
import React from 'react';
import apiClient from './api/client';
```

## Ready to Code!

Everything is configured and ready. Start with Week 2: Authentication System.
