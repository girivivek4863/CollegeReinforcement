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

    /* Animation Definition */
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

    /* --- CAROUSEL STYLING (Restored Logic) --- */
    .announcement-carousel {
        max-width: 95%; 
        margin: 30px auto 0 auto; 
        box-shadow: 0 15px 30px rgba(0,0,0,0.5); 
        border-radius: 15px; 
        overflow: hidden; 
    }

    .carousel-item {
        height: 250px; /* Mobile height */
        background-color: #000;
    }

    .carousel-item img {
        border-radius: 15px;
        height: 100%;
        width: 100%;
        object-fit: cover; 
        object-position: center;
    }

    /* Dynamic Inner Box - Fixed for Mobile & Desktop */
    .carousel-caption {
        position: absolute;
        bottom: 10px;
        left: 50%;
        transform: translateX(-50%);
        
        /* Auto width logic */
        width: max-content;    
        max-width: 90%; /* Prevent overflow on small screens */      
        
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
        white-space: normal; /* Allow wrap on mobile */
    }
    
    .carousel-caption p {
        font-size: 0.85rem;
        margin-bottom: 0;
        font-weight: 600;
        line-height: 1.2;
        display: block; /* Ensure visibility */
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

    .register-card {
        width: 100%;
        max-width: 450px;
        padding: 20px 30px;
        background: rgba(255, 255, 255, 1);
        border-radius: 20px;
        box-shadow: 0 15px 40px rgba(0,0,0,0.2);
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

    /* --- RESTORED FORM ELEMENTS STYLING (High Quality) --- */
    .form-control, .form-select {
        border-radius: 6px;
        border: 1px solid #e0e0e0;
        padding: 7px 12px;
        font-size: 0.9rem;
        background-color: #f8f9fa; /* That subtle gray look */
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

    /* --- DESKTOP SPECIFIC OVERRIDES (Large Screens >= 992px) --- */
    @media (min-width: 992px) {
        body {
            overflow: hidden; 
            height: 100vh;
        }
        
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
        
        /* Slight Font bump on Desktop */
        .carousel-caption h5 { font-size: 1.1rem; white-space: nowrap; }
        .carousel-caption p { font-size: 0.9rem; }

        .right-panel {
            height: 100vh; 
            padding: 0px 20px;
        }

        .register-card { margin-top: 0; }
    }
</style>
</head>
<body>

<img src="images/college_logo.png" alt="GEHU Logo" class="college-logo-top-left">

<div class="container-fluid p-0">
    <div class="row g-0">
        
        <div class="col-lg-7 col-12 left-panel order-2 order-lg-1">
            <div class="container">
                <div class="row justify-content-center justify-content-lg-start">
                    <div class="col-md-11">
                        <h2 class="display-5">Welcome to <br>Student Portal</h2>
                        <p class="mb-lg-5 mb-3 opacity-75 fw-medium">Access your academic records, library, and campus updates in one place.</p>
                        
                        <div id="carouselExampleAutopmn" class="carousel slide announcement-carousel" data-bs-ride="carousel">
                            <div class="carousel-inner" style="border-radius: 15px;">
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

        <div class="col-lg-5 col-12 right-panel order-1 order-lg-2">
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
                        <div class="col-md-6 col-12">
                            <label class="form-label text-muted">Mobile Number</label>
                            <input type="text" id="mobile" name="mobileNo" class="form-control" placeholder="98765XXXXX" pattern="[0-9]{10}" required>
                            <small id="mobileError" class="text-danger" style="display:none; font-size: 0.7rem;">Invaild Number</small>
                        </div>
                        <div class="col-md-6 col-12">
                            <label class="form-label text-muted">Roll No.</label>
                            <input type="text" name="rollNumber" class="form-control" placeholder="24011XXX" required>
                        </div>
                        
                        <div class="col-md-6 col-6">
                            <label class="form-label text-muted">Course</label>
                            <select name="course" id="courseSelect" class="form-select" required>
                                <option value="" selected disabled>Select...</option>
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
                        
                        <div class="col-md-6 col-6">
                            <label class="form-label text-muted">Year</label>
                            <select name="year" id="yearSelect" class="form-select" required disabled>
                                <option value="" selected disabled>Select Course First</option>
                            </select>
                        </div>
                        
                        <div class="col-md-6 col-12">
                            <label class="form-label text-muted">Username</label>
                            <input type="text" name="username" class="form-control" placeholder="user123" pattern="[a-zA-Z0-9]+" required>
                        </div>
                        <div class="col-md-6 col-12">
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
    // Existing Validation
    function validateForm() {
        var mobile = document.getElementById("mobile").value;
        if(mobile.length != 10 || isNaN(mobile)) {
            document.getElementById("mobileError").style.display = "block";
            return false;
        }
        return true;
    }

    // --- DYNAMIC COURSE TO YEAR LOGIC ---
    document.addEventListener("DOMContentLoaded", function() {
        const courseSelect = document.getElementById("courseSelect");
        const yearSelect = document.getElementById("yearSelect");

        courseSelect.addEventListener("change", function() {
            const selectedCourse = this.value;
            let maxYears = 0;

            // Matching prefix logic to assign correct duration
            if(selectedCourse.startsWith("B.Tech")) {
                maxYears = 4;
            } else if(selectedCourse.startsWith("BCA") || selectedCourse === "BBA") {
                maxYears = 3;
            } else if(selectedCourse === "MCA" || selectedCourse === "MBA") {
                maxYears = 2;
            }

            // Clear old options
            yearSelect.innerHTML = '<option value="" selected disabled>Select...</option>';
            
            // Populate and enable if course is valid
            if (maxYears > 0) {
                yearSelect.disabled = false;
                for(let i = 1; i <= maxYears; i++) {
                    const option = document.createElement("option");
                    option.value = i;
                    option.textContent = i + (i === 1 ? "st" : i === 2 ? "nd" : i === 3 ? "rd" : "th");
                    yearSelect.appendChild(option);
                }
            } else {
                yearSelect.disabled = true;
                yearSelect.innerHTML = '<option value="" selected disabled>Select Course First</option>';
            }
        });
    });
</script>
</body>
</html>