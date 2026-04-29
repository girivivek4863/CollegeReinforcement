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
            overflow: hidden;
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
        .dashboard-card { background: var(--bg-card); border-radius: 16px; padding: 15px; box-shadow: var(--shadow-soft); display: flex; flex-direction: column; height: 100%; overflow: hidden; }
        
        .right-column-wrapper { grid-column: 3; grid-row: 1 / 4; display: flex; flex-direction: column; gap: 15px; }
        .right-column-wrapper .dashboard-card { flex: 1; }
        .timetable-card { grid-column: 1; grid-row: 2 / 4; }
        .academic-snapshot-card { grid-column: 2; grid-row: 2; }
        .important-announcements-card { grid-column: 2; grid-row: 3; }
        
        .widget-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 10px; flex-shrink: 0; }
        .widget-title { font-size: 15px; font-weight: 700; color: var(--text-primary); }
        .view-all { font-size: 11px; color: var(--text-secondary); cursor: pointer; } .view-all:hover { color: var(--accent-color); }

        .tt-list-container { flex-grow: 1; overflow-y: auto; padding-right: 5px; }

        .quick-actions-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; flex-grow: 1; }
        .qa-item { background: #F8F9FC; border-radius: 12px; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 5px; padding: 10px; text-decoration: none; color: var(--text-primary); font-weight: 600; font-size: 12px; transition: 0.3s; text-align: center; }
        .qa-item:hover { transform: translateY(-3px); box-shadow: 0 5px 15px rgba(0,0,0,0.05); color: var(--accent-color); background: white; border: 1px solid var(--accent-color); }
        .qa-icon { width: 35px; height: 35px; background: white; border-radius: 10px; display: flex; align-items: center; justify-content: center; color: var(--accent-color); font-size: 16px; box-shadow: 0 4px 10px rgba(0,0,0,0.05); }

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
        .schedule-timeline { display: flex; flex-direction: column; gap: 12px; position: relative; padding-left: 15px; border-left: 2px solid #eee; margin-left: 10px; flex-grow: 1; overflow-y: auto; }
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
        
        .announcement-item { display: flex; gap: 12px; padding: 10px 0; border-bottom: 1px solid #eee; align-items: center; }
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
        .btn-slide { padding: 10px 25px; background: white; color: black; border:none; border-radius: 20px; font-weight: 700; cursor: pointer; width: fit-content; margin-top: 20px; }
        .slider-nav { position: absolute; bottom: 20px; right: 20px; display: flex; gap: 10px; z-index: 10; }
        .nav-arrow { background: rgba(255,255,255,0.2); width: 40px; height: 40px; border-radius: 50%; display:flex; align-items:center; justify-content:center; color:white; cursor:pointer; backdrop-filter: blur(5px); }
        .nav-arrow:hover { background: white; color: black; }
        
        .modal-overlay { display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0, 0, 0, 0.5); z-index: 1000; justify-content: center; align-items: center; backdrop-filter: blur(5px); }
        .modal-box { background: var(--bg-card); width: 90%; max-width: 500px; border-radius: var(--border-radius); padding: 30px; box-shadow: var(--shadow-deep); position: relative; animation: slideDown 0.3s ease-out; }
        @keyframes slideDown { from { transform: translateY(-50px); opacity: 0; } to { transform: translateY(0); opacity: 1; } }
        .modal-close { position: absolute; top: 20px; right: 20px; cursor: pointer; font-size: 20px; color: var(--text-secondary); transition: 0.3s; }
        .modal-close:hover { color: var(--danger-color); transform: scale(1.1); }
        .modal-title { font-size: 20px; font-weight: 700; color: var(--text-primary); margin-bottom: 20px; border-bottom: 2px solid #eee; padding-bottom: 10px; }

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

        .dropdown-header { display: flex; align-items: center; gap: 15px; margin-bottom: 20px; padding-bottom: 20px; border-bottom: 2px solid #eee; }
        
        .profile-circle {
            width: 60px; height: 60px; border-radius: 50%; display: flex; align-items: center; 
            justify-content: center; font-weight: 700; font-size: 24px; box-shadow: var(--shadow-soft);
            overflow: hidden; padding: 0;
        }
        .profile-circle img { width: 100%; height: 100%; object-fit: cover; }
        
        .user-details { display: flex; flex-direction: column; }
        .user-name { font-size: 20px; font-weight: 700; color: var(--text-primary); word-break: break-all; }

        .dropdown-links { list-style: none; width: 100%; display: flex; flex-direction: column; gap: 10px; }
        
        .dropdown-links a { display: flex; align-items: center; gap: 15px; padding: 15px 20px; color: #555; text-decoration: none; font-weight: 500; font-size: 14px; border-radius: 16px; transition: all 0.3s ease; position: relative; }
        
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
        .profile-card { background: white; width: 100%; max-width: 800px; border-radius: var(--border-radius); box-shadow: var(--shadow-deep); padding: 70px 40px 40px; position: relative; margin-bottom: 50px; }
        
        .dp-wrapper { position: absolute; top: -60px; left: 50%; transform: translateX(-50%); width: 120px; height: 120px; z-index: 10; }
        
        .dp-container { width: 100%; height: 100%; border-radius: 50%; border: 4px solid white; box-shadow: var(--shadow-soft); background: #eee; overflow: hidden; cursor: pointer; transition: 0.3s; display: flex; align-items: center; justify-content: center; }
        .dp-container:hover { opacity: 0.9; }
        .dp-container img { width: 100%; height: 100%; object-fit: cover; }
        
        .edit-dp-btn { position: absolute; bottom: 0px; right: 0px; background: white; width: 35px; height: 35px; border-radius: 50%; display: flex; align-items: center; justify-content: center; cursor: pointer; box-shadow: var(--shadow-soft); color: var(--text-secondary); z-index: 10; border: 1px solid #eee; transition: 0.3s; }
        .edit-dp-btn:hover { color: var(--accent-color); }
        
        .profile-form-group { display: flex; align-items: center; justify-content: space-between; padding: 15px; border: 1px solid #eee; border-radius: 12px; margin-bottom: 15px; background: #fafafa; transition: 0.3s; }
        .profile-form-group label { font-weight: 600; color: var(--text-primary); font-size: 14px; width: 120px; flex-shrink: 0; }
        .profile-form-group input { border: none; background: transparent; font-size: 14px; color: var(--text-primary); width: 100%; outline: none; transition: 0.3s; }
        
        /* Editable Input Styling */
        .editable-input[readonly] { cursor: not-allowed; opacity: 0.7; }
        .editable-input:not([readonly]) { background: white; padding: 5px 10px; border-radius: 5px; border: 1px solid var(--accent-color); box-shadow: 0 0 5px rgba(211,47,47,0.1); cursor: text; opacity: 1; }
        
        .profile-form-group .icon { color: var(--text-secondary); cursor: pointer; transition: 0.3s; padding: 5px; }
        .profile-form-group .icon:hover { color: var(--accent-color); }
        
        .tooltip-icon { position: relative; }
        .tooltip-icon:hover::after { content: "Fixed details cannot be edited. Contact Academic Office."; position: absolute; bottom: 120%; right: 0; background: #333; color: white; padding: 5px 10px; border-radius: 5px; font-size: 11px; white-space: nowrap; z-index: 50; }

        .btn-actions { display: flex; justify-content: center; gap: 20px; margin-top: 30px; flex-wrap: wrap; }
        .btn-save { background: var(--accent-gradient); color: white; border: none; padding: 12px 40px; border-radius: 20px; font-weight: 600; cursor: pointer; box-shadow: 0 4px 15px rgba(211,47,47,0.3); transition: 0.3s; }
        .btn-save:hover { transform: translateY(-2px); }
        .btn-pwd { background: white; color: var(--text-primary); border: 2px solid #eee; padding: 10px 30px; border-radius: 20px; font-weight: 600; cursor: pointer; transition: 0.3s; }
        .btn-pwd:hover { border-color: var(--text-secondary); }

        .fixed-request-btn { position: absolute; bottom: 20px; right: 20px; background: white; color: var(--text-secondary); border: 1px solid #ddd; padding: 10px 20px; border-radius: 30px; font-size: 12px; font-weight: 600; cursor: pointer; box-shadow: var(--shadow-soft); transition: 0.3s; z-index: 2; }
        .fixed-request-btn:hover { color: var(--text-primary); border-color: var(--text-primary); }

        /* Full Image Modal */
        #imgViewerModal .modal-box { background: transparent; box-shadow: none; max-width: 600px; text-align: center; }
        #fullDpImage { max-width: 100%; border-radius: 20px; border: 5px solid white; box-shadow: var(--shadow-deep); }
        #imgViewerModal .modal-close { color: white; right: 0; top: -30px; font-size: 25px; }

    </style>
</head>
<body>

    <% if (currentUser != null && (currentUser.getSection() == null || currentUser.getSection().trim().isEmpty())) { %>
        <div class="modal-overlay strict-modal" style="display:flex; z-index: 9999; backdrop-filter: blur(10px);">
            <div class="modal-box" style="text-align: center;">
                <div class="modal-title" style="color: var(--danger-color);">⚠️ Action Required</div>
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
                <div class="search-bar">
                    <i class="fa-solid fa-magnifying-glass" style="color: var(--text-secondary);"></i>
                    <input type="text" placeholder="Search resources...">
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
                            <div class="profile-circle" style="<%= !hasProfilePic ? "background: var(--accent-color); color: white; border: 2px solid white;" : "border: 2px solid var(--accent-color); background: white;" %>">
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
                            <li><a href="#"><i class="fa-solid fa-gear"></i> Settings &amp; Privacy <i class="fa-solid fa-chevron-right arrow-right"></i></a></li>
                            <li><a href="#"><i class="fa-solid fa-circle-question"></i> Help &amp; Support <i class="fa-solid fa-chevron-right arrow-right"></i></a></li>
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
                                <input type="file" id="dpUpload" name="profileImage" style="display:none;" onchange="document.getElementById('dpForm').submit();">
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

                            <div class="profile-form-group" style="background: white;">
                                <label>Username:</label>
                                <input type="text" name="username" id="inpUsername" class="editable-input" value="<%= currentUser != null && currentUser.getUsername() != null ? currentUser.getUsername() : "Username123" %>" required readonly>
                                <i class="fa-solid fa-pen icon" onclick="enableEdit('inpUsername')"></i>
                            </div>
                            <div class="profile-form-group" style="background: white;">
                                <label>Email:</label>
                                <input type="email" name="email" id="inpEmail" class="editable-input" value="<%= currentUser != null && currentUser.getEmail() != null ? currentUser.getEmail() : "" %>" required readonly>
                                <i class="fa-solid fa-pen icon" onclick="enableEdit('inpEmail')"></i>
                            </div>
                            <div class="profile-form-group" style="background: white;">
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
        
        <div id="academic" class="content-section" style="display:none;"><h3>Academic Section</h3></div>
        <div id="library" class="content-section" style="display:none;"><h3>Library Section</h3></div>
    </div>
    
    <div class="modal-overlay" id="ttModal">
        <div class="modal-box">
            <i class="fa-solid fa-xmark modal-close" onclick="closeTTModal()"></i>
            <div class="modal-title">Full Schedule - <%= currentDay %></div>
            <div style="max-height: 400px; overflow-y: auto; padding-right: 5px;">
            <%
                if("Sunday".equalsIgnoreCase(currentDay) || isHolidayToday) {
                    out.println("<div style='text-align:center; padding: 20px; color: #555;'>Holiday!</div>");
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
                    out.println("<div style='text-align:center; padding: 20px; color: #555;'>No classes scheduled.</div>");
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
                <input type="password" name="oldPwd" placeholder="Current Password" required style="width: 100%; padding: 12px; margin-bottom: 15px; border-radius: 10px; border: 1px solid #ccc;">
                <input type="password" name="newPwd" placeholder="New Password" required style="width: 100%; padding: 12px; margin-bottom: 15px; border-radius: 10px; border: 1px solid #ccc;">
                <input type="password" name="confirmPwd" placeholder="Confirm New Password" required style="width: 100%; padding: 12px; margin-bottom: 20px; border-radius: 10px; border: 1px solid #ccc;">
                <button type="submit" class="btn-save" style="width:100%;">Update Password</button>
            </form>
        </div>
    </div>

    <div class="modal-overlay" id="pdfViewerModal">
        <div class="modal-box" style="width: 90%; max-width: 800px; height: 85vh; display: flex; flex-direction: column;">
            <i class="fa-solid fa-xmark modal-close" onclick="closePdfViewer()"></i>
            <div class="modal-title" id="pdfViewerTitle" style="margin-bottom: 10px;">Document Viewer</div>
            <iframe id="pdfIframe" src="" style="flex-grow: 1; width: 100%; border: none; border-radius: 12px; background: white;"></iframe>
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
                <input type="text" name="title" placeholder="Reminder Title (e.g. Do Assignment)" required style="width: 100%; padding: 12px; margin-bottom: 15px; border-radius: 10px; border: 1px solid #ccc;">
                <input type="text" name="deadline" placeholder="Deadline (e.g. Tomorrow, 5 PM)" required style="width: 100%; padding: 12px; margin-bottom: 15px; border-radius: 10px; border: 1px solid #ccc;">
                <button type="submit" class="btn-save" style="width:100%;">Add Reminder</button>
            </form>
        </div>
    </div>

    <script>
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
        });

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
        });
    </script>
</body>
</html>