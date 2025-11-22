# FlowChain - Quick Start Instructions

## 🚀 Getting Started (5 Minutes)

### Prerequisites Check
```bash
node --version    # Need v20+
npm --version     # Need v10+
docker --version  # Need v24+
git --version     # Need v2+
```

### Quick Setup

```bash
# 1. Clone repository
git clone https://github.com/yourusername/flowchain.git
cd flowchain

# 2. Start services
docker-compose up -d

# 3. Setup backend
cd backend
npm install
cp .env.example .env
npm run migrate:latest
npm run seed:run
npm run dev

# 4. Setup frontend (new terminal)
cd frontend
npm install
cp .env.example .env
npm run dev
```

**Access:**
- Frontend: http://localhost:5173
- Backend: http://localhost:3001
- API Docs: http://localhost:3001/api-docs

---

## 📋 Daily Development Workflow

### Starting Development

```bash
# Start Docker services (if not running)
docker-compose up -d

# Terminal 1: Backend
cd backend && npm run dev

# Terminal 2: Frontend
cd frontend && npm run dev

# Terminal 3: Tests (optional)
cd backend && npm run test:watch
```

### Stopping Development

```bash
# Stop Node processes (Ctrl+C in each terminal)

# Stop Docker services
docker-compose down

# Keep data but stop services
docker-compose stop
```

---

## 🗂️ Project Structure

```
flowchain/
├── backend/
│   ├── src/
│   │   ├── config/           # Configuration (DB, Redis, JWT)
│   │   ├── controllers/      # Request handlers
│   │   ├── middleware/       # Express middleware
│   │   ├── models/           # Database models
│   │   ├── routes/           # API route definitions
│   │   ├── services/         # Business logic
│   │   │   ├── auth.service.js
│   │   │   ├── delegation.service.js  # ⭐ Key file
│   │   │   ├── voting.service.js      # ⭐ Key file
│   │   │   └── proposal.service.js
│   │   ├── utils/            # Helper functions
│   │   └── app.js            # Express app entry
│   ├── tests/
│   ├── migrations/           # DB migrations
│   └── package.json
│
├── frontend/
│   ├── src/
│   │   ├── components/       # Reusable components
│   │   │   ├── common/       # Buttons, inputs, etc.
│   │   │   ├── proposal/     # Proposal-related
│   │   │   ├── delegation/   # Delegation UI
│   │   │   └── voting/       # Voting interface
│   │   ├── pages/            # Route pages
│   │   │   ├── Home.jsx
│   │   │   ├── Dashboard.jsx
│   │   │   ├── ProposalList.jsx
│   │   │   ├── ProposalDetail.jsx
│   │   │   ├── Delegations.jsx
│   │   │   └── Profile.jsx
│   │   ├── hooks/            # Custom React hooks
│   │   ├── context/          # React context (auth, etc.)
│   │   ├── api/              # API client functions
│   │   ├── utils/            # Helpers
│   │   └── App.jsx
│   └── package.json
│
├── docker-compose.yml
└── README.md
```

---

## 🔑 Key Concepts

### 1. Direct Voting
```javascript
// User votes directly on a proposal
POST /api/v1/proposals/:id/vote
{ "value": 1 }  // 1 = for, -1 = against, 0 = abstain

// Direct votes always override delegations
```

### 2. Delegation
```javascript
// Alice delegates to Bob
POST /api/v1/delegations
{ "delegateId": "bob-uuid", "categoryId": null }

// Now when Bob votes, his vote counts as 2 (himself + Alice)
```

### 3. Vote Weight Calculation
```javascript
// Bob's vote weight = 1 (self) + all delegations to him
const weight = calculateVoteWeight(userId, proposalId);

// If Alice delegated to Bob, and Carol delegated to Alice:
// Carol → Alice → Bob
// Bob's weight = 3 when he votes
```

### 4. Circular Prevention
```javascript
// This is INVALID and must be prevented:
// Alice → Bob → Carol → Alice (creates a loop)

// Before accepting delegation, always check:
const isCircular = await checkCircularDelegation(delegatorId, delegateId);
if (isCircular) throw new Error('Would create circular delegation');
```

---

## 📝 Common Development Tasks

### Create a New Migration

```bash
cd backend
npm run migrate:make create_new_table

# Edit the generated file in migrations/
# Then run:
npm run migrate:latest
```

### Add a New API Endpoint

```javascript
// 1. Create route (backend/src/routes/myroute.js)
const express = require('express');
const router = express.Router();
const myController = require('../controllers/my.controller');
const { authenticate } = require('../middleware/auth');

router.post('/', authenticate, myController.create);

module.exports = router;

// 2. Add controller (backend/src/controllers/my.controller.js)
exports.create = async (req, res) => {
  try {
    const result = await myService.create(req.body);
    res.status(201).json({ success: true, data: result });
  } catch (error) {
    res.status(400).json({ success: false, error: error.message });
  }
};

// 3. Register route (backend/src/app.js)
app.use('/api/v1/myroute', require('./routes/myroute'));
```

### Add a New React Page

```javascript
// 1. Create page component (frontend/src/pages/MyPage.jsx)
import React from 'react';

export default function MyPage() {
  return (
    <div>
      <h1>My Page</h1>
    </div>
  );
}

// 2. Add route (frontend/src/App.jsx)
import MyPage from './pages/MyPage';

<Route path="/my-page" element={<MyPage />} />
```

### Test Your Changes

```bash
# Backend tests
cd backend
npm test                      # Run all tests
npm run test:watch            # Watch mode
npm test -- delegation        # Test specific file

# Frontend tests
cd frontend
npm test                      # Run all tests
npm run test:watch            # Watch mode

# Linting
npm run lint                  # Check code style
npm run lint:fix              # Auto-fix issues
```

---

## 🐛 Debugging

### Database Issues

```bash
# Check database connection
docker exec -it flowchain_db psql -U flowchain_user -d flowchain_dev

# View tables
\dt

# Describe table
\d users

# View delegation chains
SELECT * FROM delegations WHERE is_active = true;

# Check for circular delegations manually
WITH RECURSIVE chains AS (
  SELECT delegator_id, delegate_id, 1 as depth
  FROM delegations WHERE is_active = true
  UNION ALL
  SELECT d.delegator_id, d.delegate_id, c.depth + 1
  FROM delegations d
  JOIN chains c ON d.delegator_id = c.delegate_id
  WHERE depth < 10
)
SELECT * FROM chains;
```

### Redis Cache Issues

```bash
# Connect to Redis
docker exec -it flowchain_redis redis-cli

# Check keys
KEYS delegation:*

# Clear cache
FLUSHDB

# Get specific key
GET delegation:user-id:category-id
```

### API Debugging

```bash
# Enable debug logging
# In backend/.env
DEBUG=app:*
NODE_ENV=development

# View logs
pm2 logs flowchain-api  # Production
# or just check terminal in development
```

### Frontend Debugging

```javascript
// React DevTools (Chrome/Firefox extension)
// Redux DevTools (if using Redux)

// Console logging
console.log('Vote data:', voteData);

// Network tab in browser
// Check XHR requests to API
```

---

## ⚠️ Common Pitfalls

### 1. Circular Delegation Not Checked
```javascript
// ❌ WRONG - Always check before creating delegation
await db('delegations').insert({ delegator_id, delegate_id });

// ✅ CORRECT
const isCircular = await checkCircularDelegation(delegator_id, delegate_id);
if (isCircular) throw new Error('Circular delegation not allowed');
await db('delegations').insert({ delegator_id, delegate_id });
```

### 2. Vote Weight Not Cached
```javascript
// ❌ WRONG - Recalculating on every request
const weight = await calculateVoteWeight(userId, proposalId);

// ✅ CORRECT - Cache in Redis
let weight = await redis.get(`weight:${userId}:${proposalId}`);
if (!weight) {
  weight = await calculateVoteWeight(userId, proposalId);
  await redis.setex(`weight:${userId}:${proposalId}`, 3600, weight);
}
```

### 3. Direct Vote Overriding Delegation
```javascript
// ✅ IMPORTANT - When calculating weight, exclude users who voted directly
WITH delegation_power AS (
  SELECT delegator_id
  FROM delegations
  WHERE delegate_id = $1
    AND NOT EXISTS (
      SELECT 1 FROM votes 
      WHERE user_id = delegator_id AND proposal_id = $2
    )  -- 👈 This is critical!
)
```

### 4. Not Invalidating Cache
```javascript
// ❌ WRONG - Cache not updated after delegation change
await createDelegation(userId, delegateId);

// ✅ CORRECT - Invalidate relevant caches
await createDelegation(userId, delegateId);
await redis.del(`delegation:${userId}:*`);
await redis.del(`weight:${delegateId}:*`);
```

### 5. Missing Transaction for Related Changes
```javascript
// ❌ WRONG - Votes and logs can get out of sync
await db('votes').insert(voteData);
await db('vote_logs').insert(logData);

// ✅ CORRECT - Use transaction
await db.transaction(async (trx) => {
  await trx('votes').insert(voteData);
  await trx('vote_logs').insert(logData);
});
```

---

## 🧪 Testing Checklist

Before submitting a PR, ensure:

- [ ] All tests pass (`npm test` in both backend and frontend)
- [ ] Linting passes (`npm run lint`)
- [ ] New features have tests
- [ ] No console.log() left in code (use proper logging)
- [ ] API changes documented
- [ ] Database migrations tested (up and down)
- [ ] Circular delegation prevention tested
- [ ] Vote weight calculation verified
- [ ] Cache invalidation working correctly

### Manual Testing Flow

1. **Registration & Login**
   - [ ] Register new user
   - [ ] Login with correct credentials
   - [ ] Login with wrong credentials (should fail)
   - [ ] Logout

2. **Proposals**
   - [ ] Create proposal
   - [ ] View proposal list
   - [ ] View single proposal
   - [ ] Vote on proposal
   - [ ] Change vote
   - [ ] View results

3. **Delegations**
   - [ ] Delegate to another user
   - [ ] View your delegations
   - [ ] Revoke delegation
   - [ ] Try to create circular delegation (should fail)
   - [ ] Verify vote weight increases for delegate

4. **Edge Cases**
   - [ ] Vote then delegate (vote should take precedence)
   - [ ] Delegate then vote (should override delegation)
   - [ ] Multiple levels of delegation (A→B→C, C votes with weight 3)
   - [ ] Revoke delegation mid-chain (weight should recalculate)

---

## 📚 Helpful Commands

### Database

```bash
# Reset database (WARNING: Deletes all data)
npm run migrate:rollback --all
npm run migrate:latest
npm run seed:run

# View migration status
npm run migrate:status

# Create seed file
npm run seed:make seed_name
```

### Docker

```bash
# View logs
docker-compose logs -f          # All services
docker-compose logs -f postgres # Just database

# Restart services
docker-compose restart

# Rebuild (after Dockerfile changes)
docker-compose up -d --build

# Remove volumes (WARNING: Deletes data)
docker-compose down -v
```

### Git

```bash
# Create feature branch
git checkout -b feature/delegation-ui

# Commit changes
git add .
git commit -m "feat: add delegation management UI"

# Push branch
git push origin feature/delegation-ui

# Merge main into your branch (stay updated)
git checkout main
git pull origin main
git checkout feature/delegation-ui
git merge main
```

---

## 🎯 Development Priorities

### Phase 1 Focus (Weeks 1-3)
- [ ] Authentication system
- [ ] Basic proposal CRUD
- [ ] Direct voting only
- **Skip:** Delegation, real-time updates, visualization

### Phase 2 Focus (Weeks 4-6)
- [ ] Simple delegation (general only, no categories)
- [ ] Circular delegation prevention
- [ ] Vote weight calculation
- **Skip:** Categories, visualization, real-time

### Phase 3 Focus (Weeks 7-10)
- [ ] Category-specific delegation
- [ ] Delegation chain visualization (D3.js)
- [ ] Real-time updates (WebSockets)
- **Skip:** Admin panel, analytics

---

## 🔐 Security Reminders

- **Never commit secrets** (.env files are gitignored)
- **Always validate input** (use Joi/Zod schemas)
- **Use parameterized queries** (prevent SQL injection)
- **Hash passwords** (bcrypt with cost factor 12)
- **Check authentication** (middleware on protected routes)
- **Rate limit API** (especially auth endpoints)
- **Validate delegation** (circular check is critical)

---

## 📞 Getting Help

### Documentation
- Full technical spec: `FLOWCHAIN_PROJECT_REFERENCE.md`
- API docs: http://localhost:3001/api-docs (when running)

### Issues
- Check existing issues on GitHub
- Create new issue with:
  - Clear title
  - Steps to reproduce
  - Expected vs actual behavior
  - Screenshots/logs if applicable

### Code Review
- Tag @fmpinfosolutions for review
- Respond to feedback promptly
- Keep PRs focused (one feature per PR)

---

## ✅ Ready to Start?

```bash
# 1. Make sure everything is running
docker-compose ps

# 2. Check backend
curl http://localhost:3001/health

# 3. Check frontend
open http://localhost:5173

# 4. Happy coding! 🚀
```

---

**Quick Links:**
- [Full Technical Reference](./FLOWCHAIN_PROJECT_REFERENCE.md)
- [Database Schema](#) (in technical reference)
- [API Documentation](http://localhost:3001/api-docs)
- [GitHub Repository](https://github.com/yourusername/flowchain)

**Last Updated:** November 22, 2025
