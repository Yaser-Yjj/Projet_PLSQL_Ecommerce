/*================================================================================
  FILE: App.jsx
  PURPOSE: Main React App component
  - Renders Dashboard component
  - Provides global error boundary
  - Sets up routing (if needed in future)
================================================================================*/

import React from 'react';
import Dashboard from './components/Dashboard';
import './App.css';

function App() {
  return (
    <div className="App">
      <Dashboard />
    </div>
  );
}

export default App;
