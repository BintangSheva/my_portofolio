import express from "express";
import { analyzeFinancialProfile } from "../controllers/MLController.js";
import { verifyToken } from "../middleware/authMiddleware.js";

const router = express.Router();

router.post("/analyze", verifyToken, analyzeFinancialProfile);

export default router;