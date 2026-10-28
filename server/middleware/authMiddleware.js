import jwt from "jsonwebtoken";

export const verifyToken = (req, res, next) => {
  const header = req.headers.authorization || "";
  const token = header.startsWith("Bearer ") ? header.slice(7) : null;

  if (!token) {
    return res.status(401).json({ message: "Token tidak ada" });
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET || "rahasia_negara");
    req.user = decoded;
    next();
  } catch (e) {
    return res.status(401).json({ message: "Token tidak valid" });
  }
};