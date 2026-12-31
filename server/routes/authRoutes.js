import express from "express";
import { login, register, getUserProfile, updateUser, resetUserData } from "../controllers/authController.js";
import { verifyToken } from "../middleware/authMiddleware.js";

const router = express.Router();

router.post("/register", register);
router.post("/login", login);
router.get("/profile/:id", verifyToken, getUserProfile);
router.put("/profile/:id", verifyToken, updateUser);      // Buat Edit Nama
router.delete("/reset/:id", verifyToken, resetUserData);  // Buat Reset Data

export default router;