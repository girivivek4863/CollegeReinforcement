package com.college.servlet;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import com.college.dao.DBConnection;
import com.college.dao.UserDAO;
import com.college.model.User;

@WebServlet("/SaveSectionServlet")
public class SaveSectionServlet extends HttpServlet {
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String section = req.getParameter("section");
        HttpSession session = req.getSession();
        User currentUser = (User) session.getAttribute("userObj");
        
        if (currentUser != null && section != null && !section.isEmpty()) {
            UserDAO dao = new UserDAO(DBConnection.getConnection());
            if (dao.updateUserSection(currentUser.getId(), section)) {
                currentUser.setSection(section); // Update session object dynamically
                session.setAttribute("userObj", currentUser);
            }
        }
        resp.sendRedirect("student_home.jsp");
    }
}