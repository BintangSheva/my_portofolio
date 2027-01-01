import Transaction from "../models/Transaction.js";
import mongoose from "mongoose";

const ALLOWED_FIELDS = ["name", "amount", "date", "type", "category"];
const ALLOWED_TYPES = ["income", "expense"];

const getAuthUserId = (req) => {
  const rawId = req.user?.id ?? req.user?._id ?? req.user?.userId;
  if (!rawId) return null;
  const id = String(rawId).trim();
  return mongoose.isValidObjectId(id) ? id : null;
};

const validateTransactionFields = (input, { requireAll = false } = {}) => {
  const sanitized = {};

  if (requireAll || Object.prototype.hasOwnProperty.call(input, "name")) {
    const name = typeof input.name === "string" ? input.name.trim() : "";
    if (!name) {
      return { error: "Nama transaksi wajib diisi" };
    }
    sanitized.name = name;
  }

  if (requireAll || Object.prototype.hasOwnProperty.call(input, "amount")) {
    const amount = Number(input.amount);
    if (!Number.isFinite(amount) || amount <= 0) {
      return { error: "Nominal transaksi harus berupa angka lebih dari 0" };
    }
    sanitized.amount = amount;
  }

  if (requireAll || Object.prototype.hasOwnProperty.call(input, "date")) {
    const parsedDate = new Date(input.date);
    if (!input.date || Number.isNaN(parsedDate.getTime())) {
      return { error: "Tanggal transaksi tidak valid" };
    }
    sanitized.date = parsedDate;
  }

  if (requireAll || Object.prototype.hasOwnProperty.call(input, "type")) {
    if (!ALLOWED_TYPES.includes(input.type)) {
      return { error: "Tipe transaksi harus 'income' atau 'expense'" };
    }
    sanitized.type = input.type;
  }

  if (Object.prototype.hasOwnProperty.call(input, "category") && input.category !== undefined) {
    if (typeof input.category !== "string") {
      return { error: "Kategori transaksi tidak valid" };
    }
    sanitized.category = input.category.trim() || "Lainnya";
  }

  return { data: sanitized };
};

// ==========================================
// 1. AMBIL DATA (GET)
// ==========================================
export const getTransaction = async (req, res) => {
  try {
    const authUserId = getAuthUserId(req);
    if (!authUserId) {
      return res.status(401).json({ message: "Unauthorized" });
    }

    const transactions = await Transaction.find({ userId: authUserId }).sort({ date: -1 });
    res.status(200).json(transactions);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// ==========================================
// 2. TAMBAH DATA (POST)
// ==========================================
export const createTransaction = async (req, res) => {
  try {
    const authUserId = getAuthUserId(req);
    if (!authUserId) {
      return res.status(401).json({ message: "Unauthorized" });
    }

    const body = req.body && typeof req.body === "object" ? req.body : {};
    const { data, error } = validateTransactionFields(body, { requireAll: true });
    if (error) {
      return res.status(400).json({ message: error });
    }

    const newTransaction = new Transaction({ ...data, userId: authUserId });
    await newTransaction.save();
    res.status(201).json(newTransaction);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

// ==========================================
// 3. HAPUS DATA (DELETE)
// ==========================================
export const deleteTransaction = async (req, res) => {
  try {
    const authUserId = getAuthUserId(req);
    if (!authUserId) {
      return res.status(401).json({ message: "Unauthorized" });
    }

    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "ID transaksi tidak valid" });
    }

    const transaction = await Transaction.findById(id);
    if (!transaction) {
      return res.status(404).json({ message: "Transaksi tidak ditemukan" });
    }

    if (transaction.userId.toString() !== authUserId) {
      return res.status(403).json({ message: "Akses ditolak" });
    }

    await Transaction.deleteOne({ _id: transaction._id, userId: authUserId });
    res.status(200).json({ message: "Transaction deleted successfully" });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// ==========================================
// 4. UPDATE DATA (EDIT)
// ==========================================
export const updateTransaction = async (req, res) => {
  try {
    const authUserId = getAuthUserId(req);
    if (!authUserId) {
      return res.status(401).json({ message: "Unauthorized" });
    }

    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "ID transaksi tidak valid" });
    }

    const transaction = await Transaction.findById(id);
    if (!transaction) {
      return res.status(404).json({ message: "Transaksi tidak ditemukan" });
    }

    if (transaction.userId.toString() !== authUserId) {
      return res.status(403).json({ message: "Akses ditolak" });
    }

    const body = req.body && typeof req.body === "object" ? req.body : {};
    const filtered = {};
    for (const field of ALLOWED_FIELDS) {
      if (Object.prototype.hasOwnProperty.call(body, field) && body[field] !== undefined) {
        filtered[field] = body[field];
      }
    }

    if (Object.keys(filtered).length === 0) {
      return res.status(400).json({ message: "Tidak ada field valid untuk diperbarui" });
    }

    const { data: updates, error } = validateTransactionFields(filtered);
    if (error) {
      return res.status(400).json({ message: error });
    }

    const updatedTransaction = await Transaction.findOneAndUpdate(
      { _id: transaction._id, userId: authUserId },
      { $set: updates },
      { new: true, runValidators: true }
    );

    if (!updatedTransaction) {
      return res.status(404).json({ message: "Transaksi tidak ditemukan" });
    }

    res.status(200).json(updatedTransaction);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};