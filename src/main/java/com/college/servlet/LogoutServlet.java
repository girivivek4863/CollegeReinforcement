package com.college.servlet;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/LogoutServlet")
public class LogoutServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        session.removeAttribute("userObj"); // User ka data hatao
        
        HttpSession session2 = request.getSession();
        session2.setAttribute("succMsg", "Logout Successfully"); // Message set karo
        
        response.sendRedirect("login.jsp"); // Wapas login page par bhejo
    }
}