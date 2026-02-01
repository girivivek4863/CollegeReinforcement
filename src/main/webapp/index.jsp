<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.college.model.User" %>
<%
    // 1. Session se User nikalo
    User user = (User) session.getAttribute("userObj");

    // 2. SECURITY CHECK: Agar banda login nahi hai, toh Login Page par bhejo
    if (user == null) {
        response.sendRedirect("login.jsp");
        return; // Yahi ruk jao, aage ka code mat chalao
    }
    
    // 3. Agar Login hai, toh neeche wala HTML chalega (Jisme Status dikhta hai)
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Student Profile Status</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

    <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
        <div class="container">
            <a class="navbar-brand" href="#">College Reinforcement</a>
            <div class="d-flex">
                <span class="navbar-text text-white me-3">Welcome, <b><%= user.getFullName() %></b></span>
                <a href="LogoutServlet" class="btn btn-danger btn-sm">Logout</a>
            </div>
        </div>
    </nav>

    <div class="container mt-5 text-center">
        <h2 class="mb-4">Dashboard</h2>
        
        <div class="card mx-auto shadow" style="max-width: 500px;">
            <div class="card-body">
                <h5 class="card-title mb-4">User Profile</h5>
                
                <p><strong>Name:</strong> <%= user.getFullName() %></p>
                <p><strong>Email:</strong> <%= user.getEmail() %></p>
                <p><strong>Role:</strong> <%= user.getRole() %></p>
                
                <p><strong>Status:</strong> 
                    <% if("APPROVED".equalsIgnoreCase(user.getAccountStatus())) { %>
                        <span class="badge bg-success">APPROVED</span>
                    <% } else { %>
                        <span class="badge bg-warning text-dark"><%= user.getAccountStatus() %></span>
                    <% } %>
                </p>

                <% if(!"APPROVED".equalsIgnoreCase(user.getAccountStatus())) { %>
                    <div class="alert alert-info mt-3" role="alert">
                        Account under review. Please wait for Admin approval.
                    </div>
                <% } %>
                
            </div>
        </div>
    </div>

</body>
</html>