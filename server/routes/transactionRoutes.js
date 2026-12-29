import express from "express";
import { getTransaction, createTransaction, deleteTransaction, updateTransaction } from "../controllers/transactionController.js";
import { verifyToken } from "../middleware/authMiddleware.js"; // 1. Impor middleware pengaman

const router = express.Router();

// 2. Pasang verifyToken di setiap endpoint transaksi
router.get("/", verifyToken, getTransaction);
router.post("/", verifyToken, createTransaction);
router.delete("/:id", verifyToken, deleteTransaction);
router.put("/:id", verifyToken, updateTransaction);

export default router;