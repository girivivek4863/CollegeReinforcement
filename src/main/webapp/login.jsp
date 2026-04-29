<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.college.dao.UserDAO" %>
<%@ page import="com.college.dao.DBConnection" %>
<%@ page import="java.util.*" %>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Student Login - GEHU</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

<style>
    :root {
        --primary-color: #C41E3A; /* GEHU Red */
        --secondary-color: #003366; /* Academic Blue */
        --dark-text: #222222;
    }

    @keyframes slideUpFadeIn {
        from { opacity: 0; transform: translateY(50px); }
        to { opacity: 1; transform: translateY(0); }
    }

    body {
        font-family: 'Poppins', sans-serif;
        min-height: 100vh;
        background: linear-gradient(to bottom, rgba(255, 255, 255, 1) 0%, rgba(255, 255, 255, 0.8) 30%, rgba(255, 255, 255, 0) 100%), 
                    url('images/college_bg.jpg');
        background-size: cover;
        background-position: center;
        background-attachment: fixed;
    }

    /* --- LOGO --- */
    .college-logo-top-left {
        width: 220px;
        z-index: 10;
        display: block;
        margin: 20px auto 10px auto;
        position: relative;
    }

    /* --- LEFT PANEL (Announcements) --- */
    .left-panel {
        background: transparent;
        height: auto; 
        display: flex;
        flex-direction: column;
        justify-content: center;
        padding: 40px 20px 80px 20px;
        position: relative;
        text-align: center;
    }

    .left-panel h2 {
        color: var(--secondary-color);
        font-weight: 800;
        text-shadow: 0px 0px 20px rgba(255, 255, 255, 0.8);
        font-size: 2rem;
    }
    
    .left-panel p {
        color: #333;
        font-weight: 500;
        text-shadow: 0px 0px 10px rgba(255, 255, 255, 0.8);
    }

    .announcement-carousel {
        max-width: 95%; 
        margin: 30px auto 0 auto; 
        box-shadow: 0 15px 30px rgba(0,0,0,0.5); 
        border-radius: 15px; 
        overflow: hidden; 
    }

    .carousel-item {
        height: 250px; 
        background-color: #000;
    }

    .carousel-item img {
        border-radius: 15px;
        height: 100%;
        width: 100%;
        object-fit: cover; 
        object-position: right;
    }

    .carousel-caption {
        position: absolute;
        bottom: 10px;
        left: 50%;
        transform: translateX(-50%);
        width: max-content; 
        max-width: 90%; 
        background: rgba(255, 255, 255, 0.75); 
        padding: 8px 20px; 
        border-radius: 12px;
        box-shadow: 0 5px 15px rgba(0,0,0,0.2);
        color: var(--dark-text);
        text-align: center;
        display: flex;
        flex-direction: column;
        justify-content: center;
        align-items: center;
    }
    
    .carousel-caption h5 {
        font-size: 1rem;
        margin-bottom: 2px;
        font-weight: 800;
        color: var(--primary-color);
    }
    
    .carousel-caption p {
        font-size: 0.85rem;
        margin-bottom: 0;
        font-weight: 600;
        line-height: 1.2;
    }

    /* --- RIGHT PANEL (Form) --- */
    .right-panel {
        height: auto; 
        display: flex;
        align-items: center;
        justify-content: center;
        background: transparent;
        padding: 10px 20px;
    }

    .login-card {
        width: 100%;
        max-width: 400px;
        padding: 40px 35px;
        background: rgba(255, 255, 255, 1);
        border-radius: 20px;
        box-shadow: 0 15px 40px rgba(0,0,0,0.2);
        animation: slideUpFadeIn 0.6s ease-out forwards;
        text-align: center;
    }

    .form-heading {
        color: var(--secondary-color);
        font-weight: 700;
        margin-bottom: 5px;
    }

    .form-subtext {
        color: #666;
        font-size: 0.9rem;
        margin-bottom: 25px;
    }

    .form-control {
        border-radius: 8px;
        border: 1px solid #e0e0e0;
        padding: 12px 15px;
        font-size: 0.95rem;
        background-color: #f8f9fa;
        margin-bottom: 15px;
    }
    
    .form-control:focus {
        border-color: var(--primary-color);
        box-shadow: none;
        background-color: #fff;
    }

    .btn-login {
        background: var(--primary-color);
        color: white;
        border: none;
        padding: 12px;
        border-radius: 8px;
        font-weight: 600;
        width: 100%;
        margin-top: 10px;
        transition: 0.3s;
        font-size: 1rem;
    }
    .btn-login:hover { background: #a01830; transform: translateY(-2px); }

    /* --- DESKTOP SPECIFIC OVERRIDES --- */
    @media (min-width: 992px) {
        body { overflow: hidden; height: 100vh; }
        
        .college-logo-top-left {
            position: absolute;
            top: 30px;
            left: 50px;
            margin: 0;
        }

        .left-panel {
            height: 100vh;
            padding: 40px;
            text-align: left;
            justify-content: center;
        }

        .left-panel h2 { font-size: 3rem; }

        .announcement-carousel {
            max-width: 75%;
            margin-top: 80px; 
            margin-left: 0;
            box-shadow: 0 25px 50px rgba(0,0,0,0.5); 
        }
        
        .carousel-item { height: 285px; }
        .carousel-caption h5 { font-size: 1.1rem; white-space: nowrap; }
        .carousel-caption p { font-size: 0.9rem; }

        .right-panel { height: 100vh; padding: 0px 20px; }
    }
</style>
</head>
<body>

<img src="images/college_logo.png" alt="GEHU Logo" class="college-logo-top-left">

<div class="container-fluid p-0">
    <div class="row g-0">
        
        <div class="col-lg-5 col-12 right-panel order-1 order-lg-2">
            <div class="login-card">
                <h3 class="form-heading">Student Login</h3>
                <p class="form-subtext">Enter your credentials to access portal.</p>

                <%
                    String errorMsg = (String) session.getAttribute("errorMsg");
                    String failedMsg = (String) session.getAttribute("failedMsg");
                    String succMsg = (String) session.getAttribute("succMsg");
                    if (errorMsg != null) {
                %>
                    <div class="alert alert-danger py-2 text-start" style="font-size:0.85rem;"><%= errorMsg %></div>
                <% session.removeAttribute("errorMsg"); } 
                   if (failedMsg != null) {
                %>
                    <div class="alert alert-danger py-2 text-start" style="font-size:0.85rem;"><%= failedMsg %></div>
                <% session.removeAttribute("failedMsg"); } 
                   if (succMsg != null) {
                %>
                    <div class="alert alert-success py-2 text-start" style="font-size:0.85rem;"><%= succMsg %></div>
                <% session.removeAttribute("succMsg"); } %>

                <form action="LoginServlet" method="post">
                    <div class="text-start mb-1">
                        <label class="form-label text-muted small fw-medium">Email / Username</label>
                    </div>
                    <input type="text" name="email" class="form-control" placeholder="Enter email or username" required>

                    <div class="text-start mb-1">
                         <label class="form-label text-muted small fw-medium">Password</label>
                    </div>
                    <input type="password" name="password" class="form-control" placeholder="******" required>
                    
                    <div class="text-end mb-3">
                        <a href="#" class="text-decoration-none small" style="color: var(--secondary-color);">Forgot Password?</a>
                    </div>

                    <button type="submit" class="btn btn-login shadow-sm">Login</button>

                    <div class="text-center mt-4">
                        <small>New Student? <a href="register.jsp" class="text-decoration-none fw-bold" style="color: var(--primary-color);">Create Account</a></small>
                    </div>
                </form>
            </div>
        </div>

        <div class="col-lg-7 col-12 left-panel order-2 order-lg-1">
            <div class="container">
                <div class="row justify-content-center justify-content-lg-start">
                    <div class="col-md-11">
                        <h2 class="display-5">Welcome to <br>Student Portal</h2>
                        <p class="mb-lg-5 mb-3 opacity-75 fw-medium">Access your academic records, library, and campus updates in one place.</p>
                        
                        <div id="carouselExampleAutopmn" class="carousel slide announcement-carousel" data-bs-ride="carousel">
                            <div class="carousel-inner">
                                <% 
                                    try {
                                        UserDAO dao = new UserDAO(DBConnection.getConnection());
                                        List<Map<String, String>> list = dao.getAnnouncements();
                                        if(list != null && !list.isEmpty()){
                                            int i = 0;
                                            for(Map<String, String> m : list) {
                                                i++;
                                                String activeClass = (i == 1) ? "active" : "";
                                %>
                                    <div class="carousel-item <%= activeClass %>" data-bs-interval="4000">
                                        <img src="<%= m.get("image_name") %>" class="d-block w-100" alt="<%= m.get("title") %>">
                                        <div class="carousel-caption">
                                            <h5><%= m.get("title") %></h5>
                                            <p><%= m.get("subtitle") %></p>
                                        </div>
                                    </div>
                                <% 
                                            }
                                        } else { 
                                %>
                                    <div class="carousel-item active">
                                        <img src="images/college_bg.jpg" class="d-block w-100" alt="Default">
                                        <div class="carousel-caption">
                                            <h5>Welcome</h5>
                                            <p>No announcements.</p>
                                        </div>
                                    </div>
                                <% 
                                        }
                                    } catch(Exception e) {
                                %>
                                    <div class="carousel-item active">
                                        <img src="images/college_bg.jpg" class="d-block w-100" alt="Error">
                                    </div>
                                <% } %>
                            </div>
                            <button class="carousel-control-prev" type="button" data-bs-target="#carouselExampleAutopmn" data-bs-slide="prev">
                                <span class="carousel-control-prev-icon" aria-hidden="true" style="filter: invert(1);"></span>
                            </button>
                            <button class="carousel-control-next" type="button" data-bs-target="#carouselExampleAutopmn" data-bs-slide="next">
                                <span class="carousel-control-next-icon" aria-hidden="true" style="filter: invert(1);"></span>
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </div>

    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>