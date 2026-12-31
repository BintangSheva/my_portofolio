import Transaction from "../models/Transaction.js";
import mongoose from "mongoose";

const ALLOWED_FIELDS = ["name", "amount", "date", "type", "category"];

const getAuthUserId = (req) => {
  const rawId = req.user?.id ?? req.user?._id ?? req.user?.userId;
  if (!rawId) return null;
  const id = String(rawId).trim();
  return mongoose.isValidObjectId(id) ? id : null;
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
    const transactionData = { userId: authUserId };
    for (const field of ALLOWED_FIELDS) {
      if (Object.prototype.hasOwnProperty.call(body, field) && body[field] !== undefined) {
        transactionData[field] = body[field];
      }
    }

    const newTransaction = new Transaction(transactionData);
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
    const updates = {};
    for (const field of ALLOWED_FIELDS) {
      if (Object.prototype.hasOwnProperty.call(body, field) && body[field] !== undefined) {
        updates[field] = body[field];
      }
    }

    if (Object.keys(updates).length === 0) {
      return res.status(400).json({ message: "Tidak ada field valid untuk diperbarui" });
    }

    const updatedTransaction = await Transaction.findByIdAndUpdate(
      transaction._id,
      { $set: updates },
      { new: true, runValidators: true }
    );

    res.status(200).json(updatedTransaction);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};