<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.Calendar" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.format.TextStyle" %>
<%@ page import="java.util.Locale" %>
<%@ page import="com.college.model.User" %>
<%@ page import="com.college.model.Announcement" %>
<%@ page import="com.college.model.Timetable" %>
<%@ page import="com.college.dao.DBConnection" %>
<%@ page import="com.college.dao.AnnouncementDAO" %>
<%@ page import="com.college.dao.TimetableDAO" %>
<%@ page import="com.college.dao.HolidayDAO" %>

<%
    // --- DYNAMIC GREETING LOGIC ---
    Calendar c = Calendar.getInstance(java.util.TimeZone.getTimeZone("Asia/Kolkata"));
    int timeOfDay = c.get(Calendar.HOUR_OF_DAY);
    String greeting;
    if(timeOfDay >= 0 && timeOfDay < 12){ greeting = "Good Morning"; }
    else if(timeOfDay >= 12 && timeOfDay < 16){ greeting = "Good Afternoon"; }
    else { greeting = "Good Evening"; }

    // --- USER LOGIC ---
    String userName = "Student"; 
    String userInitial = "S";
    User currentUser = (User) session.getAttribute("userObj");
    String globalDpUrl = "images/default_dp.png"; // Default Fallback
    boolean hasProfilePic = false;

    if(currentUser != null) {
        userName = currentUser.getFullName(); 
        if(userName != null && !userName.isEmpty()){
            userInitial = String.valueOf(userName.charAt(0)).toUpperCase();
        }
        if(currentUser.getProfilePic() != null && !currentUser.getProfilePic().trim().isEmpty()) {
            globalDpUrl = currentUser.getProfilePic(); // Override with user's actual DP
            hasProfilePic = true;
        }
    }

    // --- FETCH ANNOUNCEMENTS FROM DB ---
    AnnouncementDAO annDao = new AnnouncementDAO(DBConnection.getConnection());
    List<Announcement> annList = annDao.getAllAnnouncements(); 

    // --- FETCH DYNAMIC TIMETABLE FOR LOGGED IN STUDENT ---
    java.time.ZoneId istZone = java.time.ZoneId.of("Asia/Kolkata");
    String currentDay = LocalDate.now(istZone).getDayOfWeek().getDisplayName(TextStyle.FULL, Locale.ENGLISH);
    String currentDateStr = LocalDate.now(istZone).toString();
    TimetableDAO stdDao = new TimetableDAO(DBConnection.getConnection());
    HolidayDAO holDao = new HolidayDAO(DBConnection.getConnection());
    boolean isHolidayToday = holDao.isHoliday(currentDateStr);
    List<Timetable> todayClasses = new ArrayList<>();
    
 // Fetch dynamic timetable with strict type conversion
    if (currentUser != null && currentUser.getSection() != null && !currentUser.getSection().trim().isEmpty()) {
        String uCourse = String.valueOf(currentUser.getCourse());
        String uYear = String.valueOf(currentUser.getYear());
        String uSection = currentUser.getSection();
        
        todayClasses = stdDao.getTimetableByDayAndBatch(currentDay, uCourse, uYear, uSection);
    }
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
            --border-color: #E2E8F0;
            --modal-backdrop: rgba(255, 255, 255, 0.4);
            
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
            --hover-bg: #F8FAFC;
            --input-bg: #FFFFFF;
            --bg-inverted: #2B3674;
            --text-inverted: #FFFFFF;
        }

        [data-theme="dark"] {
            --bg-body: #121212;
            --bg-card: #1E1E1E;
            --text-primary: #E0E0E0;
            --text-secondary: #9E9E9E;
            --border-color: #333333;
            --modal-backdrop: rgba(0, 0, 0, 0.75);
            
            --shadow-soft: 0px 4px 20px rgba(0, 0, 0, 0.5);
            --shadow-deep: 0px 10px 40px rgba(0, 0, 0, 0.8);
            --accent-tint: rgba(211, 47, 47, 0.15); 
            --hover-bg: #2C2C2C;
            --input-bg: #121212;
            --bg-inverted: #E0E0E0;
            --text-inverted: #121212;
        }

        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Poppins', sans-serif; }
        body { background-color: var(--bg-body); color: var(--text-primary); display: flex; height: 100vh; overflow: hidden; padding: 15px; gap: 20px; }

        input:not([type="checkbox"]):not([type="radio"]):not([type="range"]):not([type="submit"]), textarea, select {
            background-color: var(--input-bg);
            color: var(--text-primary);
        }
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
            overflow-y: auto;
            overflow-x: hidden;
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

        .new-layout { display: grid; grid-template-columns: repeat(3, 1fr); grid-template-rows: 200px 1fr 1fr; gap: 15px; flex: 1; overflow: hidden; padding-bottom: 5px; }
        .announcement-wrapper { grid-column: 1 / 3; grid-row: 1; border-radius: 16px; overflow: hidden; box-shadow: var(--shadow-soft); position: relative; }
        .dashboard-card { background: var(--bg-card); border-radius: 16px; padding: 15px; box-shadow: var(--shadow-soft); display: flex; flex-direction: column; height: auto; min-height: fit-content; overflow: hidden; }
        
        .right-column-wrapper { grid-column: 3; grid-row: 1 / 4; display: flex; flex-direction: column; gap: 15px; }
        .right-column-wrapper .dashboard-card { flex: 1; }
        .new-layout .dashboard-card { height: 100%; }
        .timetable-card { grid-column: 1; grid-row: 2 / 4; height: 100%; }
        .academic-snapshot-card { grid-column: 2; grid-row: 2; height: 100%; }
        .important-announcements-card { grid-column: 2; grid-row: 3; height: 100%; }
        
        .widget-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 10px; flex-shrink: 0; }
        .widget-title { font-size: 15px; font-weight: 700; color: var(--text-primary); }
        .view-all { font-size: 11px; color: var(--text-secondary); cursor: pointer; } .view-all:hover { color: var(--accent-color); }

        .tt-list-container { flex-grow: 1; overflow-y: auto; padding-right: 5px; }

        .quick-actions-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; flex-grow: 1; }
        .qa-item { background: #F8F9FC; border-radius: 12px; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 5px; padding: 10px; text-decoration: none; color: var(--text-primary); font-weight: 600; font-size: 12px; transition: 0.3s; text-align: center; }
        .qa-item:hover { transform: translateY(-3px); box-shadow: 0 5px 15px rgba(0,0,0,0.05); color: var(--accent-color); background: var(--bg-card); border: 1px solid var(--accent-color); }
        .qa-icon { width: 35px; height: 35px; background: var(--bg-card); border-radius: 10px; display: flex; align-items: center; justify-content: center; color: var(--accent-color); font-size: 16px; box-shadow: 0 4px 10px rgba(0,0,0,0.05); }

        /* Today's Timetable styles - updated for active state */
        .tt-row { display: flex; flex-direction: column; gap: 4px; margin-bottom: 10px; padding: 12px; border-radius: 12px; background: transparent; }
        .tt-row.active { background: #E3F2FD; }
        .tt-time { font-size: 11px; font-weight: 600; color: var(--text-secondary); }
        .tt-row.active .tt-time { color: #1976D2; }
        .tt-sub { font-size: 13px; font-weight: 700; color: var(--text-primary); }
        .tt-row.active .tt-sub { color: #0D47A1; }
        .tt-loc { font-size: 11px; color: var(--text-secondary); }
        .tt-row.active .tt-loc { color: #1976D2; }

        /* Today Schedule timeline styles */
        .schedule-timeline { display: flex; flex-direction: column; gap: 12px; position: relative; padding-left: 15px; border-left: 2px solid var(--border-color); margin-left: 10px; flex-grow: 1; overflow-y: auto; }
        .timeline-item { position: relative; }
        .timeline-dot { position: absolute; left: -21px; top: 2px; width: 10px; height: 10px; border-radius: 50%; }
        .timeline-dot.primary { background: #2196F3; box-shadow: 0 0 0 3px rgba(33, 150, 243, 0.2); }
        .timeline-dot.secondary { background: #9E9E9E; box-shadow: 0 0 0 3px rgba(158, 158, 158, 0.2); }
        .timeline-time { font-size: 11px; font-weight: 600; color: var(--text-secondary); margin-bottom: 2px; }
        .timeline-title { font-size: 13px; font-weight: 700; color: var(--text-primary); }
        .timeline-desc { font-size: 11px; color: var(--text-secondary); }

        .snapshot-content { display: flex; align-items: center; justify-content: space-between; flex-grow: 1; gap: 10px; }
        .circular-chart { display: block; margin: 0 auto; max-width: 80px; max-height: 80px; }
        .circle-bg { fill: none; stroke: #eee; stroke-width: 3.8; }
        .circle { fill: none; stroke-width: 2.8; stroke-linecap: round; animation: progress 1s ease-out forwards; }
        @keyframes progress { 0% { stroke-dasharray: 0 100; } }
        .circular-chart.primary .circle { stroke: #2196F3; }
        .percentage { fill: var(--text-primary); font-family: 'Poppins', sans-serif; font-weight: 700; font-size: 0.3em; text-anchor: middle; }
        
        .snapshot-details { display: flex; flex-direction: column; gap: 10px; }
        .snap-item { display: flex; flex-direction: column; }
        .snap-label { font-size: 11px; color: var(--text-secondary); }
        .snap-val { font-size: 14px; font-weight: 700; color: var(--text-primary); }

        .reminder-item { background: #FFF9F2; border-left: 4px solid var(--warning-color); padding: 12px 15px; border-radius: 8px; margin-bottom: 10px; }
        .reminder-title { font-size: 13px; font-weight: 600; color: var(--text-primary); margin-bottom: 3px; }
        .reminder-time { font-size: 11px; color: var(--text-secondary); }
        
        .announcement-item { display: flex; gap: 12px; padding: 10px 0; border-bottom: 1px solid var(--border-color); align-items: center; }
        .announcement-item:last-child { border-bottom: none; }
        .badge { padding: 3px 8px; border-radius: 6px; font-size: 10px; font-weight: 700; color: white; }
        .badge-urgent { background: var(--danger-color); }
        .badge-exam { background: #2196F3; }
        .badge-event { background: var(--success-color); }
        .ann-text { font-size: 13px; font-weight: 500; color: var(--text-primary); }

        .slide { position: absolute; top: 0; left: 0; width: 100%; height: 100%; background-size: cover; background-position: center; opacity: 0; transition: 0.8s; }
        .slide.active { opacity: 1; }
        .slide-overlay { position: absolute; top: 0; left: 0; width: 100%; height: 100%; background: linear-gradient(90deg, rgba(0,0,0,0.7) 0%, rgba(0,0,0,0.1) 100%); }
        .slide-content { position: relative; z-index: 2; padding: 40px; color: white; display: flex; flex-direction: column; justify-content: center; height: 100%; width: 70%; }
        .slide-content h2 { font-size: 32px; margin-bottom: 10px; text-shadow: 0 4px 10px rgba(0,0,0,0.3); }
        .btn-slide { padding: 10px 25px; background: var(--bg-card); color: black; border:none; border-radius: 20px; font-weight: 700; cursor: pointer; width: fit-content; margin-top: 20px; }
        .slider-nav { position: absolute; bottom: 20px; right: 20px; display: flex; gap: 10px; z-index: 10; }
        .nav-arrow { background: rgba(255,255,255,0.2); width: 40px; height: 40px; border-radius: 50%; display:flex; align-items:center; justify-content:center; color:white; cursor:pointer; backdrop-filter: blur(5px); }
        .nav-arrow:hover { background: var(--bg-card); color: black; }
        
        .modal-overlay { display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0, 0, 0, 0.5); z-index: 1000; justify-content: center; align-items: center; backdrop-filter: blur(5px); }
        .modal-box { background: var(--bg-card); width: 90%; max-width: 500px; border-radius: var(--border-radius); padding: 30px; box-shadow: var(--shadow-deep); position: relative; animation: slideDown 0.3s ease-out; }
        @keyframes slideDown { from { transform: translateY(-50px); opacity: 0; } to { transform: translateY(0); opacity: 1; } }
        .modal-close { position: absolute; top: 20px; right: 20px; cursor: pointer; font-size: 20px; color: var(--text-secondary); transition: 0.3s; }
        .modal-close:hover { color: var(--danger-color); transform: scale(1.1); }
        .modal-title { font-size: 20px; font-weight: 700; color: var(--text-primary); margin-bottom: 20px; border-bottom: 2px solid var(--border-color); padding-bottom: 10px; }

        @media screen and (max-width: 1024px) {
            body { padding: 10px; gap: 10px; }
            .main-content { overflow-y: auto; } 
            .new-layout { grid-template-columns: 1fr; height: auto; overflow: visible; }
            .announcement-wrapper, .quick-actions-card, .timetable-card, .academic-snapshot-card, .reminders-card, .important-announcements-card { grid-column: span 1; grid-row: auto; }
            .announcement-wrapper { min-height: 200px; height: 200px; }
            .header { flex-wrap: wrap; gap: 15px; }
            .search-bar { width: 100%; max-width: 100%; }
        }

        @media screen and (max-width: 768px) {
            .slide-content { width: 100%; padding: 20px; }
            .slide-content h2 { font-size: 24px; }
            .sidebar:not(.collapsed) { position: absolute; z-index: 1000; height: 100%; }
        }
        
        .profile-section { position: relative; } 
        .profile-trigger { cursor: pointer; position: relative; overflow: hidden; padding: 0; }
        .profile-trigger img { width: 100%; height: 100%; object-fit: cover; }

        .profile-dropdown {
            display: none; position: absolute; top: calc(100% + 15px); right: 0; width: 320px;
            background: var(--bg-card); border-radius: var(--border-radius); box-shadow: var(--shadow-deep);
            z-index: 101; padding: 25px; overflow: hidden; animation: slideDown 0.3s ease-out; 
        }
        
        .profile-dropdown.active { display: block; }

        .dropdown-header { display: flex; align-items: center; gap: 15px; margin-bottom: 20px; padding-bottom: 20px; border-bottom: 2px solid var(--border-color); }
        
        .profile-circle {
            width: 60px; height: 60px; border-radius: 50%; display: flex; align-items: center; 
            justify-content: center; font-weight: 700; font-size: 24px; box-shadow: var(--shadow-soft);
            overflow: hidden; padding: 0;
        }
        .profile-circle img { width: 100%; height: 100%; object-fit: cover; }
        
        .user-details { display: flex; flex-direction: column; }
        .user-name { font-size: 20px; font-weight: 700; color: var(--text-primary); word-break: break-all; }

        .dropdown-links { list-style: none; width: 100%; display: flex; flex-direction: column; gap: 10px; }
        
        .dropdown-links a { display: flex; align-items: center; gap: 15px; padding: 15px 20px; color: var(--text-secondary); text-decoration: none; font-weight: 500; font-size: 14px; border-radius: 16px; transition: all 0.3s ease; position: relative; }
        
        .dropdown-links a:hover { background: var(--accent-tint); color: var(--accent-color); transform: scale(1.02); }
        .dropdown-links i:not(.arrow-right) { font-size: 18px; width: 20px; text-align: center; color: var(--text-secondary); transition: 0.3s; }
        .dropdown-links a:hover i:not(.arrow-right) { color: var(--accent-color); }
        .arrow-right { margin-left: auto; font-size: 12px; color: var(--text-secondary); transition: 0.3s; }
        .dropdown-links a:hover .arrow-right { color: var(--accent-color); transform: translateX(3px); }

        /* --- PROFILE NEW CSS WITH AESTHETIC BACKGROUND --- */
        #profile { 
            height: 100%; 
            overflow-y: auto; 
            padding-bottom: 30px; 
        }
        .profile-wrapper { 
            position: relative;
            background: linear-gradient(135deg, #fdfdfd 0%, #f0f2f5 100%);
            min-height: 100%;
            border-radius: var(--border-radius);
            padding: 30px;
            overflow: hidden;
            z-index: 1;
        }
        .profile-wrapper::before {
            content: '';
            position: absolute;
            top: -150px; right: -100px;
            width: 500px; height: 500px;
            background: radial-gradient(circle, rgba(211,47,47,0.04) 0%, rgba(211,47,47,0) 70%);
            border-radius: 50%;
            z-index: -1;
        }
        .profile-wrapper::after {
            content: '';
            position: absolute;
            bottom: -100px; left: -100px;
            width: 400px; height: 400px;
            background: radial-gradient(circle, rgba(43,54,116,0.04) 0%, rgba(43,54,116,0) 70%);
            border-radius: 50%;
            z-index: -1;
        }
        .profile-heading { font-size: 24px; font-weight: 700; color: var(--text-primary); margin-bottom: 40px; position: relative; z-index: 2;}
        
        .profile-card-container { display: flex; justify-content: center; position: relative; z-index: 2;}
        .profile-card { background: var(--bg-card); width: 100%; max-width: 800px; border-radius: var(--border-radius); box-shadow: var(--shadow-deep); padding: 70px 40px 40px; position: relative; margin-bottom: 50px; }
        
        .dp-wrapper { position: absolute; top: -60px; left: 50%; transform: translateX(-50%); width: 120px; height: 120px; z-index: 10; }
        
        .dp-container { width: 100%; height: 100%; border-radius: 50%; border: 4px solid white; box-shadow: var(--shadow-soft); background: #eee; overflow: hidden; cursor: pointer; transition: 0.3s; display: flex; align-items: center; justify-content: center; }
        .dp-container:hover { opacity: 0.9; }
        .dp-container img { width: 100%; height: 100%; object-fit: cover; }
        
        .edit-dp-btn { position: absolute; bottom: 0px; right: 0px; background: var(--bg-card); width: 35px; height: 35px; border-radius: 50%; display: flex; align-items: center; justify-content: center; cursor: pointer; box-shadow: var(--shadow-soft); color: var(--text-secondary); z-index: 10; border: 1px solid var(--border-color); transition: 0.3s; }
        .edit-dp-btn:hover { color: var(--accent-color); }
        
        .profile-form-group { display: flex; align-items: center; justify-content: space-between; padding: 15px; border: 1px solid var(--border-color); border-radius: 12px; margin-bottom: 15px; background: var(--hover-bg); transition: 0.3s; }
        .profile-form-group label { font-weight: 600; color: var(--text-primary); font-size: 14px; width: 120px; flex-shrink: 0; }
        .profile-form-group input { border: none; background: transparent; font-size: 14px; color: var(--text-primary); width: 100%; outline: none; transition: 0.3s; }
        
        /* Editable Input Styling */
        .editable-input[readonly] { cursor: not-allowed; opacity: 0.7; }
        .editable-input:not([readonly]) { background: var(--input-bg); padding: 5px 10px; border-radius: 5px; border: 1px solid var(--accent-color); box-shadow: 0 0 5px rgba(211,47,47,0.1); cursor: text; opacity: 1; }
        
        .profile-form-group .icon { color: var(--text-secondary); cursor: pointer; transition: 0.3s; padding: 5px; }
        .profile-form-group .icon:hover { color: var(--accent-color); }
        
        .tooltip-icon { position: relative; }
        .tooltip-icon:hover::after { content: "Fixed details cannot be edited. Contact Academic Office."; position: absolute; bottom: 120%; right: 0; background: #333; color: white; padding: 5px 10px; border-radius: 5px; font-size: 11px; white-space: nowrap; z-index: 50; }

        .btn-actions { display: flex; justify-content: center; gap: 20px; margin-top: 30px; flex-wrap: wrap; }
        .btn-save { background: var(--accent-gradient); color: white; border: none; padding: 12px 40px; border-radius: 20px; font-weight: 600; cursor: pointer; box-shadow: 0 4px 15px rgba(211,47,47,0.3); transition: 0.3s; }
        .btn-save:hover { transform: translateY(-2px); }
        .btn-pwd { background: var(--bg-card); color: var(--text-primary); border: 2px solid var(--border-color); padding: 10px 30px; border-radius: 20px; font-weight: 600; cursor: pointer; transition: 0.3s; }
        .btn-pwd:hover { border-color: var(--text-secondary); }

        .fixed-request-btn { position: absolute; bottom: 20px; right: 20px; background: var(--bg-card); color: var(--text-secondary); border: 1px solid var(--border-color); padding: 10px 20px; border-radius: 30px; font-size: 12px; font-weight: 600; cursor: pointer; box-shadow: var(--shadow-soft); transition: 0.3s; z-index: 2; }
        .fixed-request-btn:hover { color: var(--text-primary); border-color: var(--text-primary); }

        /* Full Image Modal */
        #imgViewerModal .modal-box { background: transparent; box-shadow: none; max-width: 600px; text-align: center; }
        #fullDpImage { max-width: 100%; border-radius: 20px; border: 5px solid white; box-shadow: var(--shadow-deep); }
        #imgViewerModal .modal-close { color: white; right: 0; top: -30px; font-size: 25px; }

        /* Settings Toggle Switch */
        .settings-toggle { position: relative; display: inline-block; width: 48px; height: 26px; flex-shrink: 0; }
        .settings-toggle input { opacity: 0; width: 0; height: 0; }
        .settings-slider { position: absolute; cursor: pointer; top: 0; left: 0; right: 0; bottom: 0; background: #ddd; border-radius: 26px; transition: 0.3s; }
        .settings-slider::before { position: absolute; content: ''; height: 20px; width: 20px; left: 3px; bottom: 3px; background: var(--bg-card); border-radius: 50%; transition: 0.3s; box-shadow: 0 2px 4px rgba(0,0,0,0.2); }
        .settings-toggle input:checked + .settings-slider { background: var(--accent-color); }
        .settings-toggle input:checked + .settings-slider::before { transform: translateX(22px); }

        @keyframes fadeIn { from { opacity: 0; transform: translateY(10px); } to { opacity: 1; transform: translateY(0); } }
        @keyframes slideDown { from { opacity: 0; transform: translateY(-30px) scale(0.97); } to { opacity: 1; transform: translateY(0) scale(1); } }

        /* Global Search Dropdown CSS */
        .search-dropdown { position: absolute; top: calc(100% + 15px); left: 0; width: 400px; max-height: 450px; overflow-y: auto; background: var(--bg-card); border-radius: 16px; box-shadow: 0 15px 50px rgba(0,0,0,0.15); z-index: 1000; border: 1px solid #f0f0f0; animation: fadeIn 0.2s ease; }
        .search-dropdown::-webkit-scrollbar { width: 6px; }
        .search-dropdown::-webkit-scrollbar-thumb { background: #ddd; border-radius: 10px; }
        .search-item { padding: 15px 20px; display: flex; align-items: center; gap: 15px; cursor: pointer; transition: 0.2s; border-bottom: 1px solid #f8f8f8; text-decoration: none; color: inherit; }
        .search-item:last-child { border-bottom: none; }
        .search-item:hover, .search-item.selected { background: #f8f9fc; }
        .search-item-icon { width: 42px; height: 42px; border-radius: 12px; display: flex; align-items: center; justify-content: center; font-size: 18px; flex-shrink: 0; }
        .search-item-content { flex: 1; overflow: hidden; }
        .search-item-title { font-size: 14px; font-weight: 700; color: var(--text-primary); margin-bottom: 3px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .search-item-desc { font-size: 12px; color: var(--text-secondary); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }

    </style>
</head>
<body>

    <% if (currentUser != null && (currentUser.getSection() == null || currentUser.getSection().trim().isEmpty())) { %>
        <div class="modal-overlay strict-modal" style="display:flex; z-index: 9999; backdrop-filter: blur(10px);">
            <div class="modal-box" style="text-align: center;">
                <div class="modal-title" style="color: var(--danger-color);">âš ï¸ Action Required</div>
                <p style="font-size: 14px; margin-bottom: 20px;">You haven't assigned a section yet. Please select your section to proceed. <br><b>Disclaimer: Once selected, your section cannot be edited.</b></p>
                
                <form action="SaveSectionServlet" method="POST">
                    <select name="section" required style="width: 100%; padding: 12px; margin-bottom: 20px; border-radius: 12px; border: 1px solid #ccc;">
                        <option value="" disabled selected>Select Section (A to I)</option>
                        <option value="A">Section A</option>
                        <option value="B">Section B</option>
                        <option value="C">Section C</option>
                        <option value="D">Section D</option>
                        <option value="E">Section E</option>
                        <option value="F">Section F</option>
                        <option value="G">Section G</option>
                        <option value="H">Section H</option>
                        <option value="I">Section I</option>
                    </select>
                    <button type="submit" style="background: var(--accent-color); color: white; border: none; padding: 12px 20px; border-radius: 12px; cursor: pointer; width: 100%; font-weight: 600;">Confirm Section</button>
                </form>
            </div>
        </div>
    <% } %>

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
                <div class="search-bar" style="position: relative;">
                    <i class="fa-solid fa-magnifying-glass" style="color: var(--text-secondary);"></i>
                    <input type="text" id="globalSearchInput" placeholder="Search resources..." autocomplete="off" onkeyup="handleGlobalSearch(this.value, event)" onclick="handleGlobalSearch(this.value, event)">
                    <!-- Global Search Dropdown -->
                    <div id="globalSearchDropdown" class="search-dropdown" style="display:none;"></div>
                </div>
                
                <div class="icon-btn"><i class="fa-solid fa-bell"></i></div> 
                <div class="profile-section">
                    <div class="icon-btn profile-trigger" id="profileTrigger" onclick="toggleProfileDropdown()" style="<%= !hasProfilePic ? "background: var(--accent-color); color: white; border: none; font-size: 20px; font-weight: bold;" : "border: 2px solid white;" %>">
                        <% if(hasProfilePic) { %>
                            <img src="<%= globalDpUrl %>" alt="User">
                        <% } else { %>
                            <span><%= userInitial %></span>
                        <% } %>
                    </div>
                    
                    <div class="profile-dropdown" id="profileDropdown">
                        <div class="dropdown-header">
                            <div class="profile-circle" style="<%= !hasProfilePic ? "background: var(--accent-color); color: white; border: 2px solid white;" : "border: 2px solid var(--accent-color); background: var(--bg-card);" %>">
                                <% if(hasProfilePic) { %>
                                    <img src="<%= globalDpUrl %>" alt="User">
                                <% } else { %>
                                    <span><%= userInitial %></span>
                                <% } %>
                            </div>
                            <div class="user-details">
                                <span class="user-name"><%= userName %></span>
                            </div>
                        </div>
                        
                        <ul class="dropdown-links">
                            <li><a href="#" onclick="showSection('profile', this)"><i class="fa-solid fa-user-pen"></i> Edit Profile <i class="fa-solid fa-chevron-right arrow-right"></i></a></li>
                            <li><a href="#" onclick="openSettingsModal(); document.getElementById('profileDropdown').classList.remove('active');"><i class="fa-solid fa-gear"></i> Settings &amp; Privacy <i class="fa-solid fa-chevron-right arrow-right"></i></a></li>
                            <li><a href="#" onclick="openHelpModal(); document.getElementById('profileDropdown').classList.remove('active');"><i class="fa-solid fa-circle-question"></i> Help &amp; Support <i class="fa-solid fa-chevron-right arrow-right"></i></a></li>
                            <li><a href="LogoutServlet" style="color: var(--danger-color);"><i class="fa-solid fa-power-off"></i> Logout <i class="fa-solid fa-chevron-right arrow-right"></i></a></li>
                        </ul>
                    </div>
                </div>
            </div>
        </div>

        <div id="dashboard" class="content-section new-layout">
            
            <!-- Hero Announcement -->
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

            <!-- Right Column Wrapper -->
            <div class="right-column-wrapper">
                <!-- Quick Actions -->
                <div class="dashboard-card quick-actions-card">
                    <div class="widget-header">
                        <span class="widget-title">Quick Actions</span>
                    </div>
                    <div class="quick-actions-grid">
                        <a href="javascript:void(0)" onclick="openPdfViewer('${pageContext.request.contextPath}/docs/syllabus_sem4_2026.pdf', 'Syllabus')" class="qa-item">
                            <div class="qa-icon" style="color: #2196F3; background: #E3F2FD;"><i class="fa-solid fa-file-lines"></i></div>
                            <span>Syllabus</span>
                        </a>
                        <a href="javascript:void(0)" onclick="openPdfViewer('${pageContext.request.contextPath}/docs/academic_calendar_2026.pdf', 'Academic Calendar')" class="qa-item">
                            <div class="qa-icon" style="color: #FF9800; background: #FFF3E0;"><i class="fa-regular fa-calendar"></i></div>
                            <span>Academic Calendar</span>
                        </a>
                        <a href="https://haldwani.gehu.in/pyqs/" class="qa-item">
                            <div class="qa-icon" style="color: #9C27B0; background: #F3E5F5;"><i class="fa-solid fa-file-pdf"></i></div>
                            <span>PYQs</span>
                        </a>
                        <a href="https://forms.gle/ZYB3xxiStFcTFw618" target="_blank" class="qa-item">
                            <div class="qa-icon" style="color: #4CAF50; background: #E8F5E9;"><i class="fa-solid fa-book"></i></div>
                            <span>Notes</span>
                        </a>
                    </div>
                </div>

                <!-- Reminders Widget -->
                <div class="dashboard-card reminders-card">
                    <div class="widget-header">
                        <span class="widget-title">Reminders Widget</span>
                        <span class="view-all" onclick="document.getElementById('remindersModal').style.display='flex'">All</span>
                    </div>
                    <div style="overflow-y: auto; flex-grow: 1; padding-right: 5px;">
                    <%
                        com.college.dao.ReminderDAO remDao = new com.college.dao.ReminderDAO(com.college.dao.DBConnection.getConnection());
                        java.util.List<com.college.model.Reminder> userReminders = new java.util.ArrayList<>();
                        if(currentUser != null) {
                            userReminders = remDao.getRemindersForUser(
                                currentUser.getEmail(), 
                                currentUser.getCourse() != null ? currentUser.getCourse() : "", 
                                String.valueOf(currentUser.getYear()), 
                                currentUser.getSection() != null ? currentUser.getSection() : ""
                            );
                        }
                        int pendingCount = 0;
                        int completedCount = 0;
                        for(com.college.model.Reminder r : userReminders) {
                            if ("COMPLETED".equals(r.getStatus())) { completedCount++; continue; }
                            pendingCount++;
                            String borderCol = "PERSONAL".equals(r.getType()) ? "#2196F3" : "var(--danger-color)";
                            String bgCol = "PERSONAL".equals(r.getType()) ? "#F4F8FB" : "#FDF3F3";
                    %>
                        <div class="reminder-item" style="background: <%= bgCol %>; border-left-color: <%= borderCol %>; display:flex; justify-content:space-between; align-items:center;">
                            <div>
                                <div class="reminder-title">
                                    <%= r.getTitle() %>
                                    <% if("ADMIN".equals(r.getType())) { %>
                                        <span style="background:var(--danger-color); color:white; font-size:9px; padding:2px 5px; border-radius:4px; margin-left:5px;">ADMIN</span>
                                    <% } %>
                                </div>
                                <div class="reminder-time"><%= r.getDeadline() %></div>
                            </div>
                            <form action="ReminderActionServlet" method="post" style="margin:0;">
                                <input type="hidden" name="action" value="updateStatus">
                                <input type="hidden" name="id" value="<%= r.getId() %>">
                                <input type="hidden" name="status" value="COMPLETED">
                                <button type="submit" style="background:none; border:none; color:#cbd5e1; cursor:pointer; transition: 0.2s;" onmouseover="this.style.color='var(--success-color)'" onmouseout="this.style.color='#cbd5e1'" title="Mark as Complete"><i class="fa-regular fa-circle-check fa-lg"></i></button>
                            </form>
                        </div>
                    <%
                        }
                        if(pendingCount == 0) {
                            out.print("<div style='text-align:center; padding:10px; color:#999; font-size:12px;'>No pending reminders.</div>");
                        }
                    %>
                    </div>
                    <div style="margin-top: 10px; text-align: center;">
                        <button onclick="document.getElementById('addReminderModal').style.display='flex'" style="background:var(--accent-tint); color:var(--accent-color); border:1px dashed var(--accent-color); padding:8px 15px; border-radius:12px; font-size:12px; font-weight:600; cursor:pointer; width:100%;"><i class="fa-solid fa-plus"></i> Add Personal Reminder</button>
                    </div>
                </div>
            </div>

            <!-- Timetable -->
            <div class="dashboard-card timetable-card">
                <div class="widget-header">
                    <span class="widget-title">Today's Timetable</span>
                    <span class="view-all" onclick="openTTModal()">View Full</span>
                </div>
                
                <div class="tt-list-container">
                    <%
                        if(currentUser == null || currentUser.getSection() == null || currentUser.getSection().trim().isEmpty()) {
                    %>
                            <div class="text-center py-4 text-muted" style="font-size: 13px; text-align:center;">Please complete your profile to view Timetable.</div>
                    <%
                        } else if("Sunday".equalsIgnoreCase(currentDay) || isHolidayToday) {
                    %>
                        <div style="display: flex; justify-content: center; align-items: center; height: 100%; flex-direction: column;">
                            <i class="fa-solid fa-mug-hot" style="font-size: 40px; color: #D32F2F; margin-bottom: 15px; opacity: 0.8;"></i>
                            <div style="font-size: 20px; font-weight: 700; color: var(--text-primary);">Holiday</div>
                            <div style="font-size: 13px; color: var(--text-secondary);">Enjoy your day off!</div>
                        </div>
                    <%
                        } else if(todayClasses != null && !todayClasses.isEmpty()) {
                            java.time.LocalTime nowTime = java.time.LocalTime.now(java.time.ZoneId.of("Asia/Kolkata"));
                            java.time.format.DateTimeFormatter dtf = java.time.format.DateTimeFormatter.ofPattern("h:mm a", Locale.ENGLISH);
                            int activeIndex = -1;
                            for (int i = 0; i < todayClasses.size(); i++) {
                                try {
                                    java.time.LocalTime startT = java.time.LocalTime.parse(todayClasses.get(i).getStartTime(), dtf);
                                    java.time.LocalTime endT = java.time.LocalTime.parse(todayClasses.get(i).getEndTime(), dtf);
                                    if (!nowTime.isBefore(startT) && nowTime.isBefore(endT)) {
                                        activeIndex = i;
                                        break;
                                    } else if (nowTime.isBefore(startT) && activeIndex == -1) {
                                        activeIndex = i;
                                    }
                                } catch (Exception e) {}
                            }
                            if (activeIndex == -1) activeIndex = 0;

                            int count = 0;
                            for(Timetable cls : todayClasses) {
                                if(count < 5) { 
                    %>
                            <div class="tt-row <%= count == activeIndex ? "active" : "" %>">
                                <div class="tt-time"><%= cls.getStartTime() %> - <%= cls.getEndTime() %></div> 
                                <div class="tt-sub">
                                    <%= cls.getSubjectName() %>
                                </div> 
                                <div class="tt-loc"><%= cls.getProfessorName() %> (<%= cls.getLocation() %>)</div>
                            </div>
                    <%
                                }
                                count++;
                            }
                            if(todayClasses.size() > 5) {
                    %>
                            <div style="text-align: center; font-size: 12px; color: var(--accent-color); margin-top: 15px; font-weight: 600; cursor: pointer;" onclick="openTTModal()">
                                + <%= (todayClasses.size() - 5) %> more classes (View Full)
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



            <!-- Academic Snapshot -->
            <div class="dashboard-card academic-snapshot-card">
                <div class="widget-header">
                    <span class="widget-title">Academic Snapshot</span>
                </div>
                <div class="snapshot-content">
                    <div style="flex: 1; display: flex; justify-content: center;">
                        <svg viewBox="0 0 36 36" class="circular-chart primary">
                            <path class="circle-bg" d="M18 2.0845 a 15.9155 15.9155 0 0 1 0 31.831 a 15.9155 15.9155 0 0 1 0 -31.831" />
                            <path class="circle" stroke-dasharray="87, 100" d="M18 2.0845 a 15.9155 15.9155 0 0 1 0 31.831 a 15.9155 15.9155 0 0 1 0 -31.831" />
                            <text x="18" y="20.35" class="percentage">87%</text>
                        </svg>
                    </div>
                    <div class="snapshot-details" style="flex: 1;">
                        <div class="snap-item">
                            <span class="snap-label">Attendance:</span>
                            <span class="snap-val">87%</span>
                        </div>
                        <div class="snap-item">
                            <span class="snap-label">GPA:</span>
                            <span class="snap-val">3.8</span>
                        </div>
                        <div class="snap-item">
                            <span class="snap-label">Pending Assignments:</span>
                            <span class="snap-val">4</span>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Important Announcements -->
            <div class="dashboard-card important-announcements-card">
                <div class="widget-header">
                    <span class="widget-title">Important Announcements</span>
                </div>
                <div style="overflow-y: auto; flex-grow: 1; padding-right: 5px;">
                    <div class="announcement-item">
                        <span class="badge badge-urgent">Urgent</span>
                        <span class="ann-text">Fee Payment Deadline: April 30th</span>
                    </div>
                    <div class="announcement-item">
                        <span class="badge badge-exam">Exam</span>
                        <span class="ann-text">Mid-Semester Exams Schedule Released</span>
                    </div>
                    <div class="announcement-item">
                        <span class="badge badge-event">Event</span>
                        <span class="ann-text">Guest Lecture by CEO of TechCorp on May 5th</span>
                    </div>
                </div>
            </div>

        </div>
        
        <div id="profile" class="content-section" style="display:none; padding-right: 0;">
            <div class="profile-wrapper">
                <div class="profile-heading">Profile Section</div>
                
                <div class="profile-card-container">
                    <div class="profile-card">
                        
                        <form action="UploadProfilePicServlet" method="POST" enctype="multipart/form-data" id="dpForm">
                            <div class="dp-wrapper">
                                <div class="dp-container" onclick="<%= hasProfilePic ? "openImageViewer('" + globalDpUrl + "')" : "document.getElementById('dpUpload').click();" %>" style="<%= !hasProfilePic ? "background: var(--accent-color); color: white; font-size: 48px; font-weight: bold;" : "" %>">
                                    <% if(hasProfilePic) { %>
                                        <img src="<%= globalDpUrl %>" alt="Profile" id="mainDpImage">
                                    <% } else { %>
                                        <span><%= userInitial %></span>
                                    <% } %>
                                </div>
                                <label for="dpUpload" class="edit-dp-btn" title="Update Profile Picture"><i class="fa-solid fa-pen"></i></label>
                                <input type="file" id="dpUpload" name="profileImage" style="background: var(--input-bg); color: var(--text-primary); display:none;" onchange="document.getElementById('dpForm').submit();">
                            </div>
                        </form>

                        <form action="UpdateProfileDetailsServlet" method="POST" style="margin-top: 10px;">
                            <div class="profile-form-group">
                                <label>Name:</label>
                                <input type="text" value="<%= currentUser != null && currentUser.getFullName() != null ? currentUser.getFullName() : "" %>" readonly>
                                <i class="fa-solid fa-circle-info icon tooltip-icon"></i>
                            </div>
                            <div class="profile-form-group">
                                <label>Student ID:</label>
                                <input type="text" value="<%= currentUser != null && currentUser.getRollNumber() != null ? currentUser.getRollNumber() : "" %>" readonly>
                                <i class="fa-solid fa-circle-info icon tooltip-icon"></i>
                            </div>
                            <div class="profile-form-group">
                                <label>Course:</label>
                                <input type="text" value="<%= currentUser != null && currentUser.getCourse() != null ? currentUser.getCourse() : "" %>" readonly>
                                <i class="fa-solid fa-circle-info icon tooltip-icon"></i>
                            </div>
                            <div class="profile-form-group">
                                <label>Year:</label>
                                <input type="text" value="<%= currentUser != null ? currentUser.getYear() : "" %>" readonly>
                                <i class="fa-solid fa-circle-info icon tooltip-icon"></i>
                            </div>
                            <div class="profile-form-group">
                                <label>Section:</label>
                                <input type="text" value="<%= (currentUser != null && currentUser.getSection() != null && !currentUser.getSection().trim().isEmpty()) ? currentUser.getSection() : "Not Assigned" %>" readonly>
                                <i class="fa-solid fa-circle-info icon tooltip-icon"></i>
                            </div>

                            <div class="profile-form-group" style="background: var(--bg-card);">
                                <label>Username:</label>
                                <input type="text" name="username" id="inpUsername" class="editable-input" value="<%= currentUser != null && currentUser.getUsername() != null ? currentUser.getUsername() : "Username123" %>" required readonly>
                                <i class="fa-solid fa-pen icon" onclick="enableEdit('inpUsername')"></i>
                            </div>
                            <div class="profile-form-group" style="background: var(--bg-card);">
                                <label>Email:</label>
                                <input type="email" name="email" id="inpEmail" class="editable-input" value="<%= currentUser != null && currentUser.getEmail() != null ? currentUser.getEmail() : "" %>" required readonly>
                                <i class="fa-solid fa-pen icon" onclick="enableEdit('inpEmail')"></i>
                            </div>
                            <div class="profile-form-group" style="background: var(--bg-card);">
                                <label>Mobile No:</label>
                                <input type="text" name="mobileNo" id="inpMobile" class="editable-input" value="<%= currentUser != null && currentUser.getMobileNo() != null ? currentUser.getMobileNo() : "98765XXXXX" %>" required readonly>
                                <i class="fa-solid fa-pen icon" onclick="enableEdit('inpMobile')"></i>
                            </div>

                            <div class="btn-actions">
                                <button type="submit" class="btn-save">Save Changes</button>
                                <button type="button" class="btn-pwd" onclick="openPwdModal()"><i class="fa-solid fa-lock"></i> Change Password</button>
                            </div>
                        </form>
                    </div>
                </div>
                <button class="fixed-request-btn"><i class="fa-solid fa-circle-info"></i> Request Change to Fixed Details</button>
            </div>
        </div>
        
        <div id="academic" class="content-section" style="display:none; animation: fadeIn 0.4s ease;">
            <div class="section-header" style="margin-bottom: 25px;">
                <h2 style="font-size: 24px; font-weight: 700; color: var(--text-primary);">Academic Dashboard</h2>
                <p style="color: var(--text-secondary); font-size: 14px;">Overview of your academic progress, subjects, and attendance.</p>
            </div>
            
            <!-- Quick Stats Row -->
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 20px; margin-bottom: 30px;">
                <div class="dashboard-card" style="display: flex; align-items: center; gap: 15px; padding: 20px; transition: transform 0.3s; cursor: default;" onmouseover="this.style.transform='translateY(-5px)'" onmouseout="this.style.transform='translateY(0)'">
                    <div style="width: 50px; height: 50px; border-radius: 15px; background: #E3F2FD; color: #2196F3; display: flex; align-items: center; justify-content: center; font-size: 24px;">
                        <i class="fa-solid fa-graduation-cap"></i>
                    </div>
                    <div>
                        <div style="font-size: 13px; color: var(--text-secondary); font-weight: 600;">Current CGPA</div>
                        <div style="font-size: 24px; font-weight: 700; color: var(--text-primary);">8.42</div>
                    </div>
                </div>
                <div class="dashboard-card" style="display: flex; align-items: center; gap: 15px; padding: 20px; transition: transform 0.3s; cursor: default;" onmouseover="this.style.transform='translateY(-5px)'" onmouseout="this.style.transform='translateY(0)'">
                    <div style="width: 50px; height: 50px; border-radius: 15px; background: #E8F5E9; color: #4CAF50; display: flex; align-items: center; justify-content: center; font-size: 24px;">
                        <i class="fa-solid fa-star"></i>
                    </div>
                    <div>
                        <div style="font-size: 13px; color: var(--text-secondary); font-weight: 600;">Credits Earned</div>
                        <div style="font-size: 24px; font-weight: 700; color: var(--text-primary);">64 / 160</div>
                    </div>
                </div>
                <div class="dashboard-card" style="display: flex; align-items: center; gap: 15px; padding: 20px; transition: transform 0.3s; cursor: default;" onmouseover="this.style.transform='translateY(-5px)'" onmouseout="this.style.transform='translateY(0)'">
                    <div style="width: 50px; height: 50px; border-radius: 15px; background: #FFF3E0; color: #FF9800; display: flex; align-items: center; justify-content: center; font-size: 24px;">
                        <i class="fa-solid fa-calendar-check"></i>
                    </div>
                    <div>
                        <div style="font-size: 13px; color: var(--text-secondary); font-weight: 600;">Attendance</div>
                        <div style="font-size: 24px; font-weight: 700; color: var(--text-primary);">87%</div>
                    </div>
                </div>
                <div class="dashboard-card" style="display: flex; align-items: center; gap: 15px; padding: 20px; transition: transform 0.3s; cursor: default;" onmouseover="this.style.transform='translateY(-5px)'" onmouseout="this.style.transform='translateY(0)'">
                    <div style="width: 50px; height: 50px; border-radius: 15px; background: #F3E5F5; color: #9C27B0; display: flex; align-items: center; justify-content: center; font-size: 24px;">
                        <i class="fa-solid fa-book-bookmark"></i>
                    </div>
                    <div>
                        <div style="font-size: 13px; color: var(--text-secondary); font-weight: 600;">Semester</div>
                        <div style="font-size: 24px; font-weight: 700; color: var(--text-primary);">4th Sem</div>
                    </div>
                </div>
            </div>

            <!-- Current Subjects Table -->
            <div class="dashboard-card" style="margin-bottom: 30px;">
                <div class="widget-header" style="margin-bottom: 15px;">
                    <span class="widget-title">Current Semester Subjects</span>
                </div>
                <div style="overflow-x: auto;">
                    <table style="width: 100%; border-collapse: collapse; text-align: left; font-size: 14px;">
                        <thead>
                            <tr style="border-bottom: 2px solid #F0F2F5; color: var(--text-secondary);">
                                <th style="padding: 12px 15px; font-weight: 600;">Course Code</th>
                                <th style="padding: 12px 15px; font-weight: 600;">Subject Name</th>
                                <th style="padding: 12px 15px; font-weight: 600;">Faculty</th>
                                <th style="padding: 12px 15px; font-weight: 600;">Credits</th>
                                <th style="padding: 12px 15px; font-weight: 600;">Attendance</th>
                                <th style="padding: 12px 15px; font-weight: 600;">Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr style="border-bottom: 1px solid #F0F2F5; transition: 0.2s;" onmouseover="this.style.backgroundColor='#fafafa'" onmouseout="this.style.backgroundColor='transparent'">
                                <td style="padding: 15px; font-weight: 600; color: var(--text-primary);">XCS-401</td>
                                <td style="padding: 15px;">Career Skills-II</td>
                                <td style="padding: 15px; color: var(--text-secondary);">Dr. Shweta Arora</td>
                                <td style="padding: 15px;">2</td>
                                <td style="padding: 15px;">
                                    <div style="display: flex; align-items: center; gap: 10px;">
                                        <div style="flex-grow: 1; height: 6px; background: #eee; border-radius: 3px; overflow: hidden;">
                                            <div style="width: 90%; height: 100%; background: var(--success-color);"></div>
                                        </div>
                                        <span style="font-size: 12px; font-weight: 600;">90%</span>
                                    </div>
                                </td>
                                <td style="padding: 15px;">
                                    <button onclick="openPdfViewer('${pageContext.request.contextPath}/docs/syllabus_sem4_2026.pdf', 'Career Skills-II Syllabus')" style="background: rgba(211, 47, 47, 0.1); border: none; color: var(--accent-color); padding: 5px 12px; border-radius: 8px; cursor: pointer; font-weight: 600; transition: 0.2s;"><i class="fa-solid fa-file-pdf"></i> Syllabus</button>
                                </td>
                            </tr>
                            <tr style="border-bottom: 1px solid #F0F2F5; transition: 0.2s;" onmouseover="this.style.backgroundColor='#fafafa'" onmouseout="this.style.backgroundColor='transparent'">
                                <td style="padding: 15px; font-weight: 600; color: var(--text-primary);">TCS-402</td>
                                <td style="padding: 15px;">Finite Automata</td>
                                <td style="padding: 15px; color: var(--text-secondary);">Mr. Aviral Awasthi</td>
                                <td style="padding: 15px;">4</td>
                                <td style="padding: 15px;">
                                    <div style="display: flex; align-items: center; gap: 10px;">
                                        <div style="flex-grow: 1; height: 6px; background: #eee; border-radius: 3px; overflow: hidden;">
                                            <div style="width: 82%; height: 100%; background: var(--success-color);"></div>
                                        </div>
                                        <span style="font-size: 12px; font-weight: 600;">82%</span>
                                    </div>
                                </td>
                                <td style="padding: 15px;">
                                    <button onclick="openPdfViewer('${pageContext.request.contextPath}/docs/syllabus_sem4_2026.pdf', 'Finite Automata Syllabus')" style="background: rgba(211, 47, 47, 0.1); border: none; color: var(--accent-color); padding: 5px 12px; border-radius: 8px; cursor: pointer; font-weight: 600; transition: 0.2s;"><i class="fa-solid fa-file-pdf"></i> Syllabus</button>
                                </td>
                            </tr>
                            <tr style="border-bottom: 1px solid #F0F2F5; transition: 0.2s;" onmouseover="this.style.backgroundColor='#fafafa'" onmouseout="this.style.backgroundColor='transparent'">
                                <td style="padding: 15px; font-weight: 600; color: var(--text-primary);">TCS-421</td>
                                <td style="padding: 15px;">Statistics and AI</td>
                                <td style="padding: 15px; color: var(--text-secondary);">Ms. Heera Patwal</td>
                                <td style="padding: 15px;">3</td>
                                <td style="padding: 15px;">
                                    <div style="display: flex; align-items: center; gap: 10px;">
                                        <div style="flex-grow: 1; height: 6px; background: #eee; border-radius: 3px; overflow: hidden;">
                                            <div style="width: 74%; height: 100%; background: var(--warning-color);"></div>
                                        </div>
                                        <span style="font-size: 12px; font-weight: 600;">74%</span>
                                    </div>
                                </td>
                                <td style="padding: 15px;">
                                    <button onclick="openPdfViewer('${pageContext.request.contextPath}/docs/syllabus_sem4_2026.pdf', 'Statistics and AI Syllabus')" style="background: rgba(211, 47, 47, 0.1); border: none; color: var(--accent-color); padding: 5px 12px; border-radius: 8px; cursor: pointer; font-weight: 600; transition: 0.2s;"><i class="fa-solid fa-file-pdf"></i> Syllabus</button>
                                </td>
                            </tr>
                            <tr style="border-bottom: 1px solid #F0F2F5; transition: 0.2s;" onmouseover="this.style.backgroundColor='#fafafa'" onmouseout="this.style.backgroundColor='transparent'">
                                <td style="padding: 15px; font-weight: 600; color: var(--text-primary);">TCS-403</td>
                                <td style="padding: 15px;">Microprocessors</td>
                                <td style="padding: 15px; color: var(--text-secondary);">Mr. Mohit Pant</td>
                                <td style="padding: 15px;">4</td>
                                <td style="padding: 15px;">
                                    <div style="display: flex; align-items: center; gap: 10px;">
                                        <div style="flex-grow: 1; height: 6px; background: #eee; border-radius: 3px; overflow: hidden;">
                                            <div style="width: 95%; height: 100%; background: var(--success-color);"></div>
                                        </div>
                                        <span style="font-size: 12px; font-weight: 600;">95%</span>
                                    </div>
                                </td>
                                <td style="padding: 15px;">
                                    <button onclick="openPdfViewer('${pageContext.request.contextPath}/docs/syllabus_sem4_2026.pdf', 'Microprocessors Syllabus')" style="background: rgba(211, 47, 47, 0.1); border: none; color: var(--accent-color); padding: 5px 12px; border-radius: 8px; cursor: pointer; font-weight: 600; transition: 0.2s;"><i class="fa-solid fa-file-pdf"></i> Syllabus</button>
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Two Column Layout for Results and Notices -->
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(400px, 1fr)); gap: 20px;">
                
                <!-- Past Results -->
                <div class="dashboard-card">
                    <div class="widget-header" style="margin-bottom: 15px;">
                        <span class="widget-title">Recent Exam Results</span>
                        <span class="view-all">View Transcript</span>
                    </div>
                    
                    <div style="display: flex; flex-direction: column; gap: 15px;">
                        <div style="padding: 15px; border: 1px solid var(--border-color); border-radius: 12px; display: flex; justify-content: space-between; align-items: center; transition: 0.2s;" onmouseover="this.style.borderColor='var(--accent-tint)'" onmouseout="this.style.borderColor='var(--border-color)'">
                            <div>
                                <div style="font-weight: 600; color: var(--text-primary);"><i class="fa-solid fa-file-contract" style="color: var(--text-secondary); margin-right: 5px;"></i> Semester 3 Final Exams</div>
                                <div style="font-size: 12px; color: var(--text-secondary); margin-left: 20px;">Dec 2025</div>
                            </div>
                            <div style="text-align: right;">
                                <div style="font-size: 18px; font-weight: 700; color: var(--success-color);">SGPA: 8.6</div>
                                <button style="background: none; border: none; color: #2196F3; font-size: 12px; font-weight: 600; cursor: pointer;"><i class="fa-solid fa-download"></i> Download PDF</button>
                            </div>
                        </div>
                        
                        <div style="padding: 15px; border: 1px solid var(--border-color); border-radius: 12px; display: flex; justify-content: space-between; align-items: center; transition: 0.2s;" onmouseover="this.style.borderColor='var(--accent-tint)'" onmouseout="this.style.borderColor='var(--border-color)'">
                            <div>
                                <div style="font-weight: 600; color: var(--text-primary);"><i class="fa-solid fa-file-contract" style="color: var(--text-secondary); margin-right: 5px;"></i> Semester 4 Mid-Terms</div>
                                <div style="font-size: 12px; color: var(--text-secondary); margin-left: 20px;">Mar 2026</div>
                            </div>
                            <div style="text-align: right;">
                                <div style="font-size: 18px; font-weight: 700; color: var(--success-color);">Passed</div>
                                <button style="background: none; border: none; color: #2196F3; font-size: 12px; font-weight: 600; cursor: pointer;"><i class="fa-regular fa-eye"></i> View Marks</button>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Upcoming Deadlines / Academic Notices -->
                <div class="dashboard-card">
                    <div class="widget-header" style="margin-bottom: 15px;">
                        <span class="widget-title">Academic Notices</span>
                    </div>
                    <div style="display: flex; flex-direction: column; gap: 15px;">
                        <div style="display: flex; gap: 15px; padding: 15px; background: var(--hover-bg); border-radius: 12px; transition: 0.2s;" onmouseover="this.style.background='#f0f0f0'" onmouseout="this.style.background='#fafafa'">
                            <div style="width: 45px; height: 45px; background: #FFF3E0; color: #FF9800; border-radius: 10px; display: flex; flex-direction: column; align-items: center; justify-content: center; font-weight: 700; line-height: 1.1; flex-shrink: 0;">
                                <span style="font-size: 16px;">15</span>
                                <span style="font-size: 10px; text-transform: uppercase;">May</span>
                            </div>
                            <div>
                                <div style="font-weight: 600; font-size: 14px; color: var(--text-primary);">End Semester Practical Exams</div>
                                <div style="font-size: 12px; color: var(--text-secondary); margin-top: 3px;">Admit cards will be available from May 10th on the portal. Please ensure all dues are cleared.</div>
                            </div>
                        </div>
                        
                        <div style="display: flex; gap: 15px; padding: 15px; background: var(--hover-bg); border-radius: 12px; transition: 0.2s;" onmouseover="this.style.background='#f0f0f0'" onmouseout="this.style.background='#fafafa'">
                            <div style="width: 45px; height: 45px; background: #E3F2FD; color: #2196F3; border-radius: 10px; display: flex; flex-direction: column; align-items: center; justify-content: center; font-weight: 700; line-height: 1.1; flex-shrink: 0;">
                                <span style="font-size: 16px;">25</span>
                                <span style="font-size: 10px; text-transform: uppercase;">May</span>
                            </div>
                            <div>
                                <div style="font-weight: 600; font-size: 14px; color: var(--text-primary);">End Semester Theory Exams</div>
                                <div style="font-size: 12px; color: var(--text-secondary); margin-top: 3px;">Check the final datesheet on the portal. Exams will be conducted in Shift 1 (9:30 AM).</div>
                            </div>
                        </div>
                    </div>
                </div>

            </div>
        </div>
        <div id="library" class="content-section" style="display:none; animation: fadeIn 0.4s ease;">
            <div class="section-header" style="margin-bottom: 25px; display: flex; justify-content: space-between; align-items: flex-end; flex-wrap: wrap; gap: 15px;">
                <div style="display: flex; flex-direction: column; gap: 8px;">
                    <div style="display: flex; align-items: center; gap: 12px; flex-wrap: wrap;">
                        <h2 style="font-size: 24px; font-weight: 700; color: var(--text-primary); margin: 0;">Library Dashboard</h2>
                        <div style="display: flex; gap: 8px;">
                            <span style="background: #E8F5E9; color: #4CAF50; padding: 4px 10px; border-radius: 8px; font-size: 11px; font-weight: 600; display: flex; align-items: center; gap: 5px; border: 1px solid rgba(76, 175, 80, 0.2);"><i class="fa-regular fa-clock"></i> Mon-Sat: 8 AM - 8 PM</span>
                            <span style="background: #FFF3E0; color: #FF9800; padding: 4px 10px; border-radius: 8px; font-size: 11px; font-weight: 600; display: flex; align-items: center; gap: 5px; border: 1px solid rgba(255, 152, 0, 0.2);"><i class="fa-regular fa-clock"></i> Sun: 8 AM - 5 PM</span>
                        </div>
                    </div>
                    <p style="color: var(--text-secondary); font-size: 14px; margin: 0;">Manage your issued books, find new arrivals, and track dues.</p>
                </div>
                <div style="position: relative; width: 300px; max-width: 100%;">
                    <i class="fa-solid fa-magnifying-glass" style="position: absolute; left: 15px; top: 50%; transform: translateY(-50%); color: var(--text-secondary);"></i>
                    <input type="text" placeholder="Search book by title, author..." style="background: var(--input-bg); color: var(--text-primary); width: 100%; padding: 10px 15px 10px 40px; border: 1px solid #e0e0e0; border-radius: 20px; font-size: 14px; outline: none; transition: 0.3s;" onfocus="this.style.borderColor='var(--accent-color)'" onblur="this.style.borderColor='#e0e0e0'">
                </div>
            </div>

            <!-- Issued Books Section -->
            <div class="dashboard-card" style="margin-bottom: 30px;">
                <div class="widget-header" style="margin-bottom: 15px;">
                    <span class="widget-title">Currently Issued Books</span>
                    <span class="view-all">View History</span>
                </div>
                <div style="overflow-x: auto;">
                    <table style="width: 100%; border-collapse: collapse; text-align: left; font-size: 14px;">
                        <thead>
                            <tr style="border-bottom: 2px solid #F0F2F5; color: var(--text-secondary);">
                                <th style="padding: 12px 15px; font-weight: 600;">Book Details</th>
                                <th style="padding: 12px 15px; font-weight: 600;">Issue Date</th>
                                <th style="padding: 12px 15px; font-weight: 600;">Due Date</th>
                                <th style="padding: 12px 15px; font-weight: 600;">Status</th>
                                <th style="padding: 12px 15px; font-weight: 600; text-align: right;">Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr style="border-bottom: 1px solid #F0F2F5; transition: 0.2s;" onmouseover="this.style.backgroundColor='#fafafa'" onmouseout="this.style.backgroundColor='transparent'">
                                <td style="padding: 15px;">
                                    <div style="display: flex; align-items: center; gap: 15px;">
                                        <div style="width: 45px; height: 60px; background: url('https://images.unsplash.com/photo-1544947950-fa07a98d237f?q=80&w=100&auto=format&fit=crop') center/cover; border-radius: 6px; box-shadow: 0 4px 8px rgba(0,0,0,0.1);"></div>
                                        <div>
                                            <div style="font-weight: 700; color: var(--text-primary); font-size: 15px;">Clean Code</div>
                                            <div style="color: var(--text-secondary); font-size: 12px; margin-top: 2px;">Robert C. Martin</div>
                                        </div>
                                    </div>
                                </td>
                                <td style="padding: 15px; color: var(--text-secondary); font-weight: 500;">Apr 15, 2026</td>
                                <td style="padding: 15px; font-weight: 600;">Apr 30, 2026</td>
                                <td style="padding: 15px;">
                                    <span style="background: rgba(255, 152, 0, 0.1); color: #FF9800; padding: 5px 12px; border-radius: 20px; font-size: 12px; font-weight: 600;"><i class="fa-regular fa-clock"></i> Due in 1 Day</span>
                                </td>
                                <td style="padding: 15px; text-align: right; min-width: 200px;">
                                    <button style="background: var(--bg-inverted); color: var(--text-inverted); border: none; padding: 8px 14px; border-radius: 8px; font-size: 13px; font-weight: 600; cursor: pointer; transition: 0.2s; margin-right: 8px;" onmouseover="this.style.transform='scale(1.05)'" onmouseout="this.style.transform='scale(1)'"><i class="fa-solid fa-rotate-right"></i> Reissue</button>
                                    <button style="background: var(--accent-tint); color: var(--accent-color); border: 1px solid var(--accent-color); padding: 8px 14px; border-radius: 8px; font-size: 13px; font-weight: 600; cursor: pointer; transition: 0.2s;" onmouseover="this.style.background='var(--accent-color)'; this.style.color='white'" onmouseout="this.style.background='var(--accent-tint)'; this.style.color='var(--accent-color)'">Submit</button>
                                </td>
                            </tr>
                            <tr style="border-bottom: 1px solid #F0F2F5; transition: 0.2s;" onmouseover="this.style.backgroundColor='#fafafa'" onmouseout="this.style.backgroundColor='transparent'">
                                <td style="padding: 15px;">
                                    <div style="display: flex; align-items: center; gap: 15px;">
                                        <div style="width: 45px; height: 60px; background: url('https://images.unsplash.com/photo-1532012197267-da84d127e765?q=80&w=100&auto=format&fit=crop') center/cover; border-radius: 6px; box-shadow: 0 4px 8px rgba(0,0,0,0.1);"></div>
                                        <div>
                                            <div style="font-weight: 700; color: var(--text-primary); font-size: 15px;">Intro to Algorithms</div>
                                            <div style="color: var(--text-secondary); font-size: 12px; margin-top: 2px;">Thomas H. Cormen</div>
                                        </div>
                                    </div>
                                </td>
                                <td style="padding: 15px; color: var(--text-secondary); font-weight: 500;">Apr 25, 2026</td>
                                <td style="padding: 15px; font-weight: 600;">May 10, 2026</td>
                                <td style="padding: 15px;">
                                    <span style="background: rgba(5, 205, 153, 0.1); color: var(--success-color); padding: 5px 12px; border-radius: 20px; font-size: 12px; font-weight: 600;"><i class="fa-solid fa-check"></i> Safe (11 Days left)</span>
                                </td>
                                <td style="padding: 15px; text-align: right;">
                                    <button style="background: #e0e0e0; color: #888; border: none; padding: 8px 14px; border-radius: 8px; font-size: 13px; font-weight: 600; cursor: not-allowed; margin-right: 8px;" title="Can only reissue within 3 days of due date"><i class="fa-solid fa-rotate-right"></i> Reissue</button>
                                    <button style="background: var(--accent-tint); color: var(--accent-color); border: 1px solid var(--accent-color); padding: 8px 14px; border-radius: 8px; font-size: 13px; font-weight: 600; cursor: pointer; transition: 0.2s;" onmouseover="this.style.background='var(--accent-color)'; this.style.color='white'" onmouseout="this.style.background='var(--accent-tint)'; this.style.color='var(--accent-color)'">Submit</button>
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Newly Arrived Books -->
            <div class="dashboard-card">
                <div class="widget-header" style="margin-bottom: 25px;">
                    <span class="widget-title" style="display: flex; align-items: center; gap: 8px;"><i class="fa-solid fa-sparkles" style="color: #FFB547; font-size: 20px;"></i> Newly Arrived Books</span>
                    <span class="view-all">Browse Library Catalog</span>
                </div>
                
                <div style="display: grid; grid-template-columns: repeat(auto-fill, minmax(160px, 1fr)); gap: 25px;">
                    <!-- Book 1 -->
                    <div style="display: flex; flex-direction: column; gap: 12px; transition: transform 0.3s; cursor: pointer;" onmouseover="this.style.transform='translateY(-8px)'" onmouseout="this.style.transform='translateY(0)'">
                        <div style="width: 100%; aspect-ratio: 2/3; background: url('https://images.unsplash.com/photo-1589829085413-56de8ae18c73?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 12px; box-shadow: var(--shadow-deep); position: relative; overflow: hidden;">
                            <div style="position: absolute; top: 12px; right: 12px; background: rgba(255,255,255,0.95); padding: 5px 10px; border-radius: 8px; font-size: 11px; font-weight: 700; color: var(--success-color); box-shadow: 0 2px 5px rgba(0,0,0,0.1);">Available</div>
                        </div>
                        <div>
                            <div style="font-weight: 700; font-size: 15px; color: var(--text-primary); white-space: nowrap; overflow: hidden; text-overflow: ellipsis;" title="Artificial Intelligence">Artificial Intelligence</div>
                            <div style="font-size: 13px; color: var(--text-secondary); margin-top: 2px;">Stuart Russell</div>
                        </div>
                    </div>
                    
                    <!-- Book 2 -->
                    <div style="display: flex; flex-direction: column; gap: 12px; transition: transform 0.3s; cursor: pointer;" onmouseover="this.style.transform='translateY(-8px)'" onmouseout="this.style.transform='translateY(0)'">
                        <div style="width: 100%; aspect-ratio: 2/3; background: url('https://images.unsplash.com/photo-1629196914539-71b5ee105bf8?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 12px; box-shadow: var(--shadow-deep); position: relative; overflow: hidden;">
                            <div style="position: absolute; top: 12px; right: 12px; background: rgba(255,255,255,0.95); padding: 5px 10px; border-radius: 8px; font-size: 11px; font-weight: 700; color: var(--danger-color); box-shadow: 0 2px 5px rgba(0,0,0,0.1);">Issued Out</div>
                        </div>
                        <div>
                            <div style="font-weight: 700; font-size: 15px; color: var(--text-primary); white-space: nowrap; overflow: hidden; text-overflow: ellipsis;" title="Data Science from Scratch">Data Science from Scratch</div>
                            <div style="font-size: 13px; color: var(--text-secondary); margin-top: 2px;">Joel Grus</div>
                        </div>
                    </div>

                    <!-- Book 3 -->
                    <div style="display: flex; flex-direction: column; gap: 12px; transition: transform 0.3s; cursor: pointer;" onmouseover="this.style.transform='translateY(-8px)'" onmouseout="this.style.transform='translateY(0)'">
                        <div style="width: 100%; aspect-ratio: 2/3; background: url('https://images.unsplash.com/photo-1516979187457-637abb4f9353?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 12px; box-shadow: var(--shadow-deep); position: relative; overflow: hidden;">
                            <div style="position: absolute; top: 12px; right: 12px; background: rgba(255,255,255,0.95); padding: 5px 10px; border-radius: 8px; font-size: 11px; font-weight: 700; color: var(--success-color); box-shadow: 0 2px 5px rgba(0,0,0,0.1);">Available</div>
                        </div>
                        <div>
                            <div style="font-weight: 700; font-size: 15px; color: var(--text-primary); white-space: nowrap; overflow: hidden; text-overflow: ellipsis;" title="The Pragmatic Programmer">The Pragmatic Programmer</div>
                            <div style="font-size: 13px; color: var(--text-secondary); margin-top: 2px;">David Thomas</div>
                        </div>
                    </div>
                    
                    <!-- Book 4 -->
                    <div style="display: flex; flex-direction: column; gap: 12px; transition: transform 0.3s; cursor: pointer;" onmouseover="this.style.transform='translateY(-8px)'" onmouseout="this.style.transform='translateY(0)'">
                        <div style="width: 100%; aspect-ratio: 2/3; background: url('https://images.unsplash.com/photo-1589998059171-989d887df446?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 12px; box-shadow: var(--shadow-deep); position: relative; overflow: hidden;">
                            <div style="position: absolute; top: 12px; right: 12px; background: rgba(255,255,255,0.95); padding: 5px 10px; border-radius: 8px; font-size: 11px; font-weight: 700; color: var(--success-color); box-shadow: 0 2px 5px rgba(0,0,0,0.1);">Available</div>
                        </div>
                        <div>
                            <div style="font-weight: 700; font-size: 15px; color: var(--text-primary); white-space: nowrap; overflow: hidden; text-overflow: ellipsis;" title="Head First Design Patterns">Head First Design Patterns</div>
                            <div style="font-size: 13px; color: var(--text-secondary); margin-top: 2px;">Eric Freeman</div>
                        </div>
                    </div>
                    
                    <!-- Book 5 -->
                    <div style="display: flex; flex-direction: column; gap: 12px; transition: transform 0.3s; cursor: pointer;" onmouseover="this.style.transform='translateY(-8px)'" onmouseout="this.style.transform='translateY(0)'">
                        <div style="width: 100%; aspect-ratio: 2/3; background: url('https://images.unsplash.com/photo-1555679427-1f6dfcce943b?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 12px; box-shadow: var(--shadow-deep); position: relative; overflow: hidden;">
                            <div style="position: absolute; top: 12px; right: 12px; background: rgba(255,255,255,0.95); padding: 5px 10px; border-radius: 8px; font-size: 11px; font-weight: 700; color: var(--success-color); box-shadow: 0 2px 5px rgba(0,0,0,0.1);">Available</div>
                        </div>
                        <div>
                            <div style="font-weight: 700; font-size: 15px; color: var(--text-primary); white-space: nowrap; overflow: hidden; text-overflow: ellipsis;" title="Cracking the Coding Interview">Cracking the Coding Interview</div>
                            <div style="font-size: 13px; color: var(--text-secondary); margin-top: 2px;">Gayle L. McDowell</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Hostel Section -->
        <div id="hostel" class="content-section" style="display:none; animation: fadeIn 0.4s ease;">
            <div class="section-header" style="margin-bottom: 25px;">
                <h2 style="font-size: 24px; font-weight: 700; color: var(--text-primary);">Campus Hostels</h2>
                <p style="color: var(--text-secondary); font-size: 14px;">Explore accommodation, facilities, and seat availability.</p>
            </div>

            <!-- Boys Hostels -->
            <h3 style="font-size: 18px; font-weight: 700; color: #1976D2; margin-bottom: 15px; display: flex; align-items: center; gap: 8px;"><i class="fa-solid fa-person"></i> Boys Hostels</h3>
            <div style="display: grid; grid-template-columns: repeat(auto-fill, minmax(320px, 1fr)); gap: 25px; margin-bottom: 40px;">
                
                <!-- Neelkanth -->
                <div class="dashboard-card" style="overflow: hidden; padding: 0;">
                    <div style="height: 180px; background: url('https://images.unsplash.com/photo-1562774053-701939374585?q=80&w=600&auto=format&fit=crop') center/cover; position: relative;">
                        <div style="position: absolute; top: 15px; right: 15px; background: #1976D2; color: white; padding: 5px 12px; border-radius: 20px; font-size: 11px; font-weight: 700; box-shadow: 0 2px 5px rgba(0,0,0,0.2);">Boys Hostel</div>
                    </div>
                    <div style="display: flex; gap: 5px; padding: 5px;">
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1522771731470-ea1189568912?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Room View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1584622650111-993a426fbf0a?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Bathroom View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1577563908411-5077b6dc7624?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Mess View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                    </div>
                    <div style="padding: 20px;">
                        <h4 style="font-size: 18px; font-weight: 700; color: var(--text-primary); margin-bottom: 5px;">Neelkanth Hostel</h4>
                        <p style="font-size: 13px; color: var(--text-secondary); margin-bottom: 15px;">Premium AC/Non-AC rooms with attached washrooms.</p>
                        
                        <div style="margin-bottom: 5px; display: flex; justify-content: space-between; font-size: 12px; font-weight: 600;">
                            <span style="color: var(--text-secondary);">Occupancy</span>
                            <span style="color: var(--text-primary);">450 / 500</span>
                        </div>
                        <div style="width: 100%; height: 8px; background: #eee; border-radius: 4px; overflow: hidden; margin-bottom: 15px;">
                            <div style="width: 90%; height: 100%; background: var(--danger-color);"></div>
                        </div>
                        
                        <button style="width: 100%; padding: 10px; background: var(--accent-tint); color: var(--accent-color); border: none; border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s;" onmouseover="this.style.background='var(--accent-color)'; this.style.color='white'" onmouseout="this.style.background='var(--accent-tint)'; this.style.color='var(--accent-color)'">View Details</button>
                    </div>
                </div>

                <!-- Panchachuli -->
                <div class="dashboard-card" style="overflow: hidden; padding: 0;">
                    <div style="height: 180px; background: url('https://images.unsplash.com/photo-1555854877-bab0e564b8d5?q=80&w=600&auto=format&fit=crop') center/cover; position: relative;">
                        <div style="position: absolute; top: 15px; right: 15px; background: #1976D2; color: white; padding: 5px 12px; border-radius: 20px; font-size: 11px; font-weight: 700; box-shadow: 0 2px 5px rgba(0,0,0,0.2);">Boys Hostel</div>
                    </div>
                    <div style="display: flex; gap: 5px; padding: 5px;">
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1554995207-c18c203602cb?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Room View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1584622781564-1d987f7333c1?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Bathroom View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1555939594-58d7cb561ad1?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Mess View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                    </div>
                    <div style="padding: 20px;">
                        <h4 style="font-size: 18px; font-weight: 700; color: var(--text-primary); margin-bottom: 5px;">Panchachuli Hostel</h4>
                        <p style="font-size: 13px; color: var(--text-secondary); margin-bottom: 15px;">Standard 3-seater and 4-seater rooms available.</p>
                        
                        <div style="margin-bottom: 5px; display: flex; justify-content: space-between; font-size: 12px; font-weight: 600;">
                            <span style="color: var(--text-secondary);">Occupancy</span>
                            <span style="color: var(--text-primary);">320 / 400</span>
                        </div>
                        <div style="width: 100%; height: 8px; background: #eee; border-radius: 4px; overflow: hidden; margin-bottom: 15px;">
                            <div style="width: 80%; height: 100%; background: #FF9800;"></div>
                        </div>
                        
                        <button style="width: 100%; padding: 10px; background: var(--accent-tint); color: var(--accent-color); border: none; border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s;" onmouseover="this.style.background='var(--accent-color)'; this.style.color='white'" onmouseout="this.style.background='var(--accent-tint)'; this.style.color='var(--accent-color)'">View Details</button>
                    </div>
                </div>

                <!-- Chandrain -->
                <div class="dashboard-card" style="overflow: hidden; padding: 0;">
                    <div style="height: 180px; background: url('https://images.unsplash.com/photo-1497366216548-37526070297c?q=80&w=600&auto=format&fit=crop') center/cover; position: relative;">
                        <div style="position: absolute; top: 15px; right: 15px; background: #1976D2; color: white; padding: 5px 12px; border-radius: 20px; font-size: 11px; font-weight: 700; box-shadow: 0 2px 5px rgba(0,0,0,0.2);">Boys Hostel</div>
                    </div>
                    <div style="display: flex; gap: 5px; padding: 5px;">
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1522771731470-ea1189568912?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Room View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1584622650111-993a426fbf0a?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Bathroom View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1577563908411-5077b6dc7624?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Mess View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                    </div>
                    <div style="padding: 20px;">
                        <h4 style="font-size: 18px; font-weight: 700; color: var(--text-primary); margin-bottom: 5px;">Chandrain Hostel</h4>
                        <p style="font-size: 13px; color: var(--text-secondary); margin-bottom: 15px;">Budget-friendly accommodation for first-year students.</p>
                        
                        <div style="margin-bottom: 5px; display: flex; justify-content: space-between; font-size: 12px; font-weight: 600;">
                            <span style="color: var(--text-secondary);">Occupancy</span>
                            <span style="color: var(--text-primary);">200 / 350</span>
                        </div>
                        <div style="width: 100%; height: 8px; background: #eee; border-radius: 4px; overflow: hidden; margin-bottom: 15px;">
                            <div style="width: 57%; height: 100%; background: var(--success-color);"></div>
                        </div>
                        
                        <button style="width: 100%; padding: 10px; background: var(--accent-tint); color: var(--accent-color); border: none; border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s;" onmouseover="this.style.background='var(--accent-color)'; this.style.color='white'" onmouseout="this.style.background='var(--accent-tint)'; this.style.color='var(--accent-color)'">View Details</button>
                    </div>
                </div>
                
                <!-- Shivalik -->
                <div class="dashboard-card" style="overflow: hidden; padding: 0;">
                    <div style="height: 180px; background: url('https://images.unsplash.com/photo-1596276020587-804acfc13d11?q=80&w=600&auto=format&fit=crop') center/cover; position: relative;">
                        <div style="position: absolute; top: 15px; right: 15px; background: #1976D2; color: white; padding: 5px 12px; border-radius: 20px; font-size: 11px; font-weight: 700; box-shadow: 0 2px 5px rgba(0,0,0,0.2);">Boys Hostel</div>
                    </div>
                    <div style="display: flex; gap: 5px; padding: 5px;">
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1554995207-c18c203602cb?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Room View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1584622781564-1d987f7333c1?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Bathroom View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1555939594-58d7cb561ad1?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Mess View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                    </div>
                    <div style="padding: 20px;">
                        <h4 style="font-size: 18px; font-weight: 700; color: var(--text-primary); margin-bottom: 5px;">Shivalik Hostel</h4>
                        <p style="font-size: 13px; color: var(--text-secondary); margin-bottom: 15px;">Newly constructed block with modern sports facilities.</p>
                        
                        <div style="margin-bottom: 5px; display: flex; justify-content: space-between; font-size: 12px; font-weight: 600;">
                            <span style="color: var(--text-secondary);">Occupancy</span>
                            <span style="color: var(--text-primary);">580 / 600</span>
                        </div>
                        <div style="width: 100%; height: 8px; background: #eee; border-radius: 4px; overflow: hidden; margin-bottom: 15px;">
                            <div style="width: 96%; height: 100%; background: var(--danger-color);"></div>
                        </div>
                        
                        <button style="width: 100%; padding: 10px; background: var(--accent-tint); color: var(--accent-color); border: none; border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s;" onmouseover="this.style.background='var(--accent-color)'; this.style.color='white'" onmouseout="this.style.background='var(--accent-tint)'; this.style.color='var(--accent-color)'">View Details</button>
                    </div>
                </div>
            </div>

            <!-- Girls Hostels -->
            <h3 style="font-size: 18px; font-weight: 700; color: #E91E63; margin-bottom: 15px; display: flex; align-items: center; gap: 8px;"><i class="fa-solid fa-person-dress"></i> Girls Hostels</h3>
            <div style="display: grid; grid-template-columns: repeat(auto-fill, minmax(320px, 1fr)); gap: 25px;">
                
                <!-- NandaDevi -->
                <div class="dashboard-card" style="overflow: hidden; padding: 0;">
                    <div style="height: 180px; background: url('https://images.unsplash.com/photo-1541888079-994c6dd015b6?q=80&w=600&auto=format&fit=crop') center/cover; position: relative;">
                        <div style="position: absolute; top: 15px; right: 15px; background: #E91E63; color: white; padding: 5px 12px; border-radius: 20px; font-size: 11px; font-weight: 700; box-shadow: 0 2px 5px rgba(0,0,0,0.2);">Girls Hostel</div>
                    </div>
                    <div style="display: flex; gap: 5px; padding: 5px;">
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1522771731470-ea1189568912?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Room View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1584622650111-993a426fbf0a?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Bathroom View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1577563908411-5077b6dc7624?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Mess View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                    </div>
                    <div style="padding: 20px;">
                        <h4 style="font-size: 18px; font-weight: 700; color: var(--text-primary); margin-bottom: 5px;">NandaDevi Hostel</h4>
                        <p style="font-size: 13px; color: var(--text-secondary); margin-bottom: 15px;">Premium AC rooms with high-speed Wi-Fi and attached washrooms.</p>
                        
                        <div style="margin-bottom: 5px; display: flex; justify-content: space-between; font-size: 12px; font-weight: 600;">
                            <span style="color: var(--text-secondary);">Occupancy</span>
                            <span style="color: var(--text-primary);">380 / 400</span>
                        </div>
                        <div style="width: 100%; height: 8px; background: #eee; border-radius: 4px; overflow: hidden; margin-bottom: 15px;">
                            <div style="width: 95%; height: 100%; background: var(--danger-color);"></div>
                        </div>
                        
                        <button style="width: 100%; padding: 10px; background: var(--accent-tint); color: var(--accent-color); border: none; border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s;" onmouseover="this.style.background='var(--accent-color)'; this.style.color='white'" onmouseout="this.style.background='var(--accent-tint)'; this.style.color='var(--accent-color)'">View Details</button>
                    </div>
                </div>

                <!-- Dunagiri -->
                <div class="dashboard-card" style="overflow: hidden; padding: 0;">
                    <div style="height: 180px; background: url('https://images.unsplash.com/photo-1555854877-bab0e564b8d5?q=80&w=600&auto=format&fit=crop') center/cover; position: relative;">
                        <div style="position: absolute; top: 15px; right: 15px; background: #E91E63; color: white; padding: 5px 12px; border-radius: 20px; font-size: 11px; font-weight: 700; box-shadow: 0 2px 5px rgba(0,0,0,0.2);">Girls Hostel</div>
                    </div>
                    <div style="display: flex; gap: 5px; padding: 5px;">
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1554995207-c18c203602cb?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Room View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1584622781564-1d987f7333c1?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Bathroom View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1555939594-58d7cb561ad1?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Mess View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                    </div>
                    <div style="padding: 20px;">
                        <h4 style="font-size: 18px; font-weight: 700; color: var(--text-primary); margin-bottom: 5px;">Dunagiri Hostel</h4>
                        <p style="font-size: 13px; color: var(--text-secondary); margin-bottom: 15px;">Standard rooms with common recreation area and strict security.</p>
                        
                        <div style="margin-bottom: 5px; display: flex; justify-content: space-between; font-size: 12px; font-weight: 600;">
                            <span style="color: var(--text-secondary);">Occupancy</span>
                            <span style="color: var(--text-primary);">210 / 300</span>
                        </div>
                        <div style="width: 100%; height: 8px; background: #eee; border-radius: 4px; overflow: hidden; margin-bottom: 15px;">
                            <div style="width: 70%; height: 100%; background: #FF9800;"></div>
                        </div>
                        
                        <button style="width: 100%; padding: 10px; background: var(--accent-tint); color: var(--accent-color); border: none; border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s;" onmouseover="this.style.background='var(--accent-color)'; this.style.color='white'" onmouseout="this.style.background='var(--accent-tint)'; this.style.color='var(--accent-color)'">View Details</button>
                    </div>
                </div>

                <!-- Mapple -->
                <div class="dashboard-card" style="overflow: hidden; padding: 0;">
                    <div style="height: 180px; background: url('https://images.unsplash.com/photo-1568225575519-c0c5bf186b19?q=80&w=600&auto=format&fit=crop') center/cover; position: relative;">
                        <div style="position: absolute; top: 15px; right: 15px; background: #E91E63; color: white; padding: 5px 12px; border-radius: 20px; font-size: 11px; font-weight: 700; box-shadow: 0 2px 5px rgba(0,0,0,0.2);">Girls Hostel</div>
                    </div>
                    <div style="display: flex; gap: 5px; padding: 5px;">
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1522771731470-ea1189568912?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Room View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1584622650111-993a426fbf0a?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Bathroom View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                        <div style="flex: 1; height: 60px; background: url('https://images.unsplash.com/photo-1577563908411-5077b6dc7624?q=80&w=300&auto=format&fit=crop') center/cover; border-radius: 4px; cursor: pointer;" title="Mess View" onmouseover="this.style.opacity='0.8'" onmouseout="this.style.opacity='1'"></div>
                    </div>
                    <div style="padding: 20px;">
                        <h4 style="font-size: 18px; font-weight: 700; color: var(--text-primary); margin-bottom: 5px;">Mapple Hostel</h4>
                        <p style="font-size: 13px; color: var(--text-secondary); margin-bottom: 15px;">Newly constructed girls hostel with modern amenities and gym.</p>
                        
                        <div style="margin-bottom: 5px; display: flex; justify-content: space-between; font-size: 12px; font-weight: 600;">
                            <span style="color: var(--text-secondary);">Occupancy</span>
                            <span style="color: var(--text-primary);">120 / 250</span>
                        </div>
                        <div style="width: 100%; height: 8px; background: #eee; border-radius: 4px; overflow: hidden; margin-bottom: 15px;">
                            <div style="width: 48%; height: 100%; background: var(--success-color);"></div>
                        </div>
                        
                        <button style="width: 100%; padding: 10px; background: var(--accent-tint); color: var(--accent-color); border: none; border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s;" onmouseover="this.style.background='var(--accent-color)'; this.style.color='white'" onmouseout="this.style.background='var(--accent-tint)'; this.style.color='var(--accent-color)'">View Details</button>
                    </div>
                </div>
            </div>
        </div>

        <!-- Lost & Found Section -->
        <div id="lostfound" class="content-section" style="display:none; animation: fadeIn 0.4s ease;">
            <div class="section-header" style="margin-bottom: 25px; display: flex; justify-content: space-between; align-items: flex-end; flex-wrap: wrap; gap: 15px;">
                <div>
                    <h2 style="font-size: 24px; font-weight: 700; color: var(--text-primary);">Lost & Found</h2>
                    <p style="color: var(--text-secondary); font-size: 14px;">Report lost items or help your peers find theirs.</p>
                </div>
                <div>
                    <button style="background: var(--accent-color); color: white; border: none; padding: 10px 20px; border-radius: 8px; font-size: 14px; font-weight: 600; cursor: pointer; transition: 0.3s; display: flex; align-items: center; gap: 8px; box-shadow: 0 4px 10px rgba(211, 47, 47, 0.3);" onmouseover="this.style.transform='translateY(-2px)'" onmouseout="this.style.transform='translateY(0)'" onclick="alert('This will open a form to upload item details and photo.')">
                        <i class="fa-solid fa-plus"></i> Report New Item
                    </button>
                </div>
            </div>

            <div style="display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 25px;">
                
                <!-- Item 1 (Lost) -->
                <div class="dashboard-card" style="padding: 0; overflow: hidden; position: relative;">
                    <div style="position: absolute; top: 15px; left: 15px; background: rgba(211, 47, 47, 0.9); color: white; padding: 5px 12px; border-radius: 20px; font-size: 11px; font-weight: 700; box-shadow: 0 2px 5px rgba(0,0,0,0.2); z-index: 2;"><i class="fa-solid fa-circle-exclamation"></i> LOST</div>
                    <div style="height: 180px; background: url('https://images.unsplash.com/photo-1627123424574-724758594e93?q=80&w=400&auto=format&fit=crop') center/cover; position: relative;"></div>
                    <div style="padding: 20px;">
                        <h4 style="font-size: 18px; font-weight: 700; color: var(--text-primary); margin-bottom: 8px;">Black Leather Wallet</h4>
                        <p style="font-size: 13px; color: var(--text-secondary); margin-bottom: 15px; min-height: 40px;">Lost near C-Block Cafeteria. Contains College ID card and some cash.</p>
                        
                        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; border-top: 1px solid var(--border-color); padding-top: 15px;">
                            <div style="display: flex; align-items: center; gap: 8px;">
                                <div style="width: 30px; height: 30px; background: #1976D2; color: white; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 12px; font-weight: 700;">RS</div>
                                <div style="font-size: 12px; font-weight: 600; color: var(--text-primary);">Rahul Sharma<br><span style="color: var(--text-secondary); font-weight: 400; font-size: 10px;">28 Apr 2026</span></div>
                            </div>
                        </div>
                        
                        <button style="width: 100%; padding: 10px; background: rgba(5, 205, 153, 0.1); color: var(--success-color); border: 1px solid var(--success-color); border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s;" onmouseover="this.style.background='var(--success-color)'; this.style.color='white'" onmouseout="this.style.background='rgba(5, 205, 153, 0.1)'; this.style.color='var(--success-color)'" onclick="alert('Notification sent to Rahul: Someone has found your item!')">I Found This!</button>
                    </div>
                </div>

                <!-- Item 2 (Found) -->
                <div class="dashboard-card" style="padding: 0; overflow: hidden; position: relative;">
                    <div style="position: absolute; top: 15px; left: 15px; background: rgba(5, 205, 153, 0.9); color: white; padding: 5px 12px; border-radius: 20px; font-size: 11px; font-weight: 700; box-shadow: 0 2px 5px rgba(0,0,0,0.2); z-index: 2;"><i class="fa-solid fa-check-circle"></i> FOUND</div>
                    <div style="height: 180px; background: url('https://images.unsplash.com/photo-1590658268037-6bf12165a8df?q=80&w=400&auto=format&fit=crop') center/cover; position: relative;"></div>
                    <div style="padding: 20px;">
                        <h4 style="font-size: 18px; font-weight: 700; color: var(--text-primary); margin-bottom: 8px;">boAt Airdopes 141</h4>
                        <p style="font-size: 13px; color: var(--text-secondary); margin-bottom: 15px; min-height: 40px;">Found on a desk in Lab 4, B-Block. Black color charging case.</p>
                        
                        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; border-top: 1px solid var(--border-color); padding-top: 15px;">
                            <div style="display: flex; align-items: center; gap: 8px;">
                                <div style="width: 30px; height: 30px; background: #E91E63; color: white; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 12px; font-weight: 700;">SG</div>
                                <div style="font-size: 12px; font-weight: 600; color: var(--text-primary);">Sneha Gupta<br><span style="color: var(--text-secondary); font-weight: 400; font-size: 10px;">29 Apr 2026</span></div>
                            </div>
                        </div>
                        
                        <button style="width: 100%; padding: 10px; background: var(--bg-inverted); color: var(--text-inverted); border: none; border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s;" onmouseover="this.style.background='#333'" onmouseout="this.style.background='var(--bg-inverted)'" onclick="alert('Claim request sent! Sneha will verify ownership details with you.')">Claim as Mine</button>
                    </div>
                </div>

                <!-- Item 3 (Lost) -->
                <div class="dashboard-card" style="padding: 0; overflow: hidden; position: relative;">
                    <div style="position: absolute; top: 15px; left: 15px; background: rgba(211, 47, 47, 0.9); color: white; padding: 5px 12px; border-radius: 20px; font-size: 11px; font-weight: 700; box-shadow: 0 2px 5px rgba(0,0,0,0.2); z-index: 2;"><i class="fa-solid fa-circle-exclamation"></i> LOST</div>
                    <div style="height: 180px; background: url('https://images.unsplash.com/photo-1582139329536-e7284fece509?q=80&w=400&auto=format&fit=crop') center/cover; position: relative;"></div>
                    <div style="padding: 20px;">
                        <h4 style="font-size: 18px; font-weight: 700; color: var(--text-primary); margin-bottom: 8px;">Bike Keys</h4>
                        <p style="font-size: 13px; color: var(--text-secondary); margin-bottom: 15px; min-height: 40px;">Lost near the main parking area. Has a Marvel Avengers keychain.</p>
                        
                        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; border-top: 1px solid var(--border-color); padding-top: 15px;">
                            <div style="display: flex; align-items: center; gap: 8px;">
                                <div style="width: 30px; height: 30px; background: #FF9800; color: white; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 12px; font-weight: 700;">AV</div>
                                <div style="font-size: 12px; font-weight: 600; color: var(--text-primary);">Aman Verma<br><span style="color: var(--text-secondary); font-weight: 400; font-size: 10px;">27 Apr 2026</span></div>
                            </div>
                        </div>
                        
                        <button style="width: 100%; padding: 10px; background: rgba(5, 205, 153, 0.1); color: var(--success-color); border: 1px solid var(--success-color); border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s;" onmouseover="this.style.background='var(--success-color)'; this.style.color='white'" onmouseout="this.style.background='rgba(5, 205, 153, 0.1)'; this.style.color='var(--success-color)'" onclick="alert('Notification sent to Aman: Someone has found your item!')">I Found This!</button>
                    </div>
                </div>

                <!-- Item 4 (Found) -->
                <div class="dashboard-card" style="padding: 0; overflow: hidden; position: relative;">
                    <div style="position: absolute; top: 15px; left: 15px; background: rgba(5, 205, 153, 0.9); color: white; padding: 5px 12px; border-radius: 20px; font-size: 11px; font-weight: 700; box-shadow: 0 2px 5px rgba(0,0,0,0.2); z-index: 2;"><i class="fa-solid fa-check-circle"></i> FOUND</div>
                    <div style="height: 180px; background: url('https://images.unsplash.com/photo-1587145820266-a5951ee6f620?q=80&w=400&auto=format&fit=crop') center/cover; position: relative;"></div>
                    <div style="padding: 20px;">
                        <h4 style="font-size: 18px; font-weight: 700; color: var(--text-primary); margin-bottom: 8px;">Scientific Calculator</h4>
                        <p style="font-size: 13px; color: var(--text-secondary); margin-bottom: 15px; min-height: 40px;">Casio calculator found in the Library reading room (table 12).</p>
                        
                        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; border-top: 1px solid var(--border-color); padding-top: 15px;">
                            <div style="display: flex; align-items: center; gap: 8px;">
                                <div style="width: 30px; height: 30px; background: #607D8B; color: white; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 12px; font-weight: 700;"><i class="fa-solid fa-book"></i></div>
                                <div style="font-size: 12px; font-weight: 600; color: var(--text-primary);">Librarian Desk<br><span style="color: var(--text-secondary); font-weight: 400; font-size: 10px;">29 Apr 2026</span></div>
                            </div>
                        </div>
                        
                        <button style="width: 100%; padding: 10px; background: var(--bg-inverted); color: var(--text-inverted); border: none; border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s;" onmouseover="this.style.background='#333'" onmouseout="this.style.background='var(--bg-inverted)'" onclick="alert('Claim request sent! Please visit the Library to collect it.')">Claim as Mine</button>
                    </div>
                </div>

            </div>
        </div>

        <!-- Clubs Section -->
        <div id="clubs" class="content-section" style="display:none; animation: fadeIn 0.4s ease;">
            <div class="section-header" style="margin-bottom: 25px;">
                <h2 style="font-size: 24px; font-weight: 700; color: var(--text-primary);">Campus Clubs & Societies</h2>
                <p style="color: var(--text-secondary); font-size: 14px;">Discover your passion and connect with like-minded peers.</p>
            </div>

            <div style="display: grid; grid-template-columns: repeat(auto-fill, minmax(300px, 1fr)); gap: 25px;">
                
                <!-- Club 1: Tech -->
                <div class="dashboard-card" style="padding: 0; overflow: hidden; position: relative;">
                    <div style="position: absolute; top: 15px; left: 15px; background: rgba(255, 255, 255, 0.95); color: #1976D2; padding: 5px 12px; border-radius: 20px; font-size: 11px; font-weight: 700; box-shadow: 0 2px 5px rgba(0,0,0,0.1);"><i class="fa-solid fa-code"></i> Tech</div>
                    <div style="height: 160px; background: url('https://images.unsplash.com/photo-1515162816999-a0c47dc192f7?q=80&w=400&auto=format&fit=crop') center/cover;"></div>
                    <div style="padding: 20px;">
                        <h4 style="font-size: 18px; font-weight: 700; color: var(--text-primary); margin-bottom: 5px;">Developers Club</h4>
                        <p style="font-size: 13px; color: var(--text-secondary); margin-bottom: 15px; min-height: 40px;">Learn, build, and scale. Join us to work on real-world coding projects and hackathons.</p>
                        
                        <div style="display: flex; align-items: center; gap: 8px; margin-bottom: 20px; font-size: 12px; font-weight: 600; color: var(--text-secondary);">
                            <i class="fa-solid fa-users"></i> 1.2k Members
                        </div>
                        
                        <div style="display: flex; gap: 10px;">
                            <button style="flex: 1; padding: 10px; background: var(--accent-tint); color: var(--accent-color); border: none; border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s;" onmouseover="this.style.background='var(--accent-color)'; this.style.color='white'" onmouseout="this.style.background='var(--accent-tint)'; this.style.color='var(--accent-color)'">Join Club</button>
                            <button style="flex: 1; padding: 10px; background: var(--bg-inverted); color: var(--text-inverted); border: none; border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s; display: flex; justify-content: center; align-items: center; gap: 8px;" onmouseover="this.style.background='#333'" onmouseout="this.style.background='var(--bg-inverted)'" onclick="openClubChat('Developers Club')"><i class="fa-regular fa-comments"></i> Chat</button>
                        </div>
                    </div>
                </div>

                <!-- Club 2: Cultural -->
                <div class="dashboard-card" style="padding: 0; overflow: hidden; position: relative;">
                    <div style="position: absolute; top: 15px; left: 15px; background: rgba(255, 255, 255, 0.95); color: #E91E63; padding: 5px 12px; border-radius: 20px; font-size: 11px; font-weight: 700; box-shadow: 0 2px 5px rgba(0,0,0,0.1);"><i class="fa-solid fa-music"></i> Cultural</div>
                    <div style="height: 160px; background: url('https://images.unsplash.com/photo-1547153760-18fc86324498?q=80&w=400&auto=format&fit=crop') center/cover;"></div>
                    <div style="padding: 20px;">
                        <h4 style="font-size: 18px; font-weight: 700; color: var(--text-primary); margin-bottom: 5px;">Rhythm & Beats</h4>
                        <p style="font-size: 13px; color: var(--text-secondary); margin-bottom: 15px; min-height: 40px;">The official dance society. From classical to hip-hop, we perform everywhere.</p>
                        
                        <div style="display: flex; align-items: center; gap: 8px; margin-bottom: 20px; font-size: 12px; font-weight: 600; color: var(--text-secondary);">
                            <i class="fa-solid fa-users"></i> 850 Members
                        </div>
                        
                        <div style="display: flex; gap: 10px;">
                            <button style="flex: 1; padding: 10px; background: rgba(5, 205, 153, 0.1); color: var(--success-color); border: 1px solid var(--success-color); border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s;"><i class="fa-solid fa-check"></i> Joined</button>
                            <button style="flex: 1; padding: 10px; background: var(--bg-inverted); color: var(--text-inverted); border: none; border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s; display: flex; justify-content: center; align-items: center; gap: 8px;" onmouseover="this.style.background='#333'" onmouseout="this.style.background='var(--bg-inverted)'" onclick="openClubChat('Rhythm & Beats')"><i class="fa-regular fa-comments"></i> Chat</button>
                        </div>
                    </div>
                </div>

                <!-- Club 3: Photography -->
                <div class="dashboard-card" style="padding: 0; overflow: hidden; position: relative;">
                    <div style="position: absolute; top: 15px; left: 15px; background: rgba(255, 255, 255, 0.95); color: #FF9800; padding: 5px 12px; border-radius: 20px; font-size: 11px; font-weight: 700; box-shadow: 0 2px 5px rgba(0,0,0,0.1);"><i class="fa-solid fa-camera"></i> Creative</div>
                    <div style="height: 160px; background: url('https://images.unsplash.com/photo-1516961642265-531546e84af2?q=80&w=400&auto=format&fit=crop') center/cover;"></div>
                    <div style="padding: 20px;">
                        <h4 style="font-size: 18px; font-weight: 700; color: var(--text-primary); margin-bottom: 5px;">Aperture Society</h4>
                        <p style="font-size: 13px; color: var(--text-secondary); margin-bottom: 15px; min-height: 40px;">Capture moments. We cover all major college events and organize photo walks.</p>
                        
                        <div style="display: flex; align-items: center; gap: 8px; margin-bottom: 20px; font-size: 12px; font-weight: 600; color: var(--text-secondary);">
                            <i class="fa-solid fa-users"></i> 540 Members
                        </div>
                        
                        <div style="display: flex; gap: 10px;">
                            <button style="flex: 1; padding: 10px; background: var(--accent-tint); color: var(--accent-color); border: none; border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s;" onmouseover="this.style.background='var(--accent-color)'; this.style.color='white'" onmouseout="this.style.background='var(--accent-tint)'; this.style.color='var(--accent-color)'">Join Club</button>
                            <button style="flex: 1; padding: 10px; background: var(--bg-inverted); color: var(--text-inverted); border: none; border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s; display: flex; justify-content: center; align-items: center; gap: 8px;" onmouseover="this.style.background='#333'" onmouseout="this.style.background='var(--bg-inverted)'" onclick="openClubChat('Aperture Society')"><i class="fa-regular fa-comments"></i> Chat</button>
                        </div>
                    </div>
                </div>

                <!-- Club 4: Sports -->
                <div class="dashboard-card" style="padding: 0; overflow: hidden; position: relative;">
                    <div style="position: absolute; top: 15px; left: 15px; background: rgba(255, 255, 255, 0.95); color: #4CAF50; padding: 5px 12px; border-radius: 20px; font-size: 11px; font-weight: 700; box-shadow: 0 2px 5px rgba(0,0,0,0.1);"><i class="fa-solid fa-basketball"></i> Sports</div>
                    <div style="height: 160px; background: url('https://images.unsplash.com/photo-1461896836934-ffe607ba8211?q=80&w=400&auto=format&fit=crop') center/cover;"></div>
                    <div style="padding: 20px;">
                        <h4 style="font-size: 18px; font-weight: 700; color: var(--text-primary); margin-bottom: 5px;">Sports Committee</h4>
                        <p style="font-size: 13px; color: var(--text-secondary); margin-bottom: 15px; min-height: 40px;">Football, Basketball, Cricket, and more. Compete in inter-college fests.</p>
                        
                        <div style="display: flex; align-items: center; gap: 8px; margin-bottom: 20px; font-size: 12px; font-weight: 600; color: var(--text-secondary);">
                            <i class="fa-solid fa-users"></i> 1.5k Members
                        </div>
                        
                        <div style="display: flex; gap: 10px;">
                            <button style="flex: 1; padding: 10px; background: var(--accent-tint); color: var(--accent-color); border: none; border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s;" onmouseover="this.style.background='var(--accent-color)'; this.style.color='white'" onmouseout="this.style.background='var(--accent-tint)'; this.style.color='var(--accent-color)'">Join Club</button>
                            <button style="flex: 1; padding: 10px; background: var(--bg-inverted); color: var(--text-inverted); border: none; border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s; display: flex; justify-content: center; align-items: center; gap: 8px;" onmouseover="this.style.background='#333'" onmouseout="this.style.background='var(--bg-inverted)'" onclick="openClubChat('Sports Committee')"><i class="fa-regular fa-comments"></i> Chat</button>
                        </div>
                    </div>
                </div>

                <!-- Club 5: Drama -->
                <div class="dashboard-card" style="padding: 0; overflow: hidden; position: relative;">
                    <div style="position: absolute; top: 15px; left: 15px; background: rgba(255, 255, 255, 0.95); color: #9C27B0; padding: 5px 12px; border-radius: 20px; font-size: 11px; font-weight: 700; box-shadow: 0 2px 5px rgba(0,0,0,0.1);"><i class="fa-solid fa-masks-theater"></i> Cultural</div>
                    <div style="height: 160px; background: url('https://images.unsplash.com/photo-1507676184212-d0330a151833?q=80&w=400&auto=format&fit=crop') center/cover;"></div>
                    <div style="padding: 20px;">
                        <h4 style="font-size: 18px; font-weight: 700; color: var(--text-primary); margin-bottom: 5px;">Theatrics Club</h4>
                        <p style="font-size: 13px; color: var(--text-secondary); margin-bottom: 15px; min-height: 40px;">Stage plays, nukkad natak, and script writing. Express your artistic side.</p>
                        
                        <div style="display: flex; align-items: center; gap: 8px; margin-bottom: 20px; font-size: 12px; font-weight: 600; color: var(--text-secondary);">
                            <i class="fa-solid fa-users"></i> 320 Members
                        </div>
                        
                        <div style="display: flex; gap: 10px;">
                            <button style="flex: 1; padding: 10px; background: var(--accent-tint); color: var(--accent-color); border: none; border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s;" onmouseover="this.style.background='var(--accent-color)'; this.style.color='white'" onmouseout="this.style.background='var(--accent-tint)'; this.style.color='var(--accent-color)'">Join Club</button>
                            <button style="flex: 1; padding: 10px; background: var(--bg-inverted); color: var(--text-inverted); border: none; border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s; display: flex; justify-content: center; align-items: center; gap: 8px;" onmouseover="this.style.background='#333'" onmouseout="this.style.background='var(--bg-inverted)'" onclick="openClubChat('Theatrics Club')"><i class="fa-regular fa-comments"></i> Chat</button>
                        </div>
                    </div>
                </div>

            </div>
        </div>

        <!-- Navigate Section -->
        <div id="navigate" class="content-section" style="display:none; animation: fadeIn 0.4s ease;">
            <div class="section-header" style="margin-bottom: 25px;">
                <h2 style="font-size: 24px; font-weight: 700; color: var(--text-primary);">Campus Navigation</h2>
                <p style="color: var(--text-secondary); font-size: 14px;">Explore Graphic Era Hill University - Bhimtal Campus.</p>
            </div>

            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(350px, 1fr)); gap: 25px; align-items: start;">
                
                <!-- Interactive Map Card -->
                <div class="dashboard-card" style="padding: 20px;">
                    <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 15px;">
                        <h3 style="font-size: 18px; font-weight: 700; color: var(--text-primary);"><i class="fa-solid fa-map-location-dot" style="color: var(--accent-color); margin-right: 8px;"></i> Interactive Map</h3>
                    </div>
                    
                    <div style="border-radius: 12px; overflow: hidden; height: 350px; box-shadow: 0 4px 15px rgba(0,0,0,0.05); margin-bottom: 20px;">
                        <!-- Embed Google Maps with GEHU Bhimtal location -->
                        <iframe src="https://maps.google.com/maps?q=Graphic%20Era%20Hill%20University%20-%20Bhimtal%20Campus&t=&z=15&ie=UTF8&iwloc=&output=embed" width="100%" height="100%" style="border:0;" allowfullscreen="" loading="lazy" referrerpolicy="no-referrer-when-downgrade"></iframe>
                    </div>

                    <p style="font-size: 13px; color: var(--text-secondary); margin-bottom: 20px; min-height: 40px;">Find your way around the campus, including hostels, academic blocks, cafeteria, and sports grounds.</p>

                    <a href="https://www.google.co.in/maps/place/Graphic+Era+Hill+University+-+Bhimtal+Campus/@29.3747451,79.5289199,672m/data=!3m1!1e3!4m6!3m5!1s0x39a0987622d2a7f3:0x8a1cf97c55e9e156!8m2!3d29.375376!4d79.5308465!16s%2Fg%2F119vbxvyj!5m2!1e2!1e4?entry=ttu&g_ep=EgoyMDI2MDQyNi4wIKXMDSoASAFQAw%3D%3D" target="_blank" style="text-decoration: none;">
                        <button style="width: 100%; padding: 12px; background: var(--bg-inverted); color: var(--text-inverted); border: none; border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s; display: flex; justify-content: center; align-items: center; gap: 8px;" onmouseover="this.style.background='#333'" onmouseout="this.style.background='var(--bg-inverted)'"><i class="fa-solid fa-arrow-up-right-from-square"></i> Open in Google Maps</button>
                    </a>
                </div>

                <!-- Virtual Campus Tour Card -->
                <div class="dashboard-card" style="padding: 20px;">
                    <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 15px;">
                        <h3 style="font-size: 18px; font-weight: 700; color: var(--text-primary);"><i class="fa-solid fa-vr-cardboard" style="color: var(--accent-color); margin-right: 8px;"></i> Virtual Campus Tour</h3>
                    </div>
                    
                    <div style="border-radius: 12px; overflow: hidden; height: 350px; position: relative; box-shadow: 0 4px 15px rgba(0,0,0,0.05); margin-bottom: 20px;">
                        <img src="https://images.unsplash.com/photo-1541339907198-e08756dedf3f?q=80&w=800&auto=format&fit=crop" alt="Campus View" style="width: 100%; height: 100%; object-fit: cover;">
                        <div style="position: absolute; inset: 0; background: linear-gradient(to top, rgba(0,0,0,0.7), transparent); display: flex; flex-direction: column; justify-content: flex-end; padding: 20px;">
                            <a href="https://gehu.ac.in/bhimtal/campus-tour/" target="_blank" style="text-decoration: none;">
                                <div style="width: 50px; height: 50px; background: rgba(255,255,255,0.2); backdrop-filter: blur(5px); border-radius: 50%; display: flex; align-items: center; justify-content: center; color: white; font-size: 20px; margin-bottom: 10px; cursor: pointer; transition: 0.3s;" onmouseover="this.style.background='var(--accent-color)'; this.style.transform='scale(1.1)'" onmouseout="this.style.background='rgba(255,255,255,0.2)'; this.style.transform='scale(1)'">
                                    <i class="fa-solid fa-play" style="margin-left: 4px;"></i>
                                </div>
                            </a>
                            <h4 style="color: white; font-size: 18px; font-weight: 600; margin: 0;">Experience GEHU Bhimtal</h4>
                            <p style="color: rgba(255,255,255,0.8); font-size: 12px; margin: 5px 0 0 0;">360Â° Panoramic View of the serene campus.</p>
                        </div>
                    </div>

                    <p style="font-size: 13px; color: var(--text-secondary); margin-bottom: 20px; min-height: 40px;">Take a walk through our lush green campus, modern infrastructure, and academic blocks from the comfort of your room.</p>

                    <a href="https://gehu.ac.in/bhimtal/campus-tour/" target="_blank" style="text-decoration: none;">
                        <button style="width: 100%; padding: 12px; background: var(--accent-tint); color: var(--accent-color); border: 2px solid var(--accent-color); border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s; display: flex; justify-content: center; align-items: center; gap: 8px;" onmouseover="this.style.background='var(--accent-color)'; this.style.color='white'" onmouseout="this.style.background='var(--accent-tint)'; this.style.color='var(--accent-color)'"><i class="fa-solid fa-person-walking"></i> Start Virtual Tour</button>
                    </a>
                </div>

            </div>
        </div>

        <!-- Feedback Section -->
        <div id="feedback" class="content-section" style="display:none; animation: fadeIn 0.4s ease;">
            <div class="section-header" style="margin-bottom: 25px;">
                <h2 style="font-size: 24px; font-weight: 700; color: var(--text-primary);">Share Your Feedback</h2>
                <p style="color: var(--text-secondary); font-size: 14px;">Help us make this College Portal better for everyone!</p>
            </div>

            <div style="display: flex; flex-direction: column; gap: 25px;">
                
                <!-- Instructions Card Banner -->
                <div class="dashboard-card" style="padding: 0; position: relative; overflow: hidden; border: none; background: linear-gradient(135deg, #FF416C 0%, #FF4B2B 100%); color: white; box-shadow: 0 10px 20px rgba(255, 65, 108, 0.2);">
                    <div style="padding: 40px; display: flex; align-items: center; justify-content: space-between; gap: 30px; position: relative; z-index: 1;">
                        <div style="flex: 1; min-width: 300px;">
                            <div style="display: flex; align-items: center; gap: 15px; margin-bottom: 15px;">
                                <div style="width: 45px; height: 45px; background: rgba(255,255,255,0.2); border-radius: 12px; display: flex; align-items: center; justify-content: center; font-size: 20px;">
                                    <i class="fa-solid fa-comments"></i>
                                </div>
                                <h3 style="font-size: 24px; font-weight: 800; margin: 0; text-shadow: 0 2px 4px rgba(0,0,0,0.1);">Your Voice Matters!</h3>
                            </div>
                            <p style="font-size: 15px; line-height: 1.6; margin-bottom: 25px; opacity: 0.95;">
                                Help us shape the future of this portal. Whether it's a bug, a feature request, or just a thought on how to make things betterâ€”we're all ears!
                            </p>
                            <div style="display: flex; gap: 15px; flex-wrap: wrap;">
                                <span style="background: rgba(255,255,255,0.15); padding: 8px 16px; border-radius: 20px; font-size: 13px; font-weight: 600; border: 1px solid rgba(255,255,255,0.2);"><i class="fa-solid fa-bug" style="margin-right: 5px;"></i> Report Bug</span>
                                <span style="background: rgba(255,255,255,0.15); padding: 8px 16px; border-radius: 20px; font-size: 13px; font-weight: 600; border: 1px solid rgba(255,255,255,0.2);"><i class="fa-solid fa-lightbulb" style="margin-right: 5px;"></i> Feature Idea</span>
                                <span style="background: rgba(255,255,255,0.15); padding: 8px 16px; border-radius: 20px; font-size: 13px; font-weight: 600; border: 1px solid rgba(255,255,255,0.2);"><i class="fa-solid fa-palette" style="margin-right: 5px;"></i> UI Suggestion</span>
                            </div>
                        </div>
                        
                        <div style="flex-shrink: 0; text-align: center; background: rgba(255,255,255,0.1); padding: 25px; border-radius: 20px; border: 1px solid rgba(255,255,255,0.2); backdrop-filter: blur(5px); max-width: 280px;">
                            <div style="font-size: 32px; margin-bottom: 10px;">ðŸŒŸ</div>
                            <h4 style="font-size: 18px; font-weight: 700; margin-bottom: 8px;">Wall of Fame</h4>
                            <p style="font-size: 12px; margin: 0; opacity: 0.9;">Top contributors with the most impactful feedback will be featured on our hall of fame page!</p>
                        </div>
                    </div>
                    <!-- Decorative background elements -->
                    <i class="fa-solid fa-message" style="position: absolute; right: -20px; bottom: -20px; font-size: 150px; color: rgba(255,255,255,0.05); transform: rotate(-15deg);"></i>
                    <div style="position: absolute; left: -30px; top: -30px; width: 100px; height: 100px; background: rgba(255,255,255,0.1); border-radius: 50%;"></div>
                </div>

                <!-- Google Form Embed -->
                <div class="dashboard-card" style="padding: 0; overflow: hidden; display: flex; flex-direction: column; border: 1px solid var(--border-color);">
                    <div style="padding: 15px 20px; background: var(--bg-card); border-bottom: 1px solid var(--border-color); display: flex; justify-content: space-between; align-items: center;">
                        <span style="font-weight: 600; font-size: 14px; color: var(--text-secondary);"><i class="fa-brands fa-google" style="color: #4285F4; margin-right: 5px;"></i> Official Feedback Form</span>
                        <a href="https://forms.gle/AMRDgHMX66c2yWr7A" target="_blank" style="text-decoration: none; font-size: 12px; color: var(--accent-color); font-weight: 600; display: flex; align-items: center; gap: 5px; padding: 6px 12px; border-radius: 20px; background: var(--accent-tint); transition: 0.2s;" onmouseover="this.style.background='var(--accent-color)'; this.style.color='white'" onmouseout="this.style.background='var(--accent-tint)'; this.style.color='var(--accent-color)'">Open in new tab <i class="fa-solid fa-arrow-up-right-from-square"></i></a>
                    </div>
                    <!-- Embedded Google Form -->
                    <iframe src="https://docs.google.com/forms/d/e/1FAIpQLSe6a3NxKovUNPsLEdfOw_zOE3MuvlYAr8ocaFFdV8rPVV10RQ/viewform?embedded=true" width="100%" height="800" frameborder="0" marginheight="0" marginwidth="0" style="border: none; background: transparent;">Loadingâ€¦</iframe>
                </div>

            </div>
        </div>

    </div>
    </div>



    <!-- ===== HELP & SUPPORT MODAL ===== -->
    <div id="helpModal" style="display:none; position:fixed; top:0; left:0; width:100%; height:100%; background: var(--modal-backdrop); z-index:1100; backdrop-filter:blur(5px); justify-content:center; align-items:center;">
        <div style="background: var(--bg-body); width:95%; max-width:900px; height:90vh; border-radius:24px; overflow:hidden; display:flex; flex-direction:column; box-shadow:0 20px 60px rgba(0,0,0,0.3); animation:slideDown 0.3s ease-out;">

            <!-- Header -->
            <div style="background: var(--bg-card); padding:20px 30px; display:flex; align-items:center; justify-content:space-between; border-bottom: 1px solid var(--border-color); flex-shrink:0;">
                <div style="display:flex; align-items:center; gap:12px;">
                    <div style="width:40px;height:40px;background:#EEF2FF;border-radius:10px;display:flex;align-items:center;justify-content:center;color:#6366F1;font-size:18px;"><i class="fa-solid fa-circle-question"></i></div>
                    <div><div style="font-size:18px;font-weight:700;color:var(--text-primary);">Help &amp; Support</div><div style="font-size:12px;color:var(--text-secondary);">Find answers, contact support, or explore resources.</div></div>
                </div>
                <i class="fa-solid fa-xmark" onclick="closeHelpModal()" style="font-size:20px;color:var(--text-secondary);cursor:pointer;padding:8px;border-radius:50%;transition:0.2s;" onmouseover="this.style.background='#f0f0f0'" onmouseout="this.style.background='transparent'"></i>
            </div>

            <!-- Body -->
            <div style="flex:1; overflow-y:auto; padding:25px; display:flex; flex-direction:column; gap:20px;">

                <!-- Search Bar -->
                <div style="background: var(--bg-card); border-radius:16px; padding:20px 25px; box-shadow:0 2px 8px rgba(0,0,0,0.05); display:flex; align-items:center; gap:12px;">
                    <i class="fa-solid fa-magnifying-glass" style="color:#6366F1; font-size:18px;"></i>
                    <input type="text" placeholder="Search for help topics, FAQs, tutorials..." style="background: var(--input-bg); color: var(--text-primary); flex:1; border:none; outline:none; font-size:15px; color:var(--text-primary); background:transparent;" id="helpSearchInput" oninput="filterHelpFAQs(this.value)">
                </div>

                <!-- Quick Help Cards -->
                <div style="display:grid; grid-template-columns:repeat(3,1fr); gap:15px;">
                    <div onclick="showHelpTab('faq')" style="background: var(--bg-card);border-radius:16px;padding:22px;box-shadow:0 2px 8px rgba(0,0,0,0.05);cursor:pointer;transition:0.2s;text-align:center;border:2px solid transparent;" onmouseover="this.style.borderColor='#6366F1';this.style.transform='translateY(-3px)'" onmouseout="this.style.borderColor='transparent';this.style.transform='translateY(0)'">
                        <div style="width:48px;height:48px;background:#EEF2FF;border-radius:12px;display:flex;align-items:center;justify-content:center;color:#6366F1;font-size:22px;margin:0 auto 12px;"><i class="fa-solid fa-circle-question"></i></div>
                        <div style="font-weight:700;font-size:14px;color:var(--text-primary);margin-bottom:4px;">FAQs</div>
                        <div style="font-size:12px;color:var(--text-secondary);">Browse common questions</div>
                    </div>
                    <div onclick="showHelpTab('contact')" style="background: var(--bg-card);border-radius:16px;padding:22px;box-shadow:0 2px 8px rgba(0,0,0,0.05);cursor:pointer;transition:0.2s;text-align:center;border:2px solid transparent;" onmouseover="this.style.borderColor='#10B981';this.style.transform='translateY(-3px)'" onmouseout="this.style.borderColor='transparent';this.style.transform='translateY(0)'">
                        <div style="width:48px;height:48px;background:#ECFDF5;border-radius:12px;display:flex;align-items:center;justify-content:center;color:#10B981;font-size:22px;margin:0 auto 12px;"><i class="fa-solid fa-headset"></i></div>
                        <div style="font-weight:700;font-size:14px;color:var(--text-primary);margin-bottom:4px;">Contact Support</div>
                        <div style="font-size:12px;color:var(--text-secondary);">Reach our help team</div>
                    </div>
                    <div onclick="showHelpTab('resources')" style="background: var(--bg-card);border-radius:16px;padding:22px;box-shadow:0 2px 8px rgba(0,0,0,0.05);cursor:pointer;transition:0.2s;text-align:center;border:2px solid transparent;" onmouseover="this.style.borderColor='#F59E0B';this.style.transform='translateY(-3px)'" onmouseout="this.style.borderColor='transparent';this.style.transform='translateY(0)'">
                        <div style="width:48px;height:48px;background:#FFFBEB;border-radius:12px;display:flex;align-items:center;justify-content:center;color:#F59E0B;font-size:22px;margin:0 auto 12px;"><i class="fa-solid fa-book-open"></i></div>
                        <div style="font-weight:700;font-size:14px;color:var(--text-primary);margin-bottom:4px;">Resources</div>
                        <div style="font-size:12px;color:var(--text-secondary);">Guides &amp; tutorials</div>
                    </div>
                </div>

                <!-- Tab Content -->
                <!-- FAQ TAB -->
                <div id="htab-faq">
                    <div style="background: var(--bg-card);border-radius:16px;padding:25px;box-shadow:0 2px 8px rgba(0,0,0,0.05);">
                        <h3 style="font-size:16px;font-weight:700;color:var(--text-primary);margin-bottom:20px;"><i class="fa-solid fa-circle-question" style="color:#6366F1;margin-right:8px;"></i>Frequently Asked Questions</h3>
                        <div id="faqList" style="display:flex;flex-direction:column;gap:10px;">
                            <div class="faq-item" style="border: 1px solid var(--border-color);border-radius:12px;overflow:hidden;">
                                <div onclick="toggleFAQ(this)" style="padding:16px 20px;display:flex;justify-content:space-between;align-items:center;cursor:pointer;font-size:14px;font-weight:600;color:var(--text-primary);" onmouseover="this.style.background='#f8f9fc'" onmouseout="this.style.background='white'">How do I reset my password? <i class="fa-solid fa-chevron-down" style="color:var(--text-secondary);transition:0.3s;"></i></div>
                                <div style="display:none;padding:0 20px 16px;font-size:13px;color:var(--text-secondary);line-height:1.7;">Go to <b>Settings &amp; Privacy → Security → Change Password</b>. Enter your current password, then set a new one. If you've forgotten your password, contact the IT helpdesk at <a href="mailto:helpdesk@gehu.ac.in" style="color:#6366F1;">helpdesk@gehu.ac.in</a>.</div>
                            </div>
                            <div class="faq-item" style="border: 1px solid var(--border-color);border-radius:12px;overflow:hidden;">
                                <div onclick="toggleFAQ(this)" style="padding:16px 20px;display:flex;justify-content:space-between;align-items:center;cursor:pointer;font-size:14px;font-weight:600;color:var(--text-primary);" onmouseover="this.style.background='#f8f9fc'" onmouseout="this.style.background='white'">How do I update my profile picture? <i class="fa-solid fa-chevron-down" style="color:var(--text-secondary);transition:0.3s;"></i></div>
                                <div style="display:none;padding:0 20px 16px;font-size:13px;color:var(--text-secondary);line-height:1.7;">Click on your profile icon at the top right → <b>Edit Profile</b>. From there you can upload or change your profile photo. Supported formats: JPG, PNG (max 2MB).</div>
                            </div>
                            <div class="faq-item" style="border: 1px solid var(--border-color);border-radius:12px;overflow:hidden;">
                                <div onclick="toggleFAQ(this)" style="padding:16px 20px;display:flex;justify-content:space-between;align-items:center;cursor:pointer;font-size:14px;font-weight:600;color:var(--text-primary);" onmouseover="this.style.background='#f8f9fc'" onmouseout="this.style.background='white'">I can't find my timetable. What should I do? <i class="fa-solid fa-chevron-down" style="color:var(--text-secondary);transition:0.3s;"></i></div>
                                <div style="display:none;padding:0 20px 16px;font-size:13px;color:var(--text-secondary);line-height:1.7;">Your timetable is visible on the Dashboard homepage. If it appears empty, your admin may not have uploaded it yet. Contact your section coordinator or check back later.</div>
                            </div>
                            <div class="faq-item" style="border: 1px solid var(--border-color);border-radius:12px;overflow:hidden;">
                                <div onclick="toggleFAQ(this)" style="padding:16px 20px;display:flex;justify-content:space-between;align-items:center;cursor:pointer;font-size:14px;font-weight:600;color:var(--text-primary);" onmouseover="this.style.background='#f8f9fc'" onmouseout="this.style.background='white'">How do I report a lost item? <i class="fa-solid fa-chevron-down" style="color:var(--text-secondary);transition:0.3s;"></i></div>
                                <div style="display:none;padding:0 20px 16px;font-size:13px;color:var(--text-secondary);line-height:1.7;">Go to <b>Lost &amp; Found</b> section from the sidebar. Click <b>"Report Lost Item"</b>, fill in the details and upload a photo. Other students will be able to claim or mark it as found.</div>
                            </div>
                            <div class="faq-item" style="border: 1px solid var(--border-color);border-radius:12px;overflow:hidden;">
                                <div onclick="toggleFAQ(this)" style="padding:16px 20px;display:flex;justify-content:space-between;align-items:center;cursor:pointer;font-size:14px;font-weight:600;color:var(--text-primary);" onmouseover="this.style.background='#f8f9fc'" onmouseout="this.style.background='white'">How do I join a campus club? <i class="fa-solid fa-chevron-down" style="color:var(--text-secondary);transition:0.3s;"></i></div>
                                <div style="display:none;padding:0 20px 16px;font-size:13px;color:var(--text-secondary);line-height:1.7;">Navigate to the <b>Clubs</b> section. Browse available clubs and click the <b>Join</b> button. Your membership request will be submitted and you'll be notified once approved.</div>
                            </div>
                            <div class="faq-item" style="border: 1px solid var(--border-color);border-radius:12px;overflow:hidden;">
                                <div onclick="toggleFAQ(this)" style="padding:16px 20px;display:flex;justify-content:space-between;align-items:center;cursor:pointer;font-size:14px;font-weight:600;color:var(--text-primary);" onmouseover="this.style.background='#f8f9fc'" onmouseout="this.style.background='white'">My attendance data looks incorrect. Who do I contact? <i class="fa-solid fa-chevron-down" style="color:var(--text-secondary);transition:0.3s;"></i></div>
                                <div style="display:none;padding:0 20px 16px;font-size:13px;color:var(--text-secondary);line-height:1.7;">Attendance is updated by your faculty. Please contact your subject teacher first. For persistent issues, email the examination cell at <a href="mailto:exam@gehu.ac.in" style="color:#6366F1;">exam@gehu.ac.in</a>.</div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- CONTACT TAB -->
                <div id="htab-contact" style="display:none;">
                    <div style="display:grid;grid-template-columns:1fr 1fr;gap:15px;margin-bottom:15px;">
                        <div style="background: var(--bg-card);border-radius:16px;padding:22px;box-shadow:0 2px 8px rgba(0,0,0,0.05);">
                            <div style="width:44px;height:44px;background:#EEF2FF;border-radius:12px;display:flex;align-items:center;justify-content:center;color:#6366F1;font-size:20px;margin-bottom:14px;"><i class="fa-solid fa-envelope"></i></div>
                            <div style="font-weight:700;font-size:14px;color:var(--text-primary);margin-bottom:5px;">Email Support</div>
                            <div style="font-size:12px;color:var(--text-secondary);margin-bottom:12px;">Get a response within 24 hours on working days.</div>
                            <a href="mailto:helpdesk@gehu.ac.in" style="display:inline-flex;align-items:center;gap:6px;padding:9px 16px;background:#EEF2FF;color:#6366F1;border-radius:20px;font-weight:600;font-size:13px;text-decoration:none;">helpdesk@gehu.ac.in <i class="fa-solid fa-arrow-up-right-from-square" style="font-size:10px;"></i></a>
                        </div>
                        <div style="background: var(--bg-card);border-radius:16px;padding:22px;box-shadow:0 2px 8px rgba(0,0,0,0.05);">
                            <div style="width:44px;height:44px;background:#ECFDF5;border-radius:12px;display:flex;align-items:center;justify-content:center;color:#10B981;font-size:20px;margin-bottom:14px;"><i class="fa-solid fa-phone"></i></div>
                            <div style="font-weight:700;font-size:14px;color:var(--text-primary);margin-bottom:5px;">Phone Support</div>
                            <div style="font-size:12px;color:var(--text-secondary);margin-bottom:12px;">Available Mon–Sat, 9:00 AM – 5:00 PM.</div>
                            <a href="tel:+91-5966-248431" style="display:inline-flex;align-items:center;gap:6px;padding:9px 16px;background:#ECFDF5;color:#10B981;border-radius:20px;font-weight:600;font-size:13px;text-decoration:none;">+91-5966-248431 <i class="fa-solid fa-phone" style="font-size:10px;"></i></a>
                        </div>
                    </div>

                    <!-- Raise a Ticket Form -->
                    <div style="background: var(--bg-card);border-radius:16px;padding:25px;box-shadow:0 2px 8px rgba(0,0,0,0.05);">
                        <h3 style="font-size:16px;font-weight:700;color:var(--text-primary);margin-bottom:5px;"><i class="fa-solid fa-ticket" style="color:#6366F1;margin-right:8px;"></i>Raise a Support Ticket</h3>
                        <p style="font-size:13px;color:var(--text-secondary);margin-bottom:20px;">Can't find what you need? Submit a ticket and our team will get back to you.</p>
                        <form onsubmit="event.preventDefault(); document.getElementById('helpTicketSuccess').style.display='flex'; this.style.display='none';">
                            <div style="margin-bottom:14px;">
                                <label style="font-size:13px;font-weight:600;color:var(--text-secondary);display:block;margin-bottom:6px;">Category</label>
                                <select style="width:100%;padding:12px 16px;border: 1px solid var(--border-color);border-radius:12px;font-size:14px;outline:none;color:var(--text-primary);appearance:auto;">
                                    <option>Technical Issue</option><option>Account Problem</option><option>Academic Query</option><option>Fee / Finance</option><option>Hostel</option><option>Other</option>
                                </select>
                            </div>
                            <div style="margin-bottom:14px;">
                                <label style="font-size:13px;font-weight:600;color:var(--text-secondary);display:block;margin-bottom:6px;">Subject</label>
                                <input type="text" placeholder="Brief description of your issue" required style="background: var(--input-bg); color: var(--text-primary); width:100%;padding:12px 16px;border: 1px solid var(--border-color);border-radius:12px;font-size:14px;outline:none;" onfocus="this.style.borderColor='#6366F1'" onblur="this.style.borderColor='var(--border-color)'">
                            </div>
                            <div style="margin-bottom:20px;">
                                <label style="font-size:13px;font-weight:600;color:var(--text-secondary);display:block;margin-bottom:6px;">Description</label>
                                <textarea rows="4" placeholder="Describe your issue in detail..." style="width:100%;padding:12px 16px;border: 1px solid var(--border-color);border-radius:12px;font-size:14px;outline:none;resize:vertical;font-family:inherit;" onfocus="this.style.borderColor='#6366F1'" onblur="this.style.borderColor='var(--border-color)'"></textarea>
                            </div>
                            <button type="submit" style="padding:12px 30px;background:linear-gradient(135deg,#6366F1,#8B5CF6);color:white;border:none;border-radius:20px;font-weight:600;cursor:pointer;font-size:14px;box-shadow:0 4px 15px rgba(99,102,241,0.35);">Submit Ticket</button>
                        </form>
                        <div id="helpTicketSuccess" style="display:none;flex-direction:column;align-items:center;padding:30px;text-align:center;">
                            <div style="width:60px;height:60px;background:#ECFDF5;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:28px;color:#10B981;margin-bottom:15px;"><i class="fa-solid fa-circle-check"></i></div>
                            <div style="font-size:16px;font-weight:700;color:var(--text-primary);margin-bottom:8px;">Ticket Submitted!</div>
                            <div style="font-size:13px;color:var(--text-secondary);">We've received your request. You'll get a response within 24 working hours on your registered email.</div>
                        </div>
                    </div>
                </div>

                <!-- RESOURCES TAB -->
                <div id="htab-resources" style="display:none;">
                    <div style="display:grid;grid-template-columns:1fr 1fr;gap:15px;">
                        <a href="https://gehu.ac.in/bhimtal/campus-tour/" target="_blank" style="background: var(--bg-card);border-radius:16px;padding:22px;box-shadow:0 2px 8px rgba(0,0,0,0.05);text-decoration:none;transition:0.2s;display:flex;align-items:flex-start;gap:15px;border:1px solid transparent;" onmouseover="this.style.borderColor='#F59E0B';this.style.transform='translateY(-2px)'" onmouseout="this.style.borderColor='transparent';this.style.transform='translateY(0)'">
                            <div style="width:44px;height:44px;background:#FFFBEB;border-radius:12px;display:flex;align-items:center;justify-content:center;color:#F59E0B;font-size:20px;flex-shrink:0;"><i class="fa-solid fa-building-columns"></i></div>
                            <div><div style="font-weight:700;font-size:14px;color:var(--text-primary);margin-bottom:4px;">Virtual Campus Tour</div><div style="font-size:12px;color:var(--text-secondary);">Explore the Bhimtal campus interactively.</div></div>
                        </a>
                        <a href="https://gehu.ac.in" target="_blank" style="background: var(--bg-card);border-radius:16px;padding:22px;box-shadow:0 2px 8px rgba(0,0,0,0.05);text-decoration:none;transition:0.2s;display:flex;align-items:flex-start;gap:15px;border:1px solid transparent;" onmouseover="this.style.borderColor='#6366F1';this.style.transform='translateY(-2px)'" onmouseout="this.style.borderColor='transparent';this.style.transform='translateY(0)'">
                            <div style="width:44px;height:44px;background:#EEF2FF;border-radius:12px;display:flex;align-items:center;justify-content:center;color:#6366F1;font-size:20px;flex-shrink:0;"><i class="fa-solid fa-globe"></i></div>
                            <div><div style="font-weight:700;font-size:14px;color:var(--text-primary);margin-bottom:4px;">GEHU Official Website</div><div style="font-size:12px;color:var(--text-secondary);">Access notices, results and university news.</div></div>
                        </a>
                        <div onclick="alert('Student Handbook PDF download coming soon!')" style="background: var(--bg-card);border-radius:16px;padding:22px;box-shadow:0 2px 8px rgba(0,0,0,0.05);text-decoration:none;cursor:pointer;transition:0.2s;display:flex;align-items:flex-start;gap:15px;border:1px solid transparent;" onmouseover="this.style.borderColor='#10B981';this.style.transform='translateY(-2px)'" onmouseout="this.style.borderColor='transparent';this.style.transform='translateY(0)'">
                            <div style="width:44px;height:44px;background:#ECFDF5;border-radius:12px;display:flex;align-items:center;justify-content:center;color:#10B981;font-size:20px;flex-shrink:0;"><i class="fa-solid fa-file-pdf"></i></div>
                            <div><div style="font-weight:700;font-size:14px;color:var(--text-primary);margin-bottom:4px;">Student Handbook</div><div style="font-size:12px;color:var(--text-secondary);">Rules, regulations and academic guidelines.</div></div>
                        </div>
                        <div onclick="alert('Video tutorials coming soon!')" style="background: var(--bg-card);border-radius:16px;padding:22px;box-shadow:0 2px 8px rgba(0,0,0,0.05);cursor:pointer;transition:0.2s;display:flex;align-items:flex-start;gap:15px;border:1px solid transparent;" onmouseover="this.style.borderColor='#EF4444';this.style.transform='translateY(-2px)'" onmouseout="this.style.borderColor='transparent';this.style.transform='translateY(0)'">
                            <div style="width:44px;height:44px;background:#FEF2F2;border-radius:12px;display:flex;align-items:center;justify-content:center;color:#EF4444;font-size:20px;flex-shrink:0;"><i class="fa-brands fa-youtube"></i></div>
                            <div><div style="font-weight:700;font-size:14px;color:var(--text-primary);margin-bottom:4px;">Video Tutorials</div><div style="font-size:12px;color:var(--text-secondary);">Step-by-step portal usage guides.</div></div>
                        </div>
                        <div onclick="showHelpTab('contact')" style="background: var(--bg-card);border-radius:16px;padding:22px;box-shadow:0 2px 8px rgba(0,0,0,0.05);cursor:pointer;transition:0.2s;display:flex;align-items:flex-start;gap:15px;border:1px solid transparent;" onmouseover="this.style.borderColor='#8B5CF6';this.style.transform='translateY(-2px)'" onmouseout="this.style.borderColor='transparent';this.style.transform='translateY(0)'">
                            <div style="width:44px;height:44px;background:#F5F3FF;border-radius:12px;display:flex;align-items:center;justify-content:center;color:#8B5CF6;font-size:20px;flex-shrink:0;"><i class="fa-solid fa-headset"></i></div>
                            <div><div style="font-weight:700;font-size:14px;color:var(--text-primary);margin-bottom:4px;">IT Helpdesk</div><div style="font-size:12px;color:var(--text-secondary);">Portal access, login and technical issues.</div></div>
                        </div>
                        <a href="https://www.google.co.in/maps/place/Graphic+Era+Hill+University+-+Bhimtal+Campus/@29.3747451,79.5289199,672m" target="_blank" style="background: var(--bg-card);border-radius:16px;padding:22px;box-shadow:0 2px 8px rgba(0,0,0,0.05);text-decoration:none;transition:0.2s;display:flex;align-items:flex-start;gap:15px;border:1px solid transparent;" onmouseover="this.style.borderColor='#3B82F6';this.style.transform='translateY(-2px)'" onmouseout="this.style.borderColor='transparent';this.style.transform='translateY(0)'">
                            <div style="width:44px;height:44px;background:#EFF6FF;border-radius:12px;display:flex;align-items:center;justify-content:center;color:#3B82F6;font-size:20px;flex-shrink:0;"><i class="fa-solid fa-map-location-dot"></i></div>
                            <div><div style="font-weight:700;font-size:14px;color:var(--text-primary);margin-bottom:4px;">Campus Map</div><div style="font-size:12px;color:var(--text-secondary);">Directions to GEHU Bhimtal campus.</div></div>
                        </a>
                    </div>
                </div>

            </div>
        </div>
    </div>
    <!-- ===== END HELP MODAL ===== -->

    <!-- ===== SETTINGS & PRIVACY MODAL ===== -->

    <div id="settingsModal" style="display:none; position:fixed; top:0; left:0; width:100%; height:100%; background: var(--modal-backdrop); z-index:1100; backdrop-filter:blur(5px); justify-content:center; align-items:center; animation: fadeIn 0.2s ease;">
        <div style="background: var(--bg-body); width:95%; max-width:1000px; height:90vh; border-radius:24px; overflow:hidden; display:flex; flex-direction:column; box-shadow: 0 20px 60px rgba(0,0,0,0.3); animation: slideDown 0.3s ease-out;">

            <!-- Modal Header -->
            <div style="background: var(--bg-card); padding:20px 30px; display:flex; align-items:center; justify-content:space-between; border-bottom: 1px solid var(--border-color); flex-shrink:0;">
                <div style="display:flex; align-items:center; gap:12px;">
                    <div style="width:40px;height:40px;background:var(--accent-tint);border-radius:10px;display:flex;align-items:center;justify-content:center;color:var(--accent-color);font-size:18px;"><i class="fa-solid fa-gear"></i></div>
                    <div>
                        <div style="font-size:18px;font-weight:700;color:var(--text-primary);">Settings &amp; Privacy</div>
                        <div style="font-size:12px;color:var(--text-secondary);">Manage your account preferences, privacy controls, and security settings.</div>
                    </div>
                </div>
                <i class="fa-solid fa-xmark" onclick="closeSettingsModal()" style="font-size:20px; color:var(--text-secondary); cursor:pointer; padding:8px; border-radius:50%; transition:0.2s;" onmouseover="this.style.background='#f0f0f0'" onmouseout="this.style.background='transparent'"></i>
            </div>

            <!-- Modal Body -->
            <div style="display:flex; flex:1; overflow:hidden;">

                <!-- Left Nav -->
                <div style="width:220px; background: var(--bg-card); padding:15px; border-right: 1px solid var(--border-color); flex-shrink:0; overflow-y:auto;">
                    <a onclick="showSettingsTab('appearance')" id="stab-appearance" style="display:flex;align-items:center;gap:12px;padding:11px 14px;border-radius:12px;cursor:pointer;background:var(--accent-tint);color:var(--accent-color);font-weight:600;font-size:14px;margin-bottom:4px;text-decoration:none;transition:0.2s;">
                        <i class="fa-solid fa-palette" style="width:18px;text-align:center;"></i> Appearance
                    </a>
                    <a onclick="showSettingsTab('notifications')" id="stab-notifications" style="display:flex;align-items:center;gap:12px;padding:11px 14px;border-radius:12px;cursor:pointer;color:var(--text-secondary);font-weight:600;font-size:14px;margin-bottom:4px;text-decoration:none;transition:0.2s;" onmouseover="this.style.background='#f5f5f5'" onmouseout="if('stab-notifications'!==activeSettingsTab)this.style.background='transparent'">
                        <i class="fa-solid fa-bell" style="width:18px;text-align:center;"></i> Notifications
                    </a>
                    <a onclick="showSettingsTab('privacy')" id="stab-privacy" style="display:flex;align-items:center;gap:12px;padding:11px 14px;border-radius:12px;cursor:pointer;color:var(--text-secondary);font-weight:600;font-size:14px;margin-bottom:4px;text-decoration:none;transition:0.2s;" onmouseover="this.style.background='#f5f5f5'" onmouseout="if('stab-privacy'!==activeSettingsTab)this.style.background='transparent'">
                        <i class="fa-solid fa-user-shield" style="width:18px;text-align:center;"></i> Privacy
                    </a>
                    <a onclick="showSettingsTab('security')" id="stab-security" style="display:flex;align-items:center;gap:12px;padding:11px 14px;border-radius:12px;cursor:pointer;color:var(--text-secondary);font-weight:600;font-size:14px;margin-bottom:4px;text-decoration:none;transition:0.2s;" onmouseover="this.style.background='#f5f5f5'" onmouseout="if('stab-security'!==activeSettingsTab)this.style.background='transparent'">
                        <i class="fa-solid fa-lock" style="width:18px;text-align:center;"></i> Security
                    </a>
                    <a onclick="showSettingsTab('account')" id="stab-account" style="display:flex;align-items:center;gap:12px;padding:11px 14px;border-radius:12px;cursor:pointer;color:var(--text-secondary);font-weight:600;font-size:14px;margin-bottom:4px;text-decoration:none;transition:0.2s;" onmouseover="this.style.background='#f5f5f5'" onmouseout="if('stab-account'!==activeSettingsTab)this.style.background='transparent'">
                        <i class="fa-solid fa-circle-user" style="width:18px;text-align:center;"></i> Account
                    </a>
                    <div style="border-top: 1px solid var(--border-color);margin:12px 0;"></div>
                    <a href="LogoutServlet" style="display:flex;align-items:center;gap:12px;padding:11px 14px;border-radius:12px;cursor:pointer;color:#EE5D50;font-weight:600;font-size:14px;text-decoration:none;transition:0.2s;" onmouseover="this.style.background='rgba(238,93,80,0.06)'" onmouseout="this.style.background='transparent'">
                        <i class="fa-solid fa-arrow-right-from-bracket" style="width:18px;text-align:center;"></i> Logout
                    </a>
                </div>

                <!-- Right Content -->
                <div style="flex:1; overflow-y:auto; padding:25px; display:flex; flex-direction:column; gap:20px;">

                    <!-- APPEARANCE -->
                    <div id="spanel-appearance">
                        <div style="background: var(--bg-card);border-radius:16px;padding:25px;box-shadow:0 2px 8px rgba(0,0,0,0.05);margin-bottom:16px;">
                            <h3 style="font-size:16px;font-weight:700;margin-bottom:5px;color:var(--text-primary);"><i class="fa-solid fa-moon" style="color:var(--accent-color);margin-right:8px;"></i>Theme</h3>
                            <p style="font-size:13px;color:var(--text-secondary);margin-bottom:20px;">Choose how the portal looks and feels.</p>
                            <div style="display:flex;gap:15px;flex-wrap:wrap;">
                                <label style="flex:1;min-width:110px;padding:18px;border:2px solid var(--accent-color);border-radius:14px;cursor:pointer;text-align:center;background:var(--accent-tint);"><i class="fa-solid fa-sun" style="font-size:22px;color:var(--accent-color);margin-bottom:8px;display:block;"></i><span style="font-size:13px;font-weight:600;color:var(--text-primary);">Light Mode</span><div style="margin-top:8px;"><input type="radio" name="themeMode" value="light" checked></div></label>
                                <label style="flex:1;min-width:110px;padding:18px;border: 2px solid var(--border-color);border-radius:14px;cursor:pointer;text-align:center;background: var(--hover-bg);"><i class="fa-solid fa-moon" style="font-size:22px;color: var(--text-secondary);margin-bottom:8px;display:block;"></i><span style="font-size:13px;font-weight:600;color:var(--text-primary);">Dark Mode</span><div style="margin-top:8px;"><input type="radio" name="themeMode" value="dark"></div></label>
                                <label style="flex:1;min-width:110px;padding:18px;border: 2px solid var(--border-color);border-radius:14px;cursor:pointer;text-align:center;background: var(--hover-bg);"><i class="fa-solid fa-circle-half-stroke" style="font-size:22px;color:#888;margin-bottom:8px;display:block;"></i><span style="font-size:13px;font-weight:600;color:var(--text-primary);">System</span><div style="margin-top:8px;"><input type="radio" name="themeMode" value="system"></div></label>
                            </div>
                        </div>
                        <div style="background: var(--bg-card);border-radius:16px;padding:25px;box-shadow:0 2px 8px rgba(0,0,0,0.05);">
                            <h3 style="font-size:16px;font-weight:700;margin-bottom:5px;color:var(--text-primary);"><i class="fa-solid fa-text-height" style="color:var(--accent-color);margin-right:8px;"></i>Font Size</h3>
                            <p style="font-size:13px;color:var(--text-secondary);margin-bottom:20px;">Adjust the text size for better readability.</p>
                            <div style="display:flex;align-items:center;gap:15px;"><span style="font-size:12px;font-weight:600;color:var(--text-secondary);">A</span><input type="range" min="12" max="18" value="14" oninput="document.body.style.fontSize=this.value+'px'; document.getElementById('fontSizeLabel').innerText=this.value+'px'" style="background: var(--input-bg); color: var(--text-primary); flex:1;accent-color:var(--accent-color);"><span style="font-size:18px;font-weight:600;color:var(--text-secondary);">A</span><span id="fontSizeLabel" style="font-size:13px;font-weight:600;background:var(--accent-tint);color:var(--accent-color);padding:4px 10px;border-radius:8px;min-width:45px;text-align:center;">14px</span></div>
                        </div>
                    </div>

                    <!-- NOTIFICATIONS -->
                    <div id="spanel-notifications" style="display:none;">
                        <div style="background: var(--bg-card);border-radius:16px;padding:25px;box-shadow:0 2px 8px rgba(0,0,0,0.05);">
                            <h3 style="font-size:16px;font-weight:700;margin-bottom:5px;color:var(--text-primary);"><i class="fa-solid fa-bell" style="color:var(--accent-color);margin-right:8px;"></i>Notification Preferences</h3>
                            <p style="font-size:13px;color:var(--text-secondary);margin-bottom:20px;">Manage what alerts you want to receive on the portal.</p>
                            <div style="display:flex;justify-content:space-between;align-items:center;padding:16px 0;border-bottom:1px solid #f0f0f0;"><div><div style="font-size:14px;font-weight:600;color:var(--text-primary);">Announcement Alerts</div><div style="font-size:12px;color:var(--text-secondary);">Get notified when new announcements are posted.</div></div><label class="settings-toggle"><input type="checkbox" checked><span class="settings-slider"></span></label></div>
                            <div style="display:flex;justify-content:space-between;align-items:center;padding:16px 0;border-bottom:1px solid #f0f0f0;"><div><div style="font-size:14px;font-weight:600;color:var(--text-primary);">Exam Reminders</div><div style="font-size:12px;color:var(--text-secondary);">Remind me before upcoming exams and deadlines.</div></div><label class="settings-toggle"><input type="checkbox" checked><span class="settings-slider"></span></label></div>
                            <div style="display:flex;justify-content:space-between;align-items:center;padding:16px 0;border-bottom:1px solid #f0f0f0;"><div><div style="font-size:14px;font-weight:600;color:var(--text-primary);">Club Activity Updates</div><div style="font-size:12px;color:var(--text-secondary);">Receive updates from clubs you have joined.</div></div><label class="settings-toggle"><input type="checkbox"><span class="settings-slider"></span></label></div>
                            <div style="display:flex;justify-content:space-between;align-items:center;padding:16px 0;border-bottom:1px solid #f0f0f0;"><div><div style="font-size:14px;font-weight:600;color:var(--text-primary);">Lost &amp; Found Matches</div><div style="font-size:12px;color:var(--text-secondary);">Get alerted if someone claims your reported lost item.</div></div><label class="settings-toggle"><input type="checkbox" checked><span class="settings-slider"></span></label></div>
                            <div style="display:flex;justify-content:space-between;align-items:center;padding:16px 0;"><div><div style="font-size:14px;font-weight:600;color:var(--text-primary);">Library Due Date Reminders</div><div style="font-size:12px;color:var(--text-secondary);">Remind me 2 days before a book is due for return.</div></div><label class="settings-toggle"><input type="checkbox" checked><span class="settings-slider"></span></label></div>
                        </div>
                    </div>

                    <!-- PRIVACY -->
                    <div id="spanel-privacy" style="display:none;">
                        <div style="background: var(--bg-card);border-radius:16px;padding:25px;box-shadow:0 2px 8px rgba(0,0,0,0.05);margin-bottom:16px;">
                            <h3 style="font-size:16px;font-weight:700;margin-bottom:5px;color:var(--text-primary);"><i class="fa-solid fa-eye" style="color:var(--accent-color);margin-right:8px;"></i>Profile Visibility</h3>
                            <p style="font-size:13px;color:var(--text-secondary);margin-bottom:20px;">Control what other students can see on your profile.</p>
                            <div style="display:flex;justify-content:space-between;align-items:center;padding:16px 0;border-bottom:1px solid #f0f0f0;"><div><div style="font-size:14px;font-weight:600;color:var(--text-primary);">Show my Profile Picture</div><div style="font-size:12px;color:var(--text-secondary);">Others can see your profile photo.</div></div><label class="settings-toggle"><input type="checkbox" checked><span class="settings-slider"></span></label></div>
                            <div style="display:flex;justify-content:space-between;align-items:center;padding:16px 0;border-bottom:1px solid #f0f0f0;"><div><div style="font-size:14px;font-weight:600;color:var(--text-primary);">Show my Section &amp; Year</div><div style="font-size:12px;color:var(--text-secondary);">Others can see which section and year you're in.</div></div><label class="settings-toggle"><input type="checkbox" checked><span class="settings-slider"></span></label></div>
                            <div style="display:flex;justify-content:space-between;align-items:center;padding:16px 0;"><div><div style="font-size:14px;font-weight:600;color:var(--text-primary);">Show my Club Memberships</div><div style="font-size:12px;color:var(--text-secondary);">Others can see which clubs you have joined.</div></div><label class="settings-toggle"><input type="checkbox"><span class="settings-slider"></span></label></div>
                        </div>
                        <div style="background: var(--bg-card);border-radius:16px;padding:25px;box-shadow:0 2px 8px rgba(0,0,0,0.05);">
                            <h3 style="font-size:16px;font-weight:700;margin-bottom:5px;color:var(--text-primary);"><i class="fa-solid fa-shield-halved" style="color:var(--accent-color);margin-right:8px;"></i>Data &amp; Activity</h3>
                            <p style="font-size:13px;color:var(--text-secondary);margin-bottom:20px;">Manage how your activity data is used.</p>
                            <div style="display:flex;justify-content:space-between;align-items:center;padding:16px 0;border-bottom:1px solid #f0f0f0;"><div><div style="font-size:14px;font-weight:600;color:var(--text-primary);">Personalised Suggestions</div><div style="font-size:12px;color:var(--text-secondary);">Allow the portal to suggest resources based on your activity.</div></div><label class="settings-toggle"><input type="checkbox" checked><span class="settings-slider"></span></label></div>
                            <div style="display:flex;justify-content:space-between;align-items:center;padding:16px 0;"><div><div style="font-size:14px;font-weight:600;color:var(--text-primary);">Usage Analytics</div><div style="font-size:12px;color:var(--text-secondary);">Help us improve by sharing anonymous usage data.</div></div><label class="settings-toggle"><input type="checkbox" checked><span class="settings-slider"></span></label></div>
                        </div>
                    </div>

                    <!-- SECURITY -->
                    <div id="spanel-security" style="display:none;">
                        <div style="background: var(--bg-card);border-radius:16px;padding:25px;box-shadow:0 2px 8px rgba(0,0,0,0.05);margin-bottom:16px;">
                            <h3 style="font-size:16px;font-weight:700;margin-bottom:5px;color:var(--text-primary);"><i class="fa-solid fa-lock" style="color:var(--accent-color);margin-right:8px;"></i>Change Password</h3>
                            <p style="font-size:13px;color:var(--text-secondary);margin-bottom:20px;">Use a strong, unique password to protect your account.</p>
                            <form onsubmit="event.preventDefault(); alert('Password change request submitted. Feature coming soon!');">
                                <div style="margin-bottom:14px;"><label style="font-size:13px;font-weight:600;color:var(--text-secondary);display:block;margin-bottom:6px;">Current Password</label><input type="password" placeholder="Enter current password" style="background: var(--input-bg); color: var(--text-primary); width:100%;padding:12px 16px;border: 1px solid var(--border-color);border-radius:12px;font-size:14px;outline:none;" onfocus="this.style.borderColor='var(--accent-color)'" onblur="this.style.borderColor='var(--border-color)'"></div>
                                <div style="margin-bottom:14px;"><label style="font-size:13px;font-weight:600;color:var(--text-secondary);display:block;margin-bottom:6px;">New Password</label><input type="password" placeholder="Enter new password" style="background: var(--input-bg); color: var(--text-primary); width:100%;padding:12px 16px;border: 1px solid var(--border-color);border-radius:12px;font-size:14px;outline:none;" onfocus="this.style.borderColor='var(--accent-color)'" onblur="this.style.borderColor='var(--border-color)'"></div>
                                <div style="margin-bottom:20px;"><label style="font-size:13px;font-weight:600;color:var(--text-secondary);display:block;margin-bottom:6px;">Confirm New Password</label><input type="password" placeholder="Re-enter new password" style="background: var(--input-bg); color: var(--text-primary); width:100%;padding:12px 16px;border: 1px solid var(--border-color);border-radius:12px;font-size:14px;outline:none;" onfocus="this.style.borderColor='var(--accent-color)'" onblur="this.style.borderColor='var(--border-color)'"></div>
                                <button type="submit" style="padding:12px 30px;background:var(--accent-gradient);color:white;border:none;border-radius:20px;font-weight:600;cursor:pointer;font-size:14px;box-shadow:0 4px 15px rgba(211,47,47,0.3);">Update Password</button>
                            </form>
                        </div>
                        <div style="background: var(--bg-card);border-radius:16px;padding:25px;box-shadow:0 2px 8px rgba(0,0,0,0.05);">
                            <h3 style="font-size:16px;font-weight:700;margin-bottom:5px;color:var(--text-primary);"><i class="fa-solid fa-clock-rotate-left" style="color:var(--accent-color);margin-right:8px;"></i>Active Sessions</h3>
                            <p style="font-size:13px;color:var(--text-secondary);margin-bottom:20px;">Review all devices currently logged into your account.</p>
                            <div style="display:flex;flex-direction:column;gap:12px;">
                                <div style="display:flex;align-items:center;gap:15px;padding:15px;background:#f8f9fc;border-radius:12px;"><div style="width:40px;height:40px;background:#E3F2FD;border-radius:10px;display:flex;align-items:center;justify-content:center;color:#2196F3;font-size:18px;"><i class="fa-solid fa-laptop"></i></div><div style="flex:1;"><div style="font-size:14px;font-weight:600;color:var(--text-primary);">Chrome on Windows</div><div style="font-size:12px;color:var(--text-secondary);">This device &bull; Active now</div></div><span style="font-size:11px;font-weight:600;background:#E8F5E9;color:#4CAF50;padding:4px 10px;border-radius:8px;">Current</span></div>
                                <div style="display:flex;align-items:center;gap:15px;padding:15px;background:#f8f9fc;border-radius:12px;"><div style="width:40px;height:40px;background:#FFF3E0;border-radius:10px;display:flex;align-items:center;justify-content:center;color:#FF9800;font-size:18px;"><i class="fa-solid fa-mobile-screen"></i></div><div style="flex:1;"><div style="font-size:14px;font-weight:600;color:var(--text-primary);">Chrome on Android</div><div style="font-size:12px;color:var(--text-secondary);">Bhimtal &bull; 2 hours ago</div></div><button onclick="alert('Session revoked!')" style="font-size:12px;font-weight:600;color:var(--accent-color);background:var(--accent-tint);border:none;padding:5px 12px;border-radius:8px;cursor:pointer;">Revoke</button></div>
                            </div>
                        </div>
                    </div>

                    <!-- ACCOUNT -->
                    <div id="spanel-account" style="display:none;">
                        <div style="background: var(--bg-card);border-radius:16px;padding:25px;box-shadow:0 2px 8px rgba(0,0,0,0.05);margin-bottom:16px;">
                            <h3 style="font-size:16px;font-weight:700;margin-bottom:5px;color:var(--text-primary);"><i class="fa-solid fa-download" style="color:var(--accent-color);margin-right:8px;"></i>Download My Data</h3>
                            <p style="font-size:13px;color:var(--text-secondary);margin-bottom:20px;">Request a copy of all your academic and personal data stored on this portal.</p>
                            <button onclick="alert('Your data export request has been submitted. You will receive a download link within 24 hours.')" style="padding:12px 25px;background:var(--text-primary);color:white;border:none;border-radius:20px;font-weight:600;cursor:pointer;font-size:14px;display:inline-flex;align-items:center;gap:8px;" onmouseover="this.style.background='#333'" onmouseout="this.style.background='var(--bg-inverted)'"><i class="fa-solid fa-file-export"></i> Request Data Export</button>
                        </div>
                        <div style="background: var(--bg-card);border-radius:16px;padding:25px;box-shadow:0 2px 8px rgba(0,0,0,0.05);border-left:4px solid #EE5D50;">
                            <h3 style="font-size:16px;font-weight:700;margin-bottom:5px;color:#EE5D50;"><i class="fa-solid fa-triangle-exclamation" style="margin-right:8px;"></i>Danger Zone</h3>
                            <p style="font-size:13px;color:var(--text-secondary);margin-bottom:20px;">These actions are permanent and cannot be undone. Please proceed with caution.</p>
                            <div style="display:flex;flex-direction:column;gap:12px;">
                                <div style="display:flex;align-items:center;justify-content:space-between;padding:15px;background:#FFF5F5;border-radius:12px;border:1px solid #FFCDD2;"><div><div style="font-size:14px;font-weight:600;color:var(--text-primary);">Deactivate Account</div><div style="font-size:12px;color:var(--text-secondary);">Temporarily disable your account. You can reactivate anytime.</div></div><button onclick="if(confirm('Are you sure you want to deactivate your account?')) alert('Request sent to admin for review.')" style="padding:9px 18px;background: var(--bg-card);color:#EE5D50;border:1.5px solid #EE5D50;border-radius:10px;font-weight:600;font-size:13px;cursor:pointer;">Deactivate</button></div>
                                <div style="display:flex;align-items:center;justify-content:space-between;padding:15px;background:#FFF5F5;border-radius:12px;border:1px solid #FFCDD2;"><div><div style="font-size:14px;font-weight:600;color:#EE5D50;">Delete Account</div><div style="font-size:12px;color:var(--text-secondary);">Permanently delete your account and all associated data.</div></div><button onclick="if(confirm('This is permanent! All your data will be deleted. Are you absolutely sure?')) alert('Request submitted. Admin will verify and process within 72 hours.')" style="padding:9px 18px;background:#EE5D50;color:white;border:none;border-radius:10px;font-weight:600;font-size:13px;cursor:pointer;">Delete</button></div>
                            </div>
                        </div>
                    </div>

                </div>
            </div>
        </div>
    </div>
    <!-- ===== END SETTINGS MODAL ===== -->

    </div>
    
    <div class="modal-overlay" id="ttModal">
        <div class="modal-box">
            <i class="fa-solid fa-xmark modal-close" onclick="closeTTModal()"></i>
            <div class="modal-title">Full Schedule - <%= currentDay %></div>
            <div style="max-height: 400px; overflow-y: auto; padding-right: 5px;">
            <%
                if("Sunday".equalsIgnoreCase(currentDay) || isHolidayToday) {
                    out.println("<div style='text-align:center; padding: 20px; color: var(--text-secondary);'>Holiday!</div>");
                } else if(todayClasses != null && !todayClasses.isEmpty()) {
                    for(Timetable cls : todayClasses) {
            %>
                <div class="tt-row" style="background: #F8F9FC; margin-bottom: 10px;">
                    <div class="tt-time" style="width: 140px; font-size: 13px; font-weight: 600; color: var(--text-secondary);"><%= cls.getStartTime() %> - <%= cls.getEndTime() %></div> 
                    <div class="tt-sub" style="font-size: 15px; font-weight: 700;"><%= cls.getSubjectName() %></div> 
                    <div class="tt-loc" style="margin-left: auto; font-size: 13px; color: var(--text-secondary);"><%= cls.getProfessorName() %> (<%= cls.getLocation() %>)</div>
                </div>
            <%
                    }
                } else {
                    out.println("<div style='text-align:center; padding: 20px; color: var(--text-secondary);'>No classes scheduled.</div>");
                }
            %>
            </div>
        </div>
    </div>

    <div class="modal-overlay" id="imgViewerModal">
        <div class="modal-box">
            <i class="fa-solid fa-xmark modal-close" onclick="closeImageViewer()"></i>
            <img src="" id="fullDpImage" alt="Profile Full">
        </div>
    </div>

    <div class="modal-overlay" id="pwdModal">
        <div class="modal-box">
            <i class="fa-solid fa-xmark modal-close" onclick="closePwdModal()"></i>
            <div class="modal-title" style="font-size:18px;">Change Password</div>
            <form action="ChangePasswordServlet" method="POST">
                <input type="password" name="oldPwd" placeholder="Current Password" required style="background: var(--input-bg); color: var(--text-primary); width: 100%; padding: 12px; margin-bottom: 15px; border-radius: 10px; border: 1px solid #ccc;">
                <input type="password" name="newPwd" placeholder="New Password" required style="background: var(--input-bg); color: var(--text-primary); width: 100%; padding: 12px; margin-bottom: 15px; border-radius: 10px; border: 1px solid #ccc;">
                <input type="password" name="confirmPwd" placeholder="Confirm New Password" required style="background: var(--input-bg); color: var(--text-primary); width: 100%; padding: 12px; margin-bottom: 20px; border-radius: 10px; border: 1px solid #ccc;">
                <button type="submit" class="btn-save" style="width:100%;">Update Password</button>
            </form>
        </div>
    </div>

    <div class="modal-overlay" id="pdfViewerModal">
        <div class="modal-box" style="width: 90%; max-width: 800px; height: 85vh; display: flex; flex-direction: column;">
            <i class="fa-solid fa-xmark modal-close" onclick="closePdfViewer()"></i>
            <div class="modal-title" id="pdfViewerTitle" style="margin-bottom: 10px;">Document Viewer</div>
            <iframe id="pdfIframe" src="" style="flex-grow: 1; width: 100%; border: none; border-radius: 12px; background: var(--bg-card);"></iframe>
        </div>
    </div>

    <div class="modal-overlay" id="remindersModal">
        <div class="modal-box">
            <i class="fa-solid fa-xmark modal-close" onclick="document.getElementById('remindersModal').style.display='none'"></i>
            <div class="modal-title" style="font-size:18px;">All Reminders</div>
            <div style="font-size:13px; font-weight:600; margin-bottom:10px; color:var(--text-secondary);">
                Pending: <%= pendingCount %> | Completed: <%= completedCount %>
            </div>
            <div style="max-height: 400px; overflow-y: auto; padding-right: 5px;">
            <%
                for(com.college.model.Reminder r : userReminders) {
                    boolean isComp = "COMPLETED".equals(r.getStatus());
            %>
                <div class="reminder-item" style="border-left-color: <%= isComp ? "var(--success-color)" : "var(--warning-color)" %>; display:flex; justify-content:space-between; align-items:center; opacity: <%= isComp ? "0.6" : "1" %>;">
                    <div>
                        <div class="reminder-title" style="<%= isComp ? "text-decoration: line-through;" : "" %>">
                            <%= r.getTitle() %>
                            <% if("ADMIN".equals(r.getType())) { %>
                                <span style="background:var(--danger-color); color:white; font-size:9px; padding:2px 5px; border-radius:4px; margin-left:5px;">ADMIN</span>
                            <% } %>
                        </div>
                        <div class="reminder-time"><%= r.getDeadline() %></div>
                    </div>
                    <% if(isComp) { %>
                    <div style="display: flex; gap: 10px;">
                        <form action="ReminderActionServlet" method="post" style="margin:0;">
                            <input type="hidden" name="action" value="updateStatus">
                            <input type="hidden" name="id" value="<%= r.getId() %>">
                            <input type="hidden" name="status" value="PENDING">
                            <button type="submit" style="background:none; border:none; color:var(--warning-color); cursor:pointer;" title="Undo (Mark as Pending)"><i class="fa-solid fa-rotate-left"></i></button>
                        </form>
                        <form action="ReminderActionServlet" method="post" style="margin:0;">
                            <input type="hidden" name="action" value="updateStatus">
                            <input type="hidden" name="id" value="<%= r.getId() %>">
                            <input type="hidden" name="status" value="DELETED">
                            <button type="submit" style="background:none; border:none; color:var(--danger-color); cursor:pointer;" title="Delete Reminder"><i class="fa-solid fa-trash"></i></button>
                        </form>
                    </div>
                    <% } %>
                </div>
            <%
                }
            %>
            </div>
        </div>
    </div>

    <div class="modal-overlay" id="addReminderModal">
        <div class="modal-box">
            <i class="fa-solid fa-xmark modal-close" onclick="document.getElementById('addReminderModal').style.display='none'"></i>
            <div class="modal-title" style="font-size:18px;">Add Personal Reminder</div>
            <form action="ReminderActionServlet" method="POST">
                <input type="hidden" name="action" value="add">
                <input type="text" name="title" placeholder="Reminder Title (e.g. Do Assignment)" required style="background: var(--input-bg); color: var(--text-primary); width: 100%; padding: 12px; margin-bottom: 15px; border-radius: 10px; border: 1px solid #ccc;">
                <input type="text" name="deadline" placeholder="Deadline (e.g. Tomorrow, 5 PM)" required style="background: var(--input-bg); color: var(--text-primary); width: 100%; padding: 12px; margin-bottom: 15px; border-radius: 10px; border: 1px solid #ccc;">
                <button type="submit" class="btn-save" style="width:100%;">Add Reminder</button>
            </form>
        </div>
    </div>

    <div class="modal-overlay" id="clubChatModal" style="display:none; z-index: 9999;">
        <div class="modal-box" style="padding: 0; overflow: hidden; display: flex; flex-direction: column; height: 85vh; max-height: 650px; width: 95%; max-width: 450px;">
            <!-- Chat Header -->
            <div style="background: var(--bg-inverted); color: var(--text-inverted); padding: 15px 20px; display: flex; align-items: center; justify-content: space-between;">
                <div style="display: flex; align-items: center; gap: 15px;">
                    <div style="width: 40px; height: 40px; background: rgba(255,255,255,0.2); border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 18px;"><i class="fa-solid fa-users"></i></div>
                    <div>
                        <h3 id="chatClubName" style="margin: 0; font-size: 16px; font-weight: 600;">Club Name</h3>
                        <span style="font-size: 11px; opacity: 0.8;">Online: 42 members</span>
                    </div>
                </div>
                <i class="fa-solid fa-xmark" style="cursor: pointer; font-size: 20px; transition: 0.3s;" onmouseover="this.style.color='var(--accent-color)'" onmouseout="this.style.color='white'" onclick="document.getElementById('clubChatModal').style.display='none'"></i>
            </div>
            
            <!-- Chat Body -->
            <div style="flex: 1; background: #e5ddd5; padding: 20px; overflow-y: auto; display: flex; flex-direction: column; gap: 15px; position: relative;">
                <div style="align-self: center; background: rgba(0,0,0,0.1); padding: 5px 12px; border-radius: 12px; font-size: 11px; color: var(--text-secondary); font-weight: 600;">Today</div>
                
                <!-- Message Left -->
                <div style="display: flex; gap: 10px; max-width: 85%;">
                    <div style="width: 30px; height: 30px; background: #FF9800; border-radius: 50%; color: white; display: flex; align-items: center; justify-content: center; font-size: 12px; font-weight: 700; flex-shrink: 0;">AK</div>
                    <div style="display: flex; flex-direction: column;">
                        <div style="font-size: 11px; color: #444; font-weight: 600; margin-bottom: 2px;">Aman Kumar</div>
                        <div style="background: var(--bg-card); padding: 10px 14px; border-radius: 0 15px 15px 15px; box-shadow: 0 1px 2px rgba(0,0,0,0.1); font-size: 14px; color: var(--text-primary); line-height: 1.4;">Hey everyone! When is our next meeting?</div>
                        <div style="font-size: 10px; color: #888; margin-top: 4px; text-align: right;">10:30 AM</div>
                    </div>
                </div>
                
                <!-- Message Left -->
                <div style="display: flex; gap: 10px; max-width: 85%;">
                    <div style="width: 30px; height: 30px; background: #4CAF50; border-radius: 50%; color: white; display: flex; align-items: center; justify-content: center; font-size: 12px; font-weight: 700; flex-shrink: 0;">SJ</div>
                    <div style="display: flex; flex-direction: column;">
                        <div style="font-size: 11px; color: #444; font-weight: 600; margin-bottom: 2px;">Simranjeet</div>
                        <div style="background: var(--bg-card); padding: 10px 14px; border-radius: 0 15px 15px 15px; box-shadow: 0 1px 2px rgba(0,0,0,0.1); font-size: 14px; color: var(--text-primary); line-height: 1.4;">It's scheduled for Friday at 4 PM in Seminar Hall 2. We'll be discussing the upcoming fest! ðŸŽ‰</div>
                        <div style="font-size: 10px; color: #888; margin-top: 4px; text-align: right;">10:35 AM</div>
                    </div>
                </div>

                <!-- Message Right (Me) -->
                <div style="display: flex; gap: 10px; max-width: 85%; align-self: flex-end; flex-direction: row-reverse;">
                    <div style="display: flex; flex-direction: column; align-items: flex-end;">
                        <div style="background: #E8F5E9; padding: 10px 14px; border-radius: 15px 0 15px 15px; box-shadow: 0 1px 2px rgba(0,0,0,0.1); font-size: 14px; color: var(--text-primary); line-height: 1.4;">Awesome, I'll be there! Should I bring my laptop?</div>
                        <div style="font-size: 10px; color: #888; margin-top: 4px; text-align: right;">10:42 AM <i class="fa-solid fa-check-double" style="color: #2196F3;"></i></div>
                    </div>
                </div>
            </div>
            
            <!-- Chat Input -->
            <div style="padding: 15px 20px; background: #f0f0f0; display: flex; align-items: center; gap: 15px;">
                <i class="fa-solid fa-face-smile" style="color: var(--text-secondary); cursor: pointer; font-size: 22px;"></i>
                <i class="fa-solid fa-paperclip" style="color: var(--text-secondary); cursor: pointer; font-size: 20px;"></i>
                <input type="text" placeholder="Type a message..." style="background: var(--input-bg); color: var(--text-primary); flex: 1; border: none; border-radius: 20px; padding: 12px 18px; font-size: 14px; outline: none; background: var(--bg-card); box-shadow: inset 0 1px 3px rgba(0,0,0,0.05);">
                <button style="width: 45px; height: 45px; border-radius: 50%; background: #00897B; color: white; border: none; cursor: pointer; display: flex; align-items: center; justify-content: center; box-shadow: 0 2px 5px rgba(0,0,0,0.2); transition: 0.2s;" onclick="alert('Message Sent!')"><i class="fa-solid fa-paper-plane" style="margin-right: 2px;"></i></button>
            </div>
        </div>
    </div>

    <script>
        // ===== SETTINGS TAB SWITCHING =====
        var activeSettingsTab = 'stab-appearance';
        function showSettingsTab(tab) {
            ['appearance','notifications','privacy','security','account'].forEach(function(t) {
                var panel = document.getElementById('spanel-' + t);
                if (panel) panel.style.display = 'none';
                var navItem = document.getElementById('stab-' + t);
                if (navItem) { navItem.style.background = 'transparent'; navItem.style.color = 'var(--text-secondary)'; }
            });
            var activePanel = document.getElementById('spanel-' + tab);
            if (activePanel) activePanel.style.display = 'block';
            var activeNav = document.getElementById('stab-' + tab);
            if (activeNav) { activeNav.style.background = 'var(--accent-tint)'; activeNav.style.color = 'var(--accent-color)'; }
            activeSettingsTab = 'stab-' + tab;
        }
        function openSettingsModal() {
            showSettingsTab('appearance');
            var m = document.getElementById('settingsModal');
            m.style.display = 'flex';
        }
        function closeSettingsModal() {
            document.getElementById('settingsModal').style.display = 'none';
        }

        // ===== HELP & SUPPORT MODAL =====
        function openHelpModal() {
            showHelpTab('faq');
            document.getElementById('helpModal').style.display = 'flex';
        }
        function closeHelpModal() {
            document.getElementById('helpModal').style.display = 'none';
        }
        function showHelpTab(tab) {
            ['faq','contact','resources'].forEach(function(t) {
                var el = document.getElementById('htab-' + t);
                if (el) el.style.display = 'none';
            });
            var active = document.getElementById('htab-' + tab);
            if (active) active.style.display = 'block';
        }
        function toggleFAQ(header) {
            var answer = header.nextElementSibling;
            var icon = header.querySelector('.fa-chevron-down');
            var isOpen = answer.style.display === 'block';
            answer.style.display = isOpen ? 'none' : 'block';
            if (icon) icon.style.transform = isOpen ? 'rotate(0deg)' : 'rotate(180deg)';
        }
        function filterHelpFAQs(query) {
            var items = document.querySelectorAll('.faq-item');
            items.forEach(function(item) {
                var text = item.innerText.toLowerCase();
                item.style.display = text.includes(query.toLowerCase()) ? 'block' : 'none';
            });
        }
        // Close modals on backdrop click
        document.addEventListener('DOMContentLoaded', function() {
            ['settingsModal','helpModal'].forEach(function(id) {
                var el = document.getElementById(id);
                if (el) el.addEventListener('click', function(e) { if (e.target === this) this.style.display = 'none'; });
            });
        });

        function openClubChat(clubName) {
            document.getElementById('chatClubName').innerText = clubName;
            document.getElementById('clubChatModal').style.display = 'flex';
        }
        function openPdfViewer(url, title) {
            document.getElementById('pdfViewerTitle').innerText = title;
            document.getElementById('pdfIframe').src = url;
            document.getElementById('pdfViewerModal').style.display = 'flex';
        }
        function closePdfViewer() {
            document.getElementById('pdfViewerModal').style.display = 'none';
            document.getElementById('pdfIframe').src = '';
        }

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
            
            let target = document.getElementById(id);
            if(id === 'dashboard') {
                target.style.display = 'grid';
            } else {
                target.style.display = 'block';
            }
            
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
            if(slides.length > 0) slides[currentSlide].classList.add('active');
        }
        function changeSlide(n) { showSlide(currentSlide + n); }
        if(slides.length > 0) setInterval(() => { changeSlide(1) }, 5000);
        
        // --- MODAL LOGIC ---
        function openTTModal() { document.getElementById('ttModal').style.display = 'flex'; }
        function closeTTModal() { document.getElementById('ttModal').style.display = 'none'; }
        
        function openPwdModal() { document.getElementById('pwdModal').style.display = 'flex'; }
        function closePwdModal() { document.getElementById('pwdModal').style.display = 'none'; }

        function openImageViewer(src) { 
            document.getElementById('fullDpImage').src = src;
            document.getElementById('imgViewerModal').style.display = 'flex'; 
        }
        function closeImageViewer() { document.getElementById('imgViewerModal').style.display = 'none'; }
        
        // Profile Edit Activation
        function enableEdit(id) {
            let el = document.getElementById(id);
            el.removeAttribute('readonly');
            el.focus();
        }

        // Cache Buster for DP 
        window.addEventListener('load', () => {
            let dpImg = document.getElementById('mainDpImage');
            if(dpImg && dpImg.src.includes('cloudinary') && !dpImg.src.includes('?t=')) {
                dpImg.src = dpImg.src + "?t=" + new Date().getTime();
            }
        });

        function toggleProfileDropdown() {
            document.getElementById('profileDropdown').classList.toggle('active');
        }
        
        // Window click listener to close modals/dropdowns on clicking outside
        window.addEventListener('click', function(e) {
            if (e.target == document.getElementById('ttModal')) closeTTModal(); 
            if (e.target == document.getElementById('imgViewerModal')) closeImageViewer();
            if (e.target == document.getElementById('pwdModal')) closePwdModal();

            const trigger = document.getElementById('profileTrigger');
            const dropdown = document.getElementById('profileDropdown');
            if (trigger && dropdown && !trigger.contains(e.target) && !dropdown.contains(e.target)) {
                dropdown.classList.remove('active');
            }

            const searchBar = document.querySelector('.search-bar');
            if (searchBar && !searchBar.contains(e.target)) {
                const searchDropdown = document.getElementById('globalSearchDropdown');
                if (searchDropdown) searchDropdown.style.display = 'none';
            }
        });

        // ===== GLOBAL SEARCH ENGINE =====
        const searchData = [
            // UI Navigation
            { title: "Dashboard", desc: "View today's timetable and announcements", type: "Page", icon: "fa-solid fa-house", color: "#D32F2F", bg: "#FFEBEE", action: "showSection('dashboard', document.querySelector('.nav-links a:nth-child(1)'))", keywords: ["home", "main", "timetable", "today", "start"] },
            { title: "Academic Records", desc: "View attendance, marks and performance", type: "Page", icon: "fa-solid fa-book-open", color: "#1976D2", bg: "#E3F2FD", action: "showSection('academic', document.querySelector('.nav-links a:nth-child(2)'))", keywords: ["marks", "grades", "attendance", "performance", "result", "gpa"] },
            { title: "Library", desc: "Search books, issued items and dues", type: "Page", icon: "fa-solid fa-book-bookmark", color: "#388E3C", bg: "#E8F5E9", action: "showSection('library', document.querySelector('.nav-links a:nth-child(3)'))", keywords: ["books", "issue", "return", "fine", "read"] },
            { title: "Hostel", desc: "Hostel details, room allocation, mess menu", type: "Page", icon: "fa-solid fa-bed", color: "#FBC02D", bg: "#FFFDE7", action: "showSection('hostel', document.querySelector('.nav-links a:nth-child(4)'))", keywords: ["room", "mess", "food", "warden", "leave"] },
            { title: "Lost & Found", desc: "Report lost items or claim found ones", type: "Page", icon: "fa-solid fa-box-open", color: "#8E24AA", bg: "#F3E5F5", action: "showSection('lostfound', document.querySelector('.nav-links a:nth-child(5)'))", keywords: ["lost", "found", "missing", "report", "claim", "item"] },
            { title: "Clubs & Societies", desc: "Explore and join university clubs", type: "Page", icon: "fa-solid fa-users", color: "#0097A7", bg: "#E0F7FA", action: "showSection('clubs', document.querySelector('.nav-links a:nth-child(6)'))", keywords: ["clubs", "society", "group", "join", "activities"] },
            { title: "Campus Map / Navigate", desc: "Find your way around the campus", type: "Page", icon: "fa-solid fa-map-location-dot", color: "#E64A19", bg: "#FBE9E7", action: "showSection('navigate', document.querySelector('.nav-links a:nth-child(7)'))", keywords: ["map", "location", "navigate", "directions", "building", "block"] },
            { title: "Feedback", desc: "Share suggestions and report issues", type: "Page", icon: "fa-solid fa-comment-dots", color: "#455A64", bg: "#ECEFF1", action: "showSection('feedback', document.querySelector('.nav-links a:nth-child(8)'))", keywords: ["feedback", "suggest", "report", "issue", "bug", "help"] },
            
            // Modals & Settings
            { title: "Edit Profile", desc: "Update personal details and photo", type: "Settings", icon: "fa-solid fa-user-pen", color: "#D32F2F", bg: "#FFEBEE", action: "showSection('profile', null)", keywords: ["profile", "edit", "photo", "dp", "name", "password"] },
            { title: "Settings & Privacy", desc: "Theme, notifications and account security", type: "Settings", icon: "fa-solid fa-gear", color: "#607D8B", bg: "#ECEFF1", action: "openSettingsModal()", keywords: ["settings", "privacy", "security", "theme", "dark mode", "font", "account"] },
            { title: "Help & Support", desc: "FAQs, contact IT helpdesk and resources", type: "Support", icon: "fa-solid fa-circle-question", color: "#6366F1", bg: "#EEF2FF", action: "openHelpModal()", keywords: ["help", "support", "faq", "contact", "email", "ticket"] },
            { title: "Logout", desc: "Sign out of your account securely", type: "Action", icon: "fa-solid fa-power-off", color: "#EE5D50", bg: "#FFF5F5", action: "window.location.href='LogoutServlet'", keywords: ["logout", "sign out", "exit", "leave"] },

            // Quick Actions
            { title: "Syllabus", desc: "Download course syllabus", type: "Quick Action", icon: "fa-solid fa-file-pdf", color: "#1976D2", bg: "#E3F2FD", action: "openPdfViewer('${pageContext.request.contextPath}/docs/syllabus_sem4_2026.pdf', 'Syllabus')", keywords: ["syllabus", "course", "curriculum", "subject"] },
            { title: "Academic Calendar", desc: "View semester calendar and holidays", type: "Quick Action", icon: "fa-solid fa-calendar", color: "#F57C00", bg: "#FFF3E0", action: "openPdfViewer('${pageContext.request.contextPath}/docs/academic_calendar_2026.pdf', 'Academic Calendar')", keywords: ["calendar", "holidays", "schedule", "dates", "events"] },
            { title: "PYQs (Previous Year Questions)", desc: "Download past exam papers", type: "Quick Action", icon: "fa-solid fa-file-pdf", color: "#8E24AA", bg: "#F3E5F5", action: "window.open('https://haldwani.gehu.in/pyqs/', '_blank')", keywords: ["pyq", "previous", "year", "questions", "papers", "exams"] },
            { title: "Notes & Study Material", desc: "Access class notes and slides", type: "Quick Action", icon: "fa-solid fa-book", color: "#388E3C", bg: "#E8F5E9", action: "window.open('https://forms.gle/ZYB3xxiStFcTFw618', '_blank')", keywords: ["notes", "study", "material", "slides", "ppts"] },

        ];

        // Dynamically scrape Hostels from the DOM
        const hostelCards = document.querySelectorAll('#hostel .dashboard-card');
        hostelCards.forEach(card => {
            const titleEl = card.querySelector('h4');
            const descEl = card.querySelector('p');
            if(titleEl) {
                const title = titleEl.innerText.trim();
                const desc = descEl ? descEl.innerText.trim() : "Campus Hostel";
                searchData.push({
                    title: title, desc: desc, type: "Hostel", 
                    icon: "fa-solid fa-building", color: "#FBC02D", bg: "#FFFDE7", 
                    action: "showSection('hostel', document.querySelector('.nav-links a:nth-child(4)'))", 
                    keywords: title.toLowerCase().split(' ').concat(["hostel", "room", title.toLowerCase()])
                });
            }
        });

        // Dynamically scrape Clubs from the DOM
        const clubCards = document.querySelectorAll('#clubs .dashboard-card');
        clubCards.forEach(card => {
            const titleEl = card.querySelector('h4');
            const descEl = card.querySelector('p');
            if(titleEl) {
                const title = titleEl.innerText.trim();
                const desc = descEl ? descEl.innerText.trim() : "Campus Club";
                searchData.push({
                    title: title, desc: desc, type: "Club", 
                    icon: "fa-solid fa-users", color: "#0097A7", bg: "#E0F7FA", 
                    action: "showSection('clubs', document.querySelector('.nav-links a:nth-child(6)'))", 
                    keywords: title.toLowerCase().split(' ').concat(["club", "society", "group", title.toLowerCase()])
                });
            }
        });
        
        // Push Generic Announcements
        searchData.push({ title: "Fee Payment Deadline", desc: "Urgent - April 30th", type: "Announcement", icon: "fa-solid fa-bullhorn", color: "#D32F2F", bg: "#FFEBEE", action: "alert('Redirecting to fee portal...')", keywords: ["fee", "payment", "due", "deadline", "money"] });
        searchData.push({ title: "Mid-Semester Exams Schedule", desc: "Exam Timetable Released", type: "Announcement", icon: "fa-solid fa-file-lines", color: "#1976D2", bg: "#E3F2FD", action: "alert('Downloading exam schedule PDF...')", keywords: ["exam", "midsem", "schedule", "datesheet", "timetable"] });


        let searchTimeout = null;

        function handleGlobalSearch(query, event) {
            const dropdown = document.getElementById('globalSearchDropdown');
            const items = dropdown.querySelectorAll('.search-item');
            
            // Handle Keyboard Navigation
            if (event && (event.key === 'ArrowDown' || event.key === 'ArrowUp' || event.key === 'Enter')) {
                let currentIndex = -1;
                items.forEach((item, index) => { if (item.classList.contains('selected')) currentIndex = index; });
                
                if (event.key === 'ArrowDown') {
                    event.preventDefault();
                    if (currentIndex < items.length - 1) {
                        if(currentIndex >= 0) items[currentIndex].classList.remove('selected');
                        items[currentIndex + 1].classList.add('selected');
                        items[currentIndex + 1].scrollIntoView({block: 'nearest'});
                    }
                } else if (event.key === 'ArrowUp') {
                    event.preventDefault();
                    if (currentIndex > 0) {
                        items[currentIndex].classList.remove('selected');
                        items[currentIndex - 1].classList.add('selected');
                        items[currentIndex - 1].scrollIntoView({block: 'nearest'});
                    }
                } else if (event.key === 'Enter') {
                    event.preventDefault();
                    if (currentIndex >= 0) {
                        items[currentIndex].click();
                    } else if (items.length > 0) {
                        items[0].click(); // Default to first
                    }
                }
                return;
            }

            query = query.trim().toLowerCase();
            if (query.length === 0) {
                dropdown.style.display = 'none';
                return;
            }

            clearTimeout(searchTimeout);
            searchTimeout = setTimeout(() => {
                const results = searchData.map(item => {
                    let score = 0;
                    const titleLower = item.title.toLowerCase();
                    const descLower = item.desc.toLowerCase();
                    
                    // Exact match in title (Highest)
                    if (titleLower === query) score += 100;
                    // Starts with in title (Very High)
                    else if (titleLower.startsWith(query)) score += 80;
                    // Contains in title (High)
                    else if (titleLower.includes(query)) score += 50;
                    
                    // Contains in description (Medium)
                    if (descLower.includes(query)) score += 20;

                    // Keyword match (Medium-Low)
                    const keywordMatch = item.keywords.some(kw => kw.includes(query));
                    if (keywordMatch) score += 30;

                    return { ...item, score };
                }).filter(item => item.score > 0).sort((a, b) => b.score - a.score).slice(0, 8); // Top 8 results

                renderSearchResults(results, query);
            }, 200); // 200ms debounce
        }

        function renderSearchResults(results, query) {
            const dropdown = document.getElementById('globalSearchDropdown');
            dropdown.innerHTML = '';

            if (results.length === 0) {
                dropdown.innerHTML = 
                    '<div style="padding: 25px; text-align: center; color: var(--text-secondary);">' +
                        '<div style="font-size: 28px; margin-bottom: 10px; color: #ccc;"><i class="fa-solid fa-magnifying-glass-minus"></i></div>' +
                        '<div style="font-size: 15px; font-weight: 700; color: var(--text-primary);">No results found</div>' +
                        '<div style="font-size: 13px; margin-top: 6px;">We couldn\'t find anything matching "' + query + '".</div>' +
                        '<div style="margin-top: 18px; font-size: 13px; padding-top: 15px; border-top: 1px solid var(--border-color);">Need help? <a href="#" onclick="openHelpModal(); document.getElementById(\'globalSearchDropdown\').style.display=\'none\'; document.getElementById(\'globalSearchInput\').value=\'\';" style="color: var(--accent-color); font-weight: 600; text-decoration: none;">Visit IT Helpdesk</a></div>' +
                    '</div>';
            } else {
                results.forEach(res => {
                    const el = document.createElement('a');
                    el.className = 'search-item';
                    el.href = '#';
                    el.onclick = function(e) {
                        e.preventDefault();
                        dropdown.style.display = 'none';
                        document.getElementById('globalSearchInput').value = '';
                        // Execute the action
                        eval(res.action);
                    };
                    el.innerHTML = 
                        '<div class="search-item-icon" style="background: ' + res.bg + '; color: ' + res.color + ';"><i class="' + res.icon + '"></i></div>' +
                        '<div class="search-item-content">' +
                            '<div class="search-item-title">' + highlightText(res.title, query) + '</div>' +
                            '<div class="search-item-desc">' + res.type + ' &bull; ' + highlightText(res.desc, query) + '</div>' +
                        '</div>';
                    dropdown.appendChild(el);
                });
            }
            dropdown.style.display = 'block';
        }

        function highlightText(text, query) {
            if (!query) return text;
            const regex = new RegExp('(' + query + ')', "gi");
            return text.replace(regex, "<span style='color: var(--accent-color); background: rgba(211,47,47,0.1); padding: 0 2px; border-radius: 4px; font-weight: 700;'>$1</span>");
        }

        // Tab Persistence logic
        window.addEventListener('DOMContentLoaded', () => {
            const urlParams = new URLSearchParams(window.location.search);
            if(urlParams.get('section') === 'profile') {
                const profileLink = document.querySelector('a[onclick*="showSection(\\\'profile\\\'"]');
                if (profileLink) showSection('profile', profileLink);
                else showSection('profile', null);
            }
            if(urlParams.get('modal') === 'reminders') {
                document.getElementById('remindersModal').style.display = 'flex';
            }

            // --- THEME SWITCHER LOGIC ---
            const savedTheme = localStorage.getItem('theme') || 'light';
            
            function applyTheme(theme) {
                if (theme === 'dark') {
                    document.documentElement.setAttribute('data-theme', 'dark');
                } else if (theme === 'light') {
                    document.documentElement.removeAttribute('data-theme');
                } else if (theme === 'system') {
                    if (window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches) {
                        document.documentElement.setAttribute('data-theme', 'dark');
                    } else {
                        document.documentElement.removeAttribute('data-theme');
                    }
                }
            }

            // Initial theme load
            applyTheme(savedTheme);
            const activeRadio = document.querySelector(`input[name="themeMode"][value="${savedTheme}"]`);
            if(activeRadio) activeRadio.checked = true;

            // Listen for theme changes
            document.querySelectorAll('input[name="themeMode"]').forEach(radio => {
                radio.addEventListener('change', function() {
                    applyTheme(this.value);
                    localStorage.setItem('theme', this.value);
                });
            });

            // Listen for system theme changes
            window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', e => {
                if(localStorage.getItem('theme') === 'system') {
                    if(e.matches) document.documentElement.setAttribute('data-theme', 'dark');
                    else document.documentElement.removeAttribute('data-theme');
                }
            });
        });
    </script>
</body>
</html>




