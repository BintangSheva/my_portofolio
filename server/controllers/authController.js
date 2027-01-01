import mongoose from "mongoose";
import User from "../models/User.js";
import Transaction from "../models/Transaction.js";
import Goal from "../models/Goal.js";
import jwt from "jsonwebtoken";
import bcrypt from "bcrypt"; // Pastikan udah npm install bcrypt

const getAuthUserId = (req) => {
  const rawId = req.user?.id ?? req.user?._id ?? req.user?.userId;
  if (!rawId) return null;
  const id = String(rawId).trim();
  return mongoose.isValidObjectId(id) ? id : null;
};

// === 1. REGISTER (DAFTAR BARU) ===
export const register = async (req, res) => {
  try {
    const body = req.body && typeof req.body === "object" ? req.body : {};
    const name = typeof body.name === "string" ? body.name.trim() : "";
    const email = typeof body.email === "string" ? body.email.trim() : "";
    const password = typeof body.password === "string" ? body.password : "";

    if (!name || !email || !password) {
      return res.status(400).json({ message: "Nama, email, dan password wajib diisi." });
    }

    // Cek apakah email udah ada?
    const existingUser = await User.findOne({ email });
    if (existingUser) return res.status(400).json({ message: "Email yang anda masukkan sudah terdaftar." });

    // Enkripsi Password
    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(password, salt);

    // Buat User Baru
    const newUser = new User({
      name,
      email,
      password: hashedPassword,
    });

    const savedUser = await newUser.save();
    const { password: _password, ...safeUser } = savedUser._doc;
    res.status(201).json(safeUser);

  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

// === 2. LOGIN (MASUK) ===
export const login = async (req, res) => {
  try {
    const body = req.body && typeof req.body === "object" ? req.body : {};
    const email = typeof body.email === "string" ? body.email.trim() : "";
    const password = typeof body.password === "string" ? body.password : "";

    if (!email || !password) {
      return res.status(400).json({ message: "Email dan password wajib diisi." });
    }

    // Cari user berdasarkan email
    const user = await User.findOne({ email });
    if (!user) return res.status(400).json({ message: "User tidak ditemukan." });

    // Cek Password
    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) return res.status(400).json({ message: "Password salah!" });

    const secret = process.env.JWT_SECRET;
    if (!secret) {
      return res.status(500).json({ message: "Konfigurasi JWT_SECRET belum tersedia" });
    }

    // Bikin Token (KTP Digital)
    const token = jwt.sign({ id: user._id.toString() }, secret, { expiresIn: "30d" });
    const { password: _password, ...userData } = user._doc;

    // Kirim data user (tanpa password) & token ke frontend
    res.status(200).json({ token, user: userData });

  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

// === 3. GET USER PROFILE (AMBIL DATA USER) ===
export const getUserProfile = async (req, res) => {
  try {
    const authUserId = getAuthUserId(req);
    if (!authUserId) {
      return res.status(401).json({ message: "Unauthorized" });
    }

    const { id } = req.params;
    if (!mongoose.isValidObjectId(id)) {
      return res.status(400).json({ message: "ID user tidak valid" });
    }

    if (authUserId !== id) {
      return res.status(403).json({ message: "Akses ditolak" });
    }

    const user = await User.findById(id).select("-password");
    if (!user) return res.status(404).json({ message: "User tidak ditemukan" });

    res.status(200).json(user);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// === 4. UPDATE USER (GANTI NAMA) ===
export const updateUser = async (req, res) => {
  try {
    const authUserId = getAuthUserId(req);
    if (!authUserId) {
      return res.status(401).json({ message: "Unauthorized" });
    }

    const { id } = req.params;
    if (!mongoose.isValidObjectId(id)) {
      return res.status(400).json({ message: "ID user tidak valid" });
    }

    if (authUserId !== id) {
      return res.status(403).json({ message: "Akses ditolak" });
    }

    const body = req.body && typeof req.body === "object" ? req.body : {};
    const name = typeof body.name === "string" ? body.name.trim() : "";
    if (!name) {
      return res.status(400).json({ message: "Nama wajib diisi" });
    }

    // Update hanya nama, jangan kembalikan password
    const user = await User.findByIdAndUpdate(
      id,
      { $set: { name } },
      { new: true, runValidators: true }
    ).select("-password");

    if (!user) {
      return res.status(404).json({ message: "User tidak ditemukan" });
    }

    res.status(200).json(user);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// === 5. RESET DATA (HAPUS TRANSAKSI & GOALS) ===
export const resetUserData = async (req, res) => {
  try {
    const authUserId = getAuthUserId(req);
    if (!authUserId) {
      return res.status(401).json({ message: "Unauthorized" });
    }

    const { id } = req.params;
    if (!mongoose.isValidObjectId(id)) {
      return res.status(400).json({ message: "ID user tidak valid" });
    }

    if (authUserId !== id) {
      return res.status(403).json({ message: "Akses ditolak" });
    }

    const userExists = await User.exists({ _id: id });
    if (!userExists) {
      return res.status(404).json({ message: "User tidak ditemukan" });
    }

    // Hapus semua transaksi & goals milik user ini
    await Transaction.deleteMany({ userId: authUserId });
    await Goal.deleteMany({ userId: authUserId });

    res.status(200).json({ message: "Data berhasil di-reset bersih! ✨" });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};