/*================================================================================
  FILE: Dashboard.jsx
  PURPOSE: Main React Dashboard Component for Industrial IoT Platform
  - Real-time alerts display with severity indicators
  - Sales analytics with recharts visualizations
  - Order status summary with metrics
  - Responsive layout with modern UI
  - Auto-refresh with configurable polling
================================================================================*/

import React, { useState, useEffect } from 'react';
import {
  LineChart, Line, BarChart, Bar, PieChart, Pie, Cell,
  XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer
} from 'recharts';
import { useApi, useMultipleApi } from '../hooks/useApi';
import './Dashboard.css';

/**
 * Main Dashboard Component
 */
const Dashboard = () => {
  const [selectedAlert, setSelectedAlert] = useState(null);
  const [autoRefresh, setAutoRefresh] = useState(true);
  const pollingInterval = autoRefresh ? 30000 : 0; // 30 seconds

  // Fetch dashboard data
  const { data: summary, loading: summaryLoading, refetch: refetchSummary } =
    useApi('/dashboard/summary', true, pollingInterval);

  const { data: alerts, loading: alertsLoading, refetch: refetchAlerts } =
    useApi('/alerts?limit=20', true, pollingInterval);

  const { data: orders, loading: ordersLoading, refetch: refetchOrders } =
    useApi('/orders?limit=10', true, pollingInterval);

  const { data: salesData, loading: salesLoading } =
    useApi('/dashboard/sales-by-category', true, 60000); // 1 minute polling

  const { data: alertStats, loading: alertStatsLoading } =
    useApi('/dashboard/alert-statistics', true, 60000);

  // Handle refresh all
  const handleRefreshAll = () => {
    refetchSummary();
    refetchAlerts();
    refetchOrders();
  };

  // Get severity color
  const getSeverityColor = (message) => {
    const msg = String(message).toLowerCase();
    if (msg.includes('critique') || msg.includes('critical')) return '#dc2626';
    if (msg.includes('urgent')) return '#ff6b35';
    if (msg.includes('alerte') || msg.includes('alert')) return '#fbbf24';
    return '#60a5fa';
  };

  return (
    <div className="dashboard">
      {/* Header */}
      <div className="dashboard-header">
        <h1>🏭 Industrial IoT Dashboard</h1>
        <div className="header-controls">
          <label className="refresh-toggle">
            <input
              type="checkbox"
              checked={autoRefresh}
              onChange={(e) => setAutoRefresh(e.target.checked)}
            />
            Auto-refresh ({autoRefresh ? '30s' : 'Off'})
          </label>
          <button className="refresh-btn" onClick={handleRefreshAll}>
            🔄 Refresh
          </button>
        </div>
      </div>

      {/* Summary Metrics */}
      <div className="metrics-grid">
        <MetricCard
          title="📦 Total Orders"
          value={summary?.total_delivered || 0}
          subtext="Delivered"
          color="#10b981"
          loading={summaryLoading}
        />
        <MetricCard
          title="⏳ Pending Orders"
          value={summary?.pending_orders || 0}
          subtext="In progress"
          color="#f59e0b"
          loading={summaryLoading}
        />
        <MetricCard
          title="⚠️ Active Alerts"
          value={summary?.active_alerts || 0}
          subtext="Requires attention"
          color="#ef4444"
          loading={summaryLoading}
        />
        <MetricCard
          title="👥 Active Clients"
          value={summary?.active_clients || 0}
          subtext="Registered"
          color="#3b82f6"
          loading={summaryLoading}
        />
        <MetricCard
          title="💰 Revenue"
          value={`$${(summary?.total_revenue || 0).toLocaleString('en-US', { maximumFractionDigits: 0 })}`}
          subtext="Total"
          color="#8b5cf6"
          loading={summaryLoading}
        />
        <MetricCard
          title="📉 Low Stock"
          value={summary?.low_stock_items || 0}
          subtext="Items"
          color="#ec4899"
          loading={summaryLoading}
        />
      </div>

      {/* Charts Row 1 */}
      <div className="charts-row">
        {/* Sales by Category */}
        <div className="chart-container">
          <h2>📊 Sales by Category</h2>
          {salesLoading ? (
            <div className="loading">Loading chart...</div>
          ) : salesData && salesData.length > 0 ? (
            <ResponsiveContainer width="100%" height={300}>
              <BarChart data={salesData}>
                <CartesianGrid strokeDasharray="3 3" />
                <XAxis dataKey="category" angle={-45} textAnchor="end" height={80} />
                <YAxis />
                <Tooltip
                  contentStyle={{ backgroundColor: '#1f2937', border: '1px solid #374151' }}
                  formatter={(value) => `$${value.toLocaleString()}`}
                />
                <Legend />
                <Bar dataKey="total_sales" fill="#3b82f6" name="Total Sales" />
                <Bar dataKey="total_quantity" fill="#10b981" name="Quantity" />
              </BarChart>
            </ResponsiveContainer>
          ) : (
            <div className="no-data">No sales data available</div>
          )}
        </div>

        {/* Alert Statistics */}
        <div className="chart-container">
          <h2>🚨 Alerts by Type</h2>
          {alertStatsLoading ? (
            <div className="loading">Loading chart...</div>
          ) : alertStats && alertStats.length > 0 ? (
            <ResponsiveContainer width="100%" height={300}>
              <PieChart>
                <Pie
                  data={alertStats}
                  dataKey="total_alerts"
                  nameKey="alert_type"
                  cx="50%"
                  cy="50%"
                  outerRadius={100}
                  label
                >
                  {alertStats.map((entry, index) => (
                    <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
                  ))}
                </Pie>
                <Tooltip
                  contentStyle={{ backgroundColor: '#1f2937', border: '1px solid #374151' }}
                />
              </PieChart>
            </ResponsiveContainer>
          ) : (
            <div className="no-data">No alert data available</div>
          )}
        </div>
      </div>

      {/* Charts Row 2 */}
      <div className="charts-row">
        {/* Recent Alerts */}
        <div className="data-container">
          <h2>⚠️ Recent Alerts</h2>
          {alertsLoading ? (
            <div className="loading">Loading alerts...</div>
          ) : alerts && alerts.length > 0 ? (
            <div className="alerts-list">
              {alerts.map((alert, index) => (
                <div
                  key={index}
                  className="alert-item"
                  style={{ borderLeftColor: getSeverityColor(alert.MESSAGE) }}
                  onClick={() => setSelectedAlert(alert)}
                >
                  <div className="alert-header">
                    <span className="alert-title">{alert.MESSAGE}</span>
                    <span className="alert-badge" style={{ backgroundColor: getSeverityColor(alert.MESSAGE) }}>
                      {alert.ACTIVE === 'Y' ? 'ACTIVE' : 'INACTIVE'}
                    </span>
                  </div>
                  <div className="alert-details">
                    <span>📊 {alert.TYPE_CAPTEUR}</span>
                    <span>🏭 {alert.NOM_PRODUIT}</span>
                    <span>📈 Value: {alert.DERNIERE_VALEUR || 'N/A'}</span>
                  </div>
                </div>
              ))}
            </div>
          ) : (
            <div className="no-data">No alerts</div>
          )}
        </div>

        {/* Recent Orders */}
        <div className="data-container">
          <h2>📋 Recent Orders</h2>
          {ordersLoading ? (
            <div className="loading">Loading orders...</div>
          ) : orders && orders.length > 0 ? (
            <div className="orders-list">
              {orders.map((order, index) => (
                <div key={index} className="order-item">
                  <div className="order-header">
                    <span className="order-id">Order #{order.ID_COMMANDE}</span>
                    <span className={`status-badge status-${order.NOM_STATUT?.toLowerCase().replace(' ', '-')}`}>
                      {order.NOM_STATUT}
                    </span>
                  </div>
                  <div className="order-details">
                    <span>👤 {order.NOM} {order.PRENOM}</span>
                    <span>📧 {order.EMAIL}</span>
                    <span>🏙️ {order.VILLE}</span>
                  </div>
                  <div className="order-amount">
                    <strong>${order.MONTANT_TOTAL?.toLocaleString('en-US', { maximumFractionDigits: 2 })}</strong>
                    <span className="item-count">({order.NOMBRE_ARTICLES} items)</span>
                  </div>
                </div>
              ))}
            </div>
          ) : (
            <div className="no-data">No orders</div>
          )}
        </div>
      </div>

      {/* Alert Details Modal */}
      {selectedAlert && (
        <div className="modal-overlay" onClick={() => setSelectedAlert(null)}>
          <div className="modal-content">
            <button className="modal-close" onClick={() => setSelectedAlert(null)}>✕</button>
            <h2>{selectedAlert.MESSAGE}</h2>
            <div className="modal-details">
              <p><strong>Sensor Type:</strong> {selectedAlert.TYPE_CAPTEUR}</p>
              <p><strong>Product:</strong> {selectedAlert.NOM_PRODUIT}</p>
              <p><strong>Category:</strong> {selectedAlert.NOM_CATEGORIE}</p>
              <p><strong>Threshold Range:</strong> {selectedAlert.SEUIL_MIN} - {selectedAlert.SEUIL_MAX}</p>
              <p><strong>Latest Value:</strong> {selectedAlert.DERNIERE_VALEUR}</p>
              <p><strong>Last Measurement:</strong> {new Date(selectedAlert.DATE_DERNIERE_MESURE).toLocaleString()}</p>
              <p><strong>Unit:</strong> {selectedAlert.UNITE_MESURE}</p>
              <p><strong>Status:</strong> <span style={{ color: getSeverityColor(selectedAlert.MESSAGE) }}>
                {selectedAlert.ACTIVE === 'Y' ? '🔴 ACTIVE' : '⚪ INACTIVE'}
              </span></p>
            </div>
          </div>
        </div>
      )}

      {/* Footer */}
      <div className="dashboard-footer">
        <p>Last updated: {new Date().toLocaleTimeString()}</p>
        <p>🔗 Data syncing from Oracle 19c • API: http://localhost:5000</p>
      </div>
    </div>
  );
};

/**
 * Metric Card Component
 */
const MetricCard = ({ title, value, subtext, color, loading }) => (
  <div className="metric-card" style={{ borderTopColor: color }}>
    {loading ? (
      <div className="loading-spinner" />
    ) : (
      <>
        <h3>{title}</h3>
        <div className="metric-value">{value}</div>
        <p className="metric-subtext">{subtext}</p>
      </>
    )}
  </div>
);

// Chart colors
const COLORS = ['#3b82f6', '#10b981', '#f59e0b', '#ef4444', '#8b5cf6', '#ec4899'];

export default Dashboard;
