import React from 'react';
import { Link } from 'react-router-dom';
import './Landing.css'; // JANGAN LUPA IMPORT CSS NYA

const Landing = () => {
  return (
    <div className="landing-container">
      
      {/* HERO SECTION (Bagian Atas Hijau) */}
      <main className="landing-hero">
        {/* Logo Sederhana di atas */}
        <div className="brand-logo">

          <span>FinMate*</span>
        </div>

        {/* Headline Utama */}
        <h1 className="hero-title">
          Asisten keuangan pribadi <br/> yang simpel & terarah.
        </h1>

        {/* Subtitle */}
        <p className="hero-subtitle">
          Catat pemasukan dan pengeluaranmu secara real-time, pantau rasio tabungan, dan wujudkan target finansialmu dengan lebih teratur.
        </p>

        {/* Tombol CTA */}
        <div className="cta-container">
          <Link to="/register" className="btn-primary">
            Daftar Sekarang
          </Link>
          <Link to="/login" className="btn-outline">
            Sudah Punya Akun?
          </Link>
        </div>
      </main>

      {/* FOOTER (Bagian Bawah Putih) */}
      <footer className="landing-footer">
        <p>© 2025 FinMate Project. Built with MERN Stack. Designed for Financial Freedom.</p>
      </footer>

    </div>
  );
};

export default Landing;