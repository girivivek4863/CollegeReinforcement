package com.college.servlet;

import java.io.IOException;
import com.college.dao.DBConnection;
import com.college.dao.UserDAO;
import com.college.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        try {
            // 1. User ka email/pass nikalo
            String email = request.getParameter("email");
            String password = request.getParameter("password");

            // 2. Database check karo
            UserDAO dao = new UserDAO(DBConnection.getConnection());
            User user = dao.loginUser(email, password);

            // 3. Session banao
            HttpSession session = request.getSession();

            if (user != null) {
                // 1. Session mein user object save karo (Taaki Login rahe)
                session.setAttribute("userObj", user);
                
             // DEBUG CODE START
                System.out.println("DEBUG CHECK 1: Role -> " + user.getRole());
                System.out.println("DEBUG CHECK 2: Status (Old) -> " + user.getStatus());
                System.out.println("DEBUG CHECK 3: Account Status (New) -> " + user.getAccountStatus());
                // DEBUG CODE END

                // 2. Role Check karo: ADMIN hai ya STUDENT?
                if ("admin".equals(user.getRole())) {
                    response.sendRedirect("admin_dashboard.jsp");
                } else {
                    // 3. Agar Student hai, toh STATUS check karo
                	if ("APPROVED".equalsIgnoreCase(user.getAccountStatus())) {
                        // Approved hai -> Naye College Page par bhejo
                        response.sendRedirect("student_home.jsp");
                    } else {
                        // Pending/Rejected hai -> Wait wale page par bhejo
                        response.sendRedirect("index.jsp");
                    }
                }
            } else {
                // Login Fail (Wrong Email/Password)
                session.setAttribute("errorMsg", "Invalid Email or Password");
                response.sendRedirect("login.jsp");
            } 

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}