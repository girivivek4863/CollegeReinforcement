package com.college.servlet;

import java.io.IOException;
import com.college.dao.DBConnection;
import com.college.dao.ReminderDAO;
import com.college.model.Reminder;
import com.college.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/ReminderActionServlet")
public class ReminderActionServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("userObj");
        User adminUser = (User) session.getAttribute("adminObj");

        if (currentUser == null && adminUser == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        ReminderDAO dao = new ReminderDAO(DBConnection.getConnection());

        try {
            if ("add".equals(action)) {
                String title = request.getParameter("title");
                String deadline = request.getParameter("deadline");
                
                if (adminUser != null) {
                    String course = request.getParameter("course");
                    String year = request.getParameter("year");
                    String section = request.getParameter("section");
                    Reminder r = new Reminder(0, title, deadline, "ADMIN", null, course, year, section);
                    dao.addAdminReminder(r);
                    session.setAttribute("succMsg", "Admin Reminder added successfully");
                    response.sendRedirect("admin_dashboard.jsp"); 
                } else {
                    Reminder r = new Reminder(0, title, deadline, "PERSONAL", currentUser.getEmail(), null, null, null);
                    dao.addPersonalReminder(r);
                    session.setAttribute("succMsg", "Reminder added successfully");
                    response.sendRedirect("student_home.jsp");
                }
            } else if ("updateStatus".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                String status = request.getParameter("status"); // "COMPLETED", "DELETED", "PENDING"
                
                if (currentUser != null) {
                    if ("COMPLETED".equals(status)) {
                        dao.markAsCompleted(id, currentUser.getEmail());
                    } else if ("DELETED".equals(status)) {
                        dao.markAsDeleted(id, currentUser.getEmail());
                    } else if ("PENDING".equals(status)) {
                        dao.markAsPending(id, currentUser.getEmail());
                    }
                    response.sendRedirect("student_home.jsp?modal=reminders");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            if (adminUser != null) {
                session.setAttribute("failedMsg", "Something went wrong.");
                response.sendRedirect("admin_dashboard.jsp");
            } else {
                session.setAttribute("failedMsg", "Something went wrong.");
                response.sendRedirect("student_home.jsp");
            }
        }
    }
}
