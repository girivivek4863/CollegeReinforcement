package com.college.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

import com.college.dao.DBConnection;
import com.college.dao.TimetableDAO;
import com.college.model.Timetable;

@WebServlet("/AddTimeTableServlet")
public class AddTimeTableServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String dayOfWeek = request.getParameter("dayOfWeek");
        String startTime = request.getParameter("startTime");
        String subjectName = request.getParameter("subjectName");
        String location = request.getParameter("location");

        Timetable t = new Timetable();
        t.setDayOfWeek(dayOfWeek);
        t.setStartTime(startTime);
        t.setSubjectName(subjectName);
        t.setLocation(location);

        TimetableDAO dao = new TimetableDAO(DBConnection.getConnection());
        boolean f = dao.addTimetableEntry(t);

        HttpSession session = request.getSession();
        if (f) {
            session.setAttribute("succMsg", "Class scheduled successfully.");
        } else {
            session.setAttribute("failedMsg", "Something went wrong on server.");
        }
        response.sendRedirect("admin_dashboard.jsp");
    }
}