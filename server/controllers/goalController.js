import mongoose from "mongoose";
import Goal from "../models/Goal.js";

const ALLOWED_UPDATE_FIELDS = [
  "title",
  "targetAmount",
  "currentAmount",
  "deadline",
  "category",
  "color",
  "icon",
];

const getAuthUserId = (req) => {
  const rawId = req.user?.id ?? req.user?._id ?? req.user?.userId;
  if (!rawId) return null;
  const id = String(rawId).trim();
  return mongoose.isValidObjectId(id) ? id : null;
};

// 1. AMBIL SEMUA MIMPI (Get)
export const getGoals = async (req, res) => {
  try {
    const authUserId = getAuthUserId(req);
    if (!authUserId) {
      return res.status(401).json({ message: "Unauthorized" });
    }

    const goals = await Goal.find({ userId: authUserId });
    res.status(200).json(goals);
  } catch (error) {
    console.error("❌ ERROR di getGoals:", error);
    res.status(500).json({ message: error.message });
  }
};

// 2. BUAT MIMPI BARU (Create)
export const createGoal = async (req, res) => {
  try {
    const authUserId = getAuthUserId(req);
    if (!authUserId) {
      return res.status(401).json({ message: "Unauthorized" });
    }

    const body = req.body && typeof req.body === "object" ? req.body : {};
    const { title, targetAmount, deadline, category, color, icon } = body;

    const goalData = {
      userId: authUserId,
      title,
      targetAmount,
      currentAmount: 0,
    };

    if (deadline !== undefined) goalData.deadline = deadline;
    if (category !== undefined) goalData.category = category;
    if (color !== undefined) goalData.color = color;
    if (icon !== undefined) goalData.icon = icon;

    const newGoal = new Goal(goalData);
    const savedGoal = await newGoal.save();

    res.status(201).json(savedGoal);
  } catch (error) {
    console.error("❌ ERROR di createGoal:", error);
    res.status(400).json({ message: error.message });
  }
};

// 3. UPDATE / NABUNG (Put)
export const updateGoal = async (req, res) => {
  try {
    const authUserId = getAuthUserId(req);
    if (!authUserId) {
      return res.status(401).json({ message: "Unauthorized" });
    }

    if (!mongoose.isValidObjectId(req.params.id)) {
      return res.status(400).json({ message: "ID goal tidak valid" });
    }

    const goal = await Goal.findById(req.params.id);
    if (!goal) {
      return res.status(404).json({ message: "Goal tidak ditemukan" });
    }

    if (goal.userId.toString() !== authUserId) {
      return res.status(403).json({ message: "Akses ditolak" });
    }

    const body = req.body && typeof req.body === "object" ? req.body : {};
    const { addAmount } = body;

    // kalau cuma update data biasa (tanpa nabung), gunakan allowlist field
    if (addAmount === undefined) {
      const updates = {};
      for (const field of ALLOWED_UPDATE_FIELDS) {
        if (Object.prototype.hasOwnProperty.call(body, field) && body[field] !== undefined) {
          updates[field] = body[field];
        }
      }

      if (Object.keys(updates).length === 0) {
        return res.status(400).json({ message: "Tidak ada field valid untuk diperbarui" });
      }

      const updated = await Goal.findOneAndUpdate(
        { _id: goal._id, userId: authUserId },
        { $set: updates },
        { new: true, runValidators: true }
      );
      if (!updated) {
        return res.status(404).json({ message: "Goal tidak ditemukan" });
      }
      return res.status(200).json(updated);
    }

    // kalau ada addAmount, berarti lagi nabung
    const parsedAddAmount = Number(addAmount);
    if (!Number.isFinite(parsedAddAmount) || parsedAddAmount < 0.01) {
      return res.status(400).json({ message: "Nominal tabungan tidak valid" });
    }

    goal.currentAmount = Number(goal.currentAmount) + parsedAddAmount;
    goal.history.push({
      amount: parsedAddAmount,
      date: new Date(),
    });
    await goal.save();

    res.status(200).json(goal);
  } catch (error) {
    console.error("❌ ERROR di updateGoal:", error);
    res.status(400).json({ message: error.message });
  }
};

// 4. HAPUS MIMPI (Delete)
export const deleteGoal = async (req, res) => {
  try {
    const authUserId = getAuthUserId(req);
    if (!authUserId) {
      return res.status(401).json({ message: "Unauthorized" });
    }

    if (!mongoose.isValidObjectId(req.params.id)) {
      return res.status(400).json({ message: "ID goal tidak valid" });
    }

    const goal = await Goal.findById(req.params.id);
    if (!goal) {
      return res.status(404).json({ message: "Goal tidak ditemukan" });
    }

    if (goal.userId.toString() !== authUserId) {
      return res.status(403).json({ message: "Akses ditolak" });
    }

    await Goal.deleteOne({ _id: goal._id, userId: authUserId });
    res.status(200).json({ message: "Goal deleted successfully" });
  } catch (error) {
    console.error("❌ ERROR di deleteGoal:", error);
    res.status(500).json({ message: error.message });
  }
};