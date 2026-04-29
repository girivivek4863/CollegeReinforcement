<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.college.dao.UserDAO" %>
<%@ page import="com.college.dao.DBConnection" %>
<%@ page import="java.util.*" %>
<%@ page import="com.college.model.Announcement" %>
<%@ page import="com.college.model.Timetable" %>
<%@ page import="com.college.dao.TimetableDAO" %>

<%
    if(session.getAttribute("adminObj") == null) {
        response.sendRedirect("admin_login.jsp");
        return;
    }

    // Fetching filter parameters for Timetable
    String selectedCourse = request.getParameter("course");
    String selectedYear = request.getParameter("year");
    String selectedSection = request.getParameter("section");
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Admin TimeTable - GEHU</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

<style>
    :root {
        --primary-bg: #f3f4f6;
        --sidebar-bg: #003366; /* GEHU Blue */
        --accent-color: #C41E3A; /* GEHU Red */
        --text-dark: #1f2937;
    }
    
    body {
        font-family: 'Inter', sans-serif;
        background-color: var(--primary-bg);
        overflow-x: hidden;
    }

    /* --- SIDEBAR --- */
    .sidebar {
        height: 100vh;
        width: 260px;
        position: fixed;
        top: 0;
        left: 0;
        background-color: var(--sidebar-bg);
        color: white;
        padding-top: 25px;
        box-shadow: 4px 0 15px rgba(0,0,0,0.1);
        z-index: 1000;
    }
    
    .brand-logo {
        text-align: center;
        font-weight: 700;
        font-size: 1.4rem;
        margin-bottom: 40px;
        letter-spacing: 1px;
    }
    
    .nav-link {
        color: rgba(255,255,255,0.75);
        padding: 14px 25px;
        font-size: 0.95rem;
        border-left: 4px solid transparent;
        transition: all 0.3s;
        cursor: pointer;
        display: flex;
        align-items: center;
    }
    
    .nav-link:hover, .nav-link.active {
        background-color: rgba(255,255,255,0.1);
        color: white;
        border-left-color: var(--accent-color);
    }
    
    .nav-link i { margin-right: 12px; font-size: 1.1rem; width: 25px; text-align: center; }

    /* --- MAIN AREA --- */
    .main-content {
        margin-left: 260px;
        padding: 30px 40px;
    }
    
    .header-box { margin-bottom: 30px; }
    .header-box h2 { font-weight: 700; color: var(--text-dark); }

    .card-box {
        background: white;
        border-radius: 16px;
        box-shadow: 0 4px 20px rgba(0,0,0,0.05);
        padding: 30px;
        display: none;
        animation: fadeIn 0.4s ease-in-out;
    }
    .card-box.active-section { display: block; }
    
    @keyframes fadeIn { from { opacity: 0; transform: translateY(10px); } to { opacity: 1; transform: translateY(0); } }

    /* --- TABLE STYLING --- */
    .custom-table { width: 100%; border-collapse: separate; border-spacing: 0 10px; }
    
    .custom-table thead th {
        border-bottom: 2px solid #eee;
        padding: 15px;
        font-weight: 600;
        color: #6b7280;
        font-size: 0.85rem;
        text-transform: uppercase;
    }
    
    .custom-table tbody tr {
        background: white;
        box-shadow: 0 2px 5px rgba(0,0,0,0.02);
        transition: transform 0.2s;
    }
    .custom-table tbody tr:hover { transform: translateY(-2px); box-shadow: 0 5px 15px rgba(0,0,0,0.05); }
    
    .custom-table td { padding: 15px; vertical-align: middle; border-top: 1px solid #f3f3f3; color: #374151; }
    
    /* View Details Button */
    .btn-view-details {
        background: #e0f2fe; 
        color: #0284c7; 
        border: none;
        padding: 8px 15px;
        border-radius: 6px;
        font-weight: 600;
        font-size: 0.85rem;
        transition: 0.2s;
    }
    .btn-view-details:hover { background: #0284c7; color: white; }

    /* --- MODAL STYLING --- */
    .modal-content { border-radius: 15px; border: none; overflow: hidden; }
    .modal-header { background: var(--sidebar-bg); color: white; padding: 15px 20px; }
    .modal-body { padding: 25px; }
    
    .detail-row {
        display: flex;
        justify-content: space-between;
        padding: 8px 0;
        border-bottom: 1px solid #f0f0f0;
    }
    .detail-label { font-weight: 600; color: #666; }
    .detail-value { font-weight: 500; color: #333; }
    
    .id-card-container {
        text-align: center;
        margin: 20px 0;
        background: #f9fafb;
        padding: 10px;
        border-radius: 10px;
        border: 2px dashed #e5e7eb;
    }
    .id-card-img {
        max-width: 100%;
        max-height: 300px;
        border-radius: 8px;
        box-shadow: 0 4px 6px rgba(0,0,0,0.1);
    }
    
    .modal-footer-custom {
        padding: 20px;
        background: #f9fafb;
        display: flex;
        gap: 10px;
        justify-content: center;
        border-top: 1px solid #eee;
    }
    
    .btn-action-approve, .btn-action-reject {
        flex: 1;
        color: white;
        border: none;
        padding: 12px;
        border-radius: 8px;
        font-weight: 600;
        text-decoration: none;
        text-align: center;
    }
    .btn-action-approve { background-color: #16a34a; }
    .btn-action-reject { background-color: #dc2626; }
    .btn-action-approve:hover { background-color: #15803d; color: white; }
    .btn-action-reject:hover { background-color: #b91c1c; color: white; }

    /* All Users Tab Styling */
    .nav-tabs .nav-link { color: #4b5563; font-weight: 500; border: none; border-bottom: 3px solid transparent; }
    .nav-tabs .nav-link.active { border-color: var(--sidebar-bg); color: var(--sidebar-bg); background: transparent; }
    .user-detail-table th { background-color: #f8fafc; font-size: 0.85rem; color: #475569; }
    .user-detail-table td { font-size: 0.9rem; }
</style>
</head>
<body>

<%
    UserDAO dao = new UserDAO(DBConnection.getConnection());
    List<Map<String, String>> pendingList = dao.getPendingUsers();
    List<Map<String, String>> activeList = dao.getActiveUsers(); 
    List<Map<String, String>> rejectedList = dao.getRejectedUsers();
%>

<nav class="sidebar">
    <div class="brand-logo">GEHU ADMIN</div>
    
    <div class="nav-links">
        <a class="nav-link active" onclick="showSection('admin-main', this)">
            <i class="fas fa-calendar-alt"></i> TimeTable
        </a>
        <a class="nav-link" onclick="showSection('requests', this)">
            <i class="fas fa-user-clock"></i> Pending Requests
        </a>
        <a class="nav-link" onclick="showSection('all-users', this)">
            <i class="fas fa-users"></i> All Users
        </a>
        <a class="nav-link" onclick="showSection('announcements', this)">
            <i class="fas fa-bullhorn"></i> Announcements
        </a>
        <a class="nav-link" onclick="showSection('admin-reminders', this)">
            <i class="fas fa-bell"></i> Reminders
        </a>
        <div style="margin-top: auto; padding-top: 200px;">
            <a class="nav-link text-danger" href="LogoutServlet">
                <i class="fas fa-sign-out-alt"></i> Logout
            </a>
        </div>
    </div>
</nav>

<div class="main-content">
    
    <div class="header-box d-flex justify-content-between align-items-center">
        <div>
            <h2>TimeTable & Management</h2>
            <p class="text-muted">Manage student timetables, approvals, and campus updates.</p>
        </div>
        <div><span class="badge bg-danger rounded-pill px-3 py-2">Admin Mode</span></div>
    </div>

    <%
        String succMsg = (String) session.getAttribute("succMsg");
        String failedMsg = (String) session.getAttribute("failedMsg");
        if(succMsg != null) {
    %>
        <div class="alert alert-success shadow-sm mb-4"><i class="fas fa-check-circle me-2"></i> <%= succMsg %></div>
    <% session.removeAttribute("succMsg"); } 
       if(failedMsg != null) {
    %>
        <div class="alert alert-danger shadow-sm mb-4"><i class="fas fa-exclamation-circle me-2"></i> <%= failedMsg %></div>
    <% session.removeAttribute("failedMsg"); } %>


    <div id="admin-main" class="card-box active-section">
        <h5 class="fw-bold mb-4 text-secondary">Manage Student Time Table</h5>

        <div class="row mb-4">
            <div class="col-12">
                <div class="border p-4 rounded bg-white shadow-sm" style="position: relative; z-index: 0;">
                    <h6 class="fw-bold text-dark mb-3"><i class="fas fa-calendar-day me-2"></i>Manage Holidays (Click Date to Toggle)</h6>
                    <div id="calendar" style="max-height: 500px;"></div>
                </div>
            </div>
        </div>

        <div class="border p-4 rounded bg-light mb-4 shadow-sm position-relative" style="z-index: 1;">
            <h6 class="fw-bold text-dark mb-3"><i class="fas fa-filter me-2"></i>Select Batch to View/Manage Timetable</h6>
            <form action="admin_dashboard.jsp" method="get" class="row g-3">
                <div class="col-md-3">
                    <select name="course" class="form-select" required>
                        <option value="" disabled <%= selectedCourse == null ? "selected" : "" %>>Select Course</option>
                        <option value="B.Tech CSE" <%= "B.Tech CSE".equals(selectedCourse) ? "selected" : "" %>>B.Tech CSE</option>
                        <option value="B.Tech IT" <%= "B.Tech IT".equals(selectedCourse) ? "selected" : "" %>>B.Tech IT</option>
                        <option value="B.Tech ECE" <%= "B.Tech ECE".equals(selectedCourse) ? "selected" : "" %>>B.Tech ECE</option>
                        <option value="B.Tech Mechanical" <%= "B.Tech Mechanical".equals(selectedCourse) ? "selected" : "" %>>B.Tech Mechanical</option>
                        <option value="B.Tech Civil" <%= "B.Tech Civil".equals(selectedCourse) ? "selected" : "" %>>B.Tech Civil</option>
                        <option value="BCA" <%= "BCA".equals(selectedCourse) ? "selected" : "" %>>BCA</option>
                        <option value="BCA (Data Science)" <%= "BCA (Data Science)".equals(selectedCourse) ? "selected" : "" %>>BCA (Data Science)</option>
                        <option value="MCA" <%= "MCA".equals(selectedCourse) ? "selected" : "" %>>MCA</option>
                        <option value="BBA" <%= "BBA".equals(selectedCourse) ? "selected" : "" %>>BBA</option>
                        <option value="MBA" <%= "MBA".equals(selectedCourse) ? "selected" : "" %>>MBA</option>
                    </select>
                </div>
                <div class="col-md-3">
                    <select name="year" class="form-select" required>
                        <option value="" disabled <%= selectedYear == null ? "selected" : "" %>>Select Year</option>
                        <option value="1" <%= "1".equals(selectedYear) ? "selected" : "" %>>1st Year</option>
                        <option value="2" <%= "2".equals(selectedYear) ? "selected" : "" %>>2nd Year</option>
                        <option value="3" <%= "3".equals(selectedYear) ? "selected" : "" %>>3rd Year</option>
                        <option value="4" <%= "4".equals(selectedYear) ? "selected" : "" %>>4th Year</option>
                    </select>
                </div>
                <div class="col-md-3">
                    <select name="section" class="form-select" required>
                        <option value="" disabled <%= selectedSection == null ? "selected" : "" %>>Select Section</option>
                        <option value="A" <%= "A".equals(selectedSection) ? "selected" : "" %>>A</option>
                        <option value="B" <%= "B".equals(selectedSection) ? "selected" : "" %>>B</option>
                        <option value="C" <%= "C".equals(selectedSection) ? "selected" : "" %>>C</option>
                        <option value="D" <%= "D".equals(selectedSection) ? "selected" : "" %>>D</option>
                        <option value="E" <%= "E".equals(selectedSection) ? "selected" : "" %>>E</option>
                        <option value="F" <%= "F".equals(selectedSection) ? "selected" : "" %>>F</option>
                        <option value="G" <%= "G".equals(selectedSection) ? "selected" : "" %>>G</option>
                        <option value="H" <%= "H".equals(selectedSection) ? "selected" : "" %>>H</option>
                        <option value="I" <%= "I".equals(selectedSection) ? "selected" : "" %>>I</option>
                    </select>
                </div>
                <div class="col-md-3">
                    <button type="submit" class="btn btn-dark w-100"><i class="fas fa-search me-2"></i>Load TimeTable</button>
                </div>
            </form>
        </div>

        <% if (selectedCourse != null && selectedYear != null && selectedSection != null) { %>
            
            <div class="border p-4 rounded bg-white shadow-sm mb-5 border-start border-4 border-primary">
                <h6 class="fw-bold text-primary mb-3"><i class="fas fa-plus-circle me-2"></i>Add Schedule for <%= selectedCourse %> (Year <%= selectedYear %>, Sec <%= selectedSection %>)</h6>
                <form action="AddTimeTableServlet" method="post" class="row g-3">
                    <input type="hidden" name="course" value="<%= selectedCourse %>">
                    <input type="hidden" name="year" value="<%= selectedYear %>">
                    <input type="hidden" name="section" value="<%= selectedSection %>">

                    <div class="col-md-3">
                        <label class="form-label small fw-bold text-muted">Day of Week</label>
                        <select name="dayOfWeek" class="form-select" required>
                            <option value="" disabled selected>Select Day</option>
                            <option value="Monday">Monday</option>
                            <option value="Tuesday">Tuesday</option>
                            <option value="Wednesday">Wednesday</option>
                            <option value="Thursday">Thursday</option>
                            <option value="Friday">Friday</option>
                            <option value="Saturday">Saturday</option>
                        </select>
                    </div>
                    <div class="col-md-2">
                        <label class="form-label small fw-bold text-muted">Start Time</label>
                        <input type="text" name="startTime" class="form-control" placeholder="10:30 AM" required>
                    </div>
                    <div class="col-md-2">
                        <label class="form-label small fw-bold text-muted">End Time</label>
                        <input type="text" name="endTime" class="form-control" placeholder="11:20 AM" required>
                    </div>
                    <div class="col-md-5">
                        <label class="form-label small fw-bold text-muted">Subject Name</label>
                        <input type="text" name="subjectName" class="form-control" placeholder="Data Structures" required>
                    </div>
                    
                    <div class="col-md-5">
                        <label class="form-label small fw-bold text-muted">Professor Name</label>
                        <input type="text" name="professorName" class="form-control" placeholder="Prof. Sharma" required>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label small fw-bold text-muted">Class/Location</label>
                        <input type="text" name="location" class="form-control" placeholder="Room 302" required>
                    </div>
                    <div class="col-md-3 d-flex align-items-end">
                        <button type="submit" class="btn btn-primary w-100"><i class="fas fa-save me-2"></i>Add to Time Table</button>
                    </div>
                </form>
            </div>

            <div class="d-flex justify-content-between align-items-center mb-3">
                <h6 class="fw-bold m-0 text-secondary">Current Records (<%= selectedCourse %>, Yr <%= selectedYear %>, Sec <%= selectedSection %>)</h6>
            </div>
            <div class="table-responsive">
                <table class="custom-table">
                    <thead>
                        <tr>
                            <th>Day</th>
                            <th>Time</th>
                            <th>Subject</th>
                            <th>Location</th>
                            <th class="text-end">Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            TimetableDAO ttDao = new TimetableDAO(DBConnection.getConnection());
                            List<Timetable> ttList = ttDao.getTimetableByFilter(selectedCourse, selectedYear, selectedSection);
                            if(ttList != null && !ttList.isEmpty()) {
                                for(Timetable t : ttList) {
                        %>
                        <tr>
                            <td class="fw-bold text-dark"><%= t.getDayOfWeek() %></td>
                            <td class="fw-bold text-danger"><%= t.getStartTime() %> - <%= t.getEndTime() %></td>
                            <td class="fw-bold"><%= t.getSubjectName() %><br><span class="small text-muted"><%= t.getProfessorName() %></span></td>
                            <td class="small text-muted"><%= t.getLocation() %></td>
                            <td class="text-end">
                                <a href="DeleteTimeTableServlet?id=<%= t.getId() %>&course=<%= selectedCourse %>&year=<%= selectedYear %>&section=<%= selectedSection %>" class="btn btn-danger btn-sm px-3">
                                    <i class="fas fa-trash-alt"></i> Delete
                                </a>
                            </td>
                        </tr>
                        <%      }
                            } else { %>
                        <tr><td colspan="5" class="text-center py-4 text-muted">No timetable entries found for this batch.</td></tr>
                        <%  } %>
                    </tbody>
                </table>
            </div>

        <% } else { %>
            <div class="text-center py-5 text-muted border rounded bg-white">
                <i class="fas fa-hand-point-up fs-2 mb-3 text-secondary"></i>
                <h5>Select Course, Year and Section above</h5>
                <p>to view or manage the schedule.</p>
            </div>
        <% } %>
    </div>

    <div id="requests" class="card-box">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <h5 class="fw-bold m-0 text-secondary">New Student Registrations</h5>
        </div>
        
        <div class="table-responsive">
            <table class="custom-table">
                <thead>
                    <tr>
                        <th>Student Name</th>
                        <th>Course (Year)</th>
                        <th>Roll Number</th>
                        <th class="text-end">View Details</th>
                    </tr>
                </thead>
                <tbody>
                    <% if(pendingList.isEmpty()) { %>
                        <tr><td colspan="4" class="text-center py-5 text-muted">No pending requests found.</td></tr>
                    <% } else { 
                        for(Map<String, String> u : pendingList) {
                    %>
                    <tr>
                        <td>
                            <div class="d-flex align-items-center">
                                <div class="bg-light rounded-circle d-flex align-items-center justify-content-center text-primary fw-bold" style="width: 40px; height: 40px; margin-right: 12px;">
                                    <%= u.get("full_name").substring(0,1).toUpperCase() %>
                                </div>
                                <div>
                                    <div class="fw-bold text-dark"><%= u.get("full_name") %></div>
                                    <div class="small text-muted"><%= u.get("email") %></div>
                                </div>
                            </div>
                        </td>
                        <td>
                            <span class="fw-medium"><%= u.get("course") %></span> 
                            <span class="text-muted small ms-1">(<%= u.get("year") %> Year)</span>
                        </td>
                        <td class="fw-medium text-secondary"><%= u.get("roll_number") %></td>
                        
                        <td class="text-end">
                            <button class="btn-view-details" 
                                onclick="openVerificationModal(
                                    '<%= u.get("id") %>',
                                    '<%= u.get("full_name") %>', 
                                    '<%= u.get("email") %>', 
                                    '<%= u.get("mobile_no") %>', 
                                    '<%= u.get("roll_number") %>', 
                                    '<%= u.get("course") %>', 
                                    '<%= u.get("year") %>', 
                                    '<%= u.get("username") %>',
                                    '<%= u.get("id_card") %>'
                                )">
                                <i class="fas fa-eye me-1"></i> View Full Details
                            </button>
                        </td>
                    </tr>
                    <% } } %>
                </tbody>
            </table>
        </div>
    </div>

    <div id="all-users" class="card-box">
        <h5 class="fw-bold mb-4 text-secondary">All Registered Users Database</h5>
        
        <ul class="nav nav-tabs mb-4" id="userTabs" role="tablist">
            <li class="nav-item" role="presentation">
                <button class="nav-link active" id="approved-tab" data-bs-toggle="tab" data-bs-target="#approved-users" type="button" role="tab">
                    <i class="fas fa-check-circle text-success me-1"></i> Approved (<%= activeList != null ? activeList.size() : 0 %>)
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="pending-tab" data-bs-toggle="tab" data-bs-target="#pending-users" type="button" role="tab">
                    <i class="fas fa-clock text-warning me-1"></i> Yet to Approve (<%= pendingList != null ? pendingList.size() : 0 %>)
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="rejected-tab" data-bs-toggle="tab" data-bs-target="#rejected-users" type="button" role="tab">
                    <i class="fas fa-times-circle text-danger me-1"></i> Rejected (<%= rejectedList != null ? rejectedList.size() : 0 %>)
                </button>
            </li>
        </ul>

        <div class="tab-content" id="userTabsContent">
            
            <div class="tab-pane fade show active" id="approved-users" role="tabpanel">
                <div class="table-responsive">
                    <table class="table table-bordered table-hover user-detail-table align-middle">
                        <thead>
                            <tr>
                                <th>Name & Username</th>
                                <th>Contact Info</th>
                                <th>Course & Roll No</th>
                                <th>ID Card Proof</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if(activeList != null && !activeList.isEmpty()) {
                                for(Map<String, String> u : activeList) { %>
                            <tr>
                                <td><strong><%= u.get("full_name") %></strong><br><span class="text-muted small">@<%= u.get("username") %></span></td>
                                <td><%= u.get("email") %><br><span class="text-muted small"><i class="fas fa-phone-alt ms-1"></i> <%= u.get("mobile_no") %></span></td>
                                <td><%= u.get("course") %> (Year: <%= u.get("year") %>)<br><span class="text-muted small">Roll: <%= u.get("roll_number") %></span></td>
                                <td class="text-center">
                                    <button onclick="viewIdCard('<%= u.get("id_card") %>')" class="btn btn-sm btn-outline-primary">
                                        <i class="fas fa-id-card"></i> View
                                    </button>
                                </td>
                            </tr>
                            <% }} else { %>
                            <tr><td colspan="4" class="text-center py-4 text-muted">No approved users found.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="tab-pane fade" id="pending-users" role="tabpanel">
                <div class="table-responsive">
                    <table class="table table-bordered table-hover user-detail-table align-middle">
                        <thead>
                            <tr>
                                <th>Name & Username</th>
                                <th>Contact Info</th>
                                <th>Course & Roll No</th>
                                <th>ID Card Proof</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if(pendingList != null && !pendingList.isEmpty()) {
                                for(Map<String, String> u : pendingList) { %>
                            <tr>
                                <td><strong><%= u.get("full_name") %></strong><br><span class="text-muted small">@<%= u.get("username") %></span></td>
                                <td><%= u.get("email") %><br><span class="text-muted small"><i class="fas fa-phone-alt ms-1"></i> <%= u.get("mobile_no") %></span></td>
                                <td><%= u.get("course") %> (Year: <%= u.get("year") %>)<br><span class="text-muted small">Roll: <%= u.get("roll_number") %></span></td>
                                <td class="text-center">
                                    <button onclick="viewIdCard('<%= u.get("id_card") %>')" class="btn btn-sm btn-outline-warning">
                                        <i class="fas fa-id-card"></i> View
                                    </button>
                                </td>
                            </tr>
                            <% }} else { %>
                            <tr><td colspan="4" class="text-center py-4 text-muted">No pending users found.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="tab-pane fade" id="rejected-users" role="tabpanel">
                <div class="table-responsive">
                    <table class="table table-bordered table-hover user-detail-table align-middle">
                        <thead>
                            <tr>
                                <th>Name & Username</th>
                                <th>Contact Info</th>
                                <th>Course & Roll No</th>
                                <th>ID Card Proof</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if(rejectedList != null && !rejectedList.isEmpty()) {
                                for(Map<String, String> u : rejectedList) { %>
                            <tr>
                                <td><strong><%= u.get("full_name") %></strong><br><span class="text-muted small">@<%= u.get("username") %></span></td>
                                <td><%= u.get("email") %><br><span class="text-muted small"><i class="fas fa-phone-alt ms-1"></i> <%= u.get("mobile_no") %></span></td>
                                <td><%= u.get("course") %> (Year: <%= u.get("year") %>)<br><span class="text-muted small">Roll: <%= u.get("roll_number") %></span></td>
                                <td class="text-center">
                                    <button onclick="viewIdCard('<%= u.get("id_card") %>')" class="btn btn-sm btn-outline-danger">
                                        <i class="fas fa-id-card"></i> View
                                    </button>
                                </td>
                            </tr>
                            <% }} else { %>
                            <tr><td colspan="4" class="text-center py-4 text-muted">No rejected users found.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

        </div>
    </div>

    <div id="admin-reminders" class="card-box">
        <h5 class="fw-bold mb-4 text-secondary">Publish New Reminder</h5>
        <div class="row justify-content-center">
            <div class="col-md-8">
                <form action="ReminderActionServlet" method="post" class="p-4 border rounded bg-white">
                    <input type="hidden" name="action" value="add">
                    <div class="mb-3">
                        <label class="form-label fw-bold small text-muted">TITLE</label>
                        <input type="text" name="title" class="form-control" placeholder="Enter reminder title (e.g. Submit Assignment)" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-bold small text-muted">DEADLINE</label>
                        <input type="text" name="deadline" class="form-control" placeholder="e.g. May 10, 11:59 PM" required>
                    </div>
                    <div class="row mb-4">
                        <div class="col-md-4">
                            <label class="form-label fw-bold small text-muted">COURSE</label>
                            <select name="course" class="form-select">
                                <option value="All" selected>All Courses</option>
                                <option value="B.Tech CSE">B.Tech CSE</option>
                                <option value="B.Tech IT">B.Tech IT</option>
                                <option value="B.Tech ECE">B.Tech ECE</option>
                                <option value="B.Tech Mechanical">B.Tech Mechanical</option>
                                <option value="B.Tech Civil">B.Tech Civil</option>
                                <option value="BCA">BCA</option>
                                <option value="BCA (Data Science)">BCA (Data Science)</option>
                                <option value="MCA">MCA</option>
                                <option value="BBA">BBA</option>
                                <option value="MBA">MBA</option>
                            </select>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label fw-bold small text-muted">YEAR</label>
                            <select name="year" class="form-select">
                                <option value="All" selected>All Years</option>
                                <option value="1">1st Year</option>
                                <option value="2">2nd Year</option>
                                <option value="3">3rd Year</option>
                                <option value="4">4th Year</option>
                            </select>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label fw-bold small text-muted">SECTION</label>
                            <select name="section" class="form-select">
                                <option value="All" selected>All Sections</option>
                                <option value="A">A</option>
                                <option value="B">B</option>
                                <option value="C">C</option>
                                <option value="D">D</option>
                                <option value="E">E</option>
                                <option value="F">F</option>
                                <option value="G">G</option>
                                <option value="H">H</option>
                                <option value="I">I</option>
                            </select>
                        </div>
                    </div>
                    <button type="submit" class="btn btn-primary w-100 py-2 fw-bold">Publish Reminder</button>
                </form>
            </div>
        </div>
    </div>

    <div id="announcements" class="card-box">
        <h5 class="fw-bold mb-4 text-secondary">Publish New Announcement</h5>
        <div class="row justify-content-center">
            <div class="col-md-8">
                <form action="AddAnnouncementServlet" method="post" enctype="multipart/form-data" class="p-4 border rounded bg-white">
                    <div class="mb-3">
                        <label class="form-label fw-bold small text-muted">TITLE</label>
                        <input type="text" name="title" class="form-control" placeholder="Enter main heading" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-bold small text-muted">SUBTITLE (Optional)</label>
                        <textarea name="subtitle" class="form-control" rows="3" placeholder="Enter short description"></textarea>
                    </div>
                    <div class="mb-4">
                        <label class="form-label fw-bold small text-muted">POSTER IMAGE</label>
                        <input type="file" name="image" class="form-control" required>
                        <div class="form-text">Recommended Size: 850x280px</div>
                    </div>
                    <button type="submit" class="btn btn-primary w-100 py-2 fw-bold">Publish Now</button>
                </form>
            </div>
        </div>
        
        <hr class="my-5"> 
        <div class="d-flex justify-content-between align-items-center mb-4">
            <h5 class="fw-bold m-0 text-secondary">Live Announcements</h5>
            <span class="badge bg-primary">Visible to Students</span>
        </div>

        <div class="table-responsive">
            <table class="custom-table">
                <thead>
                    <tr>
                        <th>Poster Preview</th>
                        <th>Title & Subtitle</th>
                        <th class="text-end">Action</th>
                    </tr>
                </thead>
                <tbody>
                    <% 
                    UserDAO daoAnn = new UserDAO(DBConnection.getConnection());
                    List<Announcement> list = daoAnn.getAllAnnouncements();
                    if(list != null && !list.isEmpty()) {
                        for(Announcement a : list) {
                    %>
                    <tr>
                        <td style="width: 150px;">
                            <img src="<%= a.getImageName() %>" class="rounded shadow-sm" style="width: 120px; height: 70px; object-fit: cover;">
                        </td>
                        <td>
                            <div class="fw-bold text-dark"><%= a.getTitle() %></div>
                            <div class="small text-muted"><%= a.getSubtitle() != null ? a.getSubtitle() : "" %></div>
                        </td>
                        
                        <td class="text-end">
                            <a href="#" class="btn btn-primary btn-sm px-3 me-2" 
                               onclick="openEditAnnouncementModal('<%= a.getId() %>', '<%= a.getTitle() %>', '<%= a.getSubtitle() %>', '<%= a.getImageName() %>')">
                               <i class="fas fa-edit me-1"></i> Edit
                            </a>
                            <a href="DeleteAnnouncementServlet?id=<%= a.getId() %>" class="btn btn-danger btn-sm px-3">
                               <i class="fas fa-trash-alt me-1"></i> Delete
                            </a>
                        </td>
                    </tr>
                    <% 
                        } 
                    } else {
                    %>
                    <tr>
                        <td colspan="3" class="text-center py-4 text-muted">No live announcements.</td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>

</div>

<div class="modal fade" id="verifyModal" tabindex="-1" aria-hidden="true" data-bs-backdrop="static">
    <div class="modal-dialog modal-dialog-centered modal-lg"> 
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title"><i class="fas fa-user-check me-2"></i> Verify Student Details</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            
            <div class="modal-body">
                <div class="row">
                    <div class="col-md-6 border-end">
                        <h6 class="fw-bold text-primary mb-3">Student Information</h6>
                        <div class="detail-row"><span class="detail-label">Name:</span> <span id="m_name" class="detail-value"></span></div>
                        <div class="detail-row"><span class="detail-label">Email:</span> <span id="m_email" class="detail-value"></span></div>
                        <div class="detail-row"><span class="detail-label">Mobile:</span> <span id="m_mobile" class="detail-value"></span></div>
                        <div class="detail-row"><span class="detail-label">Roll No:</span> <span id="m_roll" class="detail-value"></span></div>
                        <div class="detail-row"><span class="detail-label">Course:</span> <span id="m_course" class="detail-value"></span></div>
                        <div class="detail-row"><span class="detail-label">Year:</span> <span id="m_year" class="detail-value"></span></div>
                        <div class="detail-row"><span class="detail-label">Username:</span> <span id="m_username" class="detail-value"></span></div>
                    </div>
                    
                    <div class="col-md-6">
                        <h6 class="fw-bold text-primary mb-3">ID Card Proof</h6>
                        <div class="id-card-container">
                            <img id="m_id_img" src="" alt="ID Card" class="id-card-img">
                        </div>
                        <div class="text-center small text-muted mt-2">
                            Check if details match the ID Card.
                        </div>
                    </div>
                </div>
            </div>

            <div class="modal-footer-custom">
                <a id="btn_reject" href="#" class="btn-action-reject">
                    <i class="fas fa-times me-2"></i> Reject Request
                </a>
                <a id="btn_approve" href="#" class="btn-action-approve">
                    <i class="fas fa-check me-2"></i> Approve & Activate
                </a>
            </div>
        </div>
    </div>
</div>

<div class="modal fade" id="editAnnouncementModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header bg-primary text-white">
                <h5 class="modal-title">Edit Announcement</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <form action="UpdateAnnouncementServlet" method="post" enctype="multipart/form-data">
                    
                    <input type="hidden" name="id" id="edit_id">
                    <input type="hidden" name="old_image" id="edit_old_image">

                    <div class="mb-3">
                        <label class="form-label">Title</label>
                        <input type="text" name="title" id="edit_title" class="form-control" required>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Subtitle</label>
                        <textarea name="subtitle" id="edit_subtitle" class="form-control" rows="3"></textarea>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Current Image</label> <br>
                        <img id="preview_img" src="" width="100%" height="150px" style="object-fit: cover; border-radius: 5px;" class="mb-2">
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Change Image (Optional)</label>
                        <input type="file" name="image" class="form-control">
                        <small class="text-muted">Leave empty to keep the current image.</small>
                    </div>

                    <div class="text-center">
                        <button type="submit" class="btn btn-primary w-100">Update Now</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<div class="modal fade" id="idCardViewModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-lg">
        <div class="modal-content">
            <div class="modal-header bg-dark text-white">
                <h5 class="modal-title"><i class="fas fa-id-badge me-2"></i>User ID Card</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body text-center p-4">
                <img id="full_id_card_img" src="" alt="ID Card View" class="img-fluid rounded shadow" style="max-height: 70vh; object-fit: contain;">
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
    document.addEventListener("DOMContentLoaded", function() {
        const urlParams = new URLSearchParams(window.location.search);
        if(urlParams.has('course')) {
            showSection('admin-main', document.querySelector('.nav-link.active'));
        }
    });

    function showSection(sectionId, element) {
        document.querySelectorAll('.card-box').forEach(el => el.classList.remove('active-section'));
        document.querySelectorAll('.nav-link').forEach(el => el.classList.remove('active'));
        
        document.getElementById(sectionId).classList.add('active-section');
        element.classList.add('active');
    }

    function openVerificationModal(id, name, email, mobile, roll, course, year, username, idCardImg) {
        document.getElementById('m_name').innerText = name;
        document.getElementById('m_email').innerText = email;
        document.getElementById('m_mobile').innerText = mobile;
        document.getElementById('m_roll').innerText = roll;
        document.getElementById('m_course').innerText = course;
        document.getElementById('m_year').innerText = year;
        document.getElementById('m_username').innerText = username;
        
        document.getElementById('m_id_img').src = idCardImg;

        document.getElementById('btn_approve').href = "ApproveUserServlet?id=" + id + "&action=active";
        document.getElementById('btn_reject').href = "ApproveUserServlet?id=" + id + "&action=rejected";

        var myModal = new bootstrap.Modal(document.getElementById('verifyModal'));
        myModal.show();
    }

    function openEditAnnouncementModal(id, title, subtitle, image) {
        document.getElementById('edit_id').value = id;
        document.getElementById('edit_title').value = title;
        document.getElementById('edit_subtitle').value = subtitle;
        document.getElementById('edit_old_image').value = image;
        document.getElementById('preview_img').src = image;

        var editModal = new bootstrap.Modal(document.getElementById('editAnnouncementModal'));
        editModal.show();
    }

    // NEW: Function to open ID Card Image in Modal
    function viewIdCard(imageUrl) {
        document.getElementById('full_id_card_img').src = imageUrl;
        var idModal = new bootstrap.Modal(document.getElementById('idCardViewModal'));
        idModal.show();
    }

    // --- DYNAMIC COURSE TO YEAR LOGIC ---
    document.addEventListener("DOMContentLoaded", function() {
        const courseSelect = document.querySelector('select[name="course"]');
        const yearSelect = document.querySelector('select[name="year"]');
        
        let initialYear = yearSelect ? yearSelect.value : "";

        function updateYears() {
            const selectedCourse = courseSelect.value || "";
            let maxYears = 4; // default
            
            // Checking if the string begins with "B.Tech" or "BCA" to handle all variations dynamically
            if(selectedCourse.startsWith("B.Tech")) {
                maxYears = 4;
            } else if(selectedCourse.startsWith("BCA") || selectedCourse === "BBA") {
                maxYears = 3;
            } else if(selectedCourse === "MCA" || selectedCourse === "MBA") {
                maxYears = 2;
            }
            
            const prevYear = yearSelect.value || initialYear;
            yearSelect.innerHTML = '<option value="" disabled selected>Select Year</option>';
            
            for(let i = 1; i <= maxYears; i++) {
                const option = document.createElement('option');
                option.value = i;
                option.textContent = i + (i===1 ? "st" : i===2 ? "nd" : i===3 ? "rd" : "th") + " Year";
                
                if(i.toString() === prevYear) {
                    option.selected = true;
                }
                yearSelect.appendChild(option);
            }
        }

        if(courseSelect) {
            courseSelect.addEventListener('change', updateYears);
            if(courseSelect.value) updateYears(); 
        }
    });
</script>

<!-- FullCalendar Integration for Holidays -->
<script src='https://cdn.jsdelivr.net/npm/fullcalendar@6.1.8/index.global.min.js'></script>
<script>
    document.addEventListener("DOMContentLoaded", function() {
        var calendarEl = document.getElementById('calendar');
        if (calendarEl) {
            var calendar = new FullCalendar.Calendar(calendarEl, {
                initialView: 'dayGridMonth',
                height: 500,
                contentHeight: 450,
                events: 'ManageHolidayServlet',
                dateClick: function(info) {
                    var existingEvents = calendar.getEvents().filter(e => e.startStr === info.dateStr);
                    var action = existingEvents.length > 0 ? "remove" : "add";
                    
                    var msg = action === "remove" ? "Remove holiday on " + info.dateStr + "?" : "Mark " + info.dateStr + " as holiday?";
                    if(!confirm(msg)) return;

                    fetch('ManageHolidayServlet', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded',
                        },
                        body: 'date=' + info.dateStr + '&action=' + action
                    })
                    .then(response => response.json())
                    .then(data => {
                        if(data.success) {
                            calendar.refetchEvents();
                        } else {
                            alert('Failed to update holiday.');
                        }
                    });
                }
            });
            calendar.render();
        }
    });
</script>

</body>
</html>