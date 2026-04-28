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
        String endTime = request.getParameter("endTime");
        String subjectName = request.getParameter("subjectName");
        String professorName = request.getParameter("professorName");
        String location = request.getParameter("location");
        
        // Fetching new dynamic parameters
        String course = request.getParameter("course");
        String year = request.getParameter("year");
        String section = request.getParameter("section");

        Timetable t = new Timetable();
        t.setDayOfWeek(dayOfWeek);
        t.setStartTime(startTime);
        t.setEndTime(endTime);
        t.setSubjectName(subjectName);
        t.setProfessorName(professorName);
        t.setLocation(location);
        t.setCourse(course);
        t.setYear(year);
        t.setSection(section);

        TimetableDAO dao = new TimetableDAO(DBConnection.getConnection());
        boolean f = dao.addTimetableEntry(t);

        HttpSession session = request.getSession();
        if (f) {
            session.setAttribute("succMsg", "Class scheduled successfully for " + course + ".");
        } else {
            session.setAttribute("failedMsg", "Something went wrong on server.");
        }
        
        // Redirecting back with parameters so the admin doesn't lose the current view
        response.sendRedirect("admin_dashboard.jsp?course=" + course + "&year=" + year + "&section=" + section);
    }
}