<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.college.dao.UserDAO" %>
<%@ page import="com.college.dao.DBConnection" %>
<%@ page import="java.util.*" %>

<%@ page import="com.college.model.Announcement" %>

<%
    if(session.getAttribute("adminObj") == null) {
        response.sendRedirect("admin_login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Admin Dashboard - GEHU</title>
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
        max-height: 300px; /* Limit height so modal doesn't get too long */
        border-radius: 8px;
        box-shadow: 0 4px 6px rgba(0,0,0,0.1);
    }
    
    .modal-footer-custom {
        padding: 20px;
        background: #f9fafb;
        display: flex;
        gap: 10px;
        justify-content: center; /* Center buttons */
        border-top: 1px solid #eee;
    }
    
    .btn-action-approve {
        flex: 1;
        background-color: #16a34a;
        color: white;
        border: none;
        padding: 12px;
        border-radius: 8px;
        font-weight: 600;
        text-decoration: none;
        text-align: center;
    }
    .btn-action-reject {
        flex: 1;
        background-color: #dc2626;
        color: white;
        border: none;
        padding: 12px;
        border-radius: 8px;
        font-weight: 600;
        text-decoration: none;
        text-align: center;
    }
    .btn-action-approve:hover { background-color: #15803d; color: white; }
    .btn-action-reject:hover { background-color: #b91c1c; color: white; }

</style>
</head>
<body>

<nav class="sidebar">
    <div class="brand-logo">GEHU ADMIN</div>
    
    <div class="nav-links">
        <a class="nav-link active" onclick="showSection('requests', this)">
            <i class="fas fa-user-clock"></i> Pending Requests
        </a>
        <a class="nav-link" onclick="showSection('announcements', this)">
            <i class="fas fa-bullhorn"></i> Announcements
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
            <h2>Dashboard</h2>
            <p class="text-muted">Manage students and campus updates.</p>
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


    <div id="requests" class="card-box active-section">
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
                    <%
                        UserDAO dao = new UserDAO(DBConnection.getConnection());
                        List<Map<String, String>> pendingList = dao.getPendingUsers();
                        
                        if(pendingList.isEmpty()) {
                    %>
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
        
        <hr class="my-5"> <div class="d-flex justify-content-between align-items-center mb-4">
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
						    <a href="DeleteAnnouncementServlet?id=<%= a.getId() %>" class="btn btn-danger btn-sm px-3" ... >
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
    <div class="modal-dialog modal-dialog-centered modal-lg"> <div class="modal-content">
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
                        <div class="text-center small text-muted">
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

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
    // 1. Tab Switching Logic
    function showSection(sectionId, element) {
        // Sare active classes hatao
        document.querySelectorAll('.card-box').forEach(el => el.classList.remove('active-section'));
        document.querySelectorAll('.nav-link').forEach(el => el.classList.remove('active'));
        
        // Naya section dikhao
        document.getElementById(sectionId).classList.add('active-section');
        element.classList.add('active');
    }

    // 2. Updated Modal Logic (Image Fix Included)
    function openVerificationModal(id, name, email, mobile, roll, course, year, username, idCardImg) {
        
        // Text Data Fill karna
        document.getElementById('m_name').innerText = name;
        document.getElementById('m_email').innerText = email;
        document.getElementById('m_mobile').innerText = mobile;
        document.getElementById('m_roll').innerText = roll;
        document.getElementById('m_course').innerText = course;
        document.getElementById('m_year').innerText = year;
        document.getElementById('m_username').innerText = username;
        
        // --- IMAGE FIX START ---
        
        // --- NAYA CODE (Jo lagana hai) ---
// CLOUDINARY UPDATE:
// Kyunki ab 'idCardImg' khud ek poora URL hai, humein kuch jodne ki zarurat nahi
document.getElementById('m_id_img').src = idCardImg;

// Debugging ke liye (Console mein check karne ke liye)
console.log("Loading Cloud Image: " + idCardImg);
        
        // Debugging ke liye (Agar na dikhe toh F12 dabake Console check karna)
        
        
        // --- IMAGE FIX END ---

        // Action Buttons Setup
        document.getElementById('btn_approve').href = "ApproveUserServlet?id=" + id + "&action=active";
        document.getElementById('btn_reject').href = "ApproveUserServlet?id=" + id + "&action=rejected";

        // Modal Show karna
        var myModal = new bootstrap.Modal(document.getElementById('verifyModal'));
        myModal.show();
    }
</script>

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

<script>
    // Existing functions...

    // NEW FUNCTION: Edit Modal Open karne ke liye
    function openEditAnnouncementModal(id, title, subtitle, image) {
        document.getElementById('edit_id').value = id;
        document.getElementById('edit_title').value = title;
        document.getElementById('edit_subtitle').value = subtitle;
        document.getElementById('edit_old_image').value = image;
        document.getElementById('preview_img').src = image;

        // Modal show karo
        var editModal = new bootstrap.Modal(document.getElementById('editAnnouncementModal'));
        editModal.show();
    }
</script>

</body>
</html>