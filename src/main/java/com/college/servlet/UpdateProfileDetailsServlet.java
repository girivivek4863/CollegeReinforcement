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

// Imports same as above...

@WebServlet("/UpdateProfileDetailsServlet")
public class UpdateProfileDetailsServlet extends HttpServlet {
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String username = req.getParameter("username");
        String email = req.getParameter("email");
        String mobileNo = req.getParameter("mobileNo");
        
        HttpSession session = req.getSession();
        User currentUser = (User) session.getAttribute("userObj");
        
        if (currentUser != null) {
            UserDAO dao = new UserDAO(DBConnection.getConnection());
            if (dao.updateProfileDetails(currentUser.getId(), username, email, mobileNo)) {
                currentUser.setUsername(username);
                currentUser.setEmail(email);
                currentUser.setMobileNo(mobileNo);
                session.setAttribute("userObj", currentUser);
            }
        }
        resp.sendRedirect("student_home.jsp?section=profile");
    }
}