/*================================================================================
  FILE: index.js
  PURPOSE: React App entry point
  - Renders App component into DOM
  - Initializes React 18+
================================================================================*/

import React from 'react';
import ReactDOM from 'react-dom/client';
import './index.css';
import App from './App';

const root = ReactDOM.createRoot(document.getElementById('root'));
root.render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
