import React from "react";
import { BrowserRouter as Router, Routes, Route, Navigate } from "react-router-dom";

// --- IMPORT HALAMAN FINMATE ---
import Landing from "./pages/FinMate/Landing";
import Login from "./pages/FinMate/Login";
import Register from "./pages/FinMate/Register";
import FinMateDashboard from "./pages/FinMate/FinMateDashboard";
import TransactionPage from "./pages/FinMate/TransactionPage";
import Planner from "./pages/FinMate/Planner";
import Settings from "./pages/FinMate/settings";

function App() {
  const isAuthenticated = !!localStorage.getItem("token");

  return (
    <Router>
      <Routes>
        {/* HALAMAN UTAMA FINMATE */}
        <Route path="/" element={<Landing />} />
        <Route path="/finmate" element={<Landing />} />
        <Route path="/login" element={<Login />} />
        <Route path="/register" element={<Register />} />

        {/* === PROTECTED ROUTES (HARUS LOGIN) === */}
        <Route
          path="/dashboard"
          element={isAuthenticated ? <FinMateDashboard /> : <Navigate to="/login" />}
        />

        <Route
          path="/transactions"
          element={isAuthenticated ? <TransactionPage /> : <Navigate to="/login" />}
        />

        <Route
          path="/planner"
          element={isAuthenticated ? <Planner /> : <Navigate to="/login" />}
        />

        <Route
          path="/settings"
          element={isAuthenticated ? <Settings /> : <Navigate to="/login" />}
        />

        {/* REDIRECT FALLBACK */}
        <Route path="*" element={<Navigate to="/" />} />
      </Routes>
    </Router>
  );
}

export default App;