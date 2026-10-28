import express from "express";
import { getDashboardData } from "../controllers/dashboardController.js";
import { verifyToken } from "../middleware/authMiddleware.js"; // 👈 1. Impor middleware pengaman

const router = express.Router();

// simple path
router.get("/", verifyToken, getDashboardData); // 👈 2. Sisipkan verifyToken di sini

export default router;