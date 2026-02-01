<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Admin Portal - GEHU</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

<style>
    :root {
        --primary-color: #C41E3A; /* GEHU Red */
        --secondary-color: #003366; /* Academic Blue */
    }

    body {
        font-family: 'Poppins', sans-serif;
        height: 100vh;
        overflow: hidden;
        
        /* Same Background as Student Portal */
        background: linear-gradient(to bottom, rgba(255, 255, 255, 0.9) 0%, rgba(255, 255, 255, 0.7) 100%), 
                    url('images/college_bg.jpg');
        background-size: cover;
        background-position: center;
        background-attachment: fixed;
        
        display: flex;
        align-items: center;
        justify-content: center;
    }

    /* Logo at top left (Optional, agar rakhna ho) */
    .college-logo-top-left {
        position: absolute;
        top: 30px;
        left: 40px;
        width: 150px;
        z-index: 10;
    }

    .admin-card {
        background: white;
        padding: 40px 35px;
        border-radius: 20px;
        /* Thoda heavy shadow taaki Admin feel aaye */
        box-shadow: 0 20px 50px rgba(0,0,0,0.15); 
        width: 100%;
        max-width: 400px;
        text-align: center;
        border-top: 5px solid var(--primary-color); /* Red Top Border */
    }

    .admin-icon {
        font-size: 3rem;
        color: var(--secondary-color);
        margin-bottom: 15px;
    }

    .form-heading {
        color: var(--secondary-color);
        font-weight: 700;
        margin-bottom: 5px;
    }

    .form-control {
        border-radius: 8px;
        border: 1px solid #e0e0e0;
        padding: 12px 15px;
        font-size: 0.95rem;
        background-color: #f8f9fa;
        margin-bottom: 20px;
    }
    
    .form-control:focus {
        border-color: var(--primary-color);
        box-shadow: none;
        background-color: #fff;
    }

    .btn-admin {
        background: var(--primary-color);
        color: white;
        border: none;
        padding: 12px;
        border-radius: 8px;
        font-weight: 600;
        width: 100%;
        margin-top: 10px;
        transition: 0.3s;
    }
    .btn-admin:hover {
        background: #a01830;
        transform: translateY(-2px);
    }
    
    .back-link {
        color: #666;
        font-size: 0.85rem;
        text-decoration: none;
        transition: 0.3s;
    }
    .back-link:hover {
        color: var(--primary-color);
    }
</style>
</head>
<body>

<img src="images/college_logo.png" alt="GEHU Logo" class="college-logo-top-left">

<div class="admin-card">
    
    <div class="admin-icon">
        <i class="fas fa-user-shield"></i>
    </div>

    <h3 class="form-heading">Admin Portal</h3>
    <p class="text-muted small mb-4">Secure Access for Management</p>

    <%
        String msg = (String) session.getAttribute("msg");
        if(msg != null) {
    %>
        <div class="alert alert-danger py-2 mb-3" style="font-size: 0.9rem;"><%= msg %></div>
    <% session.removeAttribute("msg"); } %>

    <form action="AdminLoginServlet" method="post">
        
        <div class="text-start mb-1">
            <label class="form-label text-muted small">Admin ID</label>
        </div>
        <input type="text" name="email" class="form-control" placeholder="admin@gehu.ac.in" required>

        <div class="text-start mb-1">
            <label class="form-label text-muted small">Password</label>
        </div>
        <input type="password" name="password" class="form-control" placeholder="••••••" required>

        <button type="submit" class="btn btn-admin">Access Dashboard</button>
    </form>
    
    <div class="mt-4">
        <a href="login.jsp" class="back-link"><i class="fas fa-arrow-left"></i> Back to Student Portal</a>
    </div>
</div>

</body>
</html>