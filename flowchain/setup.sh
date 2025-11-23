#!/bin/bash
# setup.sh - Quick setup script for FlowChain

echo "🚀 FlowChain Setup"
echo "=================="

# Check prerequisites
echo "Checking prerequisites..."
command -v node >/dev/null 2>&1 || { echo "❌ Node.js is required"; exit 1; }
command -v docker >/dev/null 2>&1 || { echo "❌ Docker is required"; exit 1; }
command -v docker-compose >/dev/null 2>&1 || { echo "❌ Docker Compose is required"; exit 1; }

echo "✅ All prerequisites met"

# Start Docker services
echo ""
echo "Starting Docker services..."
docker-compose up -d

# Wait for services to be healthy
echo "Waiting for services to be ready..."
sleep 5

# Backend setup
echo ""
echo "Setting up backend..."
cd backend
npm install
npm run migrate:latest
echo "✅ Backend setup complete"

# Frontend setup
echo ""
echo "Setting up frontend..."
cd ../frontend
npm install
echo "✅ Frontend setup complete"

echo ""
echo "=========================================="
echo "✅ Setup complete!"
echo ""
echo "To start development:"
echo "1. Terminal 1: cd backend && npm run dev"
echo "2. Terminal 2: cd frontend && npm run dev"
echo ""
echo "Access points:"
echo "- Frontend: http://localhost:5173"
echo "- Backend:  http://localhost:3001"
echo "- Health:   http://localhost:3001/health"
echo "=========================================="
