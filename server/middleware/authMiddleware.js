import jwt from "jsonwebtoken";

export const verifyToken = (req, res, next) => {
  const header = req.headers.authorization || "";
  const token = header.startsWith("Bearer ") ? header.slice(7).trim() : "";

  if (!token) {
    return res.status(401).json({ message: "Token tidak ada" });
  }

  const secret = process.env.JWT_SECRET;
  if (!secret) {
    return res.status(500).json({ message: "Konfigurasi JWT_SECRET belum tersedia" });
  }

  try {
    const decoded = jwt.verify(token, secret);
    const rawUserId = decoded?.id ?? decoded?._id ?? decoded?.userId ?? decoded?.sub;
    const userId = rawUserId !== undefined && rawUserId !== null ? String(rawUserId).trim() : "";

    if (!userId) {
      return res.status(401).json({ message: "Token tidak valid" });
    }

    req.user = {
      ...decoded,
      id: userId,
      _id: userId,
      userId,
    };
    next();
  } catch (e) {
    return res.status(401).json({ message: "Token tidak valid" });
  }
};