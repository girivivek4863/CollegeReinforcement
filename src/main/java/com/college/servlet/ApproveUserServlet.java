package com.college.servlet;

import java.io.IOException;
// IMPORTS FIXED: Ab ye Jakarta use kar rha hai
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.college.dao.DBConnection;
import com.college.dao.UserDAO;
import com.college.utils.EmailHelper;

@WebServlet("/ApproveUserServlet")
public class ApproveUserServlet extends HttpServlet {
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        try {
            // 1. Data Nikaalo URL se
            int id = Integer.parseInt(request.getParameter("id"));
            String action = request.getParameter("action"); // "active" ya "rejected" aayega
            
            // Status ko convert karo (active -> APPROVED)
            String status = "PENDING";
            if("active".equals(action)) {
                status = "APPROVED";
            } else if ("rejected".equals(action)) {
                status = "REJECTED";
            }
            
            // 2. Database Update karo
            UserDAO dao = new UserDAO(DBConnection.getConnection());
            boolean f = dao.updateUserStatus(id, status);
            
            HttpSession session = request.getSession();
            
            if(f) {
                // 3. Agar Database update ho gaya, toh Email Bhejo
                String email = dao.getUserEmailById(id);
                
                if(email != null) {
                    String subject = "";
                    String message = "";
                    
                    if("APPROVED".equals(status)) {
                        subject = "Account Approved - Graphic Era Hill University";
                        message = "Dear Student,\n\nYour registration has been APPROVED by the Admin.\n\nYou can now login to the Student Portal.\n\nRegards,\nAdmin Team";
                    } else {
                        subject = "Registration Rejected - Graphic Era Hill University";
                        message = "Dear Student,\n\nYour registration request has been REJECTED due to unclear details or photo.\n\nPlease register again correctly.\n\nRegards,\nAdmin Team";
                    }
                    
                    // Email Bhejo (Ye function abhi bhi javax.mail use karega kyunki wo alag library hai)
                    // Agar yahan error aaye toh batana
                    EmailHelper.sendEmail(email, subject, message);
                }
                
                session.setAttribute("succMsg", "Student Status Updated to " + status + " & Email Sent!");
            } else {
                session.setAttribute("errorMsg", "Something went wrong on Server!");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
        }
        
        // 4. Wapas Admin Dashboard par bhejo
        response.sendRedirect("admin_dashboard.jsp");
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doGet(request, response);
    }
}