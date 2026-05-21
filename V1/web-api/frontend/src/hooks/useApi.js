/*================================================================================
  FILE: useApi.js
  PURPOSE: Custom React Hook for API calls with error handling and loading states
  - Centralize axios calls to backend
  - Handle loading, error, and data states
  - Automatic retries on failure
  - Polling support for real-time data
================================================================================*/

import { useState, useEffect, useCallback } from 'react';
import axios from 'axios';

const API_BASE_URL = process.env.REACT_APP_API_URL || 'http://localhost:5000/api';

/**
 * Custom hook for API calls
 * @param {string} endpoint - API endpoint (e.g., '/alerts', '/orders')
 * @param {boolean} immediate - Whether to call immediately on mount (default: true)
 * @param {number} pollingInterval - Polling interval in ms (0 = no polling)
 * @returns {Object} { data, loading, error, refetch }
 */
export const useApi = (endpoint, immediate = true, pollingInterval = 0) => {
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);

  // Fetch data from API
  const fetchData = useCallback(async (retries = 3) => {
    try {
      setLoading(true);
      setError(null);

      const response = await axios.get(`${API_BASE_URL}${endpoint}`, {
        timeout: 10000, // 10 second timeout
        validateStatus: function (status) {
          return status >= 200 && status < 500; // Don't throw on 4xx/5xx
        }
      });

      if (response.status === 200 && response.data.success) {
        setData(response.data.data || response.data);
        setError(null);
      } else {
        setError(response.data?.message || 'API request failed');
      }
    } catch (err) {
      if (retries > 0 && err.code === 'ECONNABORTED') {
        // Retry on timeout
        console.warn(`Timeout on ${endpoint}, retrying...`);
        setTimeout(() => fetchData(retries - 1), 1000);
      } else {
        setError(err.message || 'Failed to fetch data');
        console.error(`API Error [${endpoint}]:`, err);
      }
    } finally {
      setLoading(false);
    }
  }, [endpoint]);

  // Refetch function for manual refresh
  const refetch = useCallback(() => {
    return fetchData();
  }, [fetchData]);

  // Automatic data fetching on mount
  useEffect(() => {
    if (immediate) {
      fetchData();
    }
  }, [endpoint, immediate, fetchData]);

  // Polling support
  useEffect(() => {
    if (pollingInterval <= 0) return;

    const interval = setInterval(() => {
      fetchData();
    }, pollingInterval);

    return () => clearInterval(interval);
  }, [endpoint, pollingInterval, fetchData]);

  return { data, loading, error, refetch };
};

/**
 * Custom hook for multiple parallel API calls
 * @param {Array} endpoints - Array of endpoint strings
 * @param {boolean} immediate - Whether to call immediately on mount
 * @returns {Object} { allData, loading, errors, refetchAll }
 */
export const useMultipleApi = (endpoints, immediate = true) => {
  const [allData, setAllData] = useState({});
  const [loading, setLoading] = useState(false);
  const [errors, setErrors] = useState({});

  const fetchAll = useCallback(async () => {
    try {
      setLoading(true);
      setErrors({});

      const requests = endpoints.map(endpoint =>
        axios.get(`${API_BASE_URL}${endpoint}`, { timeout: 10000 })
          .then(res => ({ endpoint, data: res.data.data || res.data }))
          .catch(err => ({ endpoint, error: err.message }))
      );

      const results = await Promise.all(requests);

      const newData = {};
      const newErrors = {};

      results.forEach(result => {
        if (result.error) {
          newErrors[result.endpoint] = result.error;
        } else {
          newData[result.endpoint] = result.data;
        }
      });

      setAllData(newData);
      setErrors(newErrors);
    } catch (err) {
      console.error('Error fetching multiple endpoints:', err);
      setErrors({ _global: err.message });
    } finally {
      setLoading(false);
    }
  }, [endpoints]);

  const refetchAll = useCallback(() => {
    return fetchAll();
  }, [fetchAll]);

  useEffect(() => {
    if (immediate) {
      fetchAll();
    }
  }, [immediate, fetchAll]);

  return { allData, loading, errors, refetchAll };
};

export default useApi;
