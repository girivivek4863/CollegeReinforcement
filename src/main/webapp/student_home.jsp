<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Student Dashboard | CollegeReinforcement</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    
    <style>
        :root {
            --primary-color: #4a90e2;
            --bg-color: #f4f7f6;
            --sidebar-color: #2c3e50;
            --glass: rgba(255, 255, 255, 0.8);
        }

        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Poppins', sans-serif; }

        body { display: flex; background: var(--bg-color); height: 100vh; overflow: hidden; }

        /* Sidebar Styling */
        .sidebar {
            width: 260px;
            background: var(--sidebar-color);
            color: white;
            padding: 20px;
            display: flex;
            flex-direction: column;
        }

        .sidebar h2 { text-align: center; margin-bottom: 30px; font-size: 1.2rem; color: var(--primary-color); }

        .nav-link {
            padding: 15px;
            color: #bdc3c7;
            text-decoration: none;
            display: flex;
            align-items: center;
            border-radius: 8px;
            margin-bottom: 5px;
            transition: 0.3s;
        }

        .nav-link:hover, .nav-link.active { background: var(--primary-color); color: white; }
        .nav-link i { margin-right: 15px; }

        /* Main Content Area */
        .main-content { flex: 1; overflow-y: auto; padding: 20px; }

        /* Top Header & Profile */
        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding-bottom: 20px;
            border-bottom: 1px solid #ddd;
        }

        .profile-section {
            display: flex;
            align-items: center;
            cursor: pointer;
            position: relative;
        }

        .profile-img {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: var(--primary-color);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            margin-right: 10px;
        }

        /* Dashboard Cards */
        .grid-container {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin-top: 30px;
        }

        .card {
            background: var(--glass);
            backdrop-filter: blur(10px);
            padding: 25px;
            border-radius: 15px;
            box-shadow: 0 8px 32px rgba(31, 38, 135, 0.1);
            border: 1px solid rgba(255, 255, 255, 0.18);
            text-align: center;
            transition: transform 0.3s;
            cursor: pointer;
        }

        .card:hover { transform: translateY(-10px); border-color: var(--primary-color); }
        .card i { font-size: 2.5rem; color: var(--primary-color); margin-bottom: 15px; }
    </style>
</head>
<body>

    <div class="sidebar">
        <h2>COLLEGE HUB</h2>
        <a href="#" class="nav-link active"><i class="fas fa-home"></i> Dashboard</a>
        <a href="#" class="nav-link"><i class="fas fa-book"></i> Academics</a>
        <a href="#" class="nav-link"><i class="fas fa-hotel"></i> Hostel & Mess</a>
        <a href="#" class="nav-link"><i class="fas fa-search"></i> Lost & Found</a>
        <a href="#" class="nav-link"><i class="fas fa-trophy"></i> Sports</a>
        <div style="margin-top: auto;">
            <a href="LogoutServlet" class="nav-link" style="color: #e74c3c;"><i class="fas fa-sign-out-alt"></i> Logout</a>
        </div>
    </div>

    <div class="main-content">
        <div class="header">
            <h1>Welcome, ${sessionScope.user.name} 👋</h1>
            <div class="profile-section" onclick="toggleProfile()">
                <div class="profile-img"><i class="fas fa-user"></i></div>
                <span>Profile Details</span>
            </div>
        </div>

        <div class="grid-container">
            <div class="card">
                <i class="fas fa-graduation-cap"></i>
                <h3>Academics</h3>
                <p>Check attendance & results</p>
            </div>
            <div class="card">
                <i class="fas fa-utensils"></i>
                <h3>Mess & Food</h3>
                <p>Today's menu & feedback</p>
            </div>
            <div class="card">
                <i class="fas fa-box-open"></i>
                <h3>Lost or Found</h3>
                <p>Report or claim items</p>
            </div>
            <div class="card">
                <i class="fas fa-basketball-ball"></i>
                <h3>Sports</h3>
                <p>Event registrations</p>
            </div>
        </div>
    </div>

    <script>
        function toggleProfile() {
            alert("Profile Modal: \nName: ${sessionScope.user.name} \nEmail: ${sessionScope.user.email} \nRole: Student");
        }
    </script>
</body>
</html>