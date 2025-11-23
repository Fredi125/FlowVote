# FlowChain - Liquid Democracy Platform

## Quick Start

### Prerequisites
- Node.js 20+
- Docker & Docker Compose
- Git

### Setup

```bash
# 1. Start services
docker-compose up -d

# 2. Backend setup
cd backend
npm install
cp .env.example .env
npm run migrate:latest
npm run dev

# 3. Frontend setup (new terminal)
cd frontend
npm install
cp .env.example .env
npm run dev
```

### Access
- Frontend: http://localhost:5173
- Backend: http://localhost:3001
- Health: http://localhost:3001/health

### Development
- Backend hot reload: `nodemon`
- Frontend hot reload: `vite`
- Tests: `npm test`

### Project Structure
```
flowchain/
├── backend/          # Node.js/Express API
├── frontend/         # React/Vite app
└── docker-compose.yml
```

## Tech Stack
- Backend: Node.js, Express, PostgreSQL, Redis
- Frontend: React, Vite, TailwindCSS
- Infrastructure: Docker

## Phase 1 Goals
- [x] Project structure
- [ ] Authentication system
- [ ] Proposal CRUD
- [ ] Direct voting

See FLOWCHAIN_PROJECT_REFERENCE.md for full documentation.
