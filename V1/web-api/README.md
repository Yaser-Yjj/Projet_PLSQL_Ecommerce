# Industrial IoT E-Commerce Web API & Dashboard

Complete Node.js/Express backend API and React.js frontend dashboard for the Industrial IoT E-commerce platform. Connect to Oracle 19c database for real-time IoT alerts and sales analytics.

## 📁 Project Structure

```
V1/web-api/
├── backend/                    # Node.js/Express API Server
│   ├── server.js              # Main Express application
│   ├── package.json           # Backend dependencies
│   ├── .env.example           # Environment template
│   ├── .gitignore             # Git ignore rules
│   └── README.md              # Backend documentation
│
└── frontend/                  # React.js Dashboard
    ├── public/
    │   └── index.html         # HTML entry point
    ├── src/
    │   ├── components/        # React components
    │   ├── hooks/             # Custom React hooks
    │   ├── App.jsx            # App component
    │   └── index.js           # React entry point
    ├── package.json           # Frontend dependencies
    ├── .env.example           # Environment template
    ├── .gitignore             # Git ignore rules
    └── README.md              # Frontend documentation
```

## 🚀 Quick Start (5 Minutes)

### Prerequisites

- **Node.js** >= 14.0.0
- **npm** >= 6.0.0
- **Oracle 19c** database running and configured
- All database setup scripts executed (`V1/scripts/00_setup.sql` through `V1/scripts/11_data_test.sql`)

### 1. Backend Setup

```bash
cd V1/web-api/backend

# Install dependencies
npm install

# Create configuration file
cp .env.example .env

# Edit .env with Oracle database credentials
# Update: DB_USER, DB_PASSWORD, DB_CONNECTION_STRING

# Start backend server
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
```

### 2. Frontend Setup

In **new terminal**:

```bash
cd V1/web-api/frontend

# Install dependencies
npm install

# Create configuration file
cp .env.example .env.local

# Start frontend dashboard
npm start
```

**Expected Output:**
```
Compiled successfully!

You can now view industrial-iot-dashboard in the browser.

  Local:            http://localhost:3000
  On Your Network:  http://192.168.x.x:3000
```

### 3. Access Dashboard

Open browser: **http://localhost:3000**

Dashboard should display:
- ✅ Metrics cards with data (orders, alerts, revenue, etc.)
- ✅ Sales by Category chart
- ✅ Alerts by Type chart
- ✅ Recent alerts list
- ✅ Recent orders list
- ✅ Auto-refresh toggle (enabled)

---

## 🔧 Configuration

### Backend Configuration (.env)

Create `V1/web-api/backend/.env`:

```env
# Server
NODE_ENV=development
PORT=5000
FRONTEND_URL=http://localhost:3000

# Oracle Database
DB_USER=admin_ecommerce
DB_PASSWORD=admin_ecommerce
DB_CONNECTION_STRING=localhost:1521/ORCL
```

**Connection String Formats:**
- Local: `localhost:1521/ORCL`
- Docker: `oracle-db:1521/ORCL`
- Remote: `oracle.example.com:1521/ORCL`

### Frontend Configuration (.env.local)

Create `V1/web-api/frontend/.env.local`:

```env
REACT_APP_API_URL=http://localhost:5000/api
```

---

## 📊 API Endpoints

### Available Endpoints (Backend)

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/api/health` | GET | Server health check |
| `/api/alerts` | GET | All active alerts |
| `/api/alerts/critical` | GET | Critical alerts only |
| `/api/alerts/by-sensor/:id` | GET | Alerts for specific sensor |
| `/api/orders` | GET | All orders |
| `/api/orders/:id` | GET | Order details with line items |
| `/api/orders/status/:status` | GET | Orders by status |
| `/api/dashboard/summary` | GET | Key metrics (KPIs) |
| `/api/dashboard/sales-by-category` | GET | Sales aggregation |
| `/api/dashboard/alert-statistics` | GET | Alert counts by type |
| `/api/measurements/latest/:id` | GET | Sensor measurements |

### Test Endpoints

```bash
# Health check
curl http://localhost:5000/api/health

# Get alerts
curl http://localhost:5000/api/alerts

# Get orders
curl http://localhost:5000/api/orders

# Get dashboard summary
curl http://localhost:5000/api/dashboard/summary
```

---

## 📚 Database Prerequisites

### Required Scripts (Execute in Order)

```bash
cd V1/scripts

# As SYSTEM or DBA user:
sqlplus /nolog

# Then in SQL prompt:
@00_setup.sql        # User and tablespace creation
@01_tables.sql       # Schema and tables
@02_sequences.sql    # ID sequences
@06_procedures.sql   # Stored procedures
@07_functions.sql    # Stored functions
@08_triggers.sql     # Business logic triggers
@11_data_test.sql    # Test data (200+ records)
```

### Verify Setup

```sql
-- Connect as admin_ecommerce
sqlplus admin_ecommerce@localhost:1521/ORCL

-- Check tables exist
SELECT TABLE_NAME FROM USER_TABLES;

-- Check sample data
SELECT COUNT(*) FROM COMMANDES;
SELECT COUNT(*) FROM ALERTES;
SELECT COUNT(*) FROM PRODUITS;
```

---

## 🎯 Features

### Backend (Node.js/Express)

✅ **REST API** - Clean, well-documented endpoints
✅ **Connection Pooling** - Oracle oracledb with connection management
✅ **Error Handling** - Comprehensive error handling and logging
✅ **CORS** - Enabled for frontend communication
✅ **Middleware** - Express middleware for JSON parsing, CORS, etc.
✅ **Real-time Data** - Live alerts and orders from database
✅ **Performance** - Optimized queries with efficient indexing

### Frontend (React.js)

✅ **Modern UI** - Clean, dark-themed dashboard
✅ **Interactive Charts** - recharts for data visualization
✅ **Real-time Updates** - Auto-refresh with configurable polling
✅ **Responsive** - Works on desktop, tablet, mobile
✅ **Error Handling** - Graceful error messages and fallbacks
✅ **Custom Hooks** - `useApi` for centralized API calls
✅ **Performance** - Optimized component rendering

---

## 🧪 Testing

### 1. Test Backend

```bash
# Terminal 1: Start backend
cd V1/web-api/backend
npm install
npm start

# Terminal 2: Test endpoints
curl http://localhost:5000/api/health
curl http://localhost:5000/api/alerts
curl http://localhost:5000/api/dashboard/summary
```

### 2. Test Frontend

```bash
# Terminal 3: Start frontend
cd V1/web-api/frontend
npm install
npm start

# Browser: http://localhost:3000
```

### 3. Check Data

```bash
# Verify backend is returning data
curl http://localhost:5000/api/orders | jq '.data | length'

# Should return: 10+ (number of orders)
```

### 4. Browser DevTools

1. Open `http://localhost:3000`
2. Press `F12` to open DevTools
3. Go to **Console** tab - Should have no errors
4. Go to **Network** tab - Should see successful API calls (200 status)
5. Go to **Sources** tab - Can debug React components

---

## 📈 Performance Tuning

### Backend

- **Connection Pool:** Configured for 2-10 connections
- **Statement Cache:** 40 statements cached
- **Query Timeout:** 10 seconds per request
- **Indexes:** 13 database indexes on key columns

### Frontend

- **Bundle Size:** Optimized React build (~200KB gzipped)
- **Lazy Loading:** Components load on demand
- **Caching:** API responses cached in state
- **Polling Interval:** 30 seconds (configurable)

---

## 🔒 Security Considerations

### Development

- ✅ Credentials in `.env` (not committed to Git)
- ✅ CORS enabled for `localhost:3000`
- ✅ Database user has read-only access to API tables
- ✅ Error messages don't expose database details

### Production

- 🔐 Use environment variables for all secrets
- 🔐 Enable HTTPS/TLS for all connections
- 🔐 Restrict database user privileges
- 🔐 Implement API authentication (JWT, OAuth)
- 🔐 Add rate limiting to prevent abuse
- 🔐 Use secrets manager (AWS Secrets, Azure KeyVault, etc.)

---

## 🚀 Deployment

### Deploy Backend (Node.js)

**Option 1: Heroku**
```bash
heroku create industrial-iot-api
git push heroku main
heroku config:set DB_CONNECTION_STRING="production-db-url"
```

**Option 2: Docker**
```bash
docker build -t industrial-iot-api V1/web-api/backend
docker run -p 5000:5000 -e DB_CONNECTION_STRING="..." industrial-iot-api
```

**Option 3: AWS/Azure**
- Use App Service or Elastic Beanstalk
- Update environment variables in deployment config
- Ensure database connectivity from production environment

### Deploy Frontend (React)

**Option 1: Vercel**
```bash
npm install -g vercel
vercel deploy V1/web-api/frontend
vercel env add REACT_APP_API_URL
```

**Option 2: Netlify**
```bash
npm install -g netlify-cli
netlify deploy --prod --dir=build
```

**Option 3: AWS S3 + CloudFront**
```bash
npm run build
aws s3 sync build/ s3://my-bucket/
```

---

## 🐛 Troubleshooting

### Backend Won't Start

```bash
# Error: Cannot find module 'express'
→ Solution: npm install

# Error: connect ECONNREFUSED 127.0.0.1:1521
→ Solution: Verify Oracle database is running and accessible

# Error: Error creating connection pool
→ Solution: Check DB_CONNECTION_STRING, DB_USER, DB_PASSWORD in .env
```

### Frontend Shows Loading State

```bash
# Check browser console (F12)
→ Look for network errors
→ Verify backend is running on http://localhost:5000/api/health
→ Check REACT_APP_API_URL in .env.local

# Network tab shows 404
→ Backend not running
→ API endpoint doesn't exist
→ Wrong API URL configured
```

### No Data Displayed

```bash
# Check if backend is returning data
curl http://localhost:5000/api/alerts

# Verify database has data
SELECT COUNT(*) FROM ALERTES;
SELECT COUNT(*) FROM COMMANDES;

# Check browser console for errors
→ F12 → Console tab → Look for red errors
```

### CORS Error

```
Access to XMLHttpRequest at 'http://localhost:5000/api/...' 
from origin 'http://localhost:3000' has been blocked by CORS policy
```

**Solution:**
1. Verify backend is running
2. Check FRONTEND_URL in backend `.env` matches frontend URL
3. Restart backend after changing FRONTEND_URL

---

## 📖 Documentation

- **Backend README:** [V1/web-api/backend/README.md](backend/README.md)
- **Frontend README:** [V1/web-api/frontend/README.md](frontend/README.md)
- **Database Setup:** [V1/scripts/README.md](../scripts/README.md) (if exists)

---

## 🛠️ Development Workflow

### Daily Development

**Terminal 1 - Backend:**
```bash
cd V1/web-api/backend
npm run dev  # With auto-reload using nodemon
```

**Terminal 2 - Frontend:**
```bash
cd V1/web-api/frontend
npm run dev  # With hot reload
```

**Terminal 3 - Database:**
```bash
# Check Oracle is running
sqlplus admin_ecommerce/admin_ecommerce@localhost:1521/ORCL
```

**Browser:**
- Open `http://localhost:3000` for frontend
- Open `http://localhost:5000/api/health` for API health check

### Making Changes

1. **Backend Change** (e.g., new API endpoint)
   - Edit `server.js`
   - Server auto-reloads (nodemon)
   - Test with curl: `curl http://localhost:5000/api/new-endpoint`

2. **Frontend Change** (e.g., new component)
   - Edit component file
   - Browser auto-refreshes (hot reload)
   - DevTools shows changes immediately

3. **Database Change**
   - Run SQL script or manual DDL
   - Restart backend to reconnect
   - Frontend updates automatically (polling)

---

## 📊 Architecture Diagram

```
┌─────────────────────────────────────────────────────────┐
│                    Browser (Port 3000)                   │
│         React.js Dashboard - Industrial IoT              │
│  ┌──────────────────────────────────────────────────┐   │
│  │ Metrics │ Sales Chart │ Alerts │ Orders │ Modal │   │
│  └────────────────┬────────────────────────────────┘   │
└────────────────────┼─────────────────────────────────────┘
                     │ HTTP Requests (Axios)
                     │ JSON Responses
                     ▼
┌─────────────────────────────────────────────────────────┐
│           Node.js/Express Server (Port 5000)            │
│              REST API - Industrial IoT                   │
│  ┌──────────────────────────────────────────────────┐   │
│  │ /api/alerts       /api/orders                   │   │
│  │ /api/dashboard/*  /api/measurements/*           │   │
│  └────────────────┬────────────────────────────────┘   │
└────────────────────┼─────────────────────────────────────┘
                     │ SQL Queries
                     │ Result Sets
                     ▼
        ┌────────────────────────────┐
        │  Oracle 19c Database       │
        │  ADMIN_ECOMMERCE Schema    │
        │  ┌──────────────────────┐  │
        │  │ COMMANDES            │  │
        │  │ ALERTES              │  │
        │  │ CAPTEURS             │  │
        │  │ MESURES              │  │
        │  │ PRODUITS             │  │
        │  │ (+ 7 more tables)    │  │
        │  └──────────────────────┘  │
        └────────────────────────────┘
```

---

## 📝 Next Steps

1. **Install & Configure**
   - Follow Quick Start section above
   - Configure database connection in .env
   - Verify all setup scripts executed

2. **Start Services**
   - Backend: `npm start` in backend folder
   - Frontend: `npm start` in frontend folder
   - Database: Ensure Oracle is running

3. **Access Dashboard**
   - Open `http://localhost:3000`
   - Verify data is displayed
   - Test auto-refresh toggle

4. **Customize**
   - Modify colors/styling in CSS files
   - Add new API endpoints in backend
   - Create additional React components

5. **Deploy**
   - Build production bundle: `npm run build`
   - Deploy to cloud platform (Heroku, Vercel, AWS, etc.)
   - Update environment variables for production

---

## 📄 License

MIT License - See LICENSE file for details

---

## 👥 Support

For issues or questions:

1. **Backend Issues** → Check `backend/README.md`
2. **Frontend Issues** → Check `frontend/README.md`
3. **Database Issues** → Check `../scripts/` directory
4. **Troubleshooting** → See Troubleshooting section above
5. **API Documentation** → Check available endpoints in Backend README

---

**Project Version:** 1.0.0
**Last Updated:** January 2024
**Technologies:** Node.js, Express, React.js, Oracle 19c, Recharts
