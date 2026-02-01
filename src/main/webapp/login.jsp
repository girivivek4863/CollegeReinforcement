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

    /* NEW: Transition Animation Definition */
    @keyframes slideUpFadeIn {
        from {
            opacity: 0;
            transform: translateY(50px);
        }
        to {
            opacity: 1;
            transform: translateY(0);
        }
    }

    body {
        font-family: 'Poppins', sans-serif;
        height: 100vh;
        overflow: hidden;
        background: linear-gradient(to bottom, rgba(255, 255, 255, 1) 0%, rgba(255, 255, 255, 0.8) 30%, rgba(255, 255, 255, 0) 100%), 
                    url('images/college_bg.jpg');
        background-size: cover;
        background-position: center;
        background-attachment: fixed;
    }

    /* --- LEFT SIDE --- */
    .left-panel {
        background: transparent;
        height: 100vh;
        display: flex;
        flex-direction: column;
        justify-content: center;
        padding: 40px;
        position: relative;
    }

    .college-logo-top-left {
        position: absolute;
        top: 30px;
        left: 50px;
        width: 220px; /* Standard Size */
        z-index: 10;
    }

    .left-panel h2 {
        color: var(--secondary-color);
        font-weight: 800;
        text-shadow: 0px 0px 20px rgba(255, 255, 255, 0.8);
    }
    
    .left-panel p {
        color: #333;
        font-weight: 500;
        text-shadow: 0px 0px 10px rgba(255, 255, 255, 0.8);
    }

    .announcement-carousel {
        max-width: 75%;
        margin-top: 80px;
        box-shadow: 0 25px 50px rgba(0,0,0,0.5); 
        border-radius: 15px; 
    }
    
    /* --- FIXED OUTER BOX STYLING (23cm x 7.5cm approx) --- */
    .announcement-carousel {
        /* Screen par relative size maintain karne ke liye */
        max-width: 75%; 
        margin-top: 80px; 
        /* Depth Shadow */
        box-shadow: 0 25px 50px rgba(0,0,0,0.5); 
        border-radius: 15px; 
        /* Isse ensure hoga ki slider ka container fixed rahe */
        overflow: hidden; 
    }

    .carousel-item {
        /* FIXED HEIGHT: 7.5cm is approx 285px on standard screens */
        height: 285px; 
        background-color: #000; /* Fallback color */
    }

    .carousel-item img {
        border-radius: 15px;
        height: 100%; /* Parent ki fixed height le lega (285px) */
        width: 100%;
        /* CRITICAL: Image ko stretch nahi hone dega, crop karke fit karega */
        object-fit: cover; 
        object-position: center;
    }

   /* --- DYNAMIC INNER WHITE BOX (WIDTH FIRST LOGIC) --- */
    .carousel-caption {
        position: absolute;
        bottom: 15px;
        left: 50%;
        transform: translateX(-50%);
        
        /* MAGIC FIX: 'max-content' bolta hai: "Jitni text ki chaudai hai, utna fail jao" */
        width: max-content;   
        
        /* Lekin 90% se zyada mat failna taaki image se bahar na nikle */
        max-width: 90%;       
        
        /* TRANSPARENCY FIX: 0.92 se kam karke 0.75 kiya (Zyada see-through) */
        background: rgba(255, 255, 255, 0.75); 
        
        /* Styling */
        padding: 10px 30px;   /* Side padding badha di taaki text chipke nahi */
        border-radius: 12px;
        box-shadow: 0 5px 15px rgba(0,0,0,0.2);
        
        /* Text Alignment */
        color: var(--dark-text);
        text-align: center;
        
        display: flex;
        flex-direction: column;
        justify-content: center;
        align-items: center;
    }
    
    .carousel-caption h5 {
        font-size: 1.1rem;
        margin-bottom: 2px;
        font-weight: 800;
        color: var(--primary-color);
        white-space: nowrap; /* Title ko zabardasti ek line mein rakhega (jab tak jagah hai) */
    }
    
    .carousel-caption p {
        font-size: 0.9rem;
        margin-bottom: 0;
        font-weight: 600;
        line-height: 1.3;
    }
    

    /* --- RIGHT SIDE: LOGIN FORM --- */
    .right-panel {
        height: 100vh;
        display: flex;
        align-items: center;
        justify-content: center;
        background: transparent;
        padding: 20px;
    }

    .login-card {
        width: 100%;
        max-width: 400px; 
        padding: 40px 35px;
        background: white; 
        border-radius: 20px;
        box-shadow: 0 15px 40px rgba(0,0,0,0.2);
        text-align: center;
        /* NEW: Apply the animation */
        animation: slideUpFadeIn 0.6s ease-out forwards;
    }

    .form-heading {
        color: var(--secondary-color);
        font-weight: 700;
        margin-bottom: 10px;
    }

    .form-subtext {
        color: #666;
        font-size: 0.9rem;
        margin-bottom: 30px;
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
</style>
</head>
<body>

<img src="images/college_logo.png" alt="GEHU Logo" class="college-logo-top-left">

<div class="container-fluid p-0">
    <div class="row g-0">
        
        <div class="col-lg-7 d-none d-lg-flex left-panel">
            <div class="container">
                <div class="row">
                    <div class="col-md-11">
                        <h2 class="display-5">Welcome to <br>Student Portal</h2>
                        <p class="mb-5 opacity-75 fw-medium">Access your academic records, library, and campus updates in one place.</p>
                        
                        <div id="carouselExampleAutopmn" class="carousel slide announcement-carousel" data-bs-ride="carousel">
                            <div class="carousel-inner" style="border-radius: 15px;">
                                <% 
                                    UserDAO dao = new UserDAO(DBConnection.getConnection());
                                    List<Map<String, String>> list = dao.getAnnouncements();
                                    int i = 0;
                                    for(Map<String, String> m : list) {
                                        i++;
                                        String activeClass = (i == 1) ? "active" : "";
                                %>
                                    <div class="carousel-item <%= activeClass %>" data-bs-interval="4000">
                                        <img src="images/<%= m.get("image") %>" class="d-block w-100" alt="<%= m.get("title") %>">
                                        <div class="carousel-caption d-none d-md-block">
                                            <h5><%= m.get("title") %></h5>
                                            <p><%= m.get("subtitle") %></p>
                                        </div>
                                    </div>
                                <% } %>
                                <% if(i == 0) { %>
                                    <div class="carousel-item active">
                                        <img src="images/college_bg.jpg" class="d-block w-100" alt="Default">
                                        <div class="carousel-caption">
                                            <h5>Welcome to College</h5>
                                            <p>No announcements yet.</p>
                                        </div>
                                    </div>
                                <% } %>
                            </div>
                             <button class="carousel-control-prev" type="button" data-bs-target="#carouselExampleAutopmn" data-bs-slide="prev">
                                <span class="carousel-control-prev-icon" style="filter: invert(1);"></span>
                            </button>
                            <button class="carousel-control-next" type="button" data-bs-target="#carouselExampleAutopmn" data-bs-slide="next">
                                <span class="carousel-control-next-icon" style="filter: invert(1);"></span>
                            </button>
                        </div>

                    </div>
                </div>
            </div>
        </div>

        <div class="col-lg-5 right-panel">
            <div class="login-card">
                
                <h3 class="form-heading">Student Login</h3>
                <p class="form-subtext">Enter your credentials to access portal.</p>

                <%
                    String failedMsg = (String) session.getAttribute("failedMsg");
                    String succMsg = (String) session.getAttribute("succMsg");
                    if (failedMsg != null) {
                %>
                    <div class="alert alert-danger py-2 text-start" style="font-size:0.9rem;"><%= failedMsg %></div>
                <% session.removeAttribute("failedMsg"); } 
                   if (succMsg != null) {
                %>
                    <div class="alert alert-success py-2 text-start" style="font-size:0.9rem;"><%= succMsg %></div>
                <% session.removeAttribute("succMsg"); }
                %>

                <form action="LoginServlet" method="post">
                    
                    <div class="text-start mb-1">
                        <label class="form-label text-muted small">Email / Username</label>
                    </div>
                    <input type="text" name="email" class="form-control" placeholder="Enter email or username" required>

                    <div class="text-start mb-1">
                         <label class="form-label text-muted small">Password</label>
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
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>