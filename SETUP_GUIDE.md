# 🏭 Industrial IoT E-Commerce Platform - Complete Setup Guide

Complete end-to-end setup guide for the Industrial IoT E-commerce platform including Oracle database, Node.js API backend, and React.js dashboard frontend.

## 📋 Table of Contents

1. [System Requirements](#system-requirements)
2. [Database Setup (Phase 1)](#database-setup-phase-1)
3. [Backend API Setup (Phase 2)](#backend-api-setup-phase-2)
4. [Frontend Dashboard Setup (Phase 3)](#frontend-dashboard-setup-phase-3)
5. [Verification & Testing](#verification--testing)
6. [Troubleshooting](#troubleshooting)
7. [Project Structure](#project-structure)

---

## ✅ System Requirements

### Required Software

- **Oracle Database 19c** - Download from https://www.oracle.com/database/
  - Or use Docker: `docker run -d -p 1521:1521 -e ORACLE_PASSWORD=oracle gvenzl/oracle-xe`

- **Node.js** >= 14.0.0 - Download from https://nodejs.org
  ```bash
  node --version  # Should be >= v14.0.0
  npm --version   # Should be >= 6.0.0
  ```

- **Git** (optional but recommended) - https://git-scm.com

### Hardware Requirements

- CPU: 2+ cores
- RAM: 4GB minimum (8GB recommended)
- Disk: 5GB free space

### Recommended Tools

- **SQL Client:** SQLPlus, SQL Developer, DBeaver, or VS Code with Oracle Extensions
- **API Testing:** Postman, Insomnia, or curl
- **Version Control:** Git

---

## 🗄️ Database Setup (Phase 1)

### Step 1.1: Verify Oracle Installation

```bash
# Check if Oracle is running
sqlplus -v

# If using Docker, verify container
docker ps | grep oracle
```

### Step 1.2: Create Default User (Optional)

If you don't have a default user, create one:

```bash
# Connect as SYSTEM user
sqlplus system@localhost:1521/ORCL

# Create admin user (if doesn't exist)
CREATE USER admin_ecommerce IDENTIFIED BY admin_ecommerce;
GRANT CONNECT, RESOURCE, DBA TO admin_ecommerce;
GRANT UNLIMITED TABLESPACE TO admin_ecommerce;
```

### Step 1.3: Execute Database Setup Scripts

Open terminal and navigate to scripts directory:

```bash
cd V1/scripts
```

Execute scripts in order:

```bash
# Connect to SQL*Plus
sqlplus admin_ecommerce/admin_ecommerce@localhost:1521/ORCL

# Run setup scripts in sequence
@00_setup.sql
@01_tables.sql
@02_sequences.sql
@06_procedures.sql
@07_functions.sql
@08_triggers.sql
@11_data_test.sql

# Exit SQL*Plus
exit
```

**What Each Script Does:**
- `00_setup.sql` → User creation, tablespaces, quotas
- `01_tables.sql` → Creates 12 core tables with relationships
- `02_sequences.sql` → Creates 12 sequences for auto-increment IDs
- `06_procedures.sql` → Creates 3 stored procedures with error handling
- `07_functions.sql` → Creates 3 reusable functions
- `08_triggers.sql` → Creates 3 business logic triggers
- `11_data_test.sql` → Inserts 200+ test records

### Step 1.4: Verify Database Setup

```bash
sqlplus admin_ecommerce/admin_ecommerce@localhost:1521/ORCL

# Check tables exist
SELECT TABLE_NAME FROM USER_TABLES ORDER BY TABLE_NAME;

# Should return 12 tables:
# ADMIN, ALERTES, CAPTEURS, CATEGORIES, CLIENTS, COMMANDES, etc.

# Check sample data
SELECT COUNT(*) AS TOTAL_ORDERS FROM COMMANDES;
SELECT COUNT(*) AS TOTAL_ALERTS FROM ALERTES;
SELECT COUNT(*) AS TOTAL_PRODUCTS FROM PRODUITS;

# Expected results
# TOTAL_ORDERS: 20+
# TOTAL_ALERTS: 20+
# TOTAL_PRODUCTS: 20+

exit
```

✅ **Database Setup Complete!**

---

## 🚀 Backend API Setup (Phase 2)

### Step 2.1: Navigate to Backend Directory

```bash
cd V1/web-api/backend
```

### Step 2.2: Install Node.js Dependencies

```bash
npm install
```

This installs packages specified in `package.json`:
- express (REST API framework)
- oracledb (Oracle driver)
- cors (Cross-Origin Resource Sharing)
- dotenv (Environment variables)
- body-parser (JSON parsing)

Expected output: "added XX packages"

### Step 2.3: Configure Environment Variables

```bash
# Copy example to actual config
cp .env.example .env

# Edit .env with your database details
# Windows: notepad .env
# Mac/Linux: nano .env
```

Configure `.env`:
```env
NODE_ENV=development
PORT=5000
FRONTEND_URL=http://localhost:3000

DB_USER=admin_ecommerce
DB_PASSWORD=admin_ecommerce
DB_CONNECTION_STRING=localhost:1521/ORCL
```

### Step 2.4: Start Backend Server

```bash
npm start
```

**Expected Output:**
```
╔════════════════════════════════════════════════════════╗
║  Industrial IoT E-Commerce API Server                  ║
║  Running on http://localhost:5000                      ║
║  Database: Oracle 19c                                  ║
║  Ready to serve API requests                           ║
╚════════════════════════════════════════════════════════╝

Available Endpoints:
  GET /api/health
  GET /api/alerts
  GET /api/orders
  GET /api/dashboard/summary
  ...
```

### Step 2.5: Verify Backend is Running

In new terminal:

```bash
# Test health endpoint
curl http://localhost:5000/api/health

# Expected response:
# {"status":"OK","message":"Industrial IoT API Server is running",...}

# Test alerts endpoint
curl http://localhost:5000/api/alerts?limit=5

# Expected response: JSON array of alerts
```

✅ **Backend Setup Complete!**

---

## 💻 Frontend Dashboard Setup (Phase 3)

### Step 3.1: Open New Terminal and Navigate to Frontend

```bash
# In new terminal window/tab
cd V1/web-api/frontend
```

### Step 3.2: Install Frontend Dependencies

```bash
npm install
```

This installs:
- react (UI library)
- react-dom (React rendering)
- axios (HTTP client)
- recharts (Charts library)
- date-fns (Date utilities)
- react-router-dom (Routing)

Expected output: "added XX packages"

### Step 3.3: Configure Frontend Environment

```bash
# Copy example to actual config
cp .env.example .env.local

# Edit .env.local
# Windows: notepad .env.local
# Mac/Linux: nano .env.local
```

Configure `.env.local`:
```env
REACT_APP_API_URL=http://localhost:5000/api
```

### Step 3.4: Start Frontend Dashboard

```bash
npm start
```

**Expected Output:**
```
Compiled successfully!

You can now view industrial-iot-dashboard in the browser.

  Local:            http://localhost:3000
  On Your Network:  http://192.168.x.x:3000

Note: Some features may not work behind a corporate proxy.
```

### Step 3.5: Access Dashboard

Open browser: **http://localhost:3000**

Dashboard should display:
- ✅ Metrics cards (Orders, Alerts, Revenue, etc.)
- ✅ Sales by Category chart
- ✅ Alerts by Type chart
- ✅ Recent alerts list with details
- ✅ Recent orders list
- ✅ Auto-refresh toggle (enabled by default)

✅ **Frontend Setup Complete!**

---

## ✔️ Verification & Testing

### Test 1: Database Connection

```bash
# From terminal
sqlplus admin_ecommerce/admin_ecommerce@localhost:1521/ORCL

# Run verification query
SELECT 'Database Connected!' AS STATUS FROM DUAL;

# Expected: "Database Connected!"

exit
```

### Test 2: API Endpoints

```bash
# Test Health
curl http://localhost:5000/api/health | jq .

# Test Alerts
curl "http://localhost:5000/api/alerts?limit=5" | jq '.data | length'
# Expected: 5 (or number of alerts)

# Test Orders
curl "http://localhost:5000/api/orders?limit=5" | jq '.data | length'
# Expected: 5+ (or number of orders)

# Test Dashboard Summary
curl http://localhost:5000/api/dashboard/summary | jq .summary
# Expected: JSON with metrics (total_delivered, pending_orders, etc.)
```

### Test 3: Frontend Dashboard

1. Open browser: `http://localhost:3000`
2. Verify page loads without errors (check console: F12)
3. Check metrics display numbers (not loading state)
4. Click on alert item → should show modal with details
5. Toggle auto-refresh checkbox → should enable/disable polling
6. Click refresh button → should update data

### Test 4: End-to-End Flow

1. **Add data to database:**
   ```bash
   sqlplus admin_ecommerce/admin_ecommerce@localhost:1521/ORCL
   
   INSERT INTO ALERTES (ID_ALERTE, ID_CAPTEUR, SEUIL_MIN, SEUIL_MAX, MESSAGE, ACTIVE)
   VALUES (99, 1, 0, 100, 'TEST Alert', 'Y');
   COMMIT;
   ```

2. **Verify API returns new data:**
   ```bash
   curl http://localhost:5000/api/alerts | grep "TEST Alert"
   ```

3. **Verify dashboard shows new data:**
   - Refresh dashboard or wait for auto-refresh (30 seconds)
   - Should see new alert in "Recent Alerts" section

✅ **Full System Tested Successfully!**

---

## 🐛 Troubleshooting

### Issue: "Cannot connect to database"

**Symptom:** Backend shows error "Error creating connection pool"

**Solution:**
1. Verify Oracle is running: `sqlplus -v`
2. Check connection string format: `localhost:1521/ORCL`
3. Test direct connection:
   ```bash
   sqlplus admin_ecommerce/admin_ecommerce@localhost:1521/ORCL
   ```
4. Update `.env` if any values are wrong
5. Restart backend: Stop (Ctrl+C) and run `npm start` again

### Issue: "Port 5000 already in use"

**Symptom:** Backend shows error "EADDRINUSE :::5000"

**Solution:**
1. Kill process using port 5000:
   - **Linux/Mac:** `lsof -i :5000 | grep LISTEN | awk '{print $2}' | xargs kill -9`
   - **Windows:** `netstat -ano | findstr :5000` then `taskkill /PID <PID>`
2. Or use different port in `.env`: `PORT=5001`

### Issue: "CORS error in browser"

**Symptom:** Browser console shows "blocked by CORS policy"

**Solution:**
1. Verify backend is running: `curl http://localhost:5000/api/health`
2. Check FRONTEND_URL in backend `.env` is `http://localhost:3000`
3. Restart backend after changing `.env`
4. Clear browser cache (Ctrl+Shift+Delete) and reload

### Issue: "Dashboard shows loading forever"

**Symptom:** Dashboard stuck on "Loading..." state

**Solution:**
1. Open browser DevTools (F12)
2. Go to Console tab → look for red errors
3. Go to Network tab → check API requests status:
   - 200 = OK
   - 4xx = Not found
   - 5xx = Server error
4. Verify backend is responding: `curl http://localhost:5000/api/health`
5. Check REACT_APP_API_URL in frontend `.env.local`

### Issue: "No data in charts"

**Symptom:** Charts display but no data bars/lines

**Solution:**
1. Verify test data was loaded: `SELECT COUNT(*) FROM COMMANDES;`
2. Test API endpoints directly:
   ```bash
   curl http://localhost:5000/api/dashboard/sales-by-category
   curl http://localhost:5000/api/dashboard/alert-statistics
   ```
3. If empty, run test data script: `@11_data_test.sql`
4. Refresh dashboard (F5) or toggle auto-refresh

### Issue: "npm install fails"

**Symptom:** Error like "ERR! 404 Not Found"

**Solution:**
1. Check internet connection
2. Clear npm cache: `npm cache clean --force`
3. Delete `node_modules` and `package-lock.json`:
   ```bash
   rm -rf node_modules package-lock.json
   npm install
   ```
4. If still fails, check npm registry: `npm config set registry https://registry.npmjs.org/`

---

## 📁 Project Structure

```
Projet-EFM/
├── README.md                       # Main project documentation
│
├── scripts/                        # Database setup scripts
│   ├── 00_setup.sql               # User and tablespace creation
│   ├── 01_tables.sql              # Schema and 12 tables
│   ├── 02_sequences.sql           # 12 auto-increment sequences
│   ├── 06_procedures.sql          # 3 stored procedures
│   ├── 07_functions.sql           # 3 functions
│   ├── 08_triggers.sql            # 3 business logic triggers
│   └── 11_data_test.sql           # 200+ test records
│
└── V1/
    ├── README.md                   # Project overview
    │
    ├── scripts/                    # Duplicate of scripts above
    │
    └── web-api/                    # Web interface module
        ├── README.md               # Web API/Dashboard guide
        │
        ├── backend/                # Node.js/Express API Server
        │   ├── server.js           # Express app with 12 endpoints
        │   ├── package.json        # Dependencies (express, oracledb, etc.)
        │   ├── .env.example        # Environment template
        │   ├── .env                # Actual config (Git-ignored)
        │   ├── .gitignore          # Git ignore rules
        │   └── README.md           # Backend documentation
        │
        └── frontend/               # React.js Dashboard
            ├── public/
            │   └── index.html      # HTML entry point
            ├── src/
            │   ├── components/
            │   │   ├── Dashboard.jsx    # Main dashboard component
            │   │   └── Dashboard.css    # Dashboard styling
            │   ├── hooks/
            │   │   └── useApi.js       # Custom API hook
            │   ├── App.jsx             # App wrapper component
            │   ├── App.css             # App styling
            │   ├── index.js            # React entry point
            │   └── index.css           # Global styles
            ├── package.json            # Dependencies (react, recharts, etc.)
            ├── .env.example            # Environment template
            ├── .env.local              # Actual config (Git-ignored)
            ├── .gitignore              # Git ignore rules
            └── README.md               # Frontend documentation
```

---

## 🎯 Quick Reference

### File Locations

| Component | Location |
|-----------|----------|
| Database Scripts | `V1/scripts/` |
| Backend Server | `V1/web-api/backend/server.js` |
| Backend Config | `V1/web-api/backend/.env` |
| Frontend App | `V1/web-api/frontend/src/App.jsx` |
| Frontend Config | `V1/web-api/frontend/.env.local` |

### Command Reference

```bash
# Database
sqlplus admin_ecommerce/admin_ecommerce@localhost:1521/ORCL

# Backend
cd V1/web-api/backend
npm install      # Install dependencies
npm start        # Start server
npm run dev      # Start with auto-reload

# Frontend
cd V1/web-api/frontend
npm install      # Install dependencies
npm start        # Start dashboard
npm run build    # Create production build

# Testing
curl http://localhost:5000/api/health
curl http://localhost:5000/api/alerts
curl http://localhost:3000  # Dashboard
```

### URLs

| Service | URL |
|---------|-----|
| Backend API | http://localhost:5000 |
| API Health | http://localhost:5000/api/health |
| Frontend Dashboard | http://localhost:3000 |

---

## 📊 Database Schema Overview

### 12 Core Tables

| Table | Purpose | Records |
|-------|---------|---------|
| ROLES | User role definitions | 4 |
| CLIENTS | Customer companies | 20 |
| ADMINS | Administrator users | 2 |
| CATEGORIES | Product categories | 8 |
| PRODUITS | Industrial products | 20 |
| CAPTEURS | Sensor specifications | 20 |
| MESURES | Sensor measurements | 20+ |
| ALERTES | Alert thresholds | 20 |
| COMMANDES | Customer orders | 20 |
| LIGNES_COMMANDE | Order line items | 40+ |
| STATUTS | Order statuses | 7 |
| HISTORIQUE_CONNEXIONS | User login history | 10+ |

### API Endpoints (12 Available)

| Endpoint | Data |
|----------|------|
| /api/health | Server status |
| /api/alerts | Active sensor alerts |
| /api/alerts/critical | Critical alerts |
| /api/alerts/by-sensor/:id | Sensor-specific alerts |
| /api/orders | Customer orders |
| /api/orders/:id | Order details |
| /api/orders/status/:status | Filter by status |
| /api/dashboard/summary | KPI metrics |
| /api/dashboard/sales-by-category | Sales analytics |
| /api/dashboard/alert-statistics | Alert analysis |
| /api/measurements/latest/:id | Sensor time-series |
| /api/measurements/latest/:id?limit=N | Paginated measurements |

---

## 🎓 Learning Path

1. **Database Admin** (30 min)
   - Understand Oracle 19c basics
   - Execute setup scripts
   - Verify tables and data

2. **Backend Developer** (30 min)
   - Review Node.js/Express concepts
   - Understand API endpoints
   - Test with curl

3. **Frontend Developer** (30 min)
   - Review React.js basics
   - Understand component structure
   - Customize styling

4. **Full Stack** (1+ hour)
   - Modify code end-to-end
   - Add new features
   - Deploy to cloud

---

## 🚀 Next Steps

1. ✅ Complete database setup (Phase 1)
2. ✅ Start backend server (Phase 2)
3. ✅ Start frontend dashboard (Phase 3)
4. ✅ Verify everything works
5. 🔧 Customize styling/features
6. 📦 Build for production
7. 🚀 Deploy to cloud

---

## 📚 Documentation References

- **Backend Docs:** [backend/README.md](./web-api/backend/README.md)
- **Frontend Docs:** [frontend/README.md](./web-api/frontend/README.md)
- **Web API Docs:** [web-api/README.md](./web-api/README.md)
- **Oracle 19c Docs:** https://docs.oracle.com/en/database/oracle/oracle-database/19/
- **React Docs:** https://react.dev
- **Node.js Docs:** https://nodejs.org/docs/

---

## 📞 Support

**Having issues?**

1. Check **Troubleshooting** section above
2. Review relevant README.md files
3. Check browser console (F12) for errors
4. Verify all three services are running:
   - Database: `sqlplus -v` 
   - Backend: `curl http://localhost:5000/api/health`
   - Frontend: `http://localhost:3000` (should load)

---

**Happy coding! 🎉**

Version: 1.0.0  
Last Updated: January 2024  
Platform: Windows/Mac/Linux  
