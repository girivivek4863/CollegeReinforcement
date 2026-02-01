package com.college.servlet;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/AdminLoginServlet")
public class AdminLoginServlet extends HttpServlet {
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        
        HttpSession session = request.getSession();

        // Hardcoded Credentials (Simple & Secure for now)
        if("admin@gehu.ac.in".equals(email) && "admin123".equals(password)) {
            
            // Session mein admin ko set kar diya
            session.setAttribute("adminObj", "Admin");
            response.sendRedirect("admin_dashboard.jsp");
            
        } else {
            session.setAttribute("msg", "Invalid Admin Credentials!");
            response.sendRedirect("admin_login.jsp");
        }
    }
}