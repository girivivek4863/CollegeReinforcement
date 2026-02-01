<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.college.dao.UserDAO" %>
<%@ page import="com.college.dao.DBConnection" %>
<%@ page import="java.util.*" %>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Student Registration - GEHU</title>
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
            transform: translateY(50px); /* Start slightly down */
        }
        to {
            opacity: 1;
            transform: translateY(0); /* End in position */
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
        width: 220px; /* UPDATED: Standard Size matched with Login Page */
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

    /* Carousel Styling */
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

    /* --- RIGHT SIDE: FORM --- */
    .right-panel {
        height: 100vh;
        display: flex;
        align-items: center;
        justify-content: center;
        background: transparent;
        padding: 0px 20px;
    }

    .register-card {
        width: 100%;
        max-width: 450px;
        padding: 20px 30px;
        background: rgba(255, 255, 255, 1);
        border-radius: 20px;
        box-shadow: 0 15px 40px rgba(0,0,0,0.2);
        /* NEW: Apply the animation */
        animation: slideUpFadeIn 0.6s ease-out forwards;
    }

    .form-heading {
        color: var(--secondary-color);
        font-weight: 700;
        margin-bottom: 5px;
        text-align: center;
    }

    .form-subtext {
        color: #666;
        font-size: 0.85rem;
        margin-bottom: 15px;
        text-align: center;
    }

    /* Compact Inputs */
    .form-control, .form-select {
        border-radius: 6px;
        border: 1px solid #e0e0e0;
        padding: 7px 12px;
        font-size: 0.9rem;
        background-color: #f8f9fa;
    }
    .form-label { margin-bottom: 2px; font-size: 0.85rem; font-weight: 500; }
    
    .form-control:focus, .form-select:focus {
        border-color: var(--primary-color);
        box-shadow: none;
        background-color: #fff;
    }

    .btn-register {
        background: var(--primary-color);
        color: white;
        border: none;
        padding: 10px;
        border-radius: 8px;
        font-weight: 600;
        width: 100%;
        margin-top: 10px;
        transition: 0.3s;
    }
    .btn-register:hover { background: #a01830; transform: translateY(-2px); }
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
            <div class="register-card">
                
                <h3 class="form-heading">Create Account</h3>
                <p class="form-subtext">Enter your details to register.</p>

                <%
                    String succMsg = (String) session.getAttribute("succMsg");
                    String errorMsg = (String) session.getAttribute("errorMsg");
                    if (succMsg != null) {
                %>
                    <div class="alert alert-success py-1 mb-2" style="font-size:0.8rem;"><%= succMsg %></div>
                <% session.removeAttribute("succMsg"); } 
                   if (errorMsg != null) {
                %>
                    <div class="alert alert-danger py-1 mb-2" style="font-size:0.8rem;"><%= errorMsg %></div>
                <% session.removeAttribute("errorMsg"); } %>

                <form action="RegisterServlet" method="post" enctype="multipart/form-data" onsubmit="return validateForm()">
                    <div class="row g-2">
                        <div class="col-12">
                            <label class="form-label text-muted">Full Name</label>
                            <input type="text" name="fullName" class="form-control" placeholder="As per ID Card" required>
                        </div>
                        <div class="col-12">
                            <label class="form-label text-muted">Email Address</label>
                            <input type="email" name="email" class="form-control" placeholder="student@gehu.ac.in" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label text-muted">Mobile Number</label>
                            <input type="text" id="mobile" name="mobileNo" class="form-control" placeholder="98765XXXXX" pattern="[0-9]{10}" required>
                            <small id="mobileError" class="text-danger" style="display:none; font-size: 0.7rem;">Invaild Number</small>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label text-muted">Roll No.</label>
                            <input type="text" name="rollNumber" class="form-control" placeholder="24011XXX" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label text-muted">Course</label>
                            <select name="course" class="form-select" required>
                                <option value="" selected disabled>Select...</option>
                                <option value="B.Tech CSE">B.Tech CSE</option>
                                <option value="B.Tech IT">B.Tech IT</option>
                                <option value="B.Tech Civil">B.Tech Civil</option>
                                <option value="BCA">BCA</option>
                                <option value="MCA">MCA</option>
                            </select>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label text-muted">Year</label>
                            <select name="year" class="form-select" required>
                                <option value="" selected disabled>Select...</option>
                                <option value="1">1st</option>
                                <option value="2">2nd</option>
                                <option value="3">3rd</option>
                                <option value="4">4th</option>
                            </select>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label text-muted">Username</label>
                            <input type="text" name="username" class="form-control" placeholder="user123" pattern="[a-zA-Z0-9]+" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label text-muted">Password</label>
                            <input type="password" name="password" class="form-control" placeholder="******" required>
                        </div>
                        <div class="col-12 mt-2">
                            <label class="form-label text-muted">Upload ID Card</label>
                            <input type="file" name="idCard" class="form-control form-control-sm" required>
                        </div>
                        <div class="col-12 mt-3">
                            <button type="submit" class="btn btn-register shadow-sm">Register</button>
                        </div>
                    </div>
                    <div class="text-center mt-3">
                        <small>Already registered? <a href="login.jsp" class="text-decoration-none fw-bold" style="color: var(--primary-color);">Login</a></small>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
    function validateForm() {
        var mobile = document.getElementById("mobile").value;
        if(mobile.length != 10 || isNaN(mobile)) {
            document.getElementById("mobileError").style.display = "block";
            return false;
        }
        return true;
    }
</script>
</body>
</html>