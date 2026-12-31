import React, { useState, useEffect, useCallback } from "react";
import { useNavigate } from "react-router-dom";
import Sidebar from "./Sidebar";
import "./Planner.css"; // Pastikan import CSS ini ada!

const Planner = () => {
  const [goals, setGoals] = useState([]);
  const [loading, setLoading] = useState(true);
  
  // State Form Input
  const [newGoal, setNewGoal] = useState({ title: "", targetAmount: "", category: "lifestyle" });
  const [isAdding, setIsAdding] = useState(false);
  
  // State Modal (Pop Up)
  const [strategyModal, setStrategyModal] = useState(null);

  const navigate = useNavigate();

  const redirectToLogin = useCallback(() => {
    localStorage.removeItem("token");
    localStorage.removeItem("userId");
    localStorage.removeItem("activeUser");
    navigate("/login", { replace: true });
  }, [navigate]);

  const handleHttpError = useCallback(async (res, fallbackMessage) => {
    let message = fallbackMessage;
    try {
      const errData = await res.json();
      if (errData?.message) message = errData.message;
    } catch (parseErr) {
      console.error("Gagal membaca respons error:", parseErr);
    }

    if (res.status === 401) {
      redirectToLogin();
      return;
    }
    if (res.status === 403) {
      alert(message || "Akses ditolak.");
      return;
    }
    if (res.status === 404) {
      alert(message || "Target tidak ditemukan.");
      return;
    }
    alert(message);
  }, [redirectToLogin]);

  // === FETCH DATA ===
  const fetchData = useCallback(async () => {
    const token = localStorage.getItem("token");
    if (!token) {
      setLoading(false);
      redirectToLogin();
      return;
    }

    try {
      const resGoals = await fetch("http://localhost:5000/api/goals", {
        headers: { Authorization: `Bearer ${token}` },
      });

      if (!resGoals.ok) {
        await handleHttpError(resGoals, "Gagal memuat data target.");
        return;
      }

      const dataGoals = await resGoals.json();
      setGoals(dataGoals);
    } catch (err) {
      console.error("Gagal memuat goals:", err);
    } finally {
      setLoading(false);
    }
  }, [redirectToLogin, handleHttpError]);

  useEffect(() => {
    fetchData();
  }, [fetchData]);

  // === OTAK STRATEGI (LOGIKA) ===
  const handleStrategy = (goal) => {
    const gap = goal.targetAmount - goal.currentAmount;
    const progressRatio = goal.targetAmount > 0 ? goal.currentAmount / goal.targetAmount : 0;
    
    if (gap <= 0) {
        setStrategyModal({
            title: "Target Lunas! 🎉",
            icon: "🏆",
            advice: "Hebat! Target ini sudah tercapai. Kamu bisa hapus kartu ini dan bikin mimpi baru.",
            instrument: "Tabungan / Cash",
            daily: 0,
            goalName: goal.title
        });
        return;
    }

    const dailySave = Math.round(gap / 30); 
    const category = goal.category || "lifestyle"; 

    let strategyTitle = "";
    let icon = "";
    let advice = "";
    let instrument = "";

    // LOGIKA MATRIX BERDASARKAN KATEGORI & PROGRES TABUNGAN
    if (category === "lifestyle") {
        strategyTitle = "The Latte Factor";
        icon = "☕";
        if (progressRatio < 0.3) {
            advice = `☕ Progres masih awal. Kurangi 1 pengeluaran jajan/kopi harian dan alihkan langsung ke pos target ini!`;
            instrument = "Bank Jago / Seabank (Pocket)";
        } else {
            advice = `✅ Progres sudah berjalan baik! Pakai aturan 50/30/20 dan sisihkan dari pos 'Keinginan' (30%) kamu.`;
            instrument = "Reksadana Pasar Uang";
        }
    } 
    else if (category === "emergency") {
        strategyTitle = "Liquidity First";
        icon = "🛡️";
        if (progressRatio < 0.5) {
            advice = `🚨 PRIORITAS UTAMA! Fokus penuhi dana darurat secara bertahap sebelum menambah pengeluaran non-esensial.`;
            instrument = "Emas Digital / Tabungan Terpisah";
        } else {
            advice = `🛡️ Dana daruratmu sudah mulai kuat. Simpan di instrumen yang mudah dicairkan namun tetap berbunga.`;
            instrument = "Reksadana Pasar Uang / Pendapatan Tetap";
        }
    }
    else if (category === "future") {
        strategyTitle = "Compound Interest";
        icon = "📈";
        if (progressRatio >= 0.5) {
            advice = `💎 Progres jangka panjangmu solid! Manfaatkan horizon waktu panjang untuk efek bunga berbunga.`;
            instrument = "Saham Bluechip / Reksadana Indeks";
        } else {
            advice = `🌱 Gunakan metode setor rutin tiap gajian agar target masa depan terkumpul konsisten tanpa terasa berat.`;
            instrument = "Obligasi Negara (ORI/SBR)";
        }
    }

    // Buka Modal
    setStrategyModal({
        title: strategyTitle,
        icon: icon,
        advice: advice,
        instrument: instrument,
        daily: dailySave,
        goalName: goal.title
    });
  };

  // CRUD Functions
  const handleAddGoal = async (e) => {
    e.preventDefault();
    const token = localStorage.getItem("token");
    if (!token) {
      redirectToLogin();
      return;
    }

    try {
      const res = await fetch("http://localhost:5000/api/goals", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${token}`,
        },
        body: JSON.stringify({
          title: newGoal.title,
          targetAmount: Number(newGoal.targetAmount),
          category: newGoal.category,
        }),
      });
      if (!res.ok) {
        await handleHttpError(res, "Gagal menambahkan target.");
        return;
      }
      fetchData();
      setIsAdding(false);
      setNewGoal({ title: "", targetAmount: "", category: "lifestyle" });
    } catch (err) {
      console.error("Gagal menambahkan goal:", err);
      alert("Gagal terhubung ke server.");
    }
  };

  const handleDelete = async (id) => {
    if (!window.confirm("Hapus target ini?")) return;
    const token = localStorage.getItem("token");
    if (!token) {
      redirectToLogin();
      return;
    }

    try {
      const res = await fetch(`http://localhost:5000/api/goals/${id}`, {
        method: "DELETE",
        headers: { Authorization: `Bearer ${token}` },
      });
      if (!res.ok) {
        await handleHttpError(res, "Gagal menghapus target.");
        return;
      }
      fetchData();
    } catch (err) {
      console.error("Gagal menghapus goal:", err);
      alert("Gagal terhubung ke server.");
    }
  };

  const handleAddMoney = async (goal) => {
    const amount = prompt(`Tabung berapa untuk '${goal.title}'?`);
    if (!amount) return;
    const parsedAmount = Number(amount);
    if (!Number.isFinite(parsedAmount) || parsedAmount < 0.01) {
      alert("Nominal tabungan tidak valid.");
      return;
    }

    const token = localStorage.getItem("token");
    if (!token) {
      redirectToLogin();
      return;
    }

    try {
      const res = await fetch(`http://localhost:5000/api/goals/${goal._id}`, {
        method: "PUT",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${token}`,
        },
        body: JSON.stringify({ addAmount: parsedAmount }),
      });
      if (!res.ok) {
        await handleHttpError(res, "Gagal menambah tabungan.");
        return;
      }
      fetchData();
    } catch (err) {
      console.error("Gagal menambah tabungan:", err);
      alert("Gagal terhubung ke server.");
    }
  };

  const formatRupiah = (num) => "Rp " + Number(num).toLocaleString("id-ID");

  return (
    <div className="planner-page">
      <Sidebar />
      <div className="planner-container">
        
        {/* HEADER */}
        <div className="planner-header">
          <div>
            <h1 className="page-title">Financial Dreams 🚀</h1>
            <p className="page-subtitle">Pilih kategori, atur strategi, wujudkan mimpi.</p>
          </div>
          <button className="btn-add-goal" onClick={() => setIsAdding(!isAdding)}>
            {isAdding ? "Batal ❌" : "+ Target Baru"}
          </button>
        </div>

        {/* FORM TAMBAH */}
        {isAdding && (
          <div style={{background:'white', padding:'25px', borderRadius:'15px', marginBottom:'30px', boxShadow:'0 4px 6px rgba(0,0,0,0.05)'}}>
            <form onSubmit={handleAddGoal} style={{display:'grid', gap:'15px'}}>
                <div style={{display:'flex', gap:'15px'}}>
                    <input type="text" placeholder="Nama Target" value={newGoal.title} onChange={e => setNewGoal({...newGoal, title: e.target.value})} required style={{flex:2, padding:'12px', borderRadius:'10px', border:'1px solid #ddd'}}/>
                    <input type="number" placeholder="Butuh Rp?" value={newGoal.targetAmount} onChange={e => setNewGoal({...newGoal, targetAmount: e.target.value})} required style={{flex:1, padding:'12px', borderRadius:'10px', border:'1px solid #ddd'}}/>
                </div>
                <div style={{display:'flex', gap:'15px', alignItems:'center'}}>
                    <select value={newGoal.category} onChange={e => setNewGoal({...newGoal, category: e.target.value})} style={{flex:1, padding:'12px', borderRadius:'10px', border:'1px solid #ddd', background:'#f9fafb'}}>
                        <option value="lifestyle">🏍️ Lifestyle / Barang Impian</option>
                        <option value="emergency">🛡️ Dana Darurat / Keamanan</option>
                        <option value="future">👴 Masa Depan / Investasi</option>
                    </select>
                </div>
                <button type="submit" style={{padding:'15px', background:'#2d6a4f', color:'white', border:'none', borderRadius:'12px', fontWeight:'bold', cursor:'pointer'}}>Simpan Target ✨</button>
            </form>
          </div>
        )}

        {/* LIST GOALS (GRID KARTU) */}
        {loading ? <p>Loading...</p> : (
            <div className="goals-grid">
                {goals.map((goal) => {
                    const percent = Math.min(100, Math.round((goal.currentAmount / goal.targetAmount) * 100)) || 0;
                    let catColor = goal.category === 'emergency' ? "#ef4444" : goal.category === 'future' ? "#8b5cf6" : "#3b82f6";
                    return (
                        <div key={goal._id} className="goal-card">
                            <div className="card-top">
                                <span style={{fontSize:'0.75rem', background: catColor, color:'white', padding:'4px 10px', borderRadius:'20px', fontWeight:'bold'}}>
                                    {goal.category?.toUpperCase() || "LIFESTYLE"}
                                </span>
                                <button onClick={() => handleDelete(goal._id)} className="btn-icon">🗑️</button>
                            </div>
                            
                            <h3 className="goal-title">{goal.title}</h3>
                            <div className="money-info">
                                <div className="current-money">{formatRupiah(goal.currentAmount)}</div>
                                <div className="target-money">dari {formatRupiah(goal.targetAmount)}</div>
                            </div>

                            <div className="progress-container">
                                <div className="progress-bar-bg">
                                    <div className="progress-bar-fill" style={{ width: `${percent}%`, backgroundColor: percent >= 100 ? '#10b981' : catColor }}></div>
                                </div>
                                <span className="progress-text">{percent}% Terkumpul</span>
                            </div>

                            <div className="card-actions">
                                <button onClick={() => handleStrategy(goal)} className="btn-secondary">
                                    💡 Strategi
                                </button>
                                <button onClick={() => handleAddMoney(goal)} className="btn-primary-small">
                                    💰 Tabung
                                </button>
                            </div>
                        </div>
                    )
                })}
            </div>
        )}

        {/* === MODAL POP-UP (YANG BARU) === */}
        {strategyModal && (
            <div className="modal-overlay" onClick={() => setStrategyModal(null)}>
                <div className="modal-content" onClick={(e) => e.stopPropagation()}>
                    <span className="modal-icon">{strategyModal.icon}</span>
                    <span className="strategy-badge">{strategyModal.title}</span>
                    
                    <h2 className="modal-title">Analisa: {strategyModal.goalName}</h2>
                    
                    <p className="modal-body">"{strategyModal.advice}"</p>

                    <div className="recommendation-grid">
                        <div className="rec-box" style={{borderLeftColor: '#3b82f6'}}>
                            <span className="rec-label">💰 Wajib Nabung</span>
                            <span className="rec-val" style={{color: '#2563eb'}}>{formatRupiah(strategyModal.daily)}/hari</span>
                        </div>
                        <div className="rec-box" style={{borderLeftColor: '#10b981'}}>
                            <span className="rec-label">📈 Rekomendasi</span>
                            <span className="rec-val" style={{color: '#059669', fontSize:'0.9rem'}}>{strategyModal.instrument}</span>
                        </div>
                    </div>

                    <button className="btn-close" onClick={() => setStrategyModal(null)}>
                        Siap, Mengerti! 🫡
                    </button>
                </div>
            </div>
        )}

      </div>
    </div>
  );
};

export default Planner;