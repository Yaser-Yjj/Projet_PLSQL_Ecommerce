# Industrial IoT E-Commerce API Server

Node.js/Express API backend for the Industrial IoT E-commerce platform. Connects to Oracle 19c database to provide real-time data endpoints for alerts, orders, and sensor measurements.

## 🚀 Quick Start

### Prerequisites

- Node.js >= 14.0.0
- npm >= 6.0.0
- Oracle 19c database (running and accessible)
- Database setup scripts executed (`V1/scripts/00_setup.sql` through `V1/scripts/11_data_test.sql`)

### Installation

1. **Navigate to backend directory:**
   ```bash
   cd V1/web-api/backend
   ```

2. **Install dependencies:**
   ```bash
   npm install
   ```

3. **Create .env configuration file:**
   ```bash
   cp .env.example .env
   ```

4. **Edit .env with your Oracle database credentials:**
   ```
   NODE_ENV=development
   PORT=5000
   FRONTEND_URL=http://localhost:3000
   DB_USER=admin_ecommerce
   DB_PASSWORD=admin_ecommerce
   DB_CONNECTION_STRING=localhost:1521/ORCL
   ```

### Running the Server

**Development mode** (with auto-reload on file changes):
```bash
npm run dev
```

**Production mode:**
```bash
npm start
```

Server will start on `http://localhost:5000` and display available endpoints.

---

## 📋 Database Prerequisites

Before running the API, ensure your Oracle database has been fully configured:

### Required Setup Scripts (in order)

1. **00_setup.sql** - User creation and tablespace setup
   ```sql
   sqlplus /nolog
   @V1/scripts/00_setup.sql
   ```

2. **01_tables.sql** - Schema and table creation
   ```sql
   @V1/scripts/01_tables.sql
   ```

3. **02_sequences.sql** - Sequence creation for ID auto-generation
   ```sql
   @V1/scripts/02_sequences.sql
   ```

4. **06_procedures.sql** - Stored procedures
   ```sql
   @V1/scripts/06_procedures.sql
   ```

5. **07_functions.sql** - Stored functions
   ```sql
   @V1/scripts/07_functions.sql
   ```

6. **08_triggers.sql** - Business logic triggers
   ```sql
   @V1/scripts/08_triggers.sql
   ```

7. **11_data_test.sql** - Test data population
   ```sql
   @V1/scripts/11_data_test.sql
   ```

### Verify Database Connection

Test the connection before starting the server:

```bash
sqlplus admin_ecommerce@localhost:1521/ORCL
```

Then verify tables exist:
```sql
SELECT TABLE_NAME FROM USER_TABLES;
```

---

## 🔌 API Endpoints

### Health Check
```
GET /api/health
```
Returns server status and environment info.

**Response:**
```json
{
  "status": "OK",
  "message": "Industrial IoT API Server is running",
  "timestamp": "2024-01-15T10:30:00.000Z",
  "environment": "development"
}
```

### Alerts Endpoints

#### Get All Active Alerts
```
GET /api/alerts?limit=100&offset=0
```
Fetches all active alerts with sensor and product details.

**Query Parameters:**
- `limit` (default: 100) - Number of records to return
- `offset` (default: 0) - Pagination offset
- `active` (default: true) - Filter by active status

**Response:**
```json
{
  "success": true,
  "count": 5,
  "data": [
    {
      "ID_ALERTE": 1,
      "ID_CAPTEUR": 10,
      "TYPE_CAPTEUR": "Temperature Sensor",
      "NOM_PRODUIT": "Industrial Thermometer Pro",
      "SEUIL_MIN": 0,
      "SEUIL_MAX": 100,
      "MESSAGE": "High temperature alert",
      "DERNIERE_VALEUR": 95.5,
      "DATE_DERNIERE_MESURE": "2024-01-15T09:45:00Z"
    }
  ],
  "timestamp": "2024-01-15T10:30:00.000Z"
}
```

#### Get Critical Alerts
```
GET /api/alerts/critical
```
Fetches only active critical alerts.

#### Get Alerts for Specific Sensor
```
GET /api/alerts/by-sensor/:sensorId
```
**Example:** `GET /api/alerts/by-sensor/10`

### Orders Endpoints

#### Get All Orders
```
GET /api/orders?limit=50&offset=0&status=PENDING
```
Fetches orders with client and status information.

**Query Parameters:**
- `limit` (default: 50) - Number of records
- `offset` (default: 0) - Pagination offset
- `status` (optional) - Filter by status (e.g., PENDING, CONFIRMED, SHIPPED, DELIVERED)

**Response:**
```json
{
  "success": true,
  "count": 20,
  "data": [
    {
      "ID_COMMANDE": 1,
      "DATE_COMMANDE": "2024-01-10T08:00:00Z",
      "MONTANT_TOTAL": 5000.00,
      "NOM": "TechCorp",
      "EMAIL": "orders@techcorp.com",
      "NOM_STATUT": "CONFIRMED",
      "NOMBRE_ARTICLES": 3
    }
  ],
  "timestamp": "2024-01-15T10:30:00.000Z"
}
```

#### Get Order Details
```
GET /api/orders/:orderId
```
**Example:** `GET /api/orders/5`

Returns order header and line items.

**Response:**
```json
{
  "success": true,
  "order": {
    "ID_COMMANDE": 5,
    "DATE_COMMANDE": "2024-01-10T08:00:00Z",
    "MONTANT_TOTAL": 5000.00,
    "NOM_STATUT": "CONFIRMED"
  },
  "lineItems": [
    {
      "ID_LIGNE": 1,
      "NOM_PRODUIT": "Temperature Sensor",
      "QUANTITE": 10,
      "PRIX_UNITAIRE": 250.00,
      "MONTANT_LIGNE": 2500.00
    }
  ],
  "itemCount": 3,
  "timestamp": "2024-01-15T10:30:00.000Z"
}
```

#### Get Orders by Status
```
GET /api/orders/status/PENDING
```
**Valid statuses:** PENDING, CONFIRMED, PROCESSING, SHIPPED, DELIVERED, CANCELLED, RETURN

### Dashboard Endpoints

#### Get Dashboard Summary
```
GET /api/dashboard/summary
```
Returns key metrics for the dashboard.

**Response:**
```json
{
  "success": true,
  "summary": {
    "total_delivered": 45,
    "pending_orders": 12,
    "active_alerts": 8,
    "active_clients": 38,
    "total_revenue": 125000.50,
    "low_stock_items": 3
  },
  "timestamp": "2024-01-15T10:30:00.000Z"
}
```

#### Get Sales by Category
```
GET /api/dashboard/sales-by-category
```
Returns sales aggregation by product category.

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "category": "Temperature Sensors",
      "orders": 15,
      "total_quantity": 120,
      "total_sales": 25000.00,
      "avg_price": 208.33
    }
  ],
  "timestamp": "2024-01-15T10:30:00.000Z"
}
```

#### Get Alert Statistics
```
GET /api/dashboard/alert-statistics
```
Returns alert counts grouped by sensor type.

### Measurements Endpoints

#### Get Latest Sensor Measurements
```
GET /api/measurements/latest/:sensorId?limit=50
```
**Example:** `GET /api/measurements/latest/10?limit=50`

**Response:**
```json
{
  "success": true,
  "sensorId": 10,
  "count": 50,
  "data": [
    {
      "ID_MESURE": 500,
      "VALEUR": 95.5,
      "DATE_MESURE": "2024-01-15T09:45:00Z",
      "STATUT": "ALERTE",
      "TYPE_CAPTEUR": "Temperature Sensor",
      "UNITE_MESURE": "°C",
      "PLAGE_MIN": 0,
      "PLAGE_MAX": 100
    }
  ],
  "timestamp": "2024-01-15T10:30:00.000Z"
}
```

---

## 🧪 Testing with curl

### Test health endpoint
```bash
curl http://localhost:5000/api/health
```

### Get all alerts
```bash
curl http://localhost:5000/api/alerts
```

### Get orders with limit
```bash
curl "http://localhost:5000/api/orders?limit=10"
```

### Get dashboard summary
```bash
curl http://localhost:5000/api/dashboard/summary
```

### Get orders by status
```bash
curl http://localhost:5000/api/orders/status/PENDING
```

---

## 🔒 Security Configuration

### Environment Variables (.env)

**NEVER commit .env file to version control** - it contains database credentials!

1. Create `.env` from `.env.example`
2. Update with your local credentials
3. Add `.env` to `.gitignore` (already configured)

### CORS Configuration

CORS is enabled to allow requests from the React frontend (default: `http://localhost:3000`).

To change allowed origin, modify FRONTEND_URL in `.env`:
```
FRONTEND_URL=http://localhost:3000
```

### Database User Privileges

For security, the API user (`admin_ecommerce`) should have limited privileges:

```sql
-- Recommended read-only privileges for API
GRANT SELECT ON ADMIN_ECOMMERCE.ALERTES TO api_user;
GRANT SELECT ON ADMIN_ECOMMERCE.COMMANDES TO api_user;
GRANT SELECT ON ADMIN_ECOMMERCE.CAPTEURS TO api_user;
GRANT SELECT ON ADMIN_ECOMMERCE.MESURES TO api_user;
GRANT SELECT ON ADMIN_ECOMMERCE.LIGNES_COMMANDE TO api_user;
```

---

## 🛠️ Development

### Development Dependencies

The project includes `nodemon` for automatic server reload during development:

```bash
npm run dev
```

This watches for file changes in `server.js` and automatically restarts the server.

### Connection Pool Management

The server manages an Oracle connection pool with these settings:
- **Pool Min:** 2 connections
- **Pool Max:** 10 connections
- **Pool Increment:** 1 connection
- **Pool Timeout:** 60 seconds (idle connection closure)
- **Wait Timeout:** 3000 ms (max wait for available connection)

These can be adjusted in `server.js` in the `createConnectionPool()` function.

### Error Handling

All endpoints include:
- Database connection error handling
- SQL execution error catching
- Response error formatting
- Proper HTTP status codes (200, 400, 404, 500)

### Logging

Server logs important events to console:
- Server startup
- Connection pool status
- Query execution errors
- Graceful shutdown

---

## 📊 Architecture

```
V1/web-api/backend/
├── server.js           # Express app & API endpoints
├── package.json        # Dependencies & metadata
├── .env.example        # Environment variables template
├── .gitignore          # Git ignore rules
└── README.md           # This file
```

### Database Connection Flow

```
Server Request
    ↓
Express Route Handler
    ↓
SQL Query Construction
    ↓
Get Connection from Pool
    ↓
Execute Query
    ↓
Format Response
    ↓
Return Connection to Pool
    ↓
JSON Response to Client
```

---

## 🚨 Troubleshooting

### "Cannot create connection pool"

**Problem:** Database connection failed
**Solutions:**
1. Verify Oracle database is running: `sqlplus -v`
2. Check DB_CONNECTION_STRING in .env
3. Verify DB_USER and DB_PASSWORD are correct
4. Test connection: `sqlplus admin_ecommerce/admin_ecommerce@localhost:1521/ORCL`

### "ECONNREFUSED - Connection refused"

**Problem:** Cannot connect to Oracle port 1521
**Solutions:**
1. Check Oracle listener status: `lsnrctl status`
2. Verify DB_CONNECTION_STRING format
3. For Docker: ensure container is running and port is exposed

### "Table or view does not exist"

**Problem:** API queries fail with "ORA-00942"
**Solutions:**
1. Verify all setup scripts have been executed
2. Check table names: `SELECT TABLE_NAME FROM USER_TABLES;`
3. Verify user permissions: `SELECT * FROM USER_TAB_PRIVS;`

### "No more data to read from socket"

**Problem:** Connection pool timeout or socket closed
**Solutions:**
1. Increase POOL_WAIT_TIMEOUT in server.js
2. Check database listener logs
3. Verify network connectivity

### CORS errors in browser console

**Problem:** React frontend gets "Access to XMLHttpRequest blocked by CORS policy"
**Solutions:**
1. Verify FRONTEND_URL is correct in .env
2. Ensure server is running on correct PORT
3. Check browser console for exact error

---

## 📝 API Response Format

All responses follow a consistent JSON format:

### Success Response
```json
{
  "success": true,
  "data": {},
  "timestamp": "2024-01-15T10:30:00.000Z"
}
```

### Error Response
```json
{
  "success": false,
  "error": "Error title",
  "message": "Detailed error message",
  "timestamp": "2024-01-15T10:30:00.000Z"
}
```

---

## 📚 Related Files

- **Database Schema:** `V1/scripts/01_tables.sql`
- **Test Data:** `V1/scripts/11_data_test.sql`
- **PL/SQL Procedures:** `V1/scripts/06_procedures.sql`
- **React Dashboard:** `V1/web-api/frontend/Dashboard.jsx` (TODO)

---

## 📄 License

MIT License - See LICENSE file for details

---

## 👥 Support

For issues or questions about the API:
1. Check troubleshooting section above
2. Review database setup scripts
3. Verify .env configuration
4. Check server console logs

---

**Last Updated:** January 2024
**API Version:** 1.0.0
**Database:** Oracle 19c
