<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*" %>
<%
    String officerName = (String) session.getAttribute("userName");
    String officerId   = (String) session.getAttribute("userId");
    if(officerName == null) officerName = "Traffic Officer";
    if(officerId   == null) officerId   = "OFF-001";
    String ctx = request.getContextPath();
    String initials = "";
    String[] parts = officerName.split(" ");
    for(String p : parts){ if(!p.isEmpty()) initials += p.charAt(0); }
    if(initials.length() > 2) initials = initials.substring(0,2);
    initials = initials.toUpperCase();
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Officer Dashboard — Traffic Dept</title>

<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Rajdhani:wght@400;500;600;700&family=IBM+Plex+Mono:wght@300;400;500&family=Outfit:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"/>

<style>
*,*::before,*::after{box-sizing:border-box;margin:0;padding:0;}

:root{
  --bg:#ffffff;
  --surface:#f8f9fc;
  --surf2:#f0f2f7;
  --surf3:#e8ecf4;
  --border:rgba(0,0,0,0.06);
  --border2:rgba(0,0,0,0.12);
  --cyan:#007aff;
  --cyan-d:rgba(0,122,255,0.07);
  --cyan-glow:0 0 12px rgba(0,122,255,0.2);
  --crimson:#e63946;
  --gold:#f4a261;
  --emerald:#2a9d8f;
  --violet:#6c5ce7;
  --amber:#e76f51;
  --text1:#1a1d26;
  --text2:#5a5f72;
  --text3:#8e94a8;
  --sidebar:270px;
}

html,body{height:100%;overflow:hidden;}
body{font-family:'Outfit',sans-serif;background:var(--bg);color:var(--text1);display:flex;position:relative;}
body::before,body::after{display:none;}

/* ─── SIDEBAR ─── */
.sidebar{
  width:var(--sidebar);flex-shrink:0;
  background:var(--surface);
  border-right:1px solid var(--border2);
  display:flex;flex-direction:column;
  height:100vh;position:relative;z-index:10;
  box-shadow:2px 0 16px rgba(0,0,0,0.05);
  overflow:hidden;
}
.sidebar-hero{position:relative;height:200px;overflow:hidden;flex-shrink:0;}
.sidebar-hero img{width:100%;height:100%;object-fit:cover;filter:brightness(0.65) saturate(0.9);display:block;}
.sidebar-hero::after{
  content:'';position:absolute;inset:0;
  background:linear-gradient(to bottom,rgba(255,255,255,0) 0%,rgba(255,255,255,0.4) 60%,var(--surface) 100%);
}
.sidebar-hero-content{position:absolute;bottom:0;left:0;right:0;padding:16px 20px;z-index:2;}
.logo-badge{
  display:inline-flex;align-items:center;gap:8px;
  background:rgba(0,122,255,0.1);border:1px solid rgba(0,122,255,0.25);
  border-radius:6px;padding:4px 10px;margin-bottom:12px;
}
.logo-badge span{font-family:'IBM Plex Mono',monospace;font-size:9px;color:var(--cyan);letter-spacing:2px;text-transform:uppercase;font-weight:600;}
.logo-dot{width:6px;height:6px;border-radius:50%;background:var(--crimson);box-shadow:0 0 6px var(--crimson);animation:blink 1.8s infinite;}
@keyframes blink{0%,100%{opacity:1;}50%{opacity:0.2;}}

.profile-card{
  margin:0 14px 4px;
  background:var(--surf2);border:1px solid var(--border);
  border-radius:12px;padding:14px 16px;
  display:flex;flex-direction:column;align-items:center;
  position:relative;overflow:hidden;flex-shrink:0;
}
.profile-card::before{content:'';position:absolute;top:0;left:0;right:0;height:2px;background:linear-gradient(90deg,transparent,var(--cyan),transparent);opacity:0.6;}
.avatar{
  width:54px;height:54px;border-radius:12px;
  background:linear-gradient(135deg,var(--cyan),var(--violet));
  display:flex;align-items:center;justify-content:center;
  font-family:'Rajdhani',sans-serif;font-size:20px;font-weight:700;
  color:#ffffff;margin-bottom:10px;box-shadow:0 0 12px rgba(0,122,255,0.25);
}
.profile-name{font-family:'Rajdhani',sans-serif;font-size:16px;font-weight:700;letter-spacing:1px;text-align:center;color:var(--text1);}
.profile-id{font-family:'IBM Plex Mono',monospace;font-size:10px;color:var(--text3);letter-spacing:1.5px;margin-top:3px;}
.duty-badge{
  margin-top:10px;display:flex;align-items:center;gap:7px;
  background:rgba(42,157,143,0.1);border:1px solid rgba(42,157,143,0.3);
  border-radius:20px;padding:4px 12px;
}
.duty-dot{width:7px;height:7px;border-radius:50%;background:var(--emerald);box-shadow:0 0 8px var(--emerald);animation:pulse 2.5s infinite;}
@keyframes pulse{0%,100%{opacity:1;transform:scale(1);}50%{opacity:0.4;transform:scale(0.9);}}
.duty-text{font-family:'IBM Plex Mono',monospace;font-size:10px;color:var(--emerald);letter-spacing:2px;font-weight:500;}

/* ── NAV ── */
.nav{flex:1;padding:12px 14px;overflow-y:auto;}
.nav-section-label{
  font-family:'IBM Plex Mono',monospace;font-size:8.5px;color:var(--text3);
  text-transform:uppercase;letter-spacing:2px;padding:0 8px;margin:14px 0 6px;
  display:flex;align-items:center;gap:6px;
}
.nav-section-label::after{content:'';flex:1;height:1px;background:linear-gradient(90deg,var(--border2),transparent);}

.nav a{
  display:flex;align-items:center;gap:10px;
  padding:9px 12px;border-radius:7px;
  color:var(--text2);text-decoration:none;
  font-size:13.5px;font-weight:500;
  transition:all 0.18s;margin-bottom:2px;
  border:1px solid transparent;position:relative;overflow:hidden;
}
.nav a::before{
  content:'';position:absolute;left:0;top:20%;bottom:20%;width:2px;
  background:var(--cyan);border-radius:2px;transform:scaleY(0);transition:transform 0.2s;
}
.nav a:hover{background:var(--cyan-d);color:var(--cyan);border-color:rgba(0,122,255,0.15);}
.nav a:hover::before{transform:scaleY(1);}
.nav a.active{background:var(--cyan-d);color:var(--cyan);border-color:rgba(0,122,255,0.15);font-weight:600;}
.nav a.active::before{transform:scaleY(1);}
.nav a.danger{color:var(--text2);}
.nav a.danger:hover{background:rgba(230,57,70,0.06);color:var(--crimson);border-color:rgba(230,57,70,0.15);}
.nav a.danger:hover::before{background:var(--crimson);}

.nav-icon{font-size:16px;width:20px;text-align:center;flex-shrink:0;}
.nav-badge{
  margin-left:auto;background:rgba(230,57,70,0.08);color:var(--crimson);
  border:1px solid rgba(230,57,70,0.2);border-radius:10px;
  font-family:'IBM Plex Mono',monospace;font-size:9px;padding:2px 7px;
}

.sidebar-footer{
  padding:14px 20px;border-top:1px solid var(--border);
  display:flex;align-items:center;justify-content:space-between;flex-shrink:0;
}
.sys-status{display:flex;align-items:center;gap:7px;}
.sys-dot{width:6px;height:6px;border-radius:50%;background:var(--emerald);box-shadow:0 0 6px var(--emerald);animation:pulse 2s infinite;}
.sys-label{font-family:'IBM Plex Mono',monospace;font-size:9px;color:var(--text3);letter-spacing:1.5px;text-transform:uppercase;}
.shift-timer{font-family:'IBM Plex Mono',monospace;font-size:10px;color:var(--cyan);letter-spacing:1px;}

/* ─── MAIN ─── */
.main{flex:1;display:flex;flex-direction:column;height:100vh;overflow:hidden;position:relative;z-index:1;}
.topbar{
  height:60px;flex-shrink:0;
  background:var(--surface);border-bottom:1px solid var(--border);
  padding:0 28px;display:flex;align-items:center;justify-content:space-between;
  position:relative;
}
.topbar::after{content:'';position:absolute;bottom:0;left:0;right:0;height:1px;background:linear-gradient(90deg,transparent,var(--cyan),transparent);opacity:0.2;}
.topbar-left{display:flex;align-items:center;gap:14px;}
.topbar-icon{width:36px;height:36px;border-radius:8px;background:rgba(230,57,70,0.08);border:1px solid rgba(230,57,70,0.2);display:flex;align-items:center;justify-content:center;font-size:18px;flex-shrink:0;}
.topbar-title{font-family:'Rajdhani',sans-serif;font-size:20px;font-weight:700;letter-spacing:2px;text-transform:uppercase;}
.topbar-title::before{content:'// ';font-family:'IBM Plex Mono',monospace;font-size:13px;color:var(--cyan);opacity:0.7;}
.topbar-sub{font-family:'IBM Plex Mono',monospace;font-size:10px;color:var(--text3);letter-spacing:0.5px;}
.topbar-right{display:flex;align-items:center;gap:12px;}
.clock-widget{display:flex;flex-direction:column;align-items:flex-end;background:var(--surf2);border:1px solid var(--border);border-radius:8px;padding:5px 12px;}
.clock-time{font-family:'IBM Plex Mono',monospace;font-size:16px;font-weight:500;color:var(--cyan);letter-spacing:2px;line-height:1;}
.clock-date{font-family:'IBM Plex Mono',monospace;font-size:9px;color:var(--text3);letter-spacing:1px;margin-top:2px;}
.alert-count{display:flex;align-items:center;gap:7px;background:rgba(230,57,70,0.06);border:1px solid rgba(230,57,70,0.15);border-radius:8px;padding:6px 13px;font-family:'IBM Plex Mono',monospace;font-size:11px;color:var(--crimson);letter-spacing:0.5px;}
.alert-dot{width:6px;height:6px;border-radius:50%;background:var(--crimson);box-shadow:0 0 6px var(--crimson);animation:blink 1.2s infinite;}

.content{flex:1;overflow-y:auto;padding:22px 28px 100px;}

.alert-banner{display:flex;align-items:center;gap:14px;background:rgba(231,111,81,0.08);border:1px solid rgba(231,111,81,0.2);border-radius:10px;padding:12px 18px;margin-bottom:20px;animation:fadeIn 0.4s ease;}
@keyframes fadeIn{from{opacity:0;transform:translateY(-6px);}to{opacity:1;transform:none;}}
.banner-icon{font-size:20px;flex-shrink:0;}
.banner-text{font-size:13px;color:var(--amber);font-weight:500;}
.banner-text strong{font-family:'IBM Plex Mono',monospace;letter-spacing:0.5px;}
.banner-close{margin-left:auto;background:none;border:none;color:var(--text3);cursor:pointer;font-size:16px;padding:2px;}
.banner-close:hover{color:var(--amber);}

.stats-row{display:grid;grid-template-columns:repeat(4,1fr);gap:14px;margin-bottom:20px;}
.stat{background:var(--surface);border:1px solid var(--border);border-radius:12px;padding:16px 18px 16px 20px;position:relative;overflow:hidden;transition:transform 0.2s,box-shadow 0.2s,border-color 0.2s;cursor:pointer;}
.stat:hover{transform:translateY(-3px);}
.stat::before{content:'';position:absolute;top:0;left:0;bottom:0;width:3px;border-radius:3px 0 0 3px;}
.stat.s1::before{background:var(--cyan);box-shadow:3px 0 12px rgba(0,122,255,0.2);}
.stat.s2::before{background:var(--crimson);box-shadow:3px 0 12px rgba(230,57,70,0.2);}
.stat.s3::before{background:var(--gold);box-shadow:3px 0 12px rgba(244,162,97,0.3);}
.stat.s4::before{background:var(--emerald);box-shadow:3px 0 12px rgba(42,157,143,0.25);}
.stat:hover.s1{border-color:rgba(0,122,255,0.25);box-shadow:var(--cyan-glow);}
.stat:hover.s2{border-color:rgba(230,57,70,0.25);box-shadow:0 0 16px rgba(230,57,70,0.15);}
.stat:hover.s3{border-color:rgba(244,162,97,0.25);box-shadow:0 0 16px rgba(244,162,97,0.15);}
.stat:hover.s4{border-color:rgba(42,157,143,0.25);box-shadow:0 0 16px rgba(42,157,143,0.15);}
.stat-lbl{font-family:'IBM Plex Mono',monospace;font-size:9px;color:var(--text3);text-transform:uppercase;letter-spacing:1.8px;margin-bottom:8px;}
.stat-val{font-family:'Rajdhani',sans-serif;font-size:32px;font-weight:700;line-height:1;color:var(--text1);}
.stat-sub{font-size:11px;color:var(--text3);margin-top:5px;}
.stat-icon{position:absolute;right:14px;top:14px;font-size:22px;opacity:0.25;}
.stat-trend{position:absolute;bottom:12px;right:14px;font-family:'IBM Plex Mono',monospace;font-size:10px;letter-spacing:0.5px;}
.trend-up{color:var(--crimson);}
.trend-down{color:var(--emerald);}

.dash-grid{display:grid;grid-template-columns:1fr 360px;gap:18px;margin-bottom:18px;}

.map-card{background:var(--surface);border:1px solid var(--border);border-radius:14px;overflow:hidden;position:relative;}
.map-card-header{padding:16px 20px 14px;border-bottom:1px solid var(--border);display:flex;align-items:center;justify-content:space-between;background:var(--surface);position:relative;z-index:2;}
.map-card-header::after{content:'';position:absolute;bottom:0;left:0;right:0;height:1px;background:linear-gradient(90deg,transparent,var(--cyan),transparent);opacity:0.15;}
.card-title{font-family:'Rajdhani',sans-serif;font-size:16px;font-weight:700;letter-spacing:1.5px;text-transform:uppercase;display:flex;align-items:center;gap:8px;}
.card-title::before{content:'//';font-family:'IBM Plex Mono',monospace;font-size:11px;color:var(--cyan);opacity:0.5;}
.map-meta{display:flex;gap:10px;align-items:center;}
.badge-live{display:flex;align-items:center;gap:5px;background:rgba(42,157,143,0.1);border:1px solid rgba(42,157,143,0.25);border-radius:20px;padding:3px 10px;font-family:'IBM Plex Mono',monospace;font-size:9.5px;color:var(--emerald);letter-spacing:1px;text-transform:uppercase;}
.badge-live::before{content:'';width:5px;height:5px;border-radius:50%;background:var(--emerald);box-shadow:0 0 5px var(--emerald);animation:blink 2s infinite;}
.badge-offline{display:flex;align-items:center;gap:5px;background:rgba(230,57,70,0.1);border:1px solid rgba(230,57,70,0.25);border-radius:20px;padding:3px 10px;font-family:'IBM Plex Mono',monospace;font-size:9.5px;color:var(--crimson);letter-spacing:1px;text-transform:uppercase;}
#map{height:300px;width:100%;display:block;}
.map-footer{padding:12px 20px;background:var(--surf2);display:flex;align-items:center;justify-content:space-between;border-top:1px solid var(--border);}
.gps-coords{font-family:'IBM Plex Mono',monospace;font-size:11px;color:var(--text3);display:flex;align-items:center;gap:8px;}
.gps-coords::before{content:'📍';font-size:13px;}
.zone-badge{font-family:'IBM Plex Mono',monospace;font-size:10px;background:var(--cyan-d);border:1px solid rgba(0,122,255,0.2);border-radius:5px;padding:3px 9px;color:var(--cyan);letter-spacing:1px;}

/* ── QUICK ACTIONS ── */
.actions-panel{background:var(--surface);border:1px solid var(--border);border-radius:14px;display:flex;flex-direction:column;overflow:hidden;}
.actions-header{padding:16px 20px 14px;border-bottom:1px solid var(--border);position:relative;}
.actions-header::after{content:'';position:absolute;bottom:0;left:0;right:0;height:1px;background:linear-gradient(90deg,transparent,var(--cyan),transparent);opacity:0.15;}
.actions-body{flex:1;padding:16px;display:grid;grid-template-columns:1fr 1fr;gap:10px;overflow-y:auto;}

.action-btn{
  display:flex;flex-direction:column;align-items:center;justify-content:center;
  gap:8px;padding:16px 10px;border-radius:10px;border:1px solid;
  cursor:pointer;font-family:'Rajdhani',sans-serif;font-size:13px;font-weight:700;
  letter-spacing:1px;text-transform:uppercase;
  transition:all 0.18s;position:relative;overflow:hidden;
  background:transparent;text-decoration:none;
}
.action-btn::after{content:'';position:absolute;inset:0;background:linear-gradient(135deg,rgba(0,0,0,0.02),transparent);pointer-events:none;}
.action-btn:hover{transform:translateY(-2px);}
.action-btn-icon{font-size:22px;line-height:1;}
.action-btn-label{line-height:1;text-align:center;}
.action-btn-sub{font-family:'IBM Plex Mono',monospace;font-size:8.5px;opacity:0.6;letter-spacing:0.5px;font-weight:400;text-transform:none;margin-top:-4px;}

.btn-green{border-color:rgba(42,157,143,0.3);color:var(--emerald);background:rgba(42,157,143,0.06);}
.btn-green:hover{background:rgba(42,157,143,0.14);border-color:rgba(42,157,143,0.5);box-shadow:0 0 16px rgba(42,157,143,0.15);}
.btn-blue{border-color:rgba(0,122,255,0.25);color:var(--cyan);background:rgba(0,122,255,0.05);}
.btn-blue:hover{background:rgba(0,122,255,0.12);border-color:rgba(0,122,255,0.45);box-shadow:var(--cyan-glow);}
.btn-orange{border-color:rgba(244,162,97,0.3);color:var(--amber);background:rgba(244,162,97,0.06);}
.btn-orange:hover{background:rgba(244,162,97,0.14);border-color:rgba(244,162,97,0.5);box-shadow:0 0 16px rgba(244,162,97,0.2);}
.btn-red{border-color:rgba(230,57,70,0.3);color:var(--crimson);background:rgba(230,57,70,0.06);}
.btn-red:hover{background:rgba(230,57,70,0.14);border-color:rgba(230,57,70,0.5);box-shadow:0 0 16px rgba(230,57,70,0.2);}
.btn-purple{border-color:rgba(108,92,231,0.3);color:var(--violet);background:rgba(108,92,231,0.06);}
.btn-purple:hover{background:rgba(108,92,231,0.14);border-color:rgba(108,92,231,0.5);box-shadow:0 0 16px rgba(108,92,231,0.2);}
.btn-teal{border-color:rgba(0,122,255,0.2);color:#0056b3;background:rgba(0,122,255,0.04);}
.btn-teal:hover{background:rgba(0,122,255,0.1);border-color:rgba(0,122,255,0.4);box-shadow:0 0 16px rgba(0,122,255,0.15);}

.bottom-grid{display:grid;grid-template-columns:1fr 1fr;gap:18px;}

.activity-card{background:var(--surface);border:1px solid var(--border);border-radius:14px;overflow:hidden;}
.activity-header{padding:16px 20px;border-bottom:1px solid var(--border);display:flex;align-items:center;justify-content:space-between;position:relative;}
.activity-header::after{content:'';position:absolute;bottom:0;left:0;right:0;height:1px;background:linear-gradient(90deg,transparent,var(--cyan),transparent);opacity:0.12;}
.activity-list{padding:8px 16px;}
.activity-item{display:flex;align-items:center;gap:14px;padding:11px 0;border-bottom:1px solid var(--border);animation:fadeIn 0.3s ease;}
.activity-item:last-child{border-bottom:none;}
.act-indicator{width:8px;height:8px;border-radius:50%;flex-shrink:0;}
.act-stop{background:var(--cyan);box-shadow:0 0 6px var(--cyan);}
.act-fine{background:var(--gold);box-shadow:0 0 6px var(--gold);}
.act-accident{background:var(--crimson);box-shadow:0 0 6px var(--crimson);}
.act-search{background:var(--violet);box-shadow:0 0 6px var(--violet);}
.act-body{flex:1;}
.act-title{font-size:13px;font-weight:500;color:var(--text1);}
.act-meta{font-family:'IBM Plex Mono',monospace;font-size:10px;color:var(--text3);margin-top:2px;letter-spacing:0.5px;}
.act-badge{font-family:'IBM Plex Mono',monospace;font-size:9px;padding:2px 8px;border-radius:4px;border:1px solid;flex-shrink:0;letter-spacing:0.5px;text-transform:uppercase;}
.ab-stop{background:rgba(0,122,255,0.08);color:var(--cyan);border-color:rgba(0,122,255,0.2);}
.ab-fine{background:rgba(244,162,97,0.08);color:var(--gold);border-color:rgba(244,162,97,0.2);}
.ab-accident{background:rgba(230,57,70,0.08);color:var(--crimson);border-color:rgba(230,57,70,0.2);}
.ab-search{background:rgba(108,92,231,0.08);color:var(--violet);border-color:rgba(108,92,231,0.2);}

.patrol-card{background:var(--surface);border:1px solid var(--border);border-radius:14px;overflow:hidden;}
.patrol-img-wrap{position:relative;height:220px;overflow:hidden;}
.patrol-img-wrap img{width:100%;height:100%;object-fit:cover;filter:brightness(0.9) saturate(0.9);}
.patrol-img-overlay{position:absolute;inset:0;background:linear-gradient(to top,rgba(255,255,255,0.9) 0%,rgba(255,255,255,0.2) 60%,transparent 100%);}
.patrol-img-content{position:absolute;bottom:0;left:0;right:0;padding:18px 20px;}
.patrol-zone-label{font-family:'IBM Plex Mono',monospace;font-size:9px;color:var(--cyan);letter-spacing:2px;text-transform:uppercase;margin-bottom:5px;display:flex;align-items:center;gap:6px;}
.patrol-zone-label::before{content:'';width:16px;height:1px;background:var(--cyan);}
.patrol-zone-name{font-family:'Rajdhani',sans-serif;font-size:22px;font-weight:700;letter-spacing:2px;text-transform:uppercase;color:var(--text1);}
.patrol-zone-sub{font-size:12px;color:var(--text2);margin-top:3px;}
.patrol-stats{display:flex;gap:18px;padding:14px 20px;border-top:1px solid var(--border);}
.p-stat{text-align:center;}
.p-stat-val{font-family:'Rajdhani',sans-serif;font-size:22px;font-weight:700;color:var(--text1);}
.p-stat-lbl{font-family:'IBM Plex Mono',monospace;font-size:9px;color:var(--text3);letter-spacing:1px;text-transform:uppercase;}
.patrol-divider{width:1px;background:var(--border);}

.panic-button{
  position:fixed;bottom:28px;right:28px;z-index:999;
  width:74px;height:74px;border-radius:50%;
  background:var(--crimson);color:#fff;border:none;cursor:pointer;
  font-family:'Rajdhani',sans-serif;font-size:11px;font-weight:700;
  letter-spacing:1.5px;text-transform:uppercase;
  box-shadow:0 0 24px rgba(230,57,70,0.4),0 8px 18px rgba(0,0,0,0.15);
  transition:all 0.2s;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:2px;
  animation:panic-pulse 3s infinite;
}
@keyframes panic-pulse{0%,100%{box-shadow:0 0 24px rgba(230,57,70,0.4),0 8px 18px rgba(0,0,0,0.15);}50%{box-shadow:0 0 32px rgba(230,57,70,0.6),0 8px 22px rgba(0,0,0,0.2);}}
.panic-button:hover{transform:scale(1.08);}
.panic-button:active{transform:scale(0.96);}
.panic-icon{font-size:22px;line-height:1;}
.panic-label{font-size:10px;letter-spacing:1.5px;}

/* ── CAMERA MODAL ── */
.modal-overlay{display:none;position:fixed;inset:0;z-index:10000;background:rgba(0,0,0,0.5);backdrop-filter:blur(6px);align-items:center;justify-content:center;}
.modal-overlay.open{display:flex;}
.modal{background:var(--surface);border:1px solid var(--border2);border-radius:16px;width:620px;max-width:92vw;overflow:hidden;animation:slideUp 0.25s cubic-bezier(0.34,1.56,0.64,1);box-shadow:0 0 40px rgba(0,0,0,0.12),0 24px 48px rgba(0,0,0,0.15);position:relative;}
.modal::before,.modal::after{display:none;}
@keyframes slideUp{from{opacity:0;transform:translateY(24px) scale(0.97);}}
.modal-header{padding:18px 22px;border-bottom:1px solid var(--border);display:flex;align-items:center;justify-content:space-between;}
.modal-title{font-family:'Rajdhani',sans-serif;font-size:17px;font-weight:700;letter-spacing:2px;text-transform:uppercase;}
.modal-close{background:none;border:none;color:var(--text3);font-size:22px;cursor:pointer;transition:color 0.15s;line-height:1;}
.modal-close:hover{color:var(--crimson);}
.modal-body{padding:20px;}
#cameraFeed{width:100%;border-radius:8px;display:block;border:1px solid var(--border);}
.capture-bar{display:flex;gap:10px;margin-top:14px;}
.capture-btn{flex:1;padding:13px;border-radius:8px;border:none;cursor:pointer;font-family:'Rajdhani',sans-serif;font-size:15px;font-weight:700;letter-spacing:1.5px;text-transform:uppercase;transition:all 0.18s;}
.capture-btn.primary{background:var(--cyan);color:#ffffff;box-shadow:0 0 12px rgba(0,122,255,0.3);}
.capture-btn.primary:hover{background:#0056b3;transform:translateY(-1px);box-shadow:0 0 18px rgba(0,122,255,0.4);}
.capture-btn.secondary{background:var(--surf2);color:var(--text2);border:1px solid var(--border2);}
.capture-btn.secondary:hover{color:var(--crimson);border-color:rgba(230,57,70,0.3);}
.scan-result{margin-top:12px;padding:12px 16px;background:rgba(42,157,143,0.07);border:1px solid rgba(42,157,143,0.2);border-radius:8px;display:none;}
.scan-result.show{display:block;}
.scan-plate-text{font-family:'IBM Plex Mono',monospace;font-size:20px;font-weight:500;color:var(--emerald);letter-spacing:4px;text-align:center;}
.scan-plate-sub{font-family:'IBM Plex Mono',monospace;font-size:10px;color:var(--text3);text-align:center;margin-top:4px;letter-spacing:1px;}

/* ── PANIC INBOX ── */
.panic-inbox{background:var(--surface);border:1px solid var(--border);border-radius:14px;overflow:hidden;margin-bottom:18px;display:none;}
.panic-inbox.has-alerts{display:block;}
.panic-inbox-header{padding:14px 20px;border-bottom:1px solid var(--border);display:flex;align-items:center;justify-content:space-between;background:rgba(230,57,70,0.05);}
.panic-inbox-title{font-family:'Rajdhani',sans-serif;font-size:15px;font-weight:700;letter-spacing:1.5px;text-transform:uppercase;color:var(--crimson);display:flex;align-items:center;gap:8px;}
.panic-inbox-count{font-family:'IBM Plex Mono',monospace;font-size:10px;background:rgba(230,57,70,0.12);color:var(--crimson);border:1px solid rgba(230,57,70,0.25);border-radius:10px;padding:2px 8px;}
.panic-inbox-clear{background:none;border:1px solid rgba(230,57,70,0.2);color:var(--crimson);border-radius:6px;padding:4px 12px;font-size:11px;cursor:pointer;font-family:'IBM Plex Mono',monospace;letter-spacing:0.5px;}
.panic-inbox-clear:hover{background:rgba(230,57,70,0.08);}
.panic-alert-list{padding:8px 16px;max-height:260px;overflow-y:auto;}
.panic-alert-item{display:flex;align-items:flex-start;gap:14px;padding:12px 0;border-bottom:1px solid var(--border);animation:fadeIn 0.35s ease;}
.panic-alert-item:last-child{border-bottom:none;}
.panic-alert-dot{width:10px;height:10px;border-radius:50%;background:var(--crimson);box-shadow:0 0 8px var(--crimson);flex-shrink:0;margin-top:4px;animation:blink 1.2s infinite;}
.panic-alert-body{flex:1;}
.panic-alert-title{font-size:13px;font-weight:700;color:var(--crimson);}
.panic-alert-meta{font-family:'IBM Plex Mono',monospace;font-size:10px;color:var(--text3);margin-top:3px;letter-spacing:0.5px;}
.panic-alert-loc{font-size:12px;color:var(--text2);margin-top:3px;display:flex;align-items:center;gap:5px;}
.panic-alert-time{font-family:'IBM Plex Mono',monospace;font-size:10px;background:rgba(230,57,70,0.08);color:var(--crimson);border:1px solid rgba(230,57,70,0.2);border-radius:4px;padding:2px 8px;flex-shrink:0;white-space:nowrap;}

/* Panic confirmed animation */
@keyframes panicFlash{0%,100%{background:var(--crimson);}50%{background:#ff0a30;box-shadow:0 0 50px rgba(255,10,48,0.9),0 8px 18px rgba(0,0,0,0.2);}}
.panic-active{animation:panicFlash 0.6s 4 !important;}

::-webkit-scrollbar{width:5px;}
::-webkit-scrollbar-track{background:transparent;}
::-webkit-scrollbar-thumb{background:rgba(0,0,0,0.12);border-radius:3px;}
::-webkit-scrollbar-thumb:hover{background:rgba(0,0,0,0.24);}

.leaflet-container{background:#f8f9fc !important;}
.leaflet-tile{filter:none;}
.leaflet-control-zoom a{background:var(--surface)!important;color:var(--cyan)!important;border:1px solid var(--border2)!important;}
.leaflet-control-attribution{background:rgba(255,255,255,0.7)!important;color:var(--text3)!important;font-size:9px!important;}
.leaflet-control-attribution a{color:var(--cyan)!important;}

.stat,.map-card,.actions-panel,.activity-card,.patrol-card{animation:fadeIn 0.4s ease both;}
.map-card{animation-delay:0.05s;}
.actions-panel{animation-delay:0.1s;}
.activity-card{animation-delay:0.15s;}
.patrol-card{animation-delay:0.2s;}
</style>
</head>
<body>

<!-- ═══════ SIDEBAR ═══════ -->
<div class="sidebar">

  <div class="sidebar-hero">
    <img src="https://images.unsplash.com/photo-1566288623394-377af4721861?w=400&q=80"
         alt="Police patrol car"
         onerror="this.style.display='none'">
    <div class="sidebar-hero-content">
      <div class="logo-badge">
        <div class="logo-dot"></div>
        <span>Officer Portal</span>
      </div>
      <div style="font-family:'Rajdhani',sans-serif;font-size:19px;font-weight:700;letter-spacing:2px;text-transform:uppercase;color:#1a1d26;">
        Traffic<span style="color:var(--cyan);"> Dept</span>
      </div>
      <div style="font-family:'IBM Plex Mono',monospace;font-size:9px;color:var(--text3);letter-spacing:2px;text-transform:uppercase;margin-top:3px;">
        Field Operations
      </div>
    </div>
  </div>

  <div class="profile-card">
    <div class="avatar"><%= initials %></div>
    <div class="profile-name"><%= officerName %></div>
    <div class="profile-id">Officer ID: <%= officerId %></div>
    <div class="duty-badge">
      <div class="duty-dot"></div>
      <span class="duty-text">On Duty</span>
    </div>
  </div>

  <!-- ── NAVIGATION — all hrefs wired to servlet paths ── -->
  <div class="nav">
    <div class="nav-section-label">Navigation</div>

    <a href="<%= ctx %>/app/" class="active">
      <span class="nav-icon">🏠</span> Dashboard
    </a>

    <a href="<%= ctx %>/app/violations">
      <span class="nav-icon">🚨</span> Violations
      <span class="nav-badge">3</span>
    </a>

    <a href="<%= ctx %>/app/fines">
      <span class="nav-icon">💳</span> Fines
    </a>

   


    <div class="nav-section-label">System</div>

    <a href="javascript:void(0)" onclick="triggerPanic()">
      <span class="nav-icon">⚠️</span> Emergency
    </a>

    <a href="<%= ctx %>/login?action=logout" class="danger">
      <span class="nav-icon">🚪</span> Sign Out
    </a>
  </div>

  <div class="sidebar-footer">
    <div class="sys-status">
      <div class="sys-dot"></div>
      <span class="sys-label">System Online</span>
    </div>
    <div class="shift-timer" id="shiftTimer">00:00:00</div>
  </div>
</div>

<!-- ═══════ MAIN ═══════ -->
<div class="main">

  <div class="topbar">
    <div class="topbar-left">
      <div class="topbar-icon">🚔</div>
      <div>
        <div class="topbar-title">Officer Dashboard</div>
        <div class="topbar-sub">Field Command — <%= officerName %></div>
      </div>
    </div>
    <div class="topbar-right">
      <div class="alert-count">
        <div class="alert-dot"></div>
        3 Active Alerts
      </div>
      <div class="clock-widget">
        <div class="clock-time" id="clockTime">00:00:00</div>
        <div class="clock-date" id="clockDate">Loading...</div>
      </div>
    </div>
  </div>

  <div class="content">

    <div class="alert-banner" id="alertBanner">
      <div class="banner-icon">⚠️</div>
      <div class="banner-text">
        <strong>BOLO ALERT:</strong> Stolen vehicle GP-47-XZ reported in your patrol zone. White Toyota Hilux.
      </div>
      <button class="banner-close" onclick="document.getElementById('alertBanner').style.display='none'">✕</button>
    
    
    
    <style>
.officer-report-panel {
    background: var(--surface);
    border: 1px solid var(--border);
    border-radius: 14px;
    overflow: hidden;
    margin-top: 18px;
}
.officer-report-header {
    padding: 16px 20px 14px;
    border-bottom: 1px solid var(--border);
    position: relative;
}
.officer-report-header::after {
    content: '';
    position: absolute;
    bottom: 0; left: 0; right: 0;
    height: 1px;
    background: linear-gradient(90deg, transparent, var(--cyan), transparent);
    opacity: 0.15;
}
.officer-report-body {
    padding: 16px;
    display: grid;
    grid-template-columns: 1fr 1fr 1fr;
    gap: 12px;
}
@media(max-width: 900px) {
    .officer-report-body { grid-template-columns: 1fr; }
}
.off-rpt-btn {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: 8px;
    padding: 18px 12px;
    border-radius: 10px;
    border: 1px solid;
    cursor: pointer;
    font-family: 'Rajdhani', sans-serif;
    font-size: 13px;
    font-weight: 700;
    letter-spacing: 1px;
    text-transform: uppercase;
    transition: all 0.18s;
    text-decoration: none;
}
.off-rpt-btn:hover { transform: translateY(-3px); }
.off-rpt-icon { font-size: 24px; line-height: 1; }
.off-rpt-sub {
    font-family: 'IBM Plex Mono', monospace;
    font-size: 8.5px;
    opacity: 0.65;
    letter-spacing: 0.5px;
    font-weight: 400;
    text-transform: none;
    text-align: center;
}
/* Colours matching dashboard theme */
.btn-violations {
    border-color: rgba(230,57,70,0.3);
    color: var(--crimson);
    background: rgba(230,57,70,0.06);
}
.btn-violations:hover {
    background: rgba(230,57,70,0.13);
    border-color: rgba(230,57,70,0.5);
    box-shadow: 0 0 16px rgba(230,57,70,0.15);
}
.btn-fines {
    border-color: rgba(244,162,97,0.3);
    color: var(--amber);
    background: rgba(244,162,97,0.06);
}
.btn-fines:hover {
    background: rgba(244,162,97,0.13);
    border-color: rgba(244,162,97,0.5);
    box-shadow: 0 0 16px rgba(244,162,97,0.2);
}
.btn-shift {
    border-color: rgba(0,122,255,0.25);
    color: var(--cyan);
    background: rgba(0,122,255,0.05);
}
.btn-shift:hover {
    background: rgba(0,122,255,0.12);
    border-color: rgba(0,122,255,0.45);
    box-shadow: 0 0 16px rgba(0,122,255,0.2);
}
</style>

<!-- ═══ OFFICER PDF REPORTS PANEL ═══════════════════════════════ -->
<div class="officer-report-panel">

    <div class="officer-report-header">
        <div class="card-title">📄 PDF Reports</div>
    </div>

    <div class="officer-report-body">

        <!-- Button 1: Violations Report -->
        <a href="<%= ctx %>/app/officer/report?type=violations"
           target="_blank" class="off-rpt-btn btn-violations">
            <div class="off-rpt-icon">🚨</div>
            <div>Violations Report</div>
            <div class="off-rpt-sub">All recorded violations</div>
        </a>

        <!-- Button 2: Fines Report -->
        <a href="<%= ctx %>/app/officer/report?type=fines"
           target="_blank" class="off-rpt-btn btn-fines">
            <div class="off-rpt-icon">💳</div>
            <div>Fines Report</div>
            <div class="off-rpt-sub">All fines + payment status</div>
        </a>

        <!-- Button 3: Full Shift Report -->
        <a href="<%= ctx %>/app/officer/report?type=shift"
           target="_blank" class="off-rpt-btn btn-shift">
            <div class="off-rpt-icon">📋</div>
            <div>Full Shift Report</div>
            <div class="off-rpt-sub">Violations + fines + summary</div>
        </a>

    </div>
</div>

    
    
    
    </div>

    <!-- PANIC ALERT INBOX — shown only when alerts exist -->
    <div class="panic-inbox" id="panicInbox">
      <div class="panic-inbox-header">
        <div class="panic-inbox-title">
          🚨 PANIC ALERTS
          <span class="panic-inbox-count" id="panicInboxCount">0</span>
        </div>
        <button class="panic-inbox-clear" onclick="clearPanicAlerts()">Clear All</button>
      </div>
      <div class="panic-alert-list" id="panicAlertList"></div>
    </div>

    <!-- Stats — clicking each goes to the relevant page -->
    <div class="stats-row">
      <div class="stat s1" onclick="location.href='<%= ctx %>/app/violations'" title="View all violations">
        <div class="stat-icon">🚦</div>
        <div class="stat-lbl">Stops Today</div>
        <div class="stat-val">12</div>
        <div class="stat-sub">Patrol shift</div>
        <div class="stat-trend trend-up">+4 ↑</div>
      </div>
      <div class="stat s2" onclick="location.href='<%= ctx %>/app/violations'" title="View violations">
        <div class="stat-icon">⚠</div>
        <div class="stat-lbl">Violations</div>
        <div class="stat-val">7</div>
        <div class="stat-sub">Issued today</div>
        <div class="stat-trend trend-up">+2 ↑</div>
      </div>
      <div class="stat s3" onclick="location.href='<%= ctx %>/app/voilation_officer'" title="View fines">
        <div class="stat-icon">💳</div>
        <div class="stat-lbl">Fines (ZAR)</div>
        <div class="stat-val">2,400</div>
        <div class="stat-sub">Collected today</div>
        <div class="stat-trend trend-up">+500 ↑</div>
      </div>
      <div class="stat s4" onclick="location.href='<%= ctx %>/app/violations?filter=cleared'" title="View cleared incidents">
        <div class="stat-icon">✅</div>
        <div class="stat-lbl">Cleared</div>
        <div class="stat-val">5</div>
        <div class="stat-sub">Incidents resolved</div>
        <div class="stat-trend trend-down">On track ✓</div>
      </div>
    </div>

    <div class="dash-grid">

      <!-- MAP -->
      <div class="map-card">
        <div class="map-card-header">
          <div class="card-title">Patrol Zone &amp; Location</div>
          <div class="map-meta">
            <span class="badge-live" id="connectionStatus">GPS Active</span>
          </div>
        </div>
        <div id="map"></div>
        <div class="map-footer">
          <div class="gps-coords" id="gpsCoords">Acquiring signal...</div>
          <div class="zone-badge">Zone A-7</div>
        </div>
      </div>

      <!-- QUICK ACTIONS — all wired to real pages -->
      <div class="actions-panel">
        <div class="actions-header">
          <div class="card-title">Quick Actions</div>
        </div>
        <div class="actions-body">

          

          <!-- Issue Fine → fines/new -->
 <a href="<%= ctx %>/app/officer-violations" class="action-btn btn-orange">
    <div class="action-btn-icon">💳</div>
    <div class="action-btn-label">Issue Fine</div>
    <div class="action-btn-sub">Create notice</div>
</a>

          <!-- Accident → violations/new?type=accident -->
       

          <!-- Vehicle lookup → vehicles (with search param) -->
          <a href="<%= ctx %>/app/vehicles" class="action-btn btn-purple">
            <div class="action-btn-icon">🚗</div>
            <div class="action-btn-label">Vehicle</div>
            <div class="action-btn-sub">Database lookup</div>
          </a>

          <!-- Driver lookup → drivers -->
          <a href="<%= ctx %>/app/drivers" class="action-btn btn-teal">
            <div class="action-btn-icon">👤</div>
            <div class="action-btn-label">Driver</div>
            <div class="action-btn-sub">Record search</div>
          </a>

        </div>
      </div>
    </div>

    <div class="bottom-grid">

      <!-- RECENT ACTIVITY -->
      <div class="activity-card">
        <div class="activity-header">
          <div class="card-title">Recent Activity</div>
          <a href="<%= ctx %>/app/violations" style="font-family:'IBM Plex Mono',monospace;font-size:10px;color:var(--cyan);text-decoration:none;">View all →</a>
        </div>
        <div class="activity-list" id="activityList">
          <div class="activity-item">
            <div class="act-indicator act-stop"></div>
            <div class="act-body">
              <div class="act-title">Traffic Stop — GP 42 BZ</div>
              <div class="act-meta">19:34 · N4 Highway Eastbound</div>
            </div>
            <div class="act-badge ab-stop">Stop</div>
          </div>
          <div class="activity-item">
            <div class="act-indicator act-fine"></div>
            <div class="act-body">
              <div class="act-title">Fine Issued — Speeding 120/80</div>
              <div class="act-meta">18:51 · Schonland Drive</div>
            </div>
            <div class="act-badge ab-fine">Fine</div>
          </div>
          <div class="activity-item">
            <div class="act-indicator act-accident"></div>
            <div class="act-body">
              <div class="act-title">Accident Report Filed — 2 vehicles</div>
              <div class="act-meta">17:22 · eMalahleni CBD</div>
            </div>
            <div class="act-badge ab-accident">Incident</div>
          </div>
          <div class="activity-item">
            <div class="act-indicator act-search"></div>
            <div class="act-body">
              <div class="act-title">Vehicle Search — White Hilux</div>
              <div class="act-meta">16:45 · Vosman area</div>
            </div>
            <div class="act-badge ab-search">Search</div>
          </div>
          <div class="activity-item">
            <div class="act-indicator act-stop"></div>
            <div class="act-body">
              <div class="act-title">Traffic Stop — NW 19 JD</div>
              <div class="act-meta">16:10 · President Avenue</div>
            </div>
            <div class="act-badge ab-stop">Stop</div>
          </div>
        </div>
      </div>

      <!-- PATROL ZONE -->
      <div class="patrol-card">
        <div class="patrol-img-wrap">
          <img src="https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?w=600&q=80"
               alt="Patrol road"
               onerror="this.src='https://images.unsplash.com/photo-1449965408869-eaa3f722e40d?w=600&q=80'">
          <div class="patrol-img-overlay"></div>
          <div class="patrol-img-content">
            <div class="patrol-zone-label">Current Zone</div>
            <div class="patrol-zone-name">Sector A-7</div>
            <div class="patrol-zone-sub">eMalahleni / N4 Corridor</div>
          </div>
        </div>
        <div class="patrol-stats">
          <div class="p-stat">
            <div class="p-stat-val">06:00</div>
            <div class="p-stat-lbl">Shift Start</div>
          </div>
          <div class="patrol-divider"></div>
          <div class="p-stat">
            <div class="p-stat-val" id="hoursOnDuty">0h 0m</div>
            <div class="p-stat-lbl">On Duty</div>
          </div>
          <div class="patrol-divider"></div>
          <div class="p-stat">
            <div class="p-stat-val">18:00</div>
            <div class="p-stat-lbl">Shift End</div>
          </div>
        </div>
      </div>

    </div>
  </div>
</div>

<!-- PANIC -->
<button class="panic-button" onclick="triggerPanic()">
  <div class="panic-icon">⚠️</div>
  <div class="panic-label">PANIC</div>
</button>

<!-- CAMERA MODAL -->
<div class="modal-overlay" id="cameraModal">
  <div class="modal">
    
      <!-- After capture, jump to vehicle search with the plate pre-filled -->
      <div id="plateActionBar" style="display:none;margin-top:10px;text-align:center;">
        <a id="lookupPlateLink" href="#"
           style="font-family:'IBM Plex Mono',monospace;font-size:12px;color:var(--cyan);text-decoration:none;
                  border:1px solid rgba(0,122,255,0.3);border-radius:6px;padding:8px 18px;display:inline-block;margin-top:4px;">
          🔍 Look up this plate in Vehicles →
        </a>
      </div>
    </div>
  </div>
</div>

<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
<script>
const CTX = '<%= ctx %>';   // make Java context path available to JS

/* ─── CLOCK ─── */
function updateClock(){
  const now = new Date();
  document.getElementById('clockTime').textContent =
    now.toLocaleTimeString('en-ZA',{hour:'2-digit',minute:'2-digit',second:'2-digit'});
  document.getElementById('clockDate').textContent =
    now.toLocaleDateString('en-ZA',{weekday:'short',day:'numeric',month:'short',year:'numeric'});
}
setInterval(updateClock,1000); updateClock();

/* ─── SHIFT TIMER ─── */
const shiftStart = new Date(); shiftStart.setHours(6,0,0,0);
function updateShiftTimer(){
  const now = new Date();
  const diff = Math.max(0, now - shiftStart);
  const h = Math.floor(diff/3600000);
  const m = Math.floor((diff%3600000)/60000);
  const s = Math.floor((diff%60000)/1000);
  document.getElementById('shiftTimer').textContent =
    String(h).padStart(2,'0')+':'+String(m).padStart(2,'0')+':'+String(s).padStart(2,'0');
  document.getElementById('hoursOnDuty').textContent = h+'h '+m+'m';
}
setInterval(updateShiftTimer,1000); updateShiftTimer();

/* ─── CAMERA ─── */
var cameraStream = null;
function openCamera(){
  document.getElementById('cameraModal').classList.add('open');
  document.getElementById('scanResult').classList.remove('show');
  document.getElementById('plateActionBar').style.display='none';
  navigator.mediaDevices.getUserMedia({video:{facingMode:'environment'},audio:false})
    .then(stream => { cameraStream=stream; document.getElementById('cameraFeed').srcObject=stream; })
    .catch(err => { alert('Camera unavailable: '+err.message); document.getElementById('cameraModal').classList.remove('open'); });
}
function closeCamera(){
  if(cameraStream){ cameraStream.getTracks().forEach(t=>t.stop()); cameraStream=null; }
  document.getElementById('cameraModal').classList.remove('open');
  document.getElementById('cameraFeed').srcObject=null;
}
function captureFrame(){
  var video = document.getElementById('cameraFeed');
  var canvas = document.createElement('canvas');
  canvas.width=video.videoWidth||640; canvas.height=video.videoHeight||480;
  canvas.getContext('2d').drawImage(video,0,0,canvas.width,canvas.height);
  var fakePlates=['GP 47 XZ','WC 112 GH','NW 88 AA','MP 33 TK','GP 02 FB'];
  var plate = fakePlates[Math.floor(Math.random()*fakePlates.length)];
  document.getElementById('scannedPlate').textContent = plate;
  document.getElementById('scanResult').classList.add('show');
  // Show "look up" link wired to the vehicles page with a search query
  var link = document.getElementById('lookupPlateLink');
  link.href = CTX+'/app/vehicles?search='+encodeURIComponent(plate);
  document.getElementById('plateActionBar').style.display='block';
  addActivity('Plate Scanned — '+plate,'Scan','ab-search','act-search');
}

/* ─── ACTIVITY LOG ─── */
function addActivity(title,badge,badgeClass,dotClass,location){
  location = location||'Current location';
  var list = document.getElementById('activityList');
  var now = new Date().toLocaleTimeString('en-ZA',{hour:'2-digit',minute:'2-digit'});
  var item = document.createElement('div');
  item.className='activity-item';
  item.innerHTML =
    '<div class="act-indicator '+dotClass+'"></div>'+
    '<div class="act-body">'+
      '<div class="act-title">'+title+'</div>'+
      '<div class="act-meta">'+now+' · '+location+'</div>'+
    '</div>'+
    '<div class="act-badge '+badgeClass+'">'+badge+'</div>';
  list.insertBefore(item,list.firstChild);
  while(list.children.length>8) list.removeChild(list.lastChild);
}

/* ─── GPS & MAP ─── */
var mapObj = null, mapMarker = null;
function initMap(lat,lon){
  if(!mapObj){
    mapObj = L.map('map',{zoomControl:true,attributionControl:true}).setView([lat,lon],14);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',{
      attribution:'&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
    }).addTo(mapObj);
    var icon = L.divIcon({
      className:'',
      html:'<div style="width:18px;height:18px;border-radius:50%;background:#007aff;border:2px solid #fff;box-shadow:0 0 12px rgba(0,122,255,0.8);"></div>',
      iconSize:[18,18],iconAnchor:[9,9]
    });
    mapMarker = L.marker([lat,lon],{icon:icon}).addTo(mapObj);
    mapMarker.bindPopup('<b style="font-family:monospace">Officer <%= officerName %></b><br>Zone A-7').openPopup();
  } else {
    mapMarker.setLatLng([lat,lon]);
    mapObj.setView([lat,lon],mapObj.getZoom());
  }
  document.getElementById('gpsCoords').textContent = lat.toFixed(6)+'°, '+lon.toFixed(6)+'°';
}

/* ─── PANIC ─── */
var panicGpsLat = null, panicGpsLon = null, panicAddress = 'Location unavailable';
var lastPanicPoll = 0; // epoch ms of last seen alert
var panicAlerts   = []; // client-side store

// Capture GPS coords continuously so panic always has current position
function updateGPS(){
  if(!navigator.geolocation){ initMap(-25.8553,29.2364); return; }
  navigator.geolocation.getCurrentPosition(
    function(pos){
      panicGpsLat = pos.coords.latitude;
      panicGpsLon = pos.coords.longitude;
      panicAddress = panicGpsLat.toFixed(6)+'°, '+panicGpsLon.toFixed(6)+'°';
      initMap(pos.coords.latitude, pos.coords.longitude);
      var st = document.getElementById('connectionStatus');
      st.className='badge-live'; st.textContent='GPS Active';
    },
    function(){
      initMap(-25.8553,29.2364);
      panicAddress = 'GPS unavailable';
      document.getElementById('gpsCoords').textContent='GPS unavailable — using default';
      var st = document.getElementById('connectionStatus');
      st.className='badge-offline'; st.textContent='GPS Offline';
    },
    {enableHighAccuracy:true,timeout:8000}
  );
}
updateGPS(); setInterval(updateGPS,10000);

function triggerPanic(){
  if(!confirm('⚠️ ACTIVATE EMERGENCY PANIC BUTTON?\nThis will alert dispatch and ALL officers.')){
    return;
  }

  var btn = document.querySelector('.panic-button');
  btn.classList.add('panic-active');
  btn.disabled = true;

  var body = new URLSearchParams();
  body.append('lat',         panicGpsLat  != null ? panicGpsLat  : '');
  body.append('lon',         panicGpsLon  != null ? panicGpsLon  : '');
  body.append('address',     panicAddress);
  body.append('officerId',   '<%= officerId %>');
  body.append('officerName', '<%= officerName %>');

  fetch(CTX + '/app/panic', {
    method: 'POST',
    headers: {'Content-Type':'application/x-www-form-urlencoded'},
    body: body.toString()
  })
  .then(function(r){ return r.json(); })
  .then(function(data){
    if(data.status === 'ok'){
      addActivity('⚠️ PANIC BUTTON ACTIVATED — dispatching','PANIC','ab-accident','act-accident', panicAddress);
      // force immediate poll so own alert appears in inbox too
      pollPanicAlerts();
      // re-enable button after 10 s cooldown
      setTimeout(function(){
        btn.classList.remove('panic-active');
        btn.disabled = false;
      }, 10000);
    }
  })
  .catch(function(err){
    alert('⚠️ Could not send panic alert: ' + err.message +
          '\n\nCall dispatch manually: 0861 400 800');
    btn.classList.remove('panic-active');
    btn.disabled = false;
  });
}

/* ─── PANIC INBOX — poll every 5 s ─── */
function pollPanicAlerts(){
  fetch(CTX + '/app/panic?since=' + lastPanicPoll)
  .then(function(r){ return r.json(); })
  .then(function(alerts){
    if(!alerts.length) return;

    alerts.forEach(function(a){
      // Avoid duplicates
      if(panicAlerts.some(function(x){ return x.id === a.id; })) return;

      panicAlerts.unshift(a);
      renderPanicAlert(a);
      lastPanicPoll = Math.max(lastPanicPoll, parseInt(a.timestamp));

      // Play browser notification if supported
      if('Notification' in window && Notification.permission === 'granted'){
        new Notification('🚨 PANIC ALERT', {
          body: a.officerName + ' at ' + a.address,
          icon: CTX + '/favicon.ico'
        });
      }
    });

    // Show inbox
    var inbox = document.getElementById('panicInbox');
    inbox.classList.add('has-alerts');
    document.getElementById('panicInboxCount').textContent = panicAlerts.length;
  })
  .catch(function(){}); // silent fail — network may be temporarily down
}

function renderPanicAlert(a){
  var list = document.getElementById('panicAlertList');
  var item = document.createElement('div');
  item.className = 'panic-alert-item';
  item.id = 'pa-' + a.id;

  var mapsLink = (a.lat && a.lon)
    ? '<a href="https://maps.google.com/?q='+a.lat+','+a.lon+'" target="_blank" '+
      'style="color:var(--cyan);text-decoration:none;font-size:11px;">📍 Open in Maps</a>'
    : '';

  item.innerHTML =
    '<div class="panic-alert-dot"></div>'+
    '<div class="panic-alert-body">'+
      '<div class="panic-alert-title">🚨 PANIC — '+escHtml(a.officerName)+'</div>'+
      '<div class="panic-alert-meta">Officer ID: '+escHtml(a.officerId)+'</div>'+
      '<div class="panic-alert-loc">📍 '+escHtml(a.address)+'&nbsp;&nbsp;'+mapsLink+'</div>'+
    '</div>'+
    '<div class="panic-alert-time">'+escHtml(a.timeFormatted)+'</div>';

  list.insertBefore(item, list.firstChild);
}

function clearPanicAlerts(){
  panicAlerts = [];
  document.getElementById('panicAlertList').innerHTML = '';
  document.getElementById('panicInboxCount').textContent = '0';
  document.getElementById('panicInbox').classList.remove('has-alerts');
}

function escHtml(s){
  return (s||'').replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');
}

// Request notification permission on load
if('Notification' in window && Notification.permission === 'default'){
  Notification.requestPermission();
}

// Start polling
pollPanicAlerts();
setInterval(pollPanicAlerts, 5000);

/* ─── CLOSE MODAL ON BACKDROP ─── */
document.getElementById('cameraModal').addEventListener('click',function(e){
  if(e.target===this) closeCamera();
});
</script>
</body>
</html>
