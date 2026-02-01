package com.college.servlet;

import java.io.IOException;
import com.college.dao.DBConnection;
import com.college.dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/DeleteAnnouncementServlet")
public class DeleteAnnouncementServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        
        UserDAO dao = new UserDAO(DBConnection.getConnection());
        boolean f = dao.deleteAnnouncement(id);
        
        HttpSession session = request.getSession();
        if(f) {
            session.setAttribute("succMsg", "Announcement Deleted Successfully");
        } else {
            session.setAttribute("failedMsg", "Something went wrong on Server");
        }
        response.sendRedirect("admin_dashboard.jsp");
    }
}