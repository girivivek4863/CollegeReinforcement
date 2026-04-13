<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.Calendar" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.format.TextStyle" %>
<%@ page import="java.util.Locale" %>
<%@ page import="com.college.model.User" %>
<%@ page import="com.college.model.Announcement" %>
<%@ page import="com.college.model.Timetable" %>
<%@ page import="com.college.dao.DBConnection" %>
<%@ page import="com.college.dao.AnnouncementDAO" %>
<%@ page import="com.college.dao.TimetableDAO" %>

<%
    // --- DYNAMIC GREETING LOGIC ---
    Calendar c = Calendar.getInstance();
    int timeOfDay = c.get(Calendar.HOUR_OF_DAY);
    String greeting;
    if(timeOfDay >= 0 && timeOfDay < 12){ greeting = "Good Morning"; }
    else if(timeOfDay >= 12 && timeOfDay < 16){ greeting = "Good Afternoon"; }
    else { greeting = "Good Evening"; }

    // --- USER LOGIC ---
    String userName = "Student"; 
    String userInitial = "S";
    User currentUser = (User) session.getAttribute("userObj");
    if(currentUser != null) {
        userName = currentUser.getFullName(); 
        if(userName != null && !userName.isEmpty()){
            userInitial = String.valueOf(userName.charAt(0)).toUpperCase();
        }
    }

    // --- FETCH ANNOUNCEMENTS FROM DB ---
    AnnouncementDAO annDao = new AnnouncementDAO(DBConnection.getConnection());
    List<Announcement> annList = annDao.getAllAnnouncements(); 

    // --- FETCH TIMETABLE FROM DB (Globally available for this page) ---
    String currentDay = LocalDate.now().getDayOfWeek().getDisplayName(TextStyle.FULL, Locale.ENGLISH);
    TimetableDAO stdDao = new TimetableDAO(DBConnection.getConnection());
    List<Timetable> todayClasses = stdDao.getTimetableByDay(currentDay);
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Smart Dashboard | CollegeReinforcement</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
        /* --- GLOBAL THEME VARIABLES (RED THEME) --- */
        :root {
            --bg-body: #F0F2F5;
            --bg-card: #FFFFFF; 
            --text-primary: #2B3674;
            --text-secondary: #A3AED0;
            
            --accent-color: #D32F2F; 
            --accent-gradient: linear-gradient(135deg, #D32F2F 0%, #FF5252 100%);
            
            --success-color: #05CD99;
            --warning-color: #FFB547; 
            --danger-color: #EE5D50; 
            --border-radius: 24px;
            --shadow-soft: 0px 10px 30px rgba(112, 144, 176, 0.15);
            --shadow-deep: 10px 20px 50px rgba(112, 144, 176, 0.2);
            
            --sidebar-width-open: 260px; 
            --sidebar-width-closed: 90px; 
            
            --accent-tint: rgba(211, 47, 47, 0.06); 
        }

        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Poppins', sans-serif; }
        body { background-color: var(--bg-body); color: var(--text-primary); display: flex; height: 100vh; overflow: hidden; padding: 15px; gap: 20px; }

        /* --- AESTHETIC FLOATING SIDEBAR --- */
        .sidebar { 
            width: var(--sidebar-width-open); 
            background-color: var(--bg-card); 
            padding: 30px 20px; 
            display: flex; 
            flex-direction: column; 
            transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1); 
            overflow: hidden; 
            z-index: 100;
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-deep);
            height: calc(100vh - 30px);
        }

        .sidebar.collapsed { width: var(--sidebar-width-closed); padding: 30px 10px; align-items: center; }
        .sidebar.collapsed .nav-links, .sidebar.collapsed .logo-container { width: 100%; display: flex; flex-direction: column; align-items: center; }
        .sidebar.collapsed .nav-links a { justify-content: center; padding: 0; width: 50px; height: 50px; }
        .sidebar.collapsed .link-text { display: none; }
        
        .logo-container { margin-bottom: 40px; display: flex; align-items: center; justify-content: center; height: 50px; cursor: pointer; }
        .logo-img { max-width: 100%; height: auto; max-height: 50px; transition: 0.3s; }
        .full-logo { display: block; } .circle-logo { display: none; } 
        .sidebar.collapsed .full-logo { display: none; } .sidebar.collapsed .circle-logo { display: block; max-height: 45px; }

        .nav-links { list-style: none; width: 100%; display: flex; flex-direction: column; gap: 10px; } 
        
        .nav-links a { 
            display: flex; align-items: center; gap: 15px; padding: 12px 20px; 
            color: var(--text-secondary); text-decoration: none; font-weight: 500; 
            border-radius: 16px; transition: all 0.3s ease; position: relative; overflow: hidden;
        }
        
        .nav-links a:hover, .nav-links a.active { 
            color: var(--accent-color); 
            background: var(--accent-tint);
            transform: scale(1.02);
        }
        
        .nav-links i { font-size: 20px; width: 25px; text-align: center; transition: 0.3s; }
        
        /* --- MAIN CONTENT --- */
        .main-content { 
            flex-grow: 1; 
            display: flex; flex-direction: column; gap: 20px; 
            padding-right: 5px;
            height: 100%;
            overflow: hidden; /* Tablet/Desktop no scroll */
        }
        
        ::-webkit-scrollbar { width: 8px; }
        ::-webkit-scrollbar-thumb { background: #ccc; border-radius: 4px; }
        ::-webkit-scrollbar-thumb:hover { background: var(--text-secondary); }

        .header { display: flex; justify-content: space-between; align-items: center; padding: 10px 0; flex-shrink: 0; }
        
        #live-clock-container { font-family: 'Poppins', sans-serif; }
        #live-date { font-size: 26px; font-weight: 700; color: var(--text-primary); letter-spacing: -0.5px; }
        #live-day { font-size: 14px; color: var(--text-secondary); font-weight: 500; }

        .search-bar { background: var(--bg-card); padding: 10px 20px; border-radius: 30px; display: flex; align-items: center; gap: 10px; width: 300px; box-shadow: var(--shadow-soft); border: 1px solid transparent; transition: 0.3s; }
        .search-bar:focus-within { border-color: var(--accent-color); box-shadow: 0 0 15px rgba(211, 47, 47, 0.1); }
        .search-bar input { border: none; outline: none; width: 100%; color: var(--text-primary); font-size: 14px; }
        
        .icon-btn { width: 45px; height: 45px; border-radius: 50%; background: var(--bg-card); display: flex; align-items: center; justify-content: center; color: var(--text-secondary); box-shadow: var(--shadow-soft); cursor: pointer; transition: 0.3s; font-weight: 600; }
        .icon-btn:hover { transform: translateY(-3px); color: var(--accent-color); }

        /* --- LAYOUT FIXES FOR NO-SCROLL DESKTOP --- */
        .new-layout { 
            display: flex; flex-direction: column; gap: 20px; 
            flex: 1; 
            min-height: 0; 
        }
        
        .row-top { display: flex; gap: 25px; flex: 1.1; min-height: 0; }
        .row-middle { display: flex; gap: 25px; flex: 1; min-height: 0; }

        .announcement-wrapper { flex: 6.5; border-radius: var(--border-radius); overflow: hidden; box-shadow: var(--shadow-soft); position: relative; height: 100%; }
        .library-wrapper { flex: 3.5; background: var(--bg-card); border-radius: var(--border-radius); box-shadow: var(--shadow-soft); padding: 25px; display: flex; flex-direction: column; height: 100%; }

        .timetable-card { flex: 4; background: var(--bg-card); border-radius: var(--border-radius); padding: 25px; box-shadow: var(--shadow-soft); display: flex; flex-direction: column; height: 100%; }
        .pills-container { flex: 2; display: flex; flex-direction: column; gap: 15px; justify-content: space-between; height: 100%; }
        .clubs-card { flex: 4; background: var(--bg-card); border-radius: var(--border-radius); padding: 25px; box-shadow: var(--shadow-soft); display: flex; flex-direction: column; height: 100%; }

        .widget-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; flex-shrink: 0; }
        .widget-title { font-size: 18px; font-weight: 700; color: var(--text-primary); }
        .view-all { font-size: 12px; color: var(--text-secondary); cursor: pointer; } .view-all:hover { color: var(--accent-color); }

        .tt-list-container, .club-list-container { flex-grow: 1; overflow-y: auto; padding-right: 5px; }

        .nav-pill { 
            background: #E8EBF3; color: #555; text-decoration: none; 
            border-radius: 18px; text-align: center; font-weight: 600; font-size: 14px;
            transition: 0.3s; display: flex; align-items: center; justify-content: center; 
            flex: 1; box-shadow: 0 4px 10px rgba(0,0,0,0.05);
        }
        .nav-pill:hover { background: var(--text-primary); color: white; transform: scale(1.02); }

        .tt-row { display: flex; gap: 15px; margin-bottom: 12px; align-items: center; padding: 10px; border-radius: 12px; background: #F8F9FC; }
        .tt-time { font-size: 12px; font-weight: 700; color: var(--accent-color); width: 60px; }
        .tt-sub { font-size: 14px; font-weight: 600; color: var(--text-primary); }
        .tt-loc { font-size: 11px; color: var(--text-secondary); margin-left: auto; }

        .club-item { display: flex; align-items: center; gap: 15px; margin-bottom: 15px; padding-bottom: 15px; border-bottom: 1px solid #eee; }
        .club-icon { width: 40px; height: 40px; background: #E3F2FD; color: #2196F3; border-radius: 10px; display: flex; align-items: center; justify-content: center; flex-shrink: 0;}

        .slide { position: absolute; top: 0; left: 0; width: 100%; height: 100%; background-size: cover; background-position: center; opacity: 0; transition: 0.8s; }
        .slide.active { opacity: 1; }
        .slide-overlay { position: absolute; top: 0; left: 0; width: 100%; height: 100%; background: linear-gradient(90deg, rgba(0,0,0,0.7) 0%, rgba(0,0,0,0.1) 100%); }
        .slide-content { position: relative; z-index: 2; padding: 40px; color: white; display: flex; flex-direction: column; justify-content: center; height: 100%; width: 70%; }
        .slide-content h2 { font-size: 32px; margin-bottom: 10px; text-shadow: 0 4px 10px rgba(0,0,0,0.3); }
        .btn-slide { padding: 10px 25px; background: white; color: black; border:none; border-radius: 20px; font-weight: 700; cursor: pointer; width: fit-content; margin-top: 20px; }
        .slider-nav { position: absolute; bottom: 20px; right: 20px; display: flex; gap: 10px; z-index: 10; }
        .nav-arrow { background: rgba(255,255,255,0.2); width: 40px; height: 40px; border-radius: 50%; display:flex; align-items:center; justify-content:center; color:white; cursor:pointer; backdrop-filter: blur(5px); }
        .nav-arrow:hover { background: white; color: black; }
        
        /* --- TIMETABLE MODAL CSS --- */
        .modal-overlay { display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0, 0, 0, 0.5); z-index: 1000; justify-content: center; align-items: center; backdrop-filter: blur(5px); }
        .modal-box { background: var(--bg-card); width: 90%; max-width: 500px; border-radius: var(--border-radius); padding: 30px; box-shadow: var(--shadow-deep); position: relative; animation: slideDown 0.3s ease-out; }
        @keyframes slideDown { from { transform: translateY(-50px); opacity: 0; } to { transform: translateY(0); opacity: 1; } }
        .modal-close { position: absolute; top: 20px; right: 20px; cursor: pointer; font-size: 20px; color: var(--text-secondary); transition: 0.3s; }
        .modal-close:hover { color: var(--danger-color); transform: scale(1.1); }
        .modal-title { font-size: 20px; font-weight: 700; color: var(--text-primary); margin-bottom: 20px; border-bottom: 2px solid #eee; padding-bottom: 10px; }

        /* ======== COLLEGE REINFORCEMENT RESPONSIVE FIXES ======== */

        @media screen and (max-width: 1024px) {
            body { padding: 10px; gap: 10px; }
            .main-content { overflow-y: auto; } /* Enable scroll for mobile/small screens */
            .new-layout { flex: none; display: block; height: auto; overflow: visible; }
            .row-top, .row-middle { 
                flex-direction: column; 
                height: auto; 
                display: flex;
                gap: 20px;
                margin-bottom: 20px;
            }
            .announcement-wrapper { height: 250px; }
            .library-wrapper, .timetable-card, .clubs-card { height: auto; min-height: 250px; }
            .announcement-wrapper, .library-wrapper, .timetable-card, .pills-container, .clubs-card { width: 100%; flex: none; }
            .pills-container { flex-direction: row; flex-wrap: wrap; gap: 15px; height: auto;}
            .nav-pill { flex: 1 1 45%; height: 60px; min-height: 60px; }
            .header { flex-wrap: wrap; gap: 15px; }
            .search-bar { width: 100%; max-width: 100%; }
        }

        @media screen and (max-width: 768px) {
            .slide-content { width: 100%; padding: 20px; }
            .slide-content h2 { font-size: 24px; }
            .sidebar:not(.collapsed) {
                position: absolute;
                z-index: 1000;
                height: 100%;
            }
        }
        
        /* --- PROFILE DROPDOWN CSS --- */
        .profile-section { position: relative; } 
        .profile-trigger { cursor: pointer; position: relative; }

        .profile-dropdown {
            display: none; 
            position: absolute;
            top: calc(100% + 15px);
            right: 0;
            width: 320px;
            background: var(--bg-card);
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-deep);
            z-index: 101; 
            padding: 25px;
            overflow: hidden;
            animation: slideDown 0.3s ease-out; 
        }
        
        .profile-dropdown.active { display: block; }

        .dropdown-header {
            display: flex; align-items: center; gap: 15px; margin-bottom: 20px;
            padding-bottom: 20px; border-bottom: 2px solid #eee;
        }
        
        .profile-circle {
            width: 60px; height: 60px; border-radius: 50%; color: white;
            display: flex; align-items: center; justify-content: center;
            font-weight: 700; font-size: 24px; box-shadow: var(--shadow-soft);
        }
        
        .user-details { display: flex; flex-direction: column; }
        .user-name { font-size: 20px; font-weight: 700; color: var(--text-primary); word-break: break-all; }

        .dropdown-links { list-style: none; width: 100%; display: flex; flex-direction: column; gap: 10px; }
        
        .dropdown-links a {
            display: flex; align-items: center; gap: 15px; padding: 15px 20px; color: #555;
            text-decoration: none; font-weight: 500; font-size: 14px;
            border-radius: 16px; transition: all 0.3s ease; position: relative;
        }
        
        .dropdown-links a:hover { background: var(--accent-tint); color: var(--accent-color); transform: scale(1.02); }
        .dropdown-links i:not(.arrow-right) { font-size: 18px; width: 20px; text-align: center; color: var(--text-secondary); transition: 0.3s; }
        .dropdown-links a:hover i:not(.arrow-right) { color: var(--accent-color); }
        .arrow-right { margin-left: auto; font-size: 12px; color: var(--text-secondary); transition: 0.3s; }
        .dropdown-links a:hover .arrow-right { color: var(--accent-color); transform: translateX(3px); }

    </style>
</head>
<body>

    <div class="sidebar" id="sidebar">
        <div class="logo-container" id="sidebarToggle">
            <img src="${pageContext.request.contextPath}/images/college_logo.png" alt="Logo" class="logo-img full-logo">
            <img src="${pageContext.request.contextPath}/images/college_circle_logo.png" alt="Logo" class="logo-img circle-logo">
        </div>
        
        <ul class="nav-links">
            <li><a href="#" onclick="showSection('dashboard', this)" class="active"><i class="fa-solid fa-house"></i> <span class="link-text">Dashboard</span></a></li>
            <li><a href="#" onclick="showSection('academic', this)"><i class="fa-solid fa-book-open"></i> <span class="link-text">Academic</span></a></li>
            <li><a href="#" onclick="showSection('library', this)"><i class="fa-solid fa-book"></i> <span class="link-text">Library</span></a></li>
            <li><a href="#" onclick="showSection('hostel', this)"><i class="fa-solid fa-bed"></i> <span class="link-text">Hostel</span></a></li>
            <li><a href="#" onclick="showSection('lostfound', this)"><i class="fa-solid fa-search-location"></i> <span class="link-text">Lost &amp; Found</span></a></li>
            <li><a href="#" onclick="showSection('clubs', this)"><i class="fa-solid fa-users"></i> <span class="link-text">Clubs</span></a></li>
            <li><a href="#" onclick="showSection('navigate', this)"><i class="fa-solid fa-map-location-dot"></i> <span class="link-text">Navigate</span></a></li>
            <li><a href="#" onclick="showSection('feedback', this)"><i class="fa-solid fa-comment-dots"></i> <span class="link-text">Feedback</span></a></li>
        </ul>
    </div>

    <div class="main-content">
        
        <div class="header">
            <div id="live-clock-container">
                <div id="live-date"></div>
                <div id="live-day"></div>
            </div>
            
            <div style="display: flex; gap: 20px; align-items: center;">
                <div class="search-bar">
                    <i class="fa-solid fa-magnifying-glass" style="color: var(--text-secondary);"></i>
                    <input type="text" placeholder="Search resources...">
                </div>
                
                <div class="icon-btn"><i class="fa-solid fa-bell"></i></div> 
                <div class="profile-section">
                    <div class="icon-btn profile-trigger" style="background: var(--accent-color); color: white;" id="profileTrigger" onclick="toggleProfileDropdown()">
                        <%= userInitial %>
                    </div>
                    
                    <div class="profile-dropdown" id="profileDropdown">
                        <div class="dropdown-header">
                            <div class="profile-circle" style="background: var(--accent-color);">
                                <%= userInitial %>
                            </div>
                            <div class="user-details">
                                <span class="user-name"><%= userName %></span>
                            </div>
                        </div>
                        
                        <ul class="dropdown-links">
                            <li><a href="#" onclick="showSection('profile', this)"><i class="fa-solid fa-user-pen"></i> Edit Profile <i class="fa-solid fa-chevron-right arrow-right"></i></a></li>
                            <li><a href="#"><i class="fa-solid fa-gear"></i> Settings &amp; Privacy <i class="fa-solid fa-chevron-right arrow-right"></i></a></li>
                            <li><a href="#"><i class="fa-solid fa-circle-question"></i> Help &amp; Support <i class="fa-solid fa-chevron-right arrow-right"></i></a></li>
                            <li><a href="LogoutServlet" style="color: var(--danger-color);"><i class="fa-solid fa-power-off"></i> Logout <i class="fa-solid fa-chevron-right arrow-right"></i></a></li>
                        </ul>
                    </div>
                </div>
            </div>
        </div>

        <div id="dashboard" class="content-section new-layout">
            
            <div class="row-top">
                <div class="announcement-wrapper">
                    <% 
                    if(annList != null && !annList.isEmpty()) {
                        boolean isFirst = true;
                        for(Announcement ann : annList) {
                            String activeClass = isFirst ? "active" : "";
                            isFirst = false;
                            String imgUrl = ann.getImageName();
                            if(imgUrl == null || imgUrl.isEmpty()) imgUrl = "images/default_banner.jpg";
                    %>
                        <div class="slide <%= activeClass %>" style="background-image: url('<%= imgUrl %>');">
                            <div class="slide-overlay"></div> 
                            <div class="slide-content">
                                <h2><%= ann.getTitle() %></h2>
                                <p><%= ann.getSubtitle() %></p>
                                <button class="btn-slide">Check Details</button>
                            </div>
                        </div>
                    <% 
                        }
                    } else { 
                    %>
                        <div class="slide active" style="background-image: url('images/default_banner.jpg');">
                            <div class="slide-overlay"></div>
                            <div class="slide-content">
                                <h2>Welcome Back!</h2>
                                <p>Stay updated with the latest college news.</p>
                            </div>
                        </div>
                    <% } %>

                    <div class="slider-nav">
                        <div class="nav-arrow" onclick="changeSlide(-1)"><i class="fa-solid fa-chevron-left"></i></div>
                        <div class="nav-arrow" onclick="changeSlide(1)"><i class="fa-solid fa-chevron-right"></i></div>
                    </div>
                </div>

                <div class="library-wrapper">
                    <div class="widget-header">
                        <span class="widget-title">Library Updates</span>
                        <i class="fa-solid fa-book" style="color: var(--text-secondary);"></i>
                    </div>
                    <div style="flex-grow:1; display:flex; flex-direction:column; gap:15px; justify-content:center; align-items:center; text-align:center; color: var(--text-secondary);">
                        <i class="fa-solid fa-book-open-reader" style="font-size: 40px; opacity:0.3;"></i>
                        <p style="font-size:13px;">No new books due soon.</p>
                        <a href="#" style="font-size:12px; font-weight:600; color:var(--accent-color); text-decoration:none;">Browse Catalog</a>
                    </div>
                </div>
            </div>

            <div class="row-middle">
                <div class="timetable-card">
                    <div class="widget-header">
                        <span class="widget-title">Today's Time Table</span>
                        <span class="view-all" onclick="openTTModal()">View Full</span>
                    </div>
                    
                    <div class="tt-list-container">
                        <%
                            if("Sunday".equalsIgnoreCase(currentDay)) {
                        %>
                            <div style="display: flex; justify-content: center; align-items: center; height: 100%; flex-direction: column;">
                                <i class="fa-solid fa-mug-hot" style="font-size: 40px; color: #D32F2F; margin-bottom: 15px; opacity: 0.8;"></i>
                                <div style="font-size: 20px; font-weight: 700; color: var(--text-primary);">Holiday</div>
                                <div style="font-size: 13px; color: var(--text-secondary);">Enjoy your Sunday!</div>
                            </div>
                        <%
                            } else if(todayClasses != null && !todayClasses.isEmpty()) {
                                int count = 0;
                                for(Timetable cls : todayClasses) {
                                    if(count < 4) { 
                        %>
                                <div class="tt-row">
                                    <div class="tt-time"><%= cls.getStartTime() %></div> 
                                    <div class="tt-sub"><%= cls.getSubjectName() %></div> 
                                    <div class="tt-loc"><%= cls.getLocation() %></div>
                                </div>
                        <%
                                    }
                                    count++;
                                }
                                if(todayClasses.size() > 4) {
                        %>
                                <div style="text-align: center; font-size: 12px; color: var(--accent-color); margin-top: 15px; font-weight: 600; cursor: pointer;" onclick="openTTModal()">
                                    + <%= (todayClasses.size() - 4) %> more classes (View Full)
                                </div>
                        <%
                                }
                            } else {
                        %>
                                <div class="text-center py-4 text-muted" style="font-size: 13px; text-align:center;">No classes scheduled for today.</div>
                        <%
                            }
                        %>
                    </div>
                </div>

                <div class="pills-container">
                    <a href="${pageContext.request.contextPath}/docs/syllabus_sem4_2026.pdf" target="_blank" class="nav-pill">Syllabus</a>
                    <a href="${pageContext.request.contextPath}/docs/academic_calendar_2026.pdf" target="_blank" class="nav-pill">Academic Calendar</a>
                    <a href="https://haldwani.gehu.in/pyqs/" target="_blank" class="nav-pill">PYQ's</a>
                    <a href="https://forms.gle/ZYB3xxiStFcTFw618" target="_blank" class="nav-pill">Notes</a>
                </div>
                
                <div class="clubs-card">
                    <div class="widget-header">
                        <span class="widget-title">Club Activities</span>
                        <span class="view-all">Join</span>
                    </div>
                    <div class="club-list-container">
                        <div class="club-item">
                            <div class="club-icon"><i class="fa-solid fa-code"></i></div>
                            <div><div style="font-weight:600;">Coding Club Meet</div><div style="font-size:12px; color:var(--text-secondary);">Tomorrow, 4 PM</div></div>
                        </div>
                        <div class="club-item" style="border:none;">
                            <div class="club-icon" style="background:#FFF3E0; color:#FF9800;"><i class="fa-solid fa-camera"></i></div>
                            <div><div style="font-weight:600;">Photography Walk</div><div style="font-size:12px; color:var(--text-secondary);">Sunday, 7 AM</div></div>
                        </div>
                    </div>
                </div>
            </div>

        </div>
        
        <div id="profile" class="content-section" style="display:none;"><h3>Profile Section</h3></div>
        <div id="academic" class="content-section" style="display:none;"><h3>Academic Section</h3></div>
        <div id="library" class="content-section" style="display:none;"><h3>Library Section</h3></div>
    </div>
    
    <div class="modal-overlay" id="ttModal">
        <div class="modal-box">
            <i class="fa-solid fa-xmark modal-close" onclick="closeTTModal()"></i>
            <div class="modal-title">Full Schedule - <%= currentDay %></div>
            <div style="max-height: 400px; overflow-y: auto; padding-right: 5px;">
            <%
                if("Sunday".equalsIgnoreCase(currentDay)) {
                    out.println("<div style='text-align:center; padding: 20px; color: #555;'>Holiday!</div>");
                } else if(todayClasses != null && !todayClasses.isEmpty()) {
                    for(Timetable cls : todayClasses) {
            %>
                <div class="tt-row" style="background: #F8F9FC; margin-bottom: 10px;">
                    <div class="tt-time" style="width: 70px; font-size: 14px;"><%= cls.getStartTime() %></div> 
                    <div class="tt-sub" style="font-size: 15px;"><%= cls.getSubjectName() %></div> 
                    <div class="tt-loc" style="margin-left: auto; font-size: 13px;"><%= cls.getLocation() %></div>
                </div>
            <%
                    }
                } else {
                    out.println("<div style='text-align:center; padding: 20px; color: #555;'>No classes scheduled.</div>");
                }
            %>
            </div>
        </div>
    </div>

    <script>
        // --- LIVE DATE LOGIC ---
        function updateDate() {
            const now = new Date();
            const dateOptions = { month: 'long', day: 'numeric', year: 'numeric' };
            const dayOptions = { weekday: 'long', hour: '2-digit', minute: '2-digit', second: '2-digit' };
            
            document.getElementById('live-date').innerText = now.toLocaleDateString('en-US', dateOptions);
            document.getElementById('live-day').innerText = now.toLocaleDateString('en-US', dayOptions);
        }
        setInterval(updateDate, 1000);
        updateDate();

        // --- SIDEBAR TOGGLE ---
        const sidebar = document.getElementById('sidebar');
        const toggleBtn = document.getElementById('sidebarToggle');
        toggleBtn.addEventListener('click', () => { sidebar.classList.toggle('collapsed'); });

        // --- SECTION NAVIGATION ---
        function showSection(id, btn) {
            document.querySelectorAll('.content-section').forEach(d => d.style.display = 'none');
            document.getElementById(id).style.display = 'flex';
            if(id !== 'dashboard') document.getElementById(id).style.display = 'block';
            
            document.querySelectorAll('.nav-links a').forEach(a => a.classList.remove('active'));
            if(btn) btn.classList.add('active');
            
            const dropdown = document.getElementById('profileDropdown');
            if (dropdown && dropdown.contains(btn)) {
                dropdown.classList.remove('active');
            }
        }

        // --- SLIDER LOGIC ---
        let slides = document.querySelectorAll('.slide');
        let currentSlide = 0;
        
        function showSlide(n) {
            slides.forEach(s => s.classList.remove('active'));
            currentSlide = (n + slides.length) % slides.length;
            slides[currentSlide].classList.add('active');
        }
        function changeSlide(n) { showSlide(currentSlide + n); }
        setInterval(() => { changeSlide(1) }, 5000);
        
        // --- TIMETABLE MODAL LOGIC ---
        function openTTModal() { document.getElementById('ttModal').style.display = 'flex'; }
        function closeTTModal() { document.getElementById('ttModal').style.display = 'none'; }
        
        // --- PROFILE DROPDOWN LOGIC ---
        function toggleProfileDropdown() {
            document.getElementById('profileDropdown').classList.toggle('active');
        }
        
        // Window click listener to close modals/dropdowns on clicking outside
        window.addEventListener('click', function(e) {
            if (e.target == document.getElementById('ttModal')) { 
                closeTTModal(); 
            }
            const trigger = document.getElementById('profileTrigger');
            const dropdown = document.getElementById('profileDropdown');
            if (trigger && dropdown && !trigger.contains(e.target) && !dropdown.contains(e.target)) {
                dropdown.classList.remove('active');
            }
        });

    </script>
</body>
</html>