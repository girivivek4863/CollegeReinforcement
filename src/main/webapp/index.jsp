<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.college.model.User" %>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.college.model.User" %>
<%
    // Session se user nikalo
    User userCheck = (User) session.getAttribute("userObj");

    // "GATEKEEPER LOGIC"
    // Agar user login NAHI hai (null), toh turant Login page par bhejo
    if (userCheck == null) {
        response.sendRedirect("login.jsp");
        return; // Yahi ruk jao, aage ka page mat dikhao
    }
    // Agar login hai, toh neeche ka HTML chalne do (Dashboard dikhao)
%>

<!DOCTYPE html>
<html>
<head>
<title>Home - College Reinforcement</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<nav class="navbar navbar-expand-lg navbar-dark bg-primary">
  <div class="container">
    <a class="navbar-brand" href="#">College Reinforcement</a>
    <div class="d-flex">
      <%
          // Session se user nikalo
          User user = (User) session.getAttribute("userObj");
          
          if (user == null) { 
          // Agar user login NAHI hai
      %>
          <a href="login.jsp" class="btn btn-light me-2">Login</a>
          <a href="register.jsp" class="btn btn-outline-light">Register</a>
      <% } else { 
          // Agar user Logged IN hai
      %>
          <span class="navbar-text text-white me-3">Welcome, <b><%= user.getFullName() %></b></span>
          <a href="LogoutServlet" class="btn btn-danger">Logout</a>
      <% } %>
    </div>
  </div>
</nav>

<div class="container mt-5 text-center">
    <% if (user != null) { %>
        <h1>Dashboard</h1>
        <div class="card mx-auto mt-4" style="max-width: 500px;">
            <div class="card-body">
                <h5 class="card-title">User Profile</h5>
                <p><strong>Name:</strong> <%= user.getFullName() %></p>
                <p><strong>Email:</strong> <%= user.getEmail() %></p>
                <p><strong>Role:</strong> <%= user.getRole() %></p>
                <p><strong>Status:</strong> <span class="badge bg-warning text-dark"><%= user.getAccountStatus() %></span></p>
            </div>
        </div>
    <% } else { %>
        <h1>Welcome to College Reinforcement</h1>
        <p class="lead">Please Login to access your dashboard.</p>
    <% } %>
</div>

</body>
</html>