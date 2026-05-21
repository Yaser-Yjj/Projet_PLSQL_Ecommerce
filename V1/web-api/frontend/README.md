# Industrial IoT E-Commerce Dashboard

Modern React.js dashboard for the Industrial IoT E-commerce platform. Displays real-time alerts, sales analytics, and order management with interactive recharts visualizations.

## 🚀 Quick Start

### Prerequisites

- Node.js >= 14.0.0
- npm >= 6.0.0
- Backend API server running (`V1/web-api/backend`) on `http://localhost:5000`

### Installation

1. **Navigate to frontend directory:**
   ```bash
   cd V1/web-api/frontend
   ```

2. **Install dependencies:**
   ```bash
   npm install
   ```

3. **Create .env configuration:**
   ```bash
   cp .env.example .env.local
   ```

4. **Edit .env.local (optional):**
   ```
   REACT_APP_API_URL=http://localhost:5000/api
   ```

### Running the Dashboard

**Development mode:**
```bash
npm start
```

Dashboard will open at `http://localhost:3000`

**Production build:**
```bash
npm run build
```

---

## 📋 Prerequisites

Before starting the dashboard, ensure:

1. **Backend API is running:**
   ```bash
   cd V1/web-api/backend
   npm install
   npm start
   ```
   
   Should display:
   ```
   ╔════════════════════════════════════════════════════════╗
   ║  Industrial IoT E-Commerce API Server                  ║
   ║  Running on http://localhost:5000                      ║
   ```

2. **Oracle Database is configured:**
   - All database setup scripts executed (00_setup.sql through 11_data_test.sql)
   - Database accessible from backend API
   - Test data populated

3. **API endpoints are responding:**
   ```bash
   curl http://localhost:5000/api/health
   ```
   
   Should return:
   ```json
   {
     "status": "OK",
     "message": "Industrial IoT API Server is running",
     "timestamp": "2024-01-15T10:30:00.000Z",
     "environment": "development"
   }
   ```

---

## 🎨 Dashboard Features

### 📊 Key Metrics Panel
- **Total Orders** - Delivered orders count
- **Pending Orders** - Orders in progress
- **Active Alerts** - Real-time sensor alerts
- **Active Clients** - Registered customers
- **Total Revenue** - Aggregated sales amount
- **Low Stock Items** - Product inventory warnings

### 📈 Sales Analytics
- **Sales by Category** - Bar chart showing revenue by product category
- **Alert Statistics** - Pie chart of alerts by sensor type
- **Responsive** - Automatically adjusts to screen size

### 🚨 Real-Time Alerts
- **Active Alerts List** - Displays current sensor alerts with:
  - Alert message and severity (color-coded)
  - Sensor type and product information
  - Latest measurement value
  - Active/Inactive status
- **Click for Details** - Modal popup with full alert information
  - Threshold ranges
  - Measurement units
  - Last measurement timestamp

### 📦 Recent Orders
- **Order Display** - Shows latest orders with:
  - Order ID and status
  - Customer name and contact
  - Total amount and item count
- **Status Badges** - Color-coded order status:
  - 🟡 PENDING (Yellow)
  - 🔵 CONFIRMED (Blue)
  - 🟠 PROCESSING (Orange)
  - 🟣 SHIPPED (Purple)
  - 🟢 DELIVERED (Green)
  - 🔴 CANCELLED (Red)

### 🔄 Auto-Refresh
- **Toggle Auto-Refresh** - Enable/disable automatic data updates
- **30-Second Polling** - When enabled, updates data every 30 seconds
- **Manual Refresh** - Click refresh button for immediate update
- **Real-Time** - Displays last updated timestamp

---

## 🛠️ Architecture

```
V1/web-api/frontend/
├── public/
│   └── index.html          # HTML entry point
├── src/
│   ├── components/
│   │   ├── Dashboard.jsx   # Main dashboard component
│   │   └── Dashboard.css   # Dashboard styling
│   ├── hooks/
│   │   └── useApi.js       # Custom API hook
│   ├── App.jsx             # App wrapper component
│   ├── App.css             # App styling
│   ├── index.js            # React entry point
│   └── index.css           # Global styles
├── package.json            # Dependencies & scripts
├── .env.example            # Environment template
├── .gitignore              # Git ignore rules
└── README.md               # This file
```

### Component Hierarchy

```
App.jsx
└── Dashboard.jsx
    ├── MetricCard (×6)
    ├── BarChart (Sales by Category)
    ├── PieChart (Alert Statistics)
    ├── AlertsList
    │   └── AlertItem (×20)
    ├── OrdersList
    │   └── OrderItem (×10)
    └── AlertDetailsModal
```

---

## 🧪 Testing the Dashboard

### 1. Verify Backend Health
```bash
curl http://localhost:5000/api/health
```

### 2. Test Data Endpoints
```bash
# Get alerts
curl http://localhost:5000/api/alerts

# Get orders
curl http://localhost:5000/api/orders

# Get dashboard summary
curl http://localhost:5000/api/dashboard/summary
```

### 3. Start Dashboard
```bash
npm start
```

### 4. Check Browser Console
- Press `F12` to open Developer Tools
- Go to **Console** tab
- Should show no errors
- Verify network requests in **Network** tab are successful (status 200)

---

## 🔌 API Integration

The dashboard connects to these backend endpoints:

### Health Check
```
GET /api/health
```
Returns server status for connection verification.

### Alerts Data
```
GET /api/alerts?limit=20
GET /api/alerts/critical
GET /api/alerts/by-sensor/:sensorId
```
Returns active sensor alerts with measurements.

### Orders Data
```
GET /api/orders?limit=10
GET /api/orders/:orderId
GET /api/orders/status/:status
```
Returns customer orders with line items.

### Dashboard Metrics
```
GET /api/dashboard/summary
GET /api/dashboard/sales-by-category
GET /api/dashboard/alert-statistics
```
Returns aggregated metrics for KPIs and charts.

### Sensor Measurements
```
GET /api/measurements/latest/:sensorId?limit=50
```
Returns time-series measurement data for trends.

---

## 🎨 Customization

### Changing API URL

Edit `.env.local`:
```
REACT_APP_API_URL=http://your-api-server.com/api
```

Or modify `useApi.js`:
```javascript
const API_BASE_URL = process.env.REACT_APP_API_URL || 'http://localhost:5000/api';
```

### Adjusting Polling Interval

In `Dashboard.jsx`, change:
```javascript
const pollingInterval = autoRefresh ? 30000 : 0; // Change 30000 (30 seconds)
```

### Changing Theme Colors

Edit `Dashboard.css` or `src/App.css`:
```css
:root {
  --primary-color: #3b82f6;  /* Blue */
  --success-color: #10b981;  /* Green */
  --warning-color: #f59e0b;  /* Orange */
  --danger-color: #ef4444;   /* Red */
  /* ... more colors ... */
}
```

### Customizing Metrics

Modify `Dashboard.jsx` MetricCard component:
```jsx
<MetricCard
  title="📦 Custom Metric"
  value={customValue}
  subtext="Description"
  color="#your-color"
/>
```

---

## 🔒 Security

### CORS Configuration
- Frontend runs on `http://localhost:3000` (by default)
- Backend CORS configured to allow this origin
- For production, update backend CORS settings

### Environment Variables
- `.env.local` is Git-ignored (credentials not exposed)
- Never commit `.env` files to version control
- Use `.env.example` as template

### API URL Security
- Use HTTPS in production
- Keep API_URL in environment variables
- Don't hardcode sensitive information

---

## 📱 Responsive Design

Dashboard is fully responsive:
- **Desktop:** 1920px+ (6-column metrics grid)
- **Tablet:** 768px - 1024px (2-column metrics, single chart row)
- **Mobile:** < 768px (1-column layout)

Test responsiveness:
1. Open browser DevTools (F12)
2. Click device toggle (Ctrl+Shift+M)
3. Select device or custom dimensions

---

## 🐛 Troubleshooting

### Dashboard shows "Loading..." but never loads

**Problem:** API not responding
**Solutions:**
1. Verify backend is running: `http://localhost:5000/api/health`
2. Check `.env.local` has correct API URL
3. Check browser console (F12) for network errors
4. Check backend server logs for errors

### CORS error in console

**Problem:** "Access to XMLHttpRequest blocked by CORS policy"
**Solutions:**
1. Verify backend is running on correct port (5000)
2. Check backend CORS settings (should allow localhost:3000)
3. Verify `REACT_APP_API_URL` in `.env.local` is correct

### Charts not displaying

**Problem:** recharts components not rendering
**Solutions:**
1. Verify API endpoints return data
2. Open browser DevTools Network tab
3. Check if `/api/dashboard/sales-by-category` returns data
4. Check browser console for JavaScript errors

### "Cannot find module" errors

**Problem:** Dependencies not installed
**Solutions:**
1. Ensure all dependencies installed: `npm install`
2. Clear node_modules: `rm -rf node_modules && npm install`
3. Check package.json has all required packages

### Localhost:3000 not accessible

**Problem:** Port 3000 already in use
**Solutions:**
1. Kill process using port 3000
2. On Linux/Mac: `lsof -i :3000 | grep LISTEN | awk '{print $2}' | xargs kill -9`
3. On Windows: `netstat -ano | findstr :3000` then `taskkill /PID <PID>`
4. Or run on different port: `PORT=3001 npm start`

---

## 📚 Related Documentation

- **Backend API:** `V1/web-api/backend/README.md`
- **Database Setup:** `V1/scripts/README.md` (if exists)
- **React Docs:** https://react.dev
- **Recharts Docs:** https://recharts.org
- **Axios Docs:** https://axios-http.com

---

## 🚀 Production Deployment

### Build for Production
```bash
npm run build
```

Creates optimized build in `build/` directory.

### Deploy to Server
1. Copy `build/` folder to web server
2. Configure web server to serve `build/index.html` for all routes
3. Update `REACT_APP_API_URL` to production API URL
4. Set `NODE_ENV=production`

### Example (Nginx)
```nginx
server {
    listen 80;
    server_name dashboard.example.com;

    root /var/www/dashboard/build;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }

    location /api {
        proxy_pass http://api-server:5000;
    }
}
```

---

## 📄 License

MIT License - See LICENSE file for details

---

## 👥 Support

For issues:
1. Check troubleshooting section
2. Verify backend is running
3. Check browser console (F12) for errors
4. Check backend API logs
5. Review network requests in DevTools

---

**Last Updated:** January 2024
**React Version:** 18.2.0
**Node Version:** 14.0.0+
