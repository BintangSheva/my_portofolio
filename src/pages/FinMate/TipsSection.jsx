import React from "react";

const FINANCIAL_TIPS = [
  {
    icon: "💡",
    title: "Aturan 50/30/20",
    text: "Alokasikan 50% pemasukan untuk kebutuhan pokok, 30% untuk keinginan, dan 20% untuk tabungan atau dana darurat.",
    theme: "bg-green-50 border-green-500 text-green-800",
  },
  {
    icon: "📝",
    title: "Catat Pengeluaran Harian",
    text: "Mencatat transaksi kecil seperti kopi atau ongkir membantu kamu melihat kebocoran anggaran bulanan dengan lebih jelas.",
    theme: "bg-blue-50 border-blue-500 text-blue-800",
  },
  {
    icon: "🛡️",
    title: "Prioritaskan Dana Darurat",
    text: "Sisihkan dana tabungan di awal bulan sebelum mulai berbelanja agar target keuanganmu tetap terjaga.",
    theme: "bg-yellow-50 border-yellow-500 text-yellow-800",
  },
];

const TipsSection = () => {
  const tip = FINANCIAL_TIPS[0];

  return (
    <div className={`mt-8 p-6 rounded-xl shadow-md border-l-8 transition-all duration-500 ${tip.theme}`}>
      <div className="flex items-start gap-4">
        <div className="text-4xl">{tip.icon}</div>
        <div>
          <h3 className="text-xl font-bold">{tip.title}</h3>
          <p className="text-gray-700 mt-2 text-lg">{tip.text}</p>
        </div>
      </div>
    </div>
  );
};

export default TipsSection;