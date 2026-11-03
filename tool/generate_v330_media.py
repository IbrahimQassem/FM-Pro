#!/usr/bin/env python3
"""
HudHud FM v3.3.0 — Master Promotional Media & Poster Suite Generator
Uses the official original mascot (assets/images/mascot/mascot_onboarding.webp),
official logo (assets/images/branding/logo.png), and app theme tokens.
Renders razor-sharp pixel-perfect assets via headless Chrome.
"""

import os
import subprocess
import tempfile
from pathlib import Path

PROJECT_ROOT = Path("/Users/iq/AndroidStudioProjects/acceleration/hudhud_fm")
MEDIA_DIR = PROJECT_ROOT / "docs" / "releases" / "v3.3.0" / "media"
CHROME_BIN = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

MASCOT_PATH = f"file://{PROJECT_ROOT}/assets/images/mascot/mascot_onboarding.webp"
LOGO_PATH = f"file://{PROJECT_ROOT}/assets/images/branding/logo.png"
CIRCLE_LOGO_PATH = f"file://{PROJECT_ROOT}/assets/images/branding/app_logo_circle.png"
STATION_PLACEHOLDER = f"file://{PROJECT_ROOT}/assets/images/branding/mascot_radio_placeholder.webp"

# Shared CSS styles
SHARED_HEAD = """
<meta charset="UTF-8">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Cairo:wght@400;600;700;800;900&family=Outfit:wght@500;600;700&display=swap" rel="stylesheet">
<style>
  :root {
    --hudhud-primary: #8E3E63;
    --hudhud-hero-start: #8B2648;
    --hudhud-hero-end: #451222;
    --hudhud-gold: #D4AF37;
    --hudhud-gold-glow: #F5D77F;
    --hudhud-green: #1A8F5A;
    --hudhud-green-glow: #34D399;
    --hudhud-cyan: #00E5FF;
    --bg-dark: #140F12;
    --bg-card: rgba(30, 23, 28, 0.75);
    --border-glass: rgba(255, 255, 255, 0.12);
  }
  * { box-sizing: border-box; margin: 0; padding: 0; }
  body {
    background: var(--bg-dark);
    font-family: 'Cairo', system-ui, sans-serif;
    color: #FCF8F8;
    direction: rtl;
    overflow: hidden;
  }
  .studio-bg {
    position: absolute;
    inset: 0;
    background: radial-gradient(circle at 75% 20%, #681C35 0%, #300C18 45%, #140F12 85%);
  }
  .acoustic-mesh {
    position: absolute;
    inset: 0;
    background-image: 
      radial-gradient(circle at 50% 50%, rgba(212, 175, 55, 0.05) 1.5px, transparent 1.5px),
      linear-gradient(rgba(255, 255, 255, 0.02) 1px, transparent 1px),
      linear-gradient(90deg, rgba(255, 255, 255, 0.02) 1px, transparent 1px);
    background-size: 32px 32px, 32px 32px, 32px 32px;
    opacity: 0.6;
  }
  .ambient-glow {
    position: absolute;
    border-radius: 50%;
    filter: blur(100px);
    pointer-events: none;
  }
  .glow-crimson {
    width: 500px; height: 500px;
    background: #8B2648;
    top: -100px; right: -50px;
    opacity: 0.45;
  }
  .glow-gold {
    width: 450px; height: 450px;
    background: #D4AF37;
    bottom: -80px; left: -80px;
    opacity: 0.2;
  }
  .glow-green {
    width: 420px; height: 420px;
    background: #1A8F5A;
    bottom: 25%; right: 15%;
    opacity: 0.25;
  }
</style>
"""

def generate_poster_01_html(width=896, height=1200):
    is_square = (width == height)
    phone_scale = "0.9" if is_square else "1.0"
    mascot_size = "340px" if is_square else "440px"
    mascot_bottom = "120px" if is_square else "160px"
    mascot_left = "20px" if is_square else "25px"
    
    return f"""<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
{SHARED_HEAD}
<style>
  .poster-container {{
    width: {width}px;
    height: {height}px;
    position: relative;
    padding: {"36px 40px" if is_square else "44px 44px"};
    display: flex;
    flex-direction: column;
    justify-content: space-between;
  }}
  /* Header */
  .top-bar {{
    display: flex;
    justify-content: space-between;
    align-items: center;
    z-index: 10;
  }}
  .logo-block {{
    display: flex;
    align-items: center;
    gap: 14px;
  }}
  .logo-img {{
    width: 62px;
    height: 62px;
    border-radius: 18px;
    box-shadow: 0 10px 25px rgba(139, 38, 72, 0.5);
    border: 1px solid rgba(255, 255, 255, 0.2);
  }}
  .brand-text {{
    display: flex;
    flex-direction: column;
  }}
  .brand-title {{
    font-size: 24px;
    font-weight: 900;
    letter-spacing: -0.5px;
    color: #FFF;
  }}
  .brand-sub {{
    font-size: 13px;
    color: var(--hudhud-gold);
    font-weight: 700;
  }}
  .badge-onair {{
    display: inline-flex;
    align-items: center;
    gap: 8px;
    padding: 7px 18px;
    background: rgba(229, 57, 53, 0.18);
    border: 1px solid #E53935;
    border-radius: 999px;
    color: #FF6B6B;
    font-weight: 800;
    font-size: 13px;
    box-shadow: 0 0 20px rgba(229, 57, 53, 0.35);
  }}
  .pulse-dot {{
    width: 8px; height: 8px;
    border-radius: 50%;
    background: #E53935;
    box-shadow: 0 0 10px #FF3B30;
  }}

  /* Main Visual Stage */
  .visual-stage {{
    position: relative;
    flex: 1;
    display: flex;
    align-items: center;
    justify-content: center;
    z-index: 5;
  }}

  /* Phone Mockup */
  .phone-mockup {{
    width: 320px;
    height: {"480px" if is_square else "580px"};
    background: #1A1317;
    border-radius: 40px;
    border: 4px solid #3A222C;
    box-shadow: 0 30px 80px rgba(0, 0, 0, 0.8), 0 0 40px rgba(142, 62, 99, 0.35);
    padding: 16px;
    display: flex;
    flex-direction: column;
    justify-content: space-between;
    position: absolute;
    right: {"40px" if is_square else "50px"};
    top: {"15px" if is_square else "30px"};
    transform: rotate(-3deg) scale({phone_scale});
    z-index: 6;
  }}
  .phone-notch {{
    width: 90px;
    height: 18px;
    background: #000;
    border-radius: 10px;
    margin: 0 auto 12px;
  }}
  .phone-screen {{
    flex: 1;
    background: linear-gradient(180deg, #2A1721 0%, #150F12 100%);
    border-radius: 28px;
    padding: 20px 16px;
    display: flex;
    flex-direction: column;
    gap: 14px;
    border: 1px solid rgba(255, 255, 255, 0.08);
  }}
  .station-card {{
    background: rgba(45, 25, 35, 0.85);
    border: 1px solid rgba(255, 255, 255, 0.1);
    border-radius: 22px;
    padding: 14px;
    display: flex;
    align-items: center;
    gap: 12px;
  }}
  .station-thumb {{
    width: 52px; height: 52px;
    border-radius: 14px;
    object-fit: cover;
    box-shadow: 0 4px 12px rgba(0,0,0,0.5);
  }}
  .station-info h4 {{
    font-size: 15px; font-weight: 800; color: #FFF;
  }}
  .station-info p {{
    font-size: 12px; color: var(--hudhud-gold); font-weight: 600;
  }}
  .now-playing-box {{
    background: rgba(25, 17, 21, 0.9);
    border-radius: 22px;
    padding: 16px;
    border: 1px solid rgba(212, 175, 55, 0.25);
    text-align: center;
    display: flex;
    flex-direction: column;
    gap: 10px;
  }}
  .soundwave {{
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 5px;
    height: 38px;
  }}
  .bar {{
    width: 5px;
    border-radius: 999px;
    background: linear-gradient(180deg, var(--hudhud-gold), var(--hudhud-primary));
  }}
  .bar-1 {{ height: 16px; }}
  .bar-2 {{ height: 28px; }}
  .bar-3 {{ height: 38px; }}
  .bar-4 {{ height: 22px; }}
  .bar-5 {{ height: 34px; }}
  .bar-6 {{ height: 18px; }}
  .bar-7 {{ height: 30px; }}

  /* Feature Highlight Pill */
  .feature-chip {{
    background: rgba(26, 143, 90, 0.22);
    border: 1.5px solid var(--hudhud-green-glow);
    border-radius: 14px;
    padding: 8px 12px;
    display: flex;
    align-items: center;
    gap: 8px;
    color: #4ADE80;
    font-size: 12px;
    font-weight: 800;
    box-shadow: 0 0 20px rgba(34, 197, 94, 0.25);
  }}

  /* Original Mascot Placement */
  .mascot-container {{
    position: absolute;
    left: {mascot_left};
    bottom: {mascot_bottom};
    width: {mascot_size};
    z-index: 8;
    filter: drop-shadow(0 20px 35px rgba(0, 0, 0, 0.75)) drop-shadow(0 0 30px rgba(139, 38, 72, 0.35));
  }}
  .mascot-img {{
    width: 100%;
    height: auto;
    display: block;
  }}

  /* Floating Floating Callout Cards */
  .stat-card-1 {{
    position: absolute;
    left: 20px;
    top: {"30px" if is_square else "60px"};
    background: rgba(30, 20, 26, 0.9);
    backdrop-filter: blur(16px);
    border: 1px solid rgba(212, 175, 55, 0.4);
    border-radius: 20px;
    padding: 12px 18px;
    z-index: 9;
    box-shadow: 0 15px 35px rgba(0, 0, 0, 0.6);
  }}
  .stat-card-1 strong {{
    display: block;
    font-size: 22px;
    color: var(--hudhud-gold);
    font-weight: 900;
  }}
  .stat-card-1 span {{
    font-size: 11px;
    color: #E2D3D8;
    font-weight: 600;
  }}

  .stat-card-2 {{
    position: absolute;
    right: 25px;
    bottom: {"120px" if is_square else "170px"};
    background: rgba(20, 35, 27, 0.92);
    backdrop-filter: blur(16px);
    border: 1.5px solid #22C55E;
    border-radius: 18px;
    padding: 10px 16px;
    z-index: 9;
    box-shadow: 0 15px 35px rgba(0, 0, 0, 0.6), 0 0 25px rgba(34, 197, 94, 0.3);
  }}
  .stat-card-2 strong {{
    display: block;
    font-size: 14px;
    color: #4ADE80;
    font-weight: 800;
  }}
  .stat-card-2 span {{
    font-size: 11px;
    color: #D1FAE5;
  }}

  /* Bottom Headline Banner */
  .bottom-banner {{
    background: rgba(35, 22, 30, 0.92);
    backdrop-filter: blur(20px);
    border: 1.5px solid rgba(212, 175, 55, 0.35);
    border-radius: 24px;
    padding: {"16px 24px" if is_square else "20px 28px"};
    display: flex;
    justify-content: space-between;
    align-items: center;
    z-index: 10;
    box-shadow: 0 20px 50px rgba(0, 0, 0, 0.7);
  }}
  .headline-group h2 {{
    font-size: {"21px" if is_square else "25px"};
    font-weight: 900;
    color: #FFF;
    line-height: 1.25;
  }}
  .headline-group p {{
    font-size: {"12px" if is_square else "13px"};
    color: #E2D3D8;
    font-weight: 600;
    margin-top: 4px;
  }}
  .version-tag {{
    background: linear-gradient(135deg, var(--hudhud-hero-start), var(--hudhud-primary));
    color: #FFF;
    padding: 8px 18px;
    border-radius: 14px;
    font-size: 14px;
    font-weight: 800;
    border: 1px solid rgba(255, 255, 255, 0.2);
    box-shadow: 0 6px 16px rgba(139, 38, 72, 0.4);
    white-space: nowrap;
  }}
</style>
</head>
<body>
  <div class="poster-container">
    <div class="studio-bg"></div>
    <div class="acoustic-mesh"></div>
    <div class="ambient-glow glow-crimson"></div>
    <div class="ambient-glow glow-gold"></div>
    <div class="ambient-glow glow-green"></div>

    <!-- Header -->
    <div class="top-bar">
      <div class="logo-block">
        <img src="{CIRCLE_LOGO_PATH}" class="logo-img" alt="HudHud Logo">
        <div class="brand-text">
          <span class="brand-title">هدهد إف إم</span>
          <span class="brand-sub">إذاعات اليمن كلها .. في مكان واحد</span>
        </div>
      </div>
      <div class="badge-onair">
        <div class="pulse-dot"></div>
        <span>ON AIR • مباشر</span>
      </div>
    </div>

    <!-- Main Visual Stage -->
    <div class="visual-stage">
      <!-- Stat Card 1 -->
      <div class="stat-card-1">
        <strong>0 KB</strong>
        <span>انقطاع فوري عند الإيقاف المؤقت</span>
      </div>

      <!-- Phone Mockup with Real App UI -->
      <div class="phone-mockup">
        <div class="phone-notch"></div>
        <div class="phone-screen">
          <div class="station-card">
            <img src="{CIRCLE_LOGO_PATH}" class="station-thumb" alt="Station">
            <div class="station-info">
              <h4>إذاعة صنعاء FM</h4>
              <p>البث المباشر • 95.0 MHz</p>
            </div>
          </div>

          <div class="now-playing-box">
            <div class="soundwave">
              <div class="bar bar-1"></div>
              <div class="bar bar-2"></div>
              <div class="bar bar-3"></div>
              <div class="bar bar-4"></div>
              <div class="bar bar-5"></div>
              <div class="bar bar-6"></div>
              <div class="bar bar-7"></div>
            </div>
            <span style="font-size:12px;color:#FFF;font-weight:700;">صوت نقي • بدون انقطاع</span>
          </div>

          <div class="feature-chip">
            <span>🛡️</span>
            <span>وضع توفير البيانات: نشط</span>
          </div>
        </div>
      </div>

      <!-- Stat Card 2 -->
      <div class="stat-card-2">
        <strong>⚡ وفر حتى 70%</strong>
        <span>من استهلاك باقة الإنترنت</span>
      </div>

      <!-- The Official Mascot -->
      <div class="mascot-container">
        <img src="{MASCOT_PATH}" class="mascot-img" alt="Official Mascot">
      </div>
    </div>

    <!-- Bottom Banner -->
    <div class="bottom-banner">
      <div class="headline-group">
        <h2>استمع بلا توقف.. وبأقل استهلاك</h2>
        <p>إيقاف فوري للتدفق في الخلفية • تخزين ذكي للحلقات • صور خفيفة</p>
      </div>
      <div class="version-tag">
        v3.3.0
      </div>
    </div>
  </div>
</body>
</html>
"""

def generate_poster_02_html(width=896, height=1200):
    is_square = (width == height)
    phone_scale = "0.9" if is_square else "1.0"
    mascot_size = "340px" if is_square else "440px"
    mascot_bottom = "120px" if is_square else "160px"
    mascot_right = "20px" if is_square else "25px"

    return f"""<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
{SHARED_HEAD}
<style>
  .poster-container {{
    width: {width}px;
    height: {height}px;
    position: relative;
    padding: {"36px 40px" if is_square else "44px 44px"};
    display: flex;
    flex-direction: column;
    justify-content: space-between;
  }}
  .top-bar {{
    display: flex;
    justify-content: space-between;
    align-items: center;
    z-index: 10;
  }}
  .logo-block {{
    display: flex;
    align-items: center;
    gap: 14px;
  }}
  .logo-img {{
    width: 62px;
    height: 62px;
    border-radius: 18px;
    box-shadow: 0 10px 25px rgba(139, 38, 72, 0.5);
    border: 1px solid rgba(255, 255, 255, 0.2);
  }}
  .brand-title {{
    font-size: 24px;
    font-weight: 900;
    color: #FFF;
  }}
  .brand-sub {{
    font-size: 13px;
    color: var(--hudhud-gold);
    font-weight: 700;
  }}
  .badge-category {{
    padding: 7px 18px;
    background: rgba(212, 175, 55, 0.18);
    border: 1px solid var(--hudhud-gold);
    border-radius: 999px;
    color: var(--hudhud-gold);
    font-weight: 800;
    font-size: 13px;
  }}

  /* Visual Stage */
  .visual-stage {{
    position: relative;
    flex: 1;
    display: flex;
    align-items: center;
    justify-content: center;
    z-index: 5;
  }}

  /* Phone Mockup - Episodes List */
  .phone-mockup {{
    width: 320px;
    height: {"480px" if is_square else "580px"};
    background: #1A1317;
    border-radius: 40px;
    border: 4px solid #3A222C;
    box-shadow: 0 30px 80px rgba(0, 0, 0, 0.8), 0 0 40px rgba(142, 62, 99, 0.35);
    padding: 16px;
    display: flex;
    flex-direction: column;
    position: absolute;
    left: {"40px" if is_square else "50px"};
    top: {"15px" if is_square else "30px"};
    transform: rotate(3deg) scale({phone_scale});
    z-index: 6;
  }}
  .phone-notch {{
    width: 90px; height: 18px;
    background: #000;
    border-radius: 10px;
    margin: 0 auto 12px;
  }}
  .phone-screen {{
    flex: 1;
    background: linear-gradient(180deg, #2A1721 0%, #150F12 100%);
    border-radius: 28px;
    padding: 18px 14px;
    display: flex;
    flex-direction: column;
    gap: 10px;
  }}
  .program-header {{
    font-size: 15px; font-weight: 800; color: #FFF;
    border-bottom: 1px solid rgba(255, 255, 255, 0.1);
    padding-bottom: 8px;
  }}
  .episode-item {{
    background: rgba(45, 25, 35, 0.7);
    border-radius: 16px;
    padding: 10px 12px;
    border: 1px solid rgba(255, 255, 255, 0.08);
    display: flex;
    justify-content: space-between;
    align-items: center;
  }}
  .ep-info h5 {{ font-size: 13px; font-weight: 700; color: #FFF; }}
  .ep-info p {{ font-size: 11px; color: #BBB; }}
  .cache-badge {{
    background: rgba(34, 197, 94, 0.2);
    border: 1px solid #22C55E;
    color: #4ADE80;
    font-size: 10px;
    font-weight: 800;
    padding: 3px 8px;
    border-radius: 8px;
  }}

  /* Mascot Placement */
  .mascot-container {{
    position: absolute;
    right: {mascot_right};
    bottom: {mascot_bottom};
    width: {mascot_size};
    z-index: 8;
    filter: drop-shadow(0 20px 35px rgba(0, 0, 0, 0.75)) drop-shadow(0 0 30px rgba(139, 38, 72, 0.35));
  }}
  .mascot-img {{
    width: 100%;
    height: auto;
    display: block;
  }}

  /* Stat cards */
  .stat-card-1 {{
    position: absolute;
    right: 20px;
    top: {"30px" if is_square else "60px"};
    background: rgba(30, 20, 26, 0.9);
    border: 1px solid rgba(212, 175, 55, 0.4);
    border-radius: 20px;
    padding: 12px 18px;
    z-index: 9;
    box-shadow: 0 15px 35px rgba(0, 0, 0, 0.6);
  }}
  .stat-card-1 strong {{
    display: block; font-size: 18px; color: var(--hudhud-gold); font-weight: 900;
  }}
  .stat-card-1 span {{ font-size: 11px; color: #E2D3D8; }}

  .stat-card-2 {{
    position: absolute;
    left: 25px;
    bottom: {"120px" if is_square else "170px"};
    background: rgba(20, 35, 27, 0.92);
    border: 1.5px solid #22C55E;
    border-radius: 18px;
    padding: 10px 16px;
    z-index: 9;
    box-shadow: 0 15px 35px rgba(0,0,0,0.6);
  }}
  .stat-card-2 strong {{ font-size: 14px; color: #4ADE80; font-weight: 800; display: block; }}
  .stat-card-2 span {{ font-size: 11px; color: #D1FAE5; }}

  /* Bottom Banner */
  .bottom-banner {{
    background: rgba(35, 22, 30, 0.92);
    backdrop-filter: blur(20px);
    border: 1.5px solid rgba(212, 175, 55, 0.35);
    border-radius: 24px;
    padding: {"16px 24px" if is_square else "20px 28px"};
    display: flex;
    justify-content: space-between;
    align-items: center;
    z-index: 10;
  }}
  .headline-group h2 {{
    font-size: {"21px" if is_square else "25px"};
    font-weight: 900;
    color: #FFF;
    line-height: 1.25;
  }}
  .headline-group p {{
    font-size: {"12px" if is_square else "13px"};
    color: #E2D3D8;
    margin-top: 4px;
  }}
  .version-tag {{
    background: linear-gradient(135deg, var(--hudhud-hero-start), var(--hudhud-primary));
    color: #FFF;
    padding: 8px 18px;
    border-radius: 14px;
    font-size: 14px;
    font-weight: 800;
  }}
</style>
</head>
<body>
  <div class="poster-container">
    <div class="studio-bg"></div>
    <div class="acoustic-mesh"></div>
    <div class="ambient-glow glow-crimson"></div>
    <div class="ambient-glow glow-gold"></div>

    <div class="top-bar">
      <div class="logo-block">
        <img src="{CIRCLE_LOGO_PATH}" class="logo-img" alt="HudHud Logo">
        <div>
          <div class="brand-title">هدهد إف إم</div>
          <div class="brand-sub">أرشيف البرامج والبودكاست</div>
        </div>
      </div>
      <div class="badge-category">🎧 كاش الحلقات الذكي</div>
    </div>

    <div class="visual-stage">
      <div class="stat-card-1">
        <strong>حفظ تلقائي</strong>
        <span>للحلقات عند الاستماع</span>
      </div>

      <div class="phone-mockup">
        <div class="phone-notch"></div>
        <div class="phone-screen">
          <div class="program-header">برنامج مسارات يمنية</div>
          <div class="episode-item">
            <div class="ep-info">
              <h5>الحلقة 14: تاريخ الإذاعة</h5>
              <p>مدة: 32 دقيقة</p>
            </div>
            <div class="cache-badge">✓ في الذاكرة</div>
          </div>
          <div class="episode-item">
            <div class="ep-info">
              <h5>الحلقة 13: تراث وأصوات</h5>
              <p>مدة: 28 دقيقة</p>
            </div>
            <div class="cache-badge">✓ في الذاكرة</div>
          </div>
          <div class="episode-item">
            <div class="ep-info">
              <h5>الحلقة 12: رواد البث</h5>
              <p>مدة: 35 دقيقة</p>
            </div>
            <div class="cache-badge">✓ في الذاكرة</div>
          </div>
        </div>
      </div>

      <div class="stat-card-2">
        <strong>0 ميجابايت</strong>
        <span>عند التقديم والترجيع وإعادة التشغيل</span>
      </div>

      <div class="mascot-container">
        <img src="{MASCOT_PATH}" class="mascot-img" alt="Official Mascot">
      </div>
    </div>

    <div class="bottom-banner">
      <div class="headline-group">
        <h2>برامجك وبودكاستك المفضل.. في جيبك دائماً</h2>
        <p>استمع وأعد الاستماع للحلقات المسجلة بدون استهلاك إضافي للإنترنت</p>
      </div>
      <div class="version-tag">v3.3.0</div>
    </div>
  </div>
</body>
</html>
"""

def generate_poster_03_html(width=896, height=1200):
    is_square = (width == height)
    phone_scale = "0.9" if is_square else "1.0"
    mascot_size = "340px" if is_square else "440px"
    mascot_bottom = "120px" if is_square else "160px"
    mascot_left = "20px" if is_square else "25px"

    return f"""<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
{SHARED_HEAD}
<style>
  .poster-container {{
    width: {width}px;
    height: {height}px;
    position: relative;
    padding: {"36px 40px" if is_square else "44px 44px"};
    display: flex;
    flex-direction: column;
    justify-content: space-between;
  }}
  .top-bar {{
    display: flex;
    justify-content: space-between;
    align-items: center;
    z-index: 10;
  }}
  .logo-block {{
    display: flex;
    align-items: center;
    gap: 14px;
  }}
  .logo-img {{
    width: 62px;
    height: 62px;
    border-radius: 18px;
    box-shadow: 0 10px 25px rgba(139, 38, 72, 0.5);
    border: 1px solid rgba(255, 255, 255, 0.2);
  }}
  .brand-title {{
    font-size: 24px;
    font-weight: 900;
    color: #FFF;
  }}
  .brand-sub {{
    font-size: 13px;
    color: var(--hudhud-gold);
    font-weight: 700;
  }}
  .badge-sdk {{
    padding: 7px 18px;
    background: rgba(0, 229, 255, 0.15);
    border: 1px solid var(--hudhud-cyan);
    border-radius: 999px;
    color: var(--hudhud-cyan);
    font-weight: 800;
    font-size: 13px;
  }}

  /* Visual Stage */
  .visual-stage {{
    position: relative;
    flex: 1;
    display: flex;
    align-items: center;
    justify-content: center;
    z-index: 5;
  }}

  /* Phone Mockup */
  .phone-mockup {{
    width: 320px;
    height: {"480px" if is_square else "580px"};
    background: #1A1317;
    border-radius: 40px;
    border: 4px solid #3A222C;
    box-shadow: 0 30px 80px rgba(0, 0, 0, 0.8), 0 0 40px rgba(0, 229, 255, 0.25);
    padding: 16px;
    display: flex;
    flex-direction: column;
    position: absolute;
    right: {"40px" if is_square else "50px"};
    top: {"15px" if is_square else "30px"};
    transform: rotate(-3deg) scale({phone_scale});
    z-index: 6;
  }}
  .phone-notch {{
    width: 90px; height: 18px;
    background: #000;
    border-radius: 10px;
    margin: 0 auto 12px;
  }}
  .phone-screen {{
    flex: 1;
    background: linear-gradient(180deg, #1A1C29 0%, #150F12 100%);
    border-radius: 28px;
    padding: 18px 14px;
    display: flex;
    flex-direction: column;
    gap: 12px;
  }}
  .speed-banner {{
    background: rgba(0, 229, 255, 0.15);
    border: 1px solid var(--hudhud-cyan);
    border-radius: 14px;
    padding: 10px;
    text-align: center;
    color: var(--hudhud-cyan);
    font-weight: 800;
    font-size: 13px;
  }}
  .station-mini {{
    background: rgba(45, 25, 35, 0.7);
    border-radius: 14px;
    padding: 10px;
    display: flex;
    align-items: center;
    gap: 10px;
  }}
  .station-mini h5 {{ font-size: 13px; color: #FFF; }}
  .station-mini p {{ font-size: 11px; color: #AAA; }}

  /* Mascot Placement */
  .mascot-container {{
    position: absolute;
    left: {mascot_left};
    bottom: {mascot_bottom};
    width: {mascot_size};
    z-index: 8;
    filter: drop-shadow(0 20px 35px rgba(0, 0, 0, 0.75)) drop-shadow(0 0 30px rgba(139, 38, 72, 0.35));
  }}
  .mascot-img {{
    width: 100%;
    height: auto;
    display: block;
  }}

  /* Stat cards */
  .stat-card-1 {{
    position: absolute;
    left: 20px;
    top: {"30px" if is_square else "60px"};
    background: rgba(20, 30, 35, 0.92);
    border: 1.5px solid var(--hudhud-cyan);
    border-radius: 20px;
    padding: 12px 18px;
    z-index: 9;
    box-shadow: 0 15px 35px rgba(0, 0, 0, 0.6);
  }}
  .stat-card-1 strong {{
    display: block; font-size: 18px; color: var(--hudhud-cyan); font-weight: 900;
  }}
  .stat-card-1 span {{ font-size: 11px; color: #E0F2FE; }}

  .stat-card-2 {{
    position: absolute;
    right: 25px;
    bottom: {"120px" if is_square else "170px"};
    background: rgba(30, 20, 26, 0.9);
    border: 1.5px solid var(--hudhud-gold);
    border-radius: 18px;
    padding: 10px 16px;
    z-index: 9;
  }}
  .stat-card-2 strong {{ font-size: 14px; color: var(--hudhud-gold); font-weight: 800; display: block; }}
  .stat-card-2 span {{ font-size: 11px; color: #FEF3C7; }}

  /* Bottom Banner */
  .bottom-banner {{
    background: rgba(35, 22, 30, 0.92);
    backdrop-filter: blur(20px);
    border: 1.5px solid rgba(0, 229, 255, 0.35);
    border-radius: 24px;
    padding: {"16px 24px" if is_square else "20px 28px"};
    display: flex;
    justify-content: space-between;
    align-items: center;
    z-index: 10;
  }}
  .headline-group h2 {{
    font-size: {"21px" if is_square else "25px"};
    font-weight: 900;
    color: #FFF;
    line-height: 1.25;
  }}
  .headline-group p {{
    font-size: {"12px" if is_square else "13px"};
    color: #E2D3D8;
    margin-top: 4px;
  }}
  .version-tag {{
    background: linear-gradient(135deg, #0284C7, #0369A1);
    color: #FFF;
    padding: 8px 18px;
    border-radius: 14px;
    font-size: 14px;
    font-weight: 800;
  }}
</style>
</head>
<body>
  <div class="poster-container">
    <div class="studio-bg"></div>
    <div class="acoustic-mesh"></div>
    <div class="ambient-glow glow-crimson"></div>
    <div class="ambient-glow glow-gold"></div>

    <div class="top-bar">
      <div class="logo-block">
        <img src="{CIRCLE_LOGO_PATH}" class="logo-img" alt="HudHud Logo">
        <div>
          <div class="brand-title">هدهد إف إم</div>
          <div class="brand-sub">استقرار وأداء فائق</div>
        </div>
      </div>
      <div class="badge-sdk">⚡ Target SDK 36 • Android 16</div>
    </div>

    <div class="visual-stage">
      <div class="stat-card-1">
        <strong>Google Play معتمد</strong>
        <span>100% متوافق مع أحدث الأنظمة</span>
      </div>

      <div class="phone-mockup">
        <div class="phone-notch"></div>
        <div class="phone-screen">
          <div class="speed-banner">⚡ استجابة فورية 0ms</div>
          <div class="station-mini">
            <img src="{CIRCLE_LOGO_PATH}" style="width:36px;height:36px;border-radius:10px;">
            <div>
              <h5>إذاعة عدن</h5>
              <p>تشغيل فوري • نقاء عالي</p>
            </div>
          </div>
          <div class="station-mini">
            <img src="{CIRCLE_LOGO_PATH}" style="width:36px;height:36px;border-radius:10px;">
            <div>
              <h5>إذاعة المكلا</h5>
              <p>تشغيل فوري • نقاء عالي</p>
            </div>
          </div>
        </div>
      </div>

      <div class="stat-card-2">
        <strong>صفر أخطاء تثبيت</strong>
        <span>استعلامات حزم مطابقة 100%</span>
      </div>

      <div class="mascot-container">
        <img src="{MASCOT_PATH}" class="mascot-img" alt="Official Mascot">
      </div>
    </div>

    <div class="bottom-banner">
      <div class="headline-group">
        <h2>أداء فائق واستقرار استثنائي</h2>
        <p>متوافق 100% مع أحدث أنظمة أندرويد وتجربة تشغيل فائقة السرعة</p>
      </div>
      <div class="version-tag">v3.3.0</div>
    </div>
  </div>
</body>
</html>
"""

def generate_banner_01_html(width=1024, height=500):
    return f"""<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
{SHARED_HEAD}
<style>
  .banner-container {{
    width: {width}px;
    height: {height}px;
    position: relative;
    padding: 30px 48px;
    display: flex;
    align-items: center;
    justify-content: space-between;
  }}
  .left-content {{
    width: 480px;
    z-index: 10;
    display: flex;
    flex-direction: column;
    gap: 12px;
  }}
  .logo-row {{
    display: flex;
    align-items: center;
    gap: 14px;
    margin-bottom: 6px;
  }}
  .logo-row img {{
    width: 60px;
    height: 60px;
    border-radius: 16px;
    box-shadow: 0 8px 20px rgba(139, 38, 72, 0.4);
  }}
  .banner-title {{
    font-size: 32px;
    font-weight: 900;
    color: #FFF;
    line-height: 1.15;
  }}
  .banner-sub {{
    font-size: 15px;
    color: var(--hudhud-gold);
    font-weight: 700;
  }}
  .feature-pill {{
    display: inline-flex;
    align-items: center;
    gap: 8px;
    background: rgba(26, 143, 90, 0.25);
    border: 1.5px solid var(--hudhud-green-glow);
    color: #4ADE80;
    padding: 8px 16px;
    border-radius: 12px;
    font-size: 13px;
    font-weight: 800;
    width: fit-content;
    margin-top: 8px;
  }}

  /* Center Phone */
  .center-phone {{
    width: 220px;
    height: 380px;
    background: #1A1317;
    border-radius: 30px;
    border: 3px solid #3A222C;
    box-shadow: 0 20px 50px rgba(0,0,0,0.8), 0 0 30px rgba(142, 62, 99, 0.3);
    padding: 10px;
    transform: rotate(-4deg);
    z-index: 8;
  }}
  .center-phone-screen {{
    width: 100%; height: 100%;
    background: linear-gradient(180deg, #2A1721 0%, #150F12 100%);
    border-radius: 22px;
    padding: 12px 10px;
    display: flex;
    flex-direction: column;
    justify-content: space-between;
  }}

  /* Right Mascot */
  .right-mascot {{
    width: 320px;
    z-index: 10;
    filter: drop-shadow(0 20px 30px rgba(0,0,0,0.7));
  }}
  .right-mascot img {{
    width: 100%;
    height: auto;
    display: block;
  }}
</style>
</head>
<body>
  <div class="banner-container">
    <div class="studio-bg"></div>
    <div class="acoustic-mesh"></div>
    <div class="ambient-glow glow-crimson"></div>
    <div class="ambient-glow glow-gold"></div>

    <div class="left-content">
      <div class="logo-row">
        <img src="{CIRCLE_LOGO_PATH}" alt="HudHud Logo">
        <div>
          <div style="font-size:22px;font-weight:900;">هدهد إف إم</div>
          <div class="banner-sub">إذاعات اليمن كلها .. في مكان واحد</div>
        </div>
      </div>
      <h1 class="banner-title">استمع بلا توقف..<br>وبأقل استهلاك</h1>
      <div class="feature-pill">
        <span>🛡️ وضع توفير البيانات الذكي • الإصدار 3.3.0</span>
      </div>
    </div>

    <div class="center-phone">
      <div class="center-phone-screen">
        <div style="font-size:12px;font-weight:800;color:var(--hudhud-gold);text-align:center;">بث إذاعي مباشر</div>
        <div style="text-align:center;">
          <img src="{CIRCLE_LOGO_PATH}" style="width:70px;height:70px;border-radius:18px;margin:10px auto;display:block;">
          <h4 style="font-size:14px;color:#FFF;">إذاعة صنعاء FM</h4>
          <span style="font-size:11px;color:#4ADE80;">● مباشر الآن</span>
        </div>
        <div style="background:rgba(26,143,90,0.3);border:1px solid #22C55E;border-radius:10px;padding:6px;font-size:10px;color:#4ADE80;text-align:center;font-weight:700;">
          0 KB عند الإيقاف المؤقت
        </div>
      </div>
    </div>

    <div class="right-mascot">
      <img src="{MASCOT_PATH}" alt="Official Mascot">
    </div>
  </div>
</body>
</html>
"""

def generate_banner_02_html(width=1024, height=500):
    return f"""<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
{SHARED_HEAD}
<style>
  .banner-container {{
    width: {width}px;
    height: {height}px;
    position: relative;
    padding: 30px 48px;
    display: flex;
    align-items: center;
    justify-content: space-between;
  }}
  .left-content {{
    width: 480px;
    z-index: 10;
    display: flex;
    flex-direction: column;
    gap: 12px;
  }}
  .logo-row {{
    display: flex;
    align-items: center;
    gap: 14px;
    margin-bottom: 6px;
  }}
  .logo-row img {{
    width: 60px;
    height: 60px;
    border-radius: 16px;
  }}
  .banner-title {{
    font-size: 30px;
    font-weight: 900;
    color: #FFF;
    line-height: 1.2;
  }}
  .banner-sub {{
    font-size: 15px;
    color: var(--hudhud-gold);
    font-weight: 700;
  }}
  .feature-pill {{
    display: inline-flex;
    align-items: center;
    gap: 8px;
    background: rgba(212, 175, 55, 0.2);
    border: 1.5px solid var(--hudhud-gold);
    color: var(--hudhud-gold);
    padding: 8px 16px;
    border-radius: 12px;
    font-size: 13px;
    font-weight: 800;
    width: fit-content;
  }}

  /* Center Web/Phone Stack */
  .center-devices {{
    width: 250px;
    height: 380px;
    position: relative;
    z-index: 8;
  }}
  .laptop-frame {{
    width: 240px;
    height: 150px;
    background: #20151C;
    border: 3px solid #452433;
    border-radius: 12px;
    padding: 6px;
    box-shadow: 0 15px 35px rgba(0,0,0,0.7);
    position: absolute;
    top: 50px;
    left: 0;
  }}
  .laptop-screen {{
    width: 100%; height: 100%;
    background: #140F12;
    border-radius: 6px;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    font-size: 11px;
    color: var(--hudhud-gold);
    font-weight: 700;
  }}
  .phone-layer {{
    width: 140px;
    height: 250px;
    background: #1A1317;
    border: 3px solid #3A222C;
    border-radius: 20px;
    padding: 6px;
    position: absolute;
    bottom: 20px;
    right: 10px;
    box-shadow: 0 20px 40px rgba(0,0,0,0.8);
  }}
  .phone-inner {{
    width: 100%; height: 100%;
    background: #2A1721;
    border-radius: 14px;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    font-size: 10px;
    color: #FFF;
  }}

  /* Right Mascot */
  .right-mascot {{
    width: 320px;
    z-index: 10;
    filter: drop-shadow(0 20px 30px rgba(0,0,0,0.7));
  }}
  .right-mascot img {{
    width: 100%;
    height: auto;
    display: block;
  }}
</style>
</head>
<body>
  <div class="banner-container">
    <div class="studio-bg"></div>
    <div class="acoustic-mesh"></div>
    <div class="ambient-glow glow-crimson"></div>
    <div class="ambient-glow glow-gold"></div>

    <div class="left-content">
      <div class="logo-row">
        <img src="{CIRCLE_LOGO_PATH}" alt="HudHud Logo">
        <div>
          <div style="font-size:22px;font-weight:900;">هدهد إف إم</div>
          <div class="banner-sub">أثير اليمن على كل شاشاتك</div>
        </div>
      </div>
      <h1 class="banner-title">التطبيق ومشغل الويب<br>hudhudfm.com</h1>
      <div class="feature-pill">
        <span>🌐 استمع مباشرة بدون تحميل • أو عبر التطبيق</span>
      </div>
    </div>

    <div class="center-devices">
      <div class="laptop-frame">
        <div class="laptop-screen">
          <img src="{CIRCLE_LOGO_PATH}" style="width:30px;height:30px;border-radius:8px;margin-bottom:4px;">
          <span>مشغل الويب المباشر</span>
        </div>
      </div>
      <div class="phone-layer">
        <div class="phone-inner">
          <img src="{CIRCLE_LOGO_PATH}" style="width:36px;height:36px;border-radius:8px;margin-bottom:6px;">
          <span style="font-size:9px;color:#4ADE80;">● بث مستقر</span>
        </div>
      </div>
    </div>

    <div class="right-mascot">
      <img src="{MASCOT_PATH}" alt="Official Mascot">
    </div>
  </div>
</body>
</html>
"""

def render_html_to_image(html_content, output_path, width, height):
    with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False) as f:
        f.write(html_content)
        temp_html = f.name

    try:
        cmd = [
            CHROME_BIN,
            "--headless",
            "--disable-gpu",
            "--allow-file-access-from-files",
            f"--window-size={width},{height}",
            f"--screenshot={output_path}",
            f"file://{temp_html}"
        ]
        res = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        if res.returncode != 0:
            print(f"Error rendering {output_path}: {res.stderr}")
            return False
        return True
    finally:
        os.unlink(temp_html)

def main():
    MEDIA_DIR.mkdir(parents=True, exist_ok=True)
    print(f"🎨 Generating v3.3.0 promotional media in {MEDIA_DIR}...")

    targets = [
        # Poster 01
        ("poster_01_data_saver.png", generate_poster_01_html(896, 1200), 896, 1200),
        ("poster_01_data_saver_square.png", generate_poster_01_html(896, 896), 896, 896),
        # Poster 02
        ("poster_02_episode_caching.png", generate_poster_02_html(896, 1200), 896, 1200),
        ("poster_02_episode_caching_square.png", generate_poster_02_html(896, 896), 896, 896),
        # Poster 03
        ("poster_03_performance_sdk36.png", generate_poster_03_html(896, 1200), 896, 1200),
        ("poster_03_performance_sdk36_square.png", generate_poster_03_html(896, 896), 896, 896),
        # Banner 01
        ("banner_01_feature_graphic_1024x500.png", generate_banner_01_html(1024, 500), 1024, 500),
        ("banner_01_live_studio.png", generate_banner_01_html(1920, 1080), 1920, 1080),
        # Banner 02
        ("banner_02_feature_graphic_1024x500.png", generate_banner_02_html(1024, 500), 1024, 500),
        ("banner_02_ecosystem.png", generate_banner_02_html(1920, 1080), 1920, 1080),
    ]

    for fname, html, w, h in targets:
        png_path = MEDIA_DIR / fname
        jpg_path = MEDIA_DIR / fname.replace(".png", ".jpg")
        print(f"Rendering {fname} ({w}x{h})...")
        if render_html_to_image(html, png_path, w, h):
            # Convert to high-quality JPEG as well
            subprocess.run(["sips", "-s", "format", "jpeg", "-s", "formatOptions", "92", str(png_path), "--out", str(jpg_path)],
                           stdout=subprocess.PIPE, stderr=subprocess.PIPE)
            print(f"  ✓ Saved: {png_path.name} & {jpg_path.name}")

    print("✨ All master promotional media successfully generated!")

if __name__ == "__main__":
    main()
