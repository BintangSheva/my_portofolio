import mongoose from "mongoose";

const GoalHistorySchema = new mongoose.Schema(
  {
    amount: { type: Number, required: true, min: 0.01 },
    date: { type: Date, default: Date.now },
  },
  { _id: false }
);

const GoalSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
      index: true,
    },
    title: { type: String, required: true, trim: true, maxlength: 120 },
    targetAmount: { type: Number, required: true, min: 1 },
    currentAmount: { type: Number, default: 0, min: 0 },
    deadline: { type: String, trim: true, default: "" },
    category: {
      type: String,
      enum: ["lifestyle", "emergency", "future"],
      default: "lifestyle",
    },
    color: { type: String, trim: true, default: "" },
    icon: { type: String, trim: true, default: "" },
    history: { type: [GoalHistorySchema], default: [] },
  },
  { timestamps: true }
);

export default mongoose.model("Goal", GoalSchema);
