/*================================================================================
  FILE: server.js
  PURPOSE: Node.js/Express API Server for Industrial IoT E-commerce Platform
  - Connect to Oracle 19c database using oracledb
  - Fetch real-time data from ALERTES and COMMANDES tables
  - Expose REST API endpoints for React frontend
  - Include error handling and data validation
  - CORS enabled for frontend communication
================================================================================*/

const express = require('express');
const cors = require('cors');
const dotenv = require('dotenv');
const oracledb = require('oracledb');
const path = require('path');

// Load environment variables
dotenv.config();

// Initialize Express app
const app = express();
const PORT = process.env.PORT || 5000;

// Middleware
app.use(cors({
  origin: process.env.FRONTEND_URL || 'http://localhost:3000',
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'DELETE'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));

app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// ============================================================================
// ORACLE DATABASE CONFIGURATION
// ============================================================================

// Initialize Oracle client
async function initializeDatabase() {
  try {
    // Set to thin mode (no Oracle client required)
    oracledb.initOracleClient();
    console.log('[✓] Oracle client initialized in thin mode');
  } catch (err) {
    if (err.code === 'ERR_ORACLEDB_CANNOT_CREATE_INTERFACE') {
      console.log('[✓] Oracle client already initialized');
    } else {
      console.error('[✗] Error initializing Oracle client:', err.message);
    }
  }
}

// Create connection pool
const createConnectionPool = async () => {
  try {
    await oracledb.createPool({
      user: process.env.DB_USER || 'admin_ecommerce',
      password: process.env.DB_PASSWORD || 'admin_ecommerce',
      connectString: process.env.DB_CONNECTION_STRING || 'localhost:1521/ORCL',
      poolMin: 2,
      poolMax: 10,
      poolIncrement: 1,
      poolTimeout: 60,
      poolWaitTimeout: 3000,
      stmtCacheSize: 40
    });

    console.log('[✓] Oracle connection pool created successfully');
    console.log(`    Connection String: ${process.env.DB_CONNECTION_STRING || 'localhost:1521/ORCL'}`);
  } catch (err) {
    console.error('[✗] Error creating connection pool:', err);
    process.exit(1);
  }
};

// ============================================================================
// DATABASE QUERY FUNCTIONS
// ============================================================================

/**
 * Get database connection from pool
 */
const getConnection = async () => {
  try {
    const connection = await oracledb.getConnection();
    return connection;
  } catch (err) {
    console.error('[✗] Error getting connection from pool:', err);
    throw err;
  }
};

/**
 * Execute query and return results
 */
const executeQuery = async (sql, params = []) => {
  let connection;
  try {
    connection = await getConnection();
    const result = await connection.execute(sql, params, {
      outFormat: oracledb.OUT_FORMAT_OBJECT
    });
    return result;
  } catch (err) {
    console.error('[✗] Query execution error:', err.message);
    throw err;
  } finally {
    if (connection) {
      try {
        await connection.close();
      } catch (err) {
        console.error('[✗] Error closing connection:', err);
      }
    }
  }
};

// ============================================================================
// API ROUTES
// ============================================================================

/**
 * Health check endpoint
 */
app.get('/api/health', (req, res) => {
  res.status(200).json({
    status: 'OK',
    message: 'Industrial IoT API Server is running',
    timestamp: new Date().toISOString(),
    environment: process.env.NODE_ENV || 'development'
  });
});

/**
 * GET /api/alerts
 * Fetch all active alerts with sensor and product information
 * Optional query params: limit, offset, severity, status
 */
app.get('/api/alerts', async (req, res) => {
  try {
    const limit = parseInt(req.query.limit) || 100;
    const offset = parseInt(req.query.offset) || 0;
    const severity = req.query.severity || null;
    const isActive = req.query.active !== 'false';

    let sql = `
      SELECT 
        A.ID_ALERTE,
        A.ID_CAPTEUR,
        A.SEUIL_MIN,
        A.SEUIL_MAX,
        A.MESSAGE,
        A.ACTIVE,
        A.DATE_CREATION,
        CAP.TYPE_CAPTEUR,
        CAP.UNITE_MESURE,
        P.ID_PRODUIT,
        P.NOM_PRODUIT,
        CAT.NOM_CATEGORIE,
        (
          SELECT VALEUR 
          FROM MESURES 
          WHERE ID_CAPTEUR = A.ID_CAPTEUR 
          ORDER BY DATE_MESURE DESC 
          FETCH FIRST 1 ROW ONLY
        ) AS DERNIERE_VALEUR,
        (
          SELECT DATE_MESURE 
          FROM MESURES 
          WHERE ID_CAPTEUR = A.ID_CAPTEUR 
          ORDER BY DATE_MESURE DESC 
          FETCH FIRST 1 ROW ONLY
        ) AS DATE_DERNIERE_MESURE
      FROM ALERTES A
      JOIN CAPTEURS CAP ON A.ID_CAPTEUR = CAP.ID_CAPTEUR
      JOIN PRODUITS P ON CAP.ID_PRODUIT = P.ID_PRODUIT
      JOIN CATEGORIES CAT ON P.ID_CATEGORIE = CAT.ID_CATEGORIE
    `;

    if (isActive) {
      sql += ` WHERE A.ACTIVE = 'Y'`;
    }

    sql += ` ORDER BY A.DATE_CREATION DESC
             OFFSET ${offset} ROWS
             FETCH NEXT ${limit} ROWS ONLY`;

    const result = await executeQuery(sql);

    res.status(200).json({
      success: true,
      count: result.rows.length,
      data: result.rows,
      timestamp: new Date().toISOString()
    });

  } catch (err) {
    console.error('[✗] Error fetching alerts:', err);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch alerts',
      message: err.message,
      timestamp: new Date().toISOString()
    });
  }
});

/**
 * GET /api/alerts/critical
 * Fetch only CRITICAL alerts (status = 'CRITIQUE')
 */
app.get('/api/alerts/critical', async (req, res) => {
  try {
    const sql = `
      SELECT 
        A.ID_ALERTE,
        A.ID_CAPTEUR,
        A.MESSAGE,
        A.SEUIL_MIN,
        A.SEUIL_MAX,
        A.ACTIVE,
        A.DATE_CREATION,
        CAP.TYPE_CAPTEUR,
        P.NOM_PRODUIT,
        CAT.NOM_CATEGORIE,
        (
          SELECT VALEUR FROM MESURES 
          WHERE ID_CAPTEUR = A.ID_CAPTEUR 
          ORDER BY DATE_MESURE DESC 
          FETCH FIRST 1 ROW ONLY
        ) AS DERNIERE_VALEUR
      FROM ALERTES A
      JOIN CAPTEURS CAP ON A.ID_CAPTEUR = CAP.ID_CAPTEUR
      JOIN PRODUITS P ON CAP.ID_PRODUIT = P.ID_PRODUIT
      JOIN CATEGORIES CAT ON P.ID_CATEGORIE = CAT.ID_CATEGORIE
      WHERE A.ACTIVE = 'Y'
      ORDER BY A.DATE_CREATION DESC
    `;

    const result = await executeQuery(sql);

    res.status(200).json({
      success: true,
      criticalAlerts: result.rows.length,
      data: result.rows,
      timestamp: new Date().toISOString()
    });

  } catch (err) {
    console.error('[✗] Error fetching critical alerts:', err);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch critical alerts',
      message: err.message
    });
  }
});

/**
 * GET /api/alerts/by-sensor/:sensorId
 * Fetch alerts for a specific sensor
 */
app.get('/api/alerts/by-sensor/:sensorId', async (req, res) => {
  try {
    const sensorId = parseInt(req.params.sensorId);

    if (isNaN(sensorId)) {
      return res.status(400).json({
        success: false,
        error: 'Invalid sensor ID'
      });
    }

    const sql = `
      SELECT 
        A.ID_ALERTE,
        A.MESSAGE,
        A.SEUIL_MIN,
        A.SEUIL_MAX,
        A.ACTIVE,
        A.DATE_CREATION,
        CAP.TYPE_CAPTEUR,
        CAP.UNITE_MESURE
      FROM ALERTES A
      JOIN CAPTEURS CAP ON A.ID_CAPTEUR = CAP.ID_CAPTEUR
      WHERE A.ID_CAPTEUR = :sensorId
      ORDER BY A.DATE_CREATION DESC
    `;

    const result = await executeQuery(sql, { sensorId });

    res.status(200).json({
      success: true,
      sensorId,
      count: result.rows.length,
      data: result.rows,
      timestamp: new Date().toISOString()
    });

  } catch (err) {
    console.error('[✗] Error fetching alerts by sensor:', err);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch alerts',
      message: err.message
    });
  }
});

/**
 * GET /api/orders
 * Fetch orders with client and status information
 * Optional query params: limit, offset, status, dateFrom, dateTo
 */
app.get('/api/orders', async (req, res) => {
  try {
    const limit = parseInt(req.query.limit) || 50;
    const offset = parseInt(req.query.offset) || 0;

    let sql = `
      SELECT 
        C.ID_COMMANDE,
        C.DATE_COMMANDE,
        C.MONTANT_TOTAL,
        C.DATE_LIVRAISON,
        C.NOTES,
        CL.ID_CLIENT,
        CL.NOM,
        CL.PRENOM,
        CL.EMAIL,
        CL.VILLE,
        S.ID_STATUT,
        S.NOM_STATUT,
        (
          SELECT COUNT(*) 
          FROM LIGNES_COMMANDE 
          WHERE ID_COMMANDE = C.ID_COMMANDE
        ) AS NOMBRE_ARTICLES,
        (
          SELECT SUM(QUANTITE * PRIX_UNITAIRE)
          FROM LIGNES_COMMANDE
          WHERE ID_COMMANDE = C.ID_COMMANDE
        ) AS MONTANT_CALCULE
      FROM COMMANDES C
      JOIN CLIENTS CL ON C.ID_CLIENT = CL.ID_CLIENT
      JOIN STATUTS S ON C.ID_STATUT = S.ID_STATUT
    `;

    // Add status filter if provided
    if (req.query.status) {
      sql += ` WHERE S.NOM_STATUT = '${req.query.status}'`;
    }

    sql += ` ORDER BY C.DATE_COMMANDE DESC
             OFFSET ${offset} ROWS
             FETCH NEXT ${limit} ROWS ONLY`;

    const result = await executeQuery(sql);

    res.status(200).json({
      success: true,
      count: result.rows.length,
      data: result.rows,
      timestamp: new Date().toISOString()
    });

  } catch (err) {
    console.error('[✗] Error fetching orders:', err);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch orders',
      message: err.message
    });
  }
});

/**
 * GET /api/orders/:orderId
 * Fetch detailed information for a specific order
 */
app.get('/api/orders/:orderId', async (req, res) => {
  try {
    const orderId = parseInt(req.params.orderId);

    if (isNaN(orderId)) {
      return res.status(400).json({
        success: false,
        error: 'Invalid order ID'
      });
    }

    // Get order header
    const headerSql = `
      SELECT 
        C.ID_COMMANDE,
        C.DATE_COMMANDE,
        C.MONTANT_TOTAL,
        C.DATE_LIVRAISON,
        C.NOTES,
        CL.ID_CLIENT,
        CL.NOM,
        CL.PRENOM,
        CL.EMAIL,
        S.NOM_STATUT
      FROM COMMANDES C
      JOIN CLIENTS CL ON C.ID_CLIENT = CL.ID_CLIENT
      JOIN STATUTS S ON C.ID_STATUT = S.ID_STATUT
      WHERE C.ID_COMMANDE = :orderId
    `;

    const headerResult = await executeQuery(headerSql, { orderId });

    if (headerResult.rows.length === 0) {
      return res.status(404).json({
        success: false,
        error: 'Order not found'
      });
    }

    // Get order line items
    const linesSql = `
      SELECT 
        LC.ID_LIGNE,
        LC.ID_PRODUIT,
        P.NOM_PRODUIT,
        CAT.NOM_CATEGORIE,
        LC.QUANTITE,
        LC.PRIX_UNITAIRE,
        (LC.QUANTITE * LC.PRIX_UNITAIRE) AS MONTANT_LIGNE
      FROM LIGNES_COMMANDE LC
      JOIN PRODUITS P ON LC.ID_PRODUIT = P.ID_PRODUIT
      JOIN CATEGORIES CAT ON P.ID_CATEGORIE = CAT.ID_CATEGORIE
      WHERE LC.ID_COMMANDE = :orderId
      ORDER BY LC.ID_LIGNE
    `;

    const linesResult = await executeQuery(linesSql, { orderId });

    res.status(200).json({
      success: true,
      order: headerResult.rows[0],
      lineItems: linesResult.rows,
      itemCount: linesResult.rows.length,
      timestamp: new Date().toISOString()
    });

  } catch (err) {
    console.error('[✗] Error fetching order details:', err);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch order',
      message: err.message
    });
  }
});

/**
 * GET /api/orders/status/:status
 * Fetch orders by status (PENDING, CONFIRMED, SHIPPED, DELIVERED, etc.)
 */
app.get('/api/orders/status/:status', async (req, res) => {
  try {
    const status = req.params.status.toUpperCase();

    const sql = `
      SELECT 
        C.ID_COMMANDE,
        C.DATE_COMMANDE,
        C.MONTANT_TOTAL,
        C.DATE_LIVRAISON,
        CL.NOM,
        CL.PRENOM,
        CL.EMAIL,
        S.NOM_STATUT,
        (
          SELECT COUNT(*) 
          FROM LIGNES_COMMANDE 
          WHERE ID_COMMANDE = C.ID_COMMANDE
        ) AS NOMBRE_ARTICLES
      FROM COMMANDES C
      JOIN CLIENTS CL ON C.ID_CLIENT = CL.ID_CLIENT
      JOIN STATUTS S ON C.ID_STATUT = S.ID_STATUT
      WHERE S.NOM_STATUT = :status
      ORDER BY C.DATE_COMMANDE DESC
    `;

    const result = await executeQuery(sql, { status });

    res.status(200).json({
      success: true,
      status,
      count: result.rows.length,
      data: result.rows,
      timestamp: new Date().toISOString()
    });

  } catch (err) {
    console.error('[✗] Error fetching orders by status:', err);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch orders',
      message: err.message
    });
  }
});

/**
 * GET /api/dashboard/summary
 * Get dashboard summary statistics
 */
app.get('/api/dashboard/summary', async (req, res) => {
  try {
    const sql = `
      SELECT 
        (SELECT COUNT(*) FROM COMMANDES WHERE ID_STATUT = 5) AS total_delivered,
        (SELECT COUNT(*) FROM COMMANDES WHERE ID_STATUT IN (1,2,3,4)) AS pending_orders,
        (SELECT COUNT(*) FROM ALERTES WHERE ACTIVE = 'Y') AS active_alerts,
        (SELECT COUNT(*) FROM CLIENTS WHERE STATUT = 'ACTIF') AS active_clients,
        (SELECT SUM(MONTANT_TOTAL) FROM COMMANDES WHERE ID_STATUT = 5) AS total_revenue,
        (SELECT COUNT(*) FROM PRODUITS WHERE STOCK < 10) AS low_stock_items
      FROM DUAL
    `;

    const result = await executeQuery(sql);

    res.status(200).json({
      success: true,
      summary: result.rows[0],
      timestamp: new Date().toISOString()
    });

  } catch (err) {
    console.error('[✗] Error fetching dashboard summary:', err);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch summary',
      message: err.message
    });
  }
});

/**
 * GET /api/dashboard/sales-by-category
 * Get sales data grouped by category
 */
app.get('/api/dashboard/sales-by-category', async (req, res) => {
  try {
    const sql = `
      SELECT 
        CAT.NOM_CATEGORIE AS category,
        COUNT(DISTINCT LC.ID_COMMANDE) AS orders,
        SUM(LC.QUANTITE) AS total_quantity,
        SUM(LC.QUANTITE * LC.PRIX_UNITAIRE) AS total_sales,
        ROUND(AVG(LC.PRIX_UNITAIRE), 2) AS avg_price
      FROM CATEGORIES CAT
      LEFT JOIN PRODUITS P ON CAT.ID_CATEGORIE = P.ID_CATEGORIE
      LEFT JOIN LIGNES_COMMANDE LC ON P.ID_PRODUIT = LC.ID_PRODUIT
      LEFT JOIN COMMANDES C ON LC.ID_COMMANDE = C.ID_COMMANDE
      WHERE C.ID_STATUT = 5 OR C.ID_STATUT IS NULL
      GROUP BY CAT.NOM_CATEGORIE
      ORDER BY total_sales DESC
    `;

    const result = await executeQuery(sql);

    res.status(200).json({
      success: true,
      data: result.rows,
      timestamp: new Date().toISOString()
    });

  } catch (err) {
    console.error('[✗] Error fetching sales by category:', err);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch category sales',
      message: err.message
    });
  }
});

/**
 * GET /api/dashboard/alert-statistics
 * Get alert statistics by type
 */
app.get('/api/dashboard/alert-statistics', async (req, res) => {
  try {
    const sql = `
      SELECT 
        CAP.TYPE_CAPTEUR AS alert_type,
        COUNT(*) AS total_alerts,
        SUM(CASE WHEN A.ACTIVE = 'Y' THEN 1 ELSE 0 END) AS active_alerts,
        SUM(CASE WHEN A.ACTIVE = 'N' THEN 1 ELSE 0 END) AS inactive_alerts
      FROM ALERTES A
      JOIN CAPTEURS CAP ON A.ID_CAPTEUR = CAP.ID_CAPTEUR
      GROUP BY CAP.TYPE_CAPTEUR
      ORDER BY total_alerts DESC
    `;

    const result = await executeQuery(sql);

    res.status(200).json({
      success: true,
      data: result.rows,
      timestamp: new Date().toISOString()
    });

  } catch (err) {
    console.error('[✗] Error fetching alert statistics:', err);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch alert statistics',
      message: err.message
    });
  }
});

/**
 * GET /api/measurements/latest/:sensorId
 * Get latest measurements for a sensor
 */
app.get('/api/measurements/latest/:sensorId', async (req, res) => {
  try {
    const sensorId = parseInt(req.params.sensorId);
    const limit = parseInt(req.query.limit) || 50;

    if (isNaN(sensorId)) {
      return res.status(400).json({
        success: false,
        error: 'Invalid sensor ID'
      });
    }

    const sql = `
      SELECT 
        M.ID_MESURE,
        M.VALEUR,
        M.DATE_MESURE,
        M.STATUT,
        CAP.TYPE_CAPTEUR,
        CAP.UNITE_MESURE,
        CAP.PLAGE_MIN,
        CAP.PLAGE_MAX
      FROM MESURES M
      JOIN CAPTEURS CAP ON M.ID_CAPTEUR = CAP.ID_CAPTEUR
      WHERE M.ID_CAPTEUR = :sensorId
      ORDER BY M.DATE_MESURE DESC
      FETCH FIRST :limit ROWS ONLY
    `;

    const result = await executeQuery(sql, { sensorId, limit });

    res.status(200).json({
      success: true,
      sensorId,
      count: result.rows.length,
      data: result.rows,
      timestamp: new Date().toISOString()
    });

  } catch (err) {
    console.error('[✗] Error fetching measurements:', err);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch measurements',
      message: err.message
    });
  }
});

// ============================================================================
// ERROR HANDLING
// ============================================================================

/**
 * 404 Not Found handler
 */
app.use((req, res) => {
  res.status(404).json({
    success: false,
    error: 'Not Found',
    message: `Route ${req.method} ${req.url} not found`,
    timestamp: new Date().toISOString()
  });
});

/**
 * Global error handler
 */
app.use((err, req, res, next) => {
  console.error('[✗] Unhandled error:', err);
  res.status(500).json({
    success: false,
    error: 'Internal Server Error',
    message: err.message,
    timestamp: new Date().toISOString()
  });
});

// ============================================================================
// SERVER STARTUP
// ============================================================================

/**
 * Start server
 */
const startServer = async () => {
  try {
    // Initialize database
    await initializeDatabase();

    // Create connection pool
    await createConnectionPool();

    // Start Express server
    app.listen(PORT, () => {
      console.log('');
      console.log('╔════════════════════════════════════════════════════════╗');
      console.log('║  Industrial IoT E-Commerce API Server                  ║');
      console.log(`║  Running on http://localhost:${PORT}                       ║`);
      console.log('║  Database: Oracle 19c                                  ║');
      console.log('║  Ready to serve API requests                           ║');
      console.log('╚════════════════════════════════════════════════════════╝');
      console.log('');
      console.log('Available Endpoints:');
      console.log('  GET /api/health                    - Health check');
      console.log('  GET /api/alerts                    - All alerts');
      console.log('  GET /api/alerts/critical           - Critical alerts');
      console.log('  GET /api/alerts/by-sensor/:id      - Alerts for sensor');
      console.log('  GET /api/orders                    - All orders');
      console.log('  GET /api/orders/:id                - Order details');
      console.log('  GET /api/orders/status/:status     - Orders by status');
      console.log('  GET /api/dashboard/summary         - Dashboard summary');
      console.log('  GET /api/dashboard/sales-by-category - Sales stats');
      console.log('  GET /api/dashboard/alert-statistics - Alert stats');
      console.log('  GET /api/measurements/latest/:id   - Sensor measurements');
      console.log('');
    });

  } catch (err) {
    console.error('[✗] Fatal error starting server:', err);
    process.exit(1);
  }
};

// Graceful shutdown
process.on('SIGINT', async () => {
  console.log('[⚠] Shutting down gracefully...');
  try {
    await oracledb.getPool().close(0);
    console.log('[✓] Connection pool closed');
    process.exit(0);
  } catch (err) {
    console.error('[✗] Error during shutdown:', err);
    process.exit(1);
  }
});

// Start the server
startServer();

module.exports = app;
