<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.college.model.User" %>
<%
    User user = (User) session.getAttribute("userObj");
    
    if (user == null) {
        response.sendRedirect("login.jsp");
        return; // Yahi ruk jao, aage ka code mat chalao
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Account Status - Student Portal</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <style>
        :root {
            --primary-bg: #f4f6f9; /* Soft background from your dashboard */
            --primary-red: #C41E3A; /* GEHU Red */
            --card-bg: #ffffff;
            --text-main: #1e293b;
            --text-muted: #64748b;
            --border-color: #e2e8f0;
        }

        body {
            font-family: 'Poppins', sans-serif;
            background-color: var(--primary-bg);
            color: var(--text-main);
            margin: 0;
            padding: 0;
            display: flex;
            flex-direction: column;
            min-height: 100vh;
        }

        /* --- Navbar Styling --- */
        .custom-navbar {
            background-color: var(--card-bg);
            box-shadow: 0 2px 10px rgba(0,0,0,0.03);
            padding: 10px 0;
            border-bottom: 1px solid var(--border-color);
        }
        
        .navbar-brand img {
            height: 45px;
            object-fit: contain;
        }

        .user-greeting {
            font-size: 0.95rem;
            font-weight: 500;
            color: var(--text-main);
        }

        .btn-logout {
            background-color: transparent;
            border: 1.5px solid var(--primary-red);
            color: var(--primary-red);
            font-weight: 600;
            transition: all 0.3s ease;
            border-radius: 8px;
            padding: 6px 18px;
            font-size: 0.9rem;
        }

        .btn-logout:hover {
            background-color: var(--primary-red);
            color: white;
        }

        /* --- Dashboard Container --- */
        .dashboard-container {
            flex: 1;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 40px 20px;
        }

        /* --- Profile Card --- */
        .profile-card {
            background: var(--card-bg);
            border-radius: 16px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
            padding: 40px;
            width: 100%;
            max-width: 500px;
            text-align: center;
        }

        .profile-icon {
            width: 70px;
            height: 70px;
            background: rgba(196, 30, 58, 0.1);
            color: var(--primary-red);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.8rem;
            margin: 0 auto 20px auto;
        }

        .card-title {
            font-weight: 700;
            font-size: 1.4rem;
            margin-bottom: 30px;
            color: var(--text-main);
        }

        /* --- User Details List --- */
        .user-details {
            text-align: left;
            background: #f8fafc;
            border-radius: 12px;
            padding: 20px 25px;
            margin-bottom: 25px;
            border: 1px solid var(--border-color);
        }

        .detail-item {
            display: flex;
            justify-content: space-between;
            padding: 12px 0;
            border-bottom: 1px dashed var(--border-color);
        }

        .detail-item:last-child {
            border-bottom: none;
        }

        .detail-label {
            color: var(--text-muted);
            font-weight: 500;
            font-size: 0.9rem;
        }

        .detail-value {
            font-weight: 600;
            color: var(--text-main);
            font-size: 0.95rem;
        }

        /* --- Status Badges --- */
        .status-badge {
            padding: 4px 12px;
            border-radius: 6px;
            font-weight: 600;
            font-size: 0.8rem;
            display: inline-block;
        }

        .badge-pending {
            background-color: #fef3c7;
            color: #92400e;
            border: 1px solid #fde68a;
        }

        .badge-approved {
            background-color: #dcfce7;
            color: #166534;
            border: 1px solid #bbf7d0;
        }

        /* --- Alert Box --- */
        .custom-alert {
            background-color: rgba(196, 30, 58, 0.05);
            color: var(--primary-red);
            border: 1px solid rgba(196, 30, 58, 0.2);
            border-radius: 12px;
            padding: 15px 20px;
            font-size: 0.9rem;
            font-weight: 500;
            display: flex;
            align-items: flex-start;
            text-align: left;
            gap: 12px;
        }
        
        .custom-alert i {
            margin-top: 3px;
        }
    </style>
</head>
<body>

    <nav class="navbar custom-navbar navbar-expand-lg">
        <div class="container">
            <a class="navbar-brand" href="#">
                <img src="images/college_logo.png" alt="Graphic Era Logo">
            </a>
            <div class="d-flex align-items-center">
                <span class="user-greeting me-4">Hello, <b><%= user.getFullName() %></b></span>
                <a href="LogoutServlet" class="btn btn-logout"><i class="fa-solid fa-right-from-bracket me-2"></i>Logout</a>
            </div>
        </div>
    </nav>

    <div class="dashboard-container">
        <div class="profile-card">
            <div class="profile-icon">
                <i class="fa-regular fa-id-badge"></i>
            </div>
            <h2 class="card-title">Account Dashboard</h2>
            
            <div class="user-details">
                <div class="detail-item">
                    <span class="detail-label">Full Name</span>
                    <span class="detail-value"><%= user.getFullName() %></span>
                </div>
                <div class="detail-item">
                    <span class="detail-label">Email Address</span>
                    <span class="detail-value"><%= user.getEmail() %></span>
                </div>
                <div class="detail-item">
                    <span class="detail-label">Registered Role</span>
                    <span class="detail-value"><%= user.getRole() %></span>
                </div>
                <div class="detail-item">
                    <span class="detail-label">Current Status</span>
                    <span class="detail-value">
                        <% if("APPROVED".equalsIgnoreCase(user.getAccountStatus())) { %>
                            <span class="status-badge badge-approved"><i class="fa-solid fa-check-circle me-1"></i>APPROVED</span>
                        <% } else { %>
                            <span class="status-badge badge-pending"><i class="fa-solid fa-hourglass-half me-1"></i><%= user.getAccountStatus() %></span>
                        <% } %>
                    </span>
                </div>
            </div>

            <% if(!"APPROVED".equalsIgnoreCase(user.getAccountStatus())) { %>
                <div class="custom-alert">
                    <i class="fa-solid fa-circle-info fs-5"></i>
                    <div>Your account is currently under review. Please wait for Admin approval to access full features.</div>
                </div>
            <% } %>
            
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>