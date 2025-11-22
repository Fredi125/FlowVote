# FlowChain - Liquid Democracy Platform
## Complete Project Reference & Technical Specification

**Project Name:** FlowChain (VoteFlow Platform)  
**Version:** 0.1.0 (MVP Development)  
**Last Updated:** November 22, 2025  
**Owner:** Fred (FMP InfoSolutions)

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Core Concepts](#core-concepts)
3. [Technical Architecture](#technical-architecture)
4. [Technology Stack](#technology-stack)
5. [Database Design](#database-design)
6. [Implementation Roadmap](#implementation-roadmap)
7. [Development Setup](#development-setup)
8. [API Specification](#api-specification)
9. [Security Considerations](#security-considerations)
10. [Performance & Scalability](#performance--scalability)
11. [Testing Strategy](#testing-strategy)
12. [Deployment Guide](#deployment-guide)

---

## Project Overview

### Vision
FlowChain is a liquid democracy platform that enables real-time participatory governance. Unlike traditional representative democracy where citizens vote every 4 years, FlowChain allows continuous participation where users can:

- Vote directly on any proposal
- Delegate their vote to trusted experts on any topic
- Revoke delegations at any time
- View complete transparency of how votes flow through delegation chains

### Key Differentiators
- **Real-time voting:** No election cycles, continuous participation
- **Flexible delegation:** Category-specific or general delegation
- **Revocable trust:** Take back your vote instantly
- **Full transparency:** See the complete delegation chain
- **Direct + representative hybrid:** Best of both worlds

### Target Users (MVP Phase)
- Municipal governments testing participatory budgeting
- Organizations wanting democratic decision-making
- Community groups and cooperatives
- Political advocacy groups

---

## Core Concepts

### 1. Direct Voting
Any user can vote directly on any proposal. A direct vote always takes precedence over delegated votes.

### 2. Vote Delegation
Users can delegate their voting power to another user, either:
- **General delegation:** All topics/categories
- **Category-specific delegation:** Only for specific domains (e.g., healthcare, education, infrastructure)

### 3. Transitive Delegation
If User A delegates to User B, and User B delegates to User C, then User C receives the combined voting power of A and B (unless they vote directly).

**Example:**
```
Alice → delegates to → Bob → delegates to → Carol

When Carol votes:
- Carol's vote weight = 3 (herself + Bob + Alice)
- Bob hasn't voted directly (delegation active)
- Alice hasn't voted directly (delegation active)

If Bob then votes directly:
- Carol's vote weight = 1 (only herself)
- Bob's vote weight = 2 (himself + Alice)
- Bob's direct vote overrides his delegation to Carol
```

### 4. Circular Delegation Prevention
The system must prevent circular delegation chains:
```
A → B → C → A  (INVALID - creates infinite loop)
```

### 5. Vote Weight Calculation
A user's vote weight on any proposal equals:
```
Weight = 1 (self) + delegations received (direct and transitive)
         - users who voted directly (they override their delegation)
```

---

## Technical Architecture

### System Architecture Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                     Client Layer                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │ Web App      │  │ Mobile App   │  │ Admin Panel  │     │
│  │ (React)      │  │ (React Native)│  │ (React)      │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└─────────────────────────────────────────────────────────────┘
                              │
                    ┌─────────┴─────────┐
                    │   Load Balancer   │
                    │   (Nginx)         │
                    └─────────┬─────────┘
                              │
┌─────────────────────────────┴─────────────────────────────┐
│                   Application Layer                        │
│  ┌────────────────────────────────────────────────────┐  │
│  │          Node.js + Express API Servers             │  │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────────┐    │  │
│  │  │ Auth     │  │ Voting   │  │ Delegation   │    │  │
│  │  │ Service  │  │ Service  │  │ Service      │    │  │
│  │  └──────────┘  └──────────┘  └──────────────┘    │  │
│  └────────────────────────────────────────────────────┘  │
└───────────────────────────────────────────────────────────┘
                              │
         ┌────────────────────┼────────────────────┐
         │                    │                    │
    ┌────┴─────┐      ┌──────┴──────┐     ┌──────┴──────┐
    │PostgreSQL│      │    Redis    │     │  WebSocket  │
    │ Database │      │    Cache    │     │   Server    │
    │          │      │             │     │ (Socket.io) │
    └──────────┘      └─────────────┘     └─────────────┘
```

### Component Responsibilities

#### Frontend (React)
- User authentication and registration
- Proposal browsing and creation
- Voting interface
- Delegation management UI
- Delegation chain visualization (D3.js)
- Real-time updates via WebSockets

#### Backend API (Node.js/Express)
- RESTful API endpoints
- Authentication and authorization (JWT)
- Business logic for voting and delegation
- Vote weight calculation
- Circular delegation detection
- Real-time event broadcasting

#### Database (PostgreSQL)
- User accounts and authentication
- Proposals and votes
- Delegation relationships
- Audit logs
- Complex recursive queries for delegation chains

#### Cache Layer (Redis)
- Session management
- Delegation chain caching
- Rate limiting
- Real-time pub/sub for WebSockets

#### WebSocket Server (Socket.io)
- Real-time vote updates
- Live delegation changes
- Proposal result streaming

---

## Technology Stack

### Backend

#### Core Framework
- **Node.js** v20.x LTS
- **Express.js** v4.x - Web framework
- **TypeScript** (optional but recommended for production)

#### Database
- **PostgreSQL** v16.x - Primary database
  - ACID compliance required
  - Recursive CTEs for delegation chains
  - JSON support for flexible proposal metadata
  - Full-text search capabilities

#### Caching & Real-time
- **Redis** v7.x - Cache and pub/sub
  - Session storage
  - Delegation chain caching
  - Rate limiting (redis-rate-limiter)
  - Real-time message queue

#### Authentication
- **jsonwebtoken** - JWT token generation
- **bcrypt** - Password hashing
- **passport.js** - Authentication middleware (optional)

#### Real-time Communication
- **Socket.io** v4.x - WebSocket implementation

#### ORM/Query Builder
- **Knex.js** - SQL query builder (lightweight)
- Alternative: **Sequelize** (full ORM if preferred)

#### Validation
- **Joi** - Request validation
- **express-validator** - Alternative validation

#### API Documentation
- **Swagger/OpenAPI** - API documentation
- **swagger-ui-express** - Interactive API docs

### Frontend

#### Core Framework
- **React** v18.x
- **React Router** v6.x - Client-side routing
- **Vite** - Build tool (faster than Create React App)

#### State Management
- **React Context API** - For MVP
- **Zustand** or **Redux Toolkit** - For complex state later

#### UI Framework
- **TailwindCSS** v3.x - Utility-first CSS
- **Headless UI** - Unstyled accessible components
- **Radix UI** - Alternative accessible primitives

#### Data Visualization
- **D3.js** v7.x - Delegation chain visualization
- **Cytoscape.js** - Alternative graph visualization
- **Recharts** - Statistical charts

#### Forms
- **React Hook Form** - Form management
- **Zod** - Client-side validation

#### API Client
- **Axios** - HTTP client
- **TanStack Query (React Query)** - Server state management

#### Real-time
- **Socket.io-client** - WebSocket client

### DevOps & Infrastructure

#### Containerization
- **Docker** - Container runtime
- **Docker Compose** - Multi-container orchestration

#### Web Server
- **Nginx** - Reverse proxy and static file serving

#### Process Management
- **PM2** - Node.js process manager

#### Hosting (MVP Phase)
- **DigitalOcean Droplet** or **Hetzner VPS** - Cost-effective
- **Vultr** - Alternative

#### CI/CD (Later Phase)
- **GitHub Actions** - Automated testing and deployment
- **GitLab CI** - Alternative

#### Monitoring (Production)
- **PM2 Plus** - Application monitoring
- **PostgreSQL pg_stat_statements** - Query performance
- **Redis INFO** - Cache performance

### Development Tools

#### Code Quality
- **ESLint** - JavaScript/TypeScript linting
- **Prettier** - Code formatting
- **Husky** - Git hooks

#### Testing
- **Jest** - Unit testing
- **Supertest** - API testing
- **React Testing Library** - Component testing
- **Playwright** or **Cypress** - E2E testing

#### API Testing
- **Postman** - Manual API testing
- **Insomnia** - Alternative REST client

---

## Database Design

### Entity Relationship Diagram

```
┌─────────────────┐         ┌──────────────────┐
│     USERS       │         │    CATEGORIES    │
├─────────────────┤         ├──────────────────┤
│ id (PK)         │         │ id (PK)          │
│ username        │         │ name             │
│ email           │         │ slug             │
│ password_hash   │         │ description      │
│ created_at      │         │ icon             │
│ verified        │         └──────────────────┘
│ is_active       │
└─────────────────┘
         │
         │ creates
         ├──────────────────────┐
         │                      │
         ▼                      ▼
┌──────────────────┐   ┌───────────────────┐
│   PROPOSALS      │   │   DELEGATIONS     │
├──────────────────┤   ├───────────────────┤
│ id (PK)          │   │ id (PK)           │
│ title            │   │ delegator_id (FK) │
│ description      │   │ delegate_id (FK)  │
│ category_id (FK) │   │ category_id (FK)  │
│ created_by (FK)  │   │ created_at        │
│ created_at       │   │ revoked_at        │
│ voting_ends_at   │   │ is_active         │
│ status           │   └───────────────────┘
└──────────────────┘            │
         │                      │ delegates to
         │ has votes            │
         ▼                      ▼
┌──────────────────┐   ┌───────────────────┐
│      VOTES       │   │  DELEGATION_LOGS  │
├──────────────────┤   ├───────────────────┤
│ id (PK)          │   │ id (PK)           │
│ user_id (FK)     │   │ delegation_id(FK) │
│ proposal_id (FK) │   │ action            │
│ vote_value       │   │ timestamp         │
│ cast_at          │   │ metadata          │
│ weight_snapshot  │   └───────────────────┘
└──────────────────┘
```

### SQL Schema

```sql
-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Users table
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    verified BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    profile_data JSONB DEFAULT '{}'::jsonb,
    
    CONSTRAINT username_length CHECK (LENGTH(username) >= 3),
    CONSTRAINT email_format CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}$')
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_username ON users(username);

-- Categories table
CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    icon VARCHAR(50),
    parent_category_id UUID REFERENCES categories(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE INDEX idx_categories_slug ON categories(slug);

-- Proposals table
CREATE TABLE proposals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    category_id UUID REFERENCES categories(id),
    created_by UUID REFERENCES users(id) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    voting_ends_at TIMESTAMP, -- NULL means continuous voting
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('draft', 'active', 'closed', 'archived')),
    metadata JSONB DEFAULT '{}'::jsonb,
    
    CONSTRAINT title_length CHECK (LENGTH(title) >= 10)
);

CREATE INDEX idx_proposals_category ON proposals(category_id);
CREATE INDEX idx_proposals_status ON proposals(status);
CREATE INDEX idx_proposals_created_by ON proposals(created_by);
CREATE INDEX idx_proposals_created_at ON proposals(created_at DESC);

-- Votes table
CREATE TABLE votes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) NOT NULL,
    proposal_id UUID REFERENCES proposals(id) NOT NULL,
    vote_value SMALLINT NOT NULL CHECK (vote_value IN (-1, 0, 1)), -- -1: against, 0: abstain, 1: for
    cast_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    weight_snapshot INTEGER DEFAULT 1, -- Cached weight at time of vote
    
    UNIQUE(user_id, proposal_id)
);

CREATE INDEX idx_votes_proposal ON votes(proposal_id);
CREATE INDEX idx_votes_user ON votes(user_id);
CREATE INDEX idx_votes_cast_at ON votes(cast_at DESC);

-- Delegations table
CREATE TABLE delegations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    delegator_id UUID REFERENCES users(id) NOT NULL, -- Person giving their vote
    delegate_id UUID REFERENCES users(id) NOT NULL,  -- Person receiving the vote
    category_id UUID REFERENCES categories(id),       -- NULL means all categories
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    revoked_at TIMESTAMP,                             -- NULL means active
    is_active BOOLEAN GENERATED ALWAYS AS (revoked_at IS NULL) STORED,
    
    CONSTRAINT no_self_delegation CHECK (delegator_id != delegate_id),
    CONSTRAINT unique_active_delegation UNIQUE (delegator_id, category_id, is_active)
);

CREATE INDEX idx_delegations_delegator ON delegations(delegator_id);
CREATE INDEX idx_delegations_delegate ON delegations(delegate_id);
CREATE INDEX idx_delegations_category ON delegations(category_id);
CREATE INDEX idx_delegations_active ON delegations(is_active) WHERE is_active = TRUE;

-- Delegation audit log
CREATE TABLE delegation_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    delegation_id UUID REFERENCES delegations(id),
    action VARCHAR(20) NOT NULL CHECK (action IN ('created', 'revoked', 'expired')),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    metadata JSONB DEFAULT '{}'::jsonb
);

CREATE INDEX idx_delegation_logs_delegation ON delegation_logs(delegation_id);
CREATE INDEX idx_delegation_logs_timestamp ON delegation_logs(timestamp DESC);

-- Vote audit log (for transparency)
CREATE TABLE vote_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    vote_id UUID REFERENCES votes(id),
    user_id UUID REFERENCES users(id),
    proposal_id UUID REFERENCES proposals(id),
    action VARCHAR(20) NOT NULL CHECK (action IN ('cast', 'changed', 'removed')),
    old_value SMALLINT,
    new_value SMALLINT,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_vote_logs_vote ON vote_logs(vote_id);
CREATE INDEX idx_vote_logs_proposal ON vote_logs(proposal_id);

-- Sessions table (for JWT refresh tokens)
CREATE TABLE sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) NOT NULL,
    refresh_token VARCHAR(500) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    ip_address INET,
    user_agent TEXT
);

CREATE INDEX idx_sessions_user ON sessions(user_id);
CREATE INDEX idx_sessions_token ON sessions(refresh_token);
CREATE INDEX idx_sessions_expires ON sessions(expires_at);
```

### Critical Database Functions

```sql
-- Function to check for circular delegations
CREATE OR REPLACE FUNCTION check_circular_delegation(
    p_delegator_id UUID,
    p_delegate_id UUID,
    p_category_id UUID
) RETURNS BOOLEAN AS $$
DECLARE
    v_circular BOOLEAN;
BEGIN
    WITH RECURSIVE delegation_chain AS (
        -- Start with the proposed new delegate
        SELECT delegate_id, 1 as depth
        FROM delegations
        WHERE delegator_id = p_delegate_id
          AND (category_id = p_category_id OR category_id IS NULL)
          AND is_active = TRUE
        
        UNION ALL
        
        -- Follow the chain
        SELECT d.delegate_id, dc.depth + 1
        FROM delegations d
        INNER JOIN delegation_chain dc ON d.delegator_id = dc.delegate_id
        WHERE (d.category_id = p_category_id OR d.category_id IS NULL)
          AND d.is_active = TRUE
          AND dc.depth < 20  -- Prevent infinite loops
    )
    SELECT EXISTS(
        SELECT 1 FROM delegation_chain WHERE delegate_id = p_delegator_id
    ) INTO v_circular;
    
    RETURN v_circular;
END;
$$ LANGUAGE plpgsql;

-- Function to calculate vote weight for a user on a proposal
CREATE OR REPLACE FUNCTION calculate_vote_weight(
    p_user_id UUID,
    p_proposal_id UUID
) RETURNS INTEGER AS $$
DECLARE
    v_category_id UUID;
    v_weight INTEGER;
BEGIN
    -- Get proposal category
    SELECT category_id INTO v_category_id FROM proposals WHERE id = p_proposal_id;
    
    WITH RECURSIVE delegation_power AS (
        -- Base case: direct delegations to this user
        SELECT 
            d.delegator_id,
            1 as weight,
            0 as depth
        FROM delegations d
        WHERE d.delegate_id = p_user_id
          AND (d.category_id = v_category_id OR d.category_id IS NULL)
          AND d.is_active = TRUE
          AND NOT EXISTS (
              SELECT 1 FROM votes v 
              WHERE v.user_id = d.delegator_id 
                AND v.proposal_id = p_proposal_id
          )
        
        UNION ALL
        
        -- Recursive case: transitive delegations
        SELECT 
            d.delegator_id,
            dp.weight + 1,
            dp.depth + 1
        FROM delegations d
        INNER JOIN delegation_power dp ON d.delegate_id = dp.delegator_id
        WHERE (d.category_id = v_category_id OR d.category_id IS NULL)
          AND d.is_active = TRUE
          AND dp.depth < 20
          AND NOT EXISTS (
              SELECT 1 FROM votes v 
              WHERE v.user_id = d.delegator_id 
                AND v.proposal_id = p_proposal_id
          )
    )
    SELECT COALESCE(SUM(weight), 0) + 1 INTO v_weight
    FROM delegation_power;
    
    RETURN v_weight;
END;
$$ LANGUAGE plpgsql;

-- Trigger to update vote weight when vote is cast
CREATE OR REPLACE FUNCTION update_vote_weight()
RETURNS TRIGGER AS $$
BEGIN
    NEW.weight_snapshot := calculate_vote_weight(NEW.user_id, NEW.proposal_id);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_vote_weight
    BEFORE INSERT OR UPDATE ON votes
    FOR EACH ROW
    EXECUTE FUNCTION update_vote_weight();
```

---

## Implementation Roadmap

### Phase 1: Foundation (Weeks 1-3)

#### Week 1: Project Setup & Core Infrastructure
- [ ] Initialize Git repository
- [ ] Set up project structure (monorepo with backend/frontend)
- [ ] Configure Docker development environment
- [ ] Set up PostgreSQL and Redis containers
- [ ] Create initial database schema
- [ ] Set up backend Express server with TypeScript
- [ ] Configure ESLint, Prettier, Husky
- [ ] Set up frontend React + Vite project
- [ ] Configure TailwindCSS

**Deliverable:** Development environment running with database migrations

#### Week 2: Authentication System
- [ ] Implement user registration endpoint
- [ ] Implement login with JWT (access + refresh tokens)
- [ ] Password hashing with bcrypt
- [ ] Email validation
- [ ] Protected route middleware
- [ ] Frontend auth forms (login/register)
- [ ] Auth context in React
- [ ] Token refresh logic
- [ ] Logout functionality

**Deliverable:** Complete authentication flow working end-to-end

#### Week 3: Proposal System (No Delegation Yet)
- [ ] Create proposal endpoint
- [ ] List proposals endpoint (pagination)
- [ ] Get single proposal endpoint
- [ ] Frontend: Create proposal form
- [ ] Frontend: Proposal list page
- [ ] Frontend: Proposal detail page
- [ ] Basic vote endpoint (direct votes only)
- [ ] Frontend: Simple vote buttons (For/Against/Abstain)
- [ ] Display vote counts

**Deliverable:** Users can create proposals and vote directly

### Phase 2: Simple Delegation (Weeks 4-6)

#### Week 4: Basic Delegation Backend
- [ ] Create delegation endpoint (general delegation only)
- [ ] Implement circular delegation check
- [ ] Revoke delegation endpoint
- [ ] Get user's delegations endpoint
- [ ] Get users delegating to current user
- [ ] Write tests for circular delegation prevention

**Deliverable:** API endpoints for delegation management

#### Week 5: Delegation Frontend
- [ ] Frontend: Delegation management page
- [ ] Frontend: Search users to delegate to
- [ ] Frontend: Show current delegation status
- [ ] Frontend: Revoke delegation button
- [ ] Frontend: Visual indicator when vote is delegated
- [ ] Show delegation count on user profiles

**Deliverable:** Users can delegate and revoke through UI

#### Week 6: Vote Weight Calculation
- [ ] Implement vote weight calculation function
- [ ] Update vote endpoints to consider delegations
- [ ] Display vote weight on proposals
- [ ] Frontend: Show "Your vote counts as X"
- [ ] Frontend: Show who delegated to you
- [ ] Update vote results to show weighted totals
- [ ] Cache delegation chains in Redis

**Deliverable:** Weighted voting working correctly

### Phase 3: Advanced Features (Weeks 7-10)

#### Week 7: Category-Specific Delegation
- [ ] Create categories table and seed data
- [ ] Update delegation to support categories
- [ ] Update vote weight calculation for categories
- [ ] Frontend: Category selection in delegation
- [ ] Frontend: Show delegations by category
- [ ] Handle conflicts (general vs category delegation)

**Deliverable:** Users can delegate by topic/category

#### Week 8: Delegation Chain Visualization
- [ ] Backend: Endpoint to fetch delegation graph
- [ ] Backend: Optimize graph query performance
- [ ] Frontend: Integrate D3.js or Cytoscape.js
- [ ] Frontend: Interactive delegation chain viewer
- [ ] Frontend: Highlight user's position in chain
- [ ] Frontend: Show vote flow animation

**Deliverable:** Visual delegation chain explorer

#### Week 9: Real-time Updates
- [ ] Set up Socket.io server
- [ ] Real-time vote updates
- [ ] Real-time delegation changes
- [ ] Frontend: Connect to WebSocket
- [ ] Frontend: Update UI on real-time events
- [ ] Redis pub/sub for scaling

**Deliverable:** Live updates when votes/delegations change

#### Week 10: Polish & Testing
- [ ] Comprehensive unit tests (>80% coverage)
- [ ] API integration tests
- [ ] Frontend component tests
- [ ] E2E tests for critical flows
- [ ] Performance testing (vote weight calculation)
- [ ] Security audit (SQL injection, XSS, CSRF)
- [ ] UI/UX improvements based on feedback

**Deliverable:** Production-ready MVP

### Phase 4: Beta Launch Preparation (Weeks 11-12)

#### Week 11: Admin Panel & Monitoring
- [ ] Admin dashboard
- [ ] User management interface
- [ ] Proposal moderation tools
- [ ] Analytics dashboard
- [ ] Set up monitoring (PM2 Plus or similar)
- [ ] Error logging (Sentry or similar)
- [ ] Performance monitoring

**Deliverable:** Admin tools for platform management

#### Week 12: Deployment & Documentation
- [ ] Set up production server (DigitalOcean/Hetzner)
- [ ] Configure Nginx reverse proxy
- [ ] SSL certificate setup (Let's Encrypt)
- [ ] Database backups automation
- [ ] CI/CD pipeline setup
- [ ] API documentation (Swagger)
- [ ] User documentation/FAQ
- [ ] Video tutorials for users

**Deliverable:** Platform live in production

### Phase 5: Post-Launch (Weeks 13+)

#### Features for Future Iterations
- [ ] Mobile app (React Native)
- [ ] Email notifications
- [ ] Proposal discussions/comments
- [ ] Proposal templates
- [ ] Multi-language support
- [ ] Identity verification integration
- [ ] Organization/municipal accounts
- [ ] API for third-party integrations
- [ ] Advanced analytics for delegates
- [ ] Reputation system
- [ ] Privacy options (anonymous voting)

---

## Development Setup

### Prerequisites

Ensure you have the following installed:
- **Node.js** v20.x or higher
- **npm** v10.x or higher (or **yarn** v4.x)
- **Docker** v24.x or higher
- **Docker Compose** v2.x or higher
- **Git** v2.x or higher
- **PostgreSQL** client tools (psql) - optional but useful
- Code editor (VS Code recommended)

### Initial Setup

#### 1. Clone Repository
```bash
git clone https://github.com/yourusername/flowchain.git
cd flowchain
```

#### 2. Project Structure
```
flowchain/
├── backend/
│   ├── src/
│   │   ├── config/         # Configuration files
│   │   ├── controllers/    # Route controllers
│   │   ├── middleware/     # Express middleware
│   │   ├── models/         # Database models
│   │   ├── routes/         # API routes
│   │   ├── services/       # Business logic
│   │   ├── utils/          # Helper functions
│   │   └── app.js          # Express app setup
│   ├── tests/              # Backend tests
│   ├── migrations/         # Database migrations
│   ├── seeds/              # Database seed data
│   ├── package.json
│   └── .env.example
├── frontend/
│   ├── public/
│   ├── src/
│   │   ├── components/     # React components
│   │   ├── pages/          # Page components
│   │   ├── hooks/          # Custom hooks
│   │   ├── context/        # React context
│   │   ├── api/            # API client
│   │   ├── utils/          # Helper functions
│   │   └── App.jsx
│   ├── package.json
│   └── .env.example
├── docker-compose.yml
├── .gitignore
└── README.md
```

#### 3. Environment Configuration

**Backend `.env` file:**
```env
# Server
NODE_ENV=development
PORT=3001
API_VERSION=v1

# Database
DB_HOST=localhost
DB_PORT=5432
DB_NAME=flowchain_dev
DB_USER=flowchain_user
DB_PASSWORD=your_secure_password

# Redis
REDIS_HOST=localhost
REDIS_PORT=6379
REDIS_PASSWORD=

# JWT
JWT_SECRET=your_jwt_secret_key_change_in_production
JWT_REFRESH_SECRET=your_refresh_secret_key_change_in_production
JWT_EXPIRES_IN=15m
JWT_REFRESH_EXPIRES_IN=7d

# CORS
CORS_ORIGIN=http://localhost:5173

# Rate Limiting
RATE_LIMIT_WINDOW_MS=900000
RATE_LIMIT_MAX_REQUESTS=100

# Email (for future use)
SMTP_HOST=smtp.mailtrap.io
SMTP_PORT=2525
SMTP_USER=
SMTP_PASSWORD=
```

**Frontend `.env` file:**
```env
VITE_API_URL=http://localhost:3001/api/v1
VITE_WS_URL=ws://localhost:3001
```

#### 4. Start Development Environment

**Using Docker Compose (Recommended):**
```bash
# Start PostgreSQL and Redis
docker-compose up -d

# Install backend dependencies
cd backend
npm install

# Run database migrations
npm run migrate:latest

# Seed database with sample data
npm run seed:run

# Start backend server
npm run dev

# In another terminal, start frontend
cd frontend
npm install
npm run dev
```

**Without Docker:**
```bash
# Ensure PostgreSQL and Redis are running locally
# Then follow backend and frontend setup as above
```

#### 5. Access the Application
- **Frontend:** http://localhost:5173
- **Backend API:** http://localhost:3001/api/v1
- **API Documentation:** http://localhost:3001/api-docs

### Docker Compose Configuration

```yaml
version: '3.8'

services:
  postgres:
    image: postgres:16-alpine
    container_name: flowchain_db
    environment:
      POSTGRES_DB: flowchain_dev
      POSTGRES_USER: flowchain_user
      POSTGRES_PASSWORD: your_secure_password
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U flowchain_user"]
      interval: 10s
      timeout: 5s
      retries: 5

  redis:
    image: redis:7-alpine
    container_name: flowchain_redis
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 10s
      timeout: 5s
      retries: 5

volumes:
  postgres_data:
  redis_data:
```

### Database Migrations

We use **Knex.js** for migrations:

```bash
# Create a new migration
npm run migrate:make migration_name

# Run all pending migrations
npm run migrate:latest

# Rollback last migration
npm run migrate:rollback

# Rollback all migrations
npm run migrate:rollback --all
```

Example migration file:
```javascript
// migrations/20250101000000_create_users_table.js
exports.up = function(knex) {
  return knex.schema.createTable('users', table => {
    table.uuid('id').primary().defaultTo(knex.raw('uuid_generate_v4()'));
    table.string('username', 50).notNullable().unique();
    table.string('email', 255).notNullable().unique();
    table.string('password_hash', 255).notNullable();
    table.timestamp('created_at').defaultTo(knex.fn.now());
    table.timestamp('updated_at').defaultTo(knex.fn.now());
    table.boolean('verified').defaultTo(false);
    table.boolean('is_active').defaultTo(true);
    table.jsonb('profile_data').defaultTo('{}');
  });
};

exports.down = function(knex) {
  return knex.schema.dropTable('users');
};
```

### Running Tests

```bash
# Backend tests
cd backend
npm test                    # Run all tests
npm run test:watch          # Watch mode
npm run test:coverage       # With coverage report

# Frontend tests
cd frontend
npm test                    # Run all tests
npm run test:watch          # Watch mode
npm run test:coverage       # With coverage report
```

---

## API Specification

### Base URL
```
Development: http://localhost:3001/api/v1
Production: https://api.voteflow.io/v1
```

### Authentication

All authenticated endpoints require a Bearer token in the Authorization header:
```
Authorization: Bearer <access_token>
```

### Response Format

**Success Response:**
```json
{
  "success": true,
  "data": { /* response data */ },
  "message": "Optional success message"
}
```

**Error Response:**
```json
{
  "success": false,
  "error": {
    "code": "ERROR_CODE",
    "message": "Human-readable error message",
    "details": { /* optional additional details */ }
  }
}
```

### Endpoints

#### Authentication Endpoints

**POST /auth/register**
Register a new user.

Request:
```json
{
  "username": "johndoe",
  "email": "john@example.com",
  "password": "SecurePassword123!"
}
```

Response:
```json
{
  "success": true,
  "data": {
    "user": {
      "id": "uuid",
      "username": "johndoe",
      "email": "john@example.com"
    },
    "tokens": {
      "accessToken": "jwt_token",
      "refreshToken": "refresh_token"
    }
  }
}
```

**POST /auth/login**
Login existing user.

Request:
```json
{
  "email": "john@example.com",
  "password": "SecurePassword123!"
}
```

Response: Same as register

**POST /auth/refresh**
Refresh access token.

Request:
```json
{
  "refreshToken": "refresh_token"
}
```

**POST /auth/logout**
Logout user (invalidate refresh token).

Headers: `Authorization: Bearer <token>`

#### User Endpoints

**GET /users/me**
Get current user profile.

**PUT /users/me**
Update current user profile.

**GET /users/:id**
Get user by ID (public profile).

**GET /users/:id/delegations**
Get delegations for a specific user.

**GET /users/:id/delegates**
Get users who have delegated to this user.

#### Proposal Endpoints

**POST /proposals**
Create a new proposal.

Request:
```json
{
  "title": "Proposal Title",
  "description": "Detailed description",
  "categoryId": "uuid",
  "votingEndsAt": "2025-12-31T23:59:59Z" // optional
}
```

**GET /proposals**
List all proposals (with pagination).

Query Parameters:
- `page`: Page number (default: 1)
- `limit`: Items per page (default: 20)
- `category`: Filter by category ID
- `status`: Filter by status (active, closed, etc.)
- `sort`: Sort field (created_at, votes_count)
- `order`: Sort order (asc, desc)

**GET /proposals/:id**
Get proposal by ID with vote results.

Response:
```json
{
  "success": true,
  "data": {
    "proposal": {
      "id": "uuid",
      "title": "Proposal Title",
      "description": "Description",
      "category": { "id": "uuid", "name": "Healthcare" },
      "createdBy": { "id": "uuid", "username": "johndoe" },
      "createdAt": "2025-11-22T10:00:00Z",
      "votingEndsAt": null,
      "status": "active"
    },
    "results": {
      "totalVotes": 150,
      "totalWeight": 327,
      "votesFor": 98,
      "votesAgainst": 42,
      "votesAbstain": 10,
      "weightFor": 213,
      "weightAgainst": 89,
      "weightAbstain": 25
    },
    "userVote": {
      "value": 1,
      "weight": 5,
      "castAt": "2025-11-22T11:30:00Z"
    }
  }
}
```

**DELETE /proposals/:id**
Delete proposal (only creator or admin).

#### Voting Endpoints

**POST /proposals/:id/vote**
Cast or update vote on a proposal.

Request:
```json
{
  "value": 1  // 1: for, -1: against, 0: abstain
}
```

Response:
```json
{
  "success": true,
  "data": {
    "vote": {
      "id": "uuid",
      "value": 1,
      "weight": 5,
      "castAt": "2025-11-22T11:30:00Z"
    },
    "updatedResults": {
      "totalWeight": 332,
      "weightFor": 218
    }
  }
}
```

**DELETE /proposals/:id/vote**
Remove vote from proposal.

**GET /proposals/:id/votes**
Get all votes for a proposal (paginated, for transparency).

#### Delegation Endpoints

**POST /delegations**
Create a new delegation.

Request:
```json
{
  "delegateId": "uuid",
  "categoryId": "uuid"  // optional, null = all categories
}
```

Response:
```json
{
  "success": true,
  "data": {
    "delegation": {
      "id": "uuid",
      "delegator": { "id": "uuid", "username": "alice" },
      "delegate": { "id": "uuid", "username": "bob" },
      "category": { "id": "uuid", "name": "Healthcare" },
      "createdAt": "2025-11-22T12:00:00Z"
    }
  }
}
```

**GET /delegations**
Get current user's active delegations.

**GET /delegations/received**
Get delegations received by current user.

**DELETE /delegations/:id**
Revoke a delegation.

**GET /delegations/:id/chain**
Get the complete delegation chain for a specific delegation.

Response:
```json
{
  "success": true,
  "data": {
    "chain": [
      { "id": "uuid", "username": "alice", "depth": 0 },
      { "id": "uuid", "username": "bob", "depth": 1 },
      { "id": "uuid", "username": "carol", "depth": 2 }
    ],
    "totalWeight": 3
  }
}
```

**POST /delegations/check-circular**
Check if a proposed delegation would create a circular chain.

Request:
```json
{
  "delegateId": "uuid",
  "categoryId": "uuid"
}
```

Response:
```json
{
  "success": true,
  "data": {
    "isCircular": false
  }
}
```

#### Category Endpoints

**GET /categories**
List all categories.

**GET /categories/:id**
Get category by ID.

**GET /categories/:id/proposals**
Get proposals in a specific category.

#### WebSocket Events

**Client → Server Events:**
- `join-proposal`: Join a proposal room for real-time updates
- `leave-proposal`: Leave a proposal room

**Server → Client Events:**
- `vote-cast`: Broadcast when someone votes
- `delegation-changed`: Broadcast when delegation is created/revoked
- `results-updated`: Broadcast updated vote results
- `proposal-created`: Broadcast new proposals

Example event payload:
```json
{
  "event": "vote-cast",
  "data": {
    "proposalId": "uuid",
    "updatedResults": {
      "totalWeight": 335,
      "weightFor": 220
    }
  }
}
```

---

## Security Considerations

### Authentication & Authorization

1. **Password Security**
   - Minimum 8 characters, require uppercase, lowercase, number, symbol
   - Hash with bcrypt (cost factor 12)
   - Never log or store plaintext passwords

2. **JWT Tokens**
   - Short-lived access tokens (15 minutes)
   - Long-lived refresh tokens (7 days)
   - Store refresh tokens in httpOnly cookies (not localStorage)
   - Implement token rotation on refresh

3. **Session Management**
   - Track active sessions in database
   - Allow users to view/revoke sessions
   - Automatic session expiry

### API Security

1. **Rate Limiting**
   - Global: 100 requests per 15 minutes per IP
   - Auth endpoints: 5 requests per 15 minutes per IP
   - Voting: 10 votes per minute per user

2. **Input Validation**
   - Validate all inputs with Joi/Zod
   - Sanitize user-generated content
   - Prevent SQL injection (use parameterized queries)
   - Prevent XSS (escape HTML in proposal descriptions)

3. **CORS Configuration**
   - Whitelist specific origins only
   - No wildcard (*) in production

4. **HTTPS Only**
   - Enforce HTTPS in production
   - Set Secure flag on cookies
   - HSTS header enabled

### Data Security

1. **Database**
   - Use least privilege principle for DB user
   - Enable SSL for database connections
   - Regular automated backups (daily)
   - Encrypt sensitive data at rest

2. **Secrets Management**
   - Never commit secrets to Git
   - Use environment variables
   - Rotate secrets regularly
   - Consider using a vault (HashiCorp Vault, AWS Secrets Manager)

### Delegation Security

1. **Circular Delegation Prevention**
   - CRITICAL: Always check before accepting delegation
   - Maximum chain depth limit (20 levels)
   - Database constraint to prevent self-delegation

2. **Vote Manipulation Prevention**
   - Snapshot vote weights at time of vote
   - Audit log for all vote changes
   - Detect suspicious voting patterns (multiple accounts)

3. **Sybil Attack Mitigation**
   - Email verification required
   - Rate limit account creation per IP
   - Consider identity verification for production (KYC)
   - Reputation system for delegates

### Privacy Considerations

1. **Vote Transparency vs Privacy**
   - MVP: Full transparency (votes are public)
   - Future: Offer anonymous voting option
   - Zero-knowledge proofs for vote verification without revealing identity

2. **User Data**
   - Minimal data collection
   - GDPR compliance (right to be forgotten)
   - Allow users to delete accounts and data

### Security Checklist

- [ ] Enable HTTPS with valid SSL certificate
- [ ] Set security headers (helmet.js)
- [ ] Implement CSRF protection
- [ ] Regular dependency updates (npm audit)
- [ ] Penetration testing before production launch
- [ ] Bug bounty program (post-launch)
- [ ] Security incident response plan

---

## Performance & Scalability

### Performance Optimization

#### Database Optimization

1. **Indexing Strategy**
   - Index all foreign keys
   - Composite indexes for common queries
   - Index on `created_at` for pagination
   - Partial indexes for active delegations

2. **Query Optimization**
   - Use EXPLAIN ANALYZE for slow queries
   - Avoid N+1 queries (use JOINs or batch loading)
   - Cache expensive recursive queries in Redis
   - Use database connection pooling

3. **Caching Strategy**
   ```javascript
   // Cache delegation chains (expensive to compute)
   const cacheKey = `delegation:${userId}:${categoryId}`;
   let chain = await redis.get(cacheKey);
   
   if (!chain) {
     chain = await computeDelegationChain(userId, categoryId);
     await redis.setex(cacheKey, 3600, JSON.stringify(chain)); // 1 hour
   }
   
   // Invalidate cache when delegation changes
   await redis.del(`delegation:${userId}:*`);
   ```

4. **Vote Weight Caching**
   - Pre-calculate and cache vote weights
   - Invalidate on vote or delegation change
   - Store snapshot in vote record

#### Application Optimization

1. **API Response Times**
   - Target: <200ms for simple queries
   - Target: <1s for complex delegation chains
   - Use compression (gzip)
   - Implement pagination for all list endpoints

2. **Frontend Optimization**
   - Code splitting with React.lazy()
   - Lazy load D3.js visualization
   - Debounce search inputs
   - Infinite scroll for proposal lists
   - Service worker for offline capability

3. **Real-time Optimization**
   - Use Socket.io rooms for targeted broadcasts
   - Throttle high-frequency events
   - Batch updates when possible

### Scalability Strategy

#### Horizontal Scaling

**Phase 1 (MVP): Single Server**
```
┌─────────────────────────────────┐
│     Single VPS (4GB RAM)        │
│  ├─ Node.js (PM2)               │
│  ├─ PostgreSQL                  │
│  └─ Redis                       │
└─────────────────────────────────┘
    Handles: ~1,000 concurrent users
```

**Phase 2: Database Separation**
```
┌──────────────┐       ┌──────────────┐
│  App Server  │ ───── │  DB Server   │
│  (Node.js)   │       │ (PostgreSQL) │
└──────────────┘       └──────────────┘
         │
         └───────────── ┌──────────────┐
                        │    Redis     │
                        └──────────────┘
    Handles: ~5,000 concurrent users
```

**Phase 3: Load Balanced**
```
                    ┌──────────────┐
                    │ Load Balancer│
                    │   (Nginx)    │
                    └──────┬───────┘
         ┌─────────────────┼─────────────────┐
         │                 │                 │
┌────────┴────────┐ ┌──────┴──────┐ ┌───────┴──────┐
│  App Server 1   │ │ App Server 2│ │ App Server 3 │
└─────────────────┘ └─────────────┘ └──────────────┘
         │                 │                 │
         └─────────────────┴─────────────────┘
                           │
                    ┌──────┴───────┐
                    │  DB Cluster  │
                    │ (Primary +   │
                    │  Replicas)   │
                    └──────────────┘
    Handles: 50,000+ concurrent users
```

#### Database Scaling

1. **Read Replicas**
   - Master for writes
   - Multiple read replicas for queries
   - Route read traffic to replicas

2. **Partitioning**
   - Partition proposals by date
   - Partition votes by proposal_id
   - Archive old closed proposals

3. **Connection Pooling**
   ```javascript
   const pool = new Pool({
     max: 20,               // Max clients in pool
     idleTimeoutMillis: 30000,
     connectionTimeoutMillis: 2000,
   });
   ```

#### Monitoring & Alerts

1. **Application Metrics**
   - Response times (P50, P95, P99)
   - Error rates
   - Active users
   - Votes per second
   - Delegation changes per hour

2. **Database Metrics**
   - Query performance
   - Connection pool usage
   - Slow query log
   - Database size growth

3. **Infrastructure Metrics**
   - CPU usage
   - Memory usage
   - Disk I/O
   - Network bandwidth

4. **Alert Thresholds**
   - Response time > 1s
   - Error rate > 1%
   - Database connections > 80%
   - CPU usage > 80% for 5+ minutes

---

## Testing Strategy

### Unit Tests

**Backend:**
```javascript
// Example: tests/services/delegation.test.js
describe('DelegationService', () => {
  describe('checkCircularDelegation', () => {
    it('should detect direct circular delegation', async () => {
      // A → B, try to create B → A
      await createDelegation(userA.id, userB.id);
      
      const isCircular = await checkCircularDelegation(userB.id, userA.id);
      expect(isCircular).toBe(true);
    });
    
    it('should detect transitive circular delegation', async () => {
      // A → B → C, try to create C → A
      await createDelegation(userA.id, userB.id);
      await createDelegation(userB.id, userC.id);
      
      const isCircular = await checkCircularDelegation(userC.id, userA.id);
      expect(isCircular).toBe(true);
    });
    
    it('should allow valid delegation chains', async () => {
      // A → B → C → D (no cycle)
      await createDelegation(userA.id, userB.id);
      await createDelegation(userB.id, userC.id);
      
      const isCircular = await checkCircularDelegation(userC.id, userD.id);
      expect(isCircular).toBe(false);
    });
  });
  
  describe('calculateVoteWeight', () => {
    it('should calculate weight with no delegations', async () => {
      const weight = await calculateVoteWeight(userA.id, proposal.id);
      expect(weight).toBe(1);
    });
    
    it('should calculate weight with direct delegations', async () => {
      await createDelegation(userB.id, userA.id); // B → A
      await createDelegation(userC.id, userA.id); // C → A
      
      const weight = await calculateVoteWeight(userA.id, proposal.id);
      expect(weight).toBe(3); // A + B + C
    });
    
    it('should exclude delegators who voted directly', async () => {
      await createDelegation(userB.id, userA.id); // B → A
      await castVote(userB.id, proposal.id, 1);   // B votes directly
      
      const weight = await calculateVoteWeight(userA.id, proposal.id);
      expect(weight).toBe(1); // Only A, B's delegation doesn't count
    });
  });
});
```

**Frontend:**
```javascript
// Example: tests/components/VoteButton.test.jsx
describe('VoteButton', () => {
  it('renders vote options', () => {
    render(<VoteButton proposalId="123" />);
    expect(screen.getByText('For')).toBeInTheDocument();
    expect(screen.getByText('Against')).toBeInTheDocument();
  });
  
  it('calls onVote when clicked', async () => {
    const onVote = jest.fn();
    render(<VoteButton proposalId="123" onVote={onVote} />);
    
    await userEvent.click(screen.getByText('For'));
    expect(onVote).toHaveBeenCalledWith(1);
  });
  
  it('shows vote weight', () => {
    render(<VoteButton proposalId="123" weight={5} />);
    expect(screen.getByText(/Your vote counts as 5/)).toBeInTheDocument();
  });
});
```

### Integration Tests

```javascript
// Example: tests/integration/voting.test.js
describe('Voting Integration', () => {
  let server, db;
  
  beforeAll(async () => {
    server = await startTestServer();
    db = await setupTestDatabase();
  });
  
  afterAll(async () => {
    await server.close();
    await db.close();
  });
  
  it('should handle complete voting flow with delegation', async () => {
    // Create users
    const alice = await createTestUser('alice');
    const bob = await createTestUser('bob');
    const carol = await createTestUser('carol');
    
    // Create proposal
    const proposal = await request(server)
      .post('/api/v1/proposals')
      .set('Authorization', `Bearer ${alice.token}`)
      .send({ title: 'Test Proposal', description: 'Description' })
      .expect(201);
    
    // Bob delegates to Carol
    await request(server)
      .post('/api/v1/delegations')
      .set('Authorization', `Bearer ${bob.token}`)
      .send({ delegateId: carol.id })
      .expect(201);
    
    // Carol votes (should have weight of 2: herself + Bob)
    const vote = await request(server)
      .post(`/api/v1/proposals/${proposal.body.data.id}/vote`)
      .set('Authorization', `Bearer ${carol.token}`)
      .send({ value: 1 })
      .expect(200);
    
    expect(vote.body.data.vote.weight).toBe(2);
    
    // Get proposal results
    const results = await request(server)
      .get(`/api/v1/proposals/${proposal.body.data.id}`)
      .expect(200);
    
    expect(results.body.data.results.totalWeight).toBe(2);
    expect(results.body.data.results.weightFor).toBe(2);
  });
});
```

### E2E Tests

```javascript
// Example: e2e/voting-flow.spec.js (Playwright)
import { test, expect } from '@playwright/test';

test.describe('Complete Voting Flow', () => {
  test('user can register, delegate, and vote', async ({ page, context }) => {
    // Register
    await page.goto('http://localhost:5173/register');
    await page.fill('[name="username"]', 'testuser');
    await page.fill('[name="email"]', 'test@example.com');
    await page.fill('[name="password"]', 'SecurePass123!');
    await page.click('button[type="submit"]');
    
    // Should redirect to dashboard
    await expect(page).toHaveURL(/.*dashboard/);
    
    // Navigate to proposals
    await page.click('text=Proposals');
    
    // Click on a proposal
    await page.click('.proposal-card:first-child');
    
    // Vote
    await page.click('button:has-text("For")');
    await expect(page.locator('text=Vote cast successfully')).toBeVisible();
    
    // Check vote is reflected
    await expect(page.locator('.vote-weight')).toContainText('1');
    
    // Navigate to delegations
    await page.click('text=Delegations');
    
    // Search for a user
    await page.fill('[placeholder="Search users"]', 'expert');
    await page.click('.user-result:first-child');
    
    // Delegate
    await page.click('button:has-text("Delegate to this user")');
    await expect(page.locator('text=Delegation created')).toBeVisible();
    
    // Verify delegation appears in list
    await expect(page.locator('.delegation-item')).toContainText('expert');
  });
});
```

### Performance Tests

```javascript
// Example: tests/performance/vote-weight-calculation.test.js
describe('Vote Weight Calculation Performance', () => {
  it('should calculate weight in <100ms for 5-level chain', async () => {
    // Create a 5-level delegation chain
    // A → B → C → D → E → User
    const users = await createDelegationChain(6);
    
    const start = Date.now();
    const weight = await calculateVoteWeight(users[5].id, proposal.id);
    const duration = Date.now() - start;
    
    expect(weight).toBe(6);
    expect(duration).toBeLessThan(100);
  });
  
  it('should handle 100 parallel vote weight calculations', async () => {
    const promises = [];
    
    for (let i = 0; i < 100; i++) {
      promises.push(calculateVoteWeight(testUser.id, proposal.id));
    }
    
    const start = Date.now();
    await Promise.all(promises);
    const duration = Date.now() - start;
    
    expect(duration).toBeLessThan(1000); // All should complete in <1s
  });
});
```

### Test Coverage Goals

- **Unit Tests:** >80% coverage
- **Integration Tests:** All critical API endpoints
- **E2E Tests:** All user flows (registration, voting, delegation)
- **Performance Tests:** Delegation chain calculation, concurrent voting

---

## Deployment Guide

### Production Server Setup

#### 1. Server Requirements (DigitalOcean/Hetzner)

**Minimum (MVP):**
- 2 vCPUs
- 4 GB RAM
- 80 GB SSD
- Ubuntu 22.04 LTS

**Recommended (Production):**
- 4 vCPUs
- 8 GB RAM
- 160 GB SSD
- Ubuntu 22.04 LTS

#### 2. Initial Server Configuration

```bash
# SSH into server
ssh root@your_server_ip

# Update system
apt update && apt upgrade -y

# Create non-root user
adduser flowchain
usermod -aG sudo flowchain
su - flowchain

# Install Node.js 20.x
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs

# Install PostgreSQL
sudo apt install -y postgresql postgresql-contrib

# Install Redis
sudo apt install -y redis-server

# Install Nginx
sudo apt install -y nginx

# Install certbot for SSL
sudo apt install -y certbot python3-certbot-nginx

# Install PM2 globally
sudo npm install -g pm2
```

#### 3. PostgreSQL Setup

```bash
# Switch to postgres user
sudo -i -u postgres

# Create database and user
createuser flowchain_user
createdb flowchain_prod
psql
  ALTER USER flowchain_user WITH ENCRYPTED PASSWORD 'your_strong_password';
  GRANT ALL PRIVILEGES ON DATABASE flowchain_prod TO flowchain_user;
  \q
exit
```

#### 4. Application Deployment

```bash
# Clone repository
cd /home/flowchain
git clone https://github.com/yourusername/flowchain.git
cd flowchain

# Backend setup
cd backend
npm install --production
cp .env.example .env
nano .env  # Configure production environment variables

# Run migrations
npm run migrate:latest

# Start with PM2
pm2 start src/app.js --name flowchain-api

# Frontend build
cd ../frontend
npm install
npm run build

# Copy build to Nginx directory
sudo cp -r dist/* /var/www/flowchain/
```

#### 5. Nginx Configuration

```bash
sudo nano /etc/nginx/sites-available/flowchain
```

```nginx
# Redirect HTTP to HTTPS
server {
    listen 80;
    server_name voteflow.io www.voteflow.io;
    return 301 https://$server_name$request_uri;
}

# HTTPS server
server {
    listen 443 ssl http2;
    server_name voteflow.io www.voteflow.io;

    ssl_certificate /etc/letsencrypt/live/voteflow.io/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/voteflow.io/privkey.pem;

    # SSL configuration
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    ssl_prefer_server_ciphers on;

    # Frontend
    root /var/www/flowchain;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }

    # API proxy
    location /api {
        proxy_pass http://localhost:3001;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # WebSocket support
    location /socket.io {
        proxy_pass http://localhost:3001;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
    }

    # Security headers
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;

    # Gzip compression
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_types text/plain text/css text/xml text/javascript application/javascript application/json;
}
```

Enable site and restart Nginx:
```bash
sudo ln -s /etc/nginx/sites-available/flowchain /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

#### 6. SSL Certificate

```bash
# Obtain SSL certificate
sudo certbot --nginx -d voteflow.io -d www.voteflow.io

# Auto-renewal is configured by certbot
# Verify auto-renewal
sudo certbot renew --dry-run
```

#### 7. Automated Backups

```bash
# Create backup script
sudo nano /usr/local/bin/backup-flowchain.sh
```

```bash
#!/bin/bash
BACKUP_DIR="/home/flowchain/backups"
DATE=$(date +%Y%m%d_%H%M%S)

# Create backup directory
mkdir -p $BACKUP_DIR

# Backup PostgreSQL
pg_dump -U flowchain_user -h localhost flowchain_prod | gzip > "$BACKUP_DIR/db_$DATE.sql.gz"

# Keep only last 7 days
find $BACKUP_DIR -name "db_*.sql.gz" -mtime +7 -delete

echo "Backup completed: $DATE"
```

```bash
# Make executable
sudo chmod +x /usr/local/bin/backup-flowchain.sh

# Add to crontab (daily at 2 AM)
sudo crontab -e
0 2 * * * /usr/local/bin/backup-flowchain.sh
```

#### 8. PM2 Startup

```bash
# Save PM2 process list
pm2 save

# Generate startup script
pm2 startup

# Follow the displayed command (example):
sudo env PATH=$PATH:/usr/bin pm2 startup systemd -u flowchain --hp /home/flowchain
```

#### 9. Monitoring

```bash
# Install PM2 monitoring (optional)
pm2 install pm2-logrotate

# View logs
pm2 logs flowchain-api

# Monitor performance
pm2 monit
```

### CI/CD Pipeline (GitHub Actions)

Create `.github/workflows/deploy.yml`:

```yaml
name: Deploy to Production

on:
  push:
    branches:
      - main

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup Node.js
        uses: actions/setup-node@v3
        with:
          node-version: '20'
      
      - name: Install backend dependencies
        run: |
          cd backend
          npm ci
      
      - name: Run backend tests
        run: |
          cd backend
          npm test
      
      - name: Install frontend dependencies
        run: |
          cd frontend
          npm ci
      
      - name: Run frontend tests
        run: |
          cd frontend
          npm test
  
  deploy:
    needs: test
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    
    steps:
      - uses: actions/checkout@v3
      
      - name: Deploy to server
        uses: appleboy/ssh-action@master
        with:
          host: ${{ secrets.SERVER_HOST }}
          username: ${{ secrets.SERVER_USER }}
          key: ${{ secrets.SSH_PRIVATE_KEY }}
          script: |
            cd /home/flowchain/flowchain
            git pull origin main
            cd backend
            npm install --production
            npm run migrate:latest
            pm2 restart flowchain-api
            cd ../frontend
            npm install
            npm run build
            sudo cp -r dist/* /var/www/flowchain/
            sudo systemctl reload nginx
```

### Environment Variables (Production)

```env
# Production .env
NODE_ENV=production
PORT=3001
API_VERSION=v1

DB_HOST=localhost
DB_PORT=5432
DB_NAME=flowchain_prod
DB_USER=flowchain_user
DB_PASSWORD=<strong_password>

REDIS_HOST=localhost
REDIS_PORT=6379

JWT_SECRET=<generated_secret_64_chars>
JWT_REFRESH_SECRET=<generated_secret_64_chars>
JWT_EXPIRES_IN=15m
JWT_REFRESH_EXPIRES_IN=7d

CORS_ORIGIN=https://voteflow.io

RATE_LIMIT_WINDOW_MS=900000
RATE_LIMIT_MAX_REQUESTS=100

# Email (configure with real SMTP)
SMTP_HOST=smtp.sendgrid.net
SMTP_PORT=587
SMTP_USER=apikey
SMTP_PASSWORD=<sendgrid_api_key>
SMTP_FROM=noreply@voteflow.io
```

### Health Checks

Create a health check endpoint:

```javascript
// backend/src/routes/health.js
router.get('/health', async (req, res) => {
  try {
    // Check database
    await db.raw('SELECT 1');
    
    // Check Redis
    await redis.ping();
    
    res.json({
      status: 'healthy',
      timestamp: new Date().toISOString(),
      services: {
        database: 'ok',
        redis: 'ok'
      }
    });
  } catch (error) {
    res.status(503).json({
      status: 'unhealthy',
      error: error.message
    });
  }
});
```

Set up monitoring with UptimeRobot or similar service to ping `/health` endpoint every 5 minutes.

---

## Additional Resources

### Documentation
- [PostgreSQL Recursive Queries](https://www.postgresql.org/docs/current/queries-with.html)
- [Liquid Democracy Wikipedia](https://en.wikipedia.org/wiki/Liquid_democracy)
- [Socket.io Documentation](https://socket.io/docs/v4/)
- [D3.js Graph Visualization](https://observablehq.com/@d3/force-directed-graph)

### Inspirational Projects
- [LiquidFeedback](https://liquidfeedback.org/) - Open-source liquid democracy platform
- [Decidim](https://decidim.org/) - Participatory democracy platform
- [Consul Democracy](https://consuldemocracy.org/) - Citizen participation tool

### Learning Resources
- [Implementing Liquid Democracy](https://medium.com/organizer-sandbox/liquid-democracy-9cf7a4cb7f)
- [Delegation in Voting Systems](https://arxiv.org/abs/1811.09296)

---

## Support & Contact

**Project Maintainer:** Fred (FMP InfoSolutions)  
**Email:** contact@fmpinfosolutions.com  
**Repository:** https://github.com/yourusername/flowchain  
**Documentation:** https://docs.voteflow.io (future)

---

## License

[To be determined - likely AGPL-3.0 for open-source or proprietary license]

---

## Changelog

### Version 0.1.0 (Current)
- Initial project specification
- Database schema design
- Technical architecture defined
- Implementation roadmap created

---

**Document Version:** 1.0  
**Last Updated:** November 22, 2025  
**Next Review:** Start of Phase 2 (Week 4)
