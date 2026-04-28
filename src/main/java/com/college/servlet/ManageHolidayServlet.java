package com.college.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

import com.college.dao.DBConnection;
import com.college.dao.HolidayDAO;

@WebServlet("/ManageHolidayServlet")
public class ManageHolidayServlet extends HttpServlet {
    
    // GET request fetches all holidays in JSON format for FullCalendar
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HolidayDAO dao = new HolidayDAO(DBConnection.getConnection());
        List<String> holidays = dao.getAllHolidays();
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        // Build JSON array for FullCalendar events
        StringBuilder json = new StringBuilder();
        json.append("[");
        for (int i = 0; i < holidays.size(); i++) {
            json.append("{");
            json.append("\"title\": \"Holiday\",");
            json.append("\"start\": \"").append(holidays.get(i)).append("\",");
            json.append("\"color\": \"#dc3545\",");
            json.append("\"allDay\": true");
            json.append("}");
            if (i < holidays.size() - 1) {
                json.append(",");
            }
        }
        json.append("]");
        out.print(json.toString());
        out.flush();
    }

    // POST request toggles a holiday
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String date = request.getParameter("date");
        String action = request.getParameter("action");
        
        HolidayDAO dao = new HolidayDAO(DBConnection.getConnection());
        boolean success = false;
        
        if ("add".equals(action)) {
            success = dao.addHoliday(date);
        } else if ("remove".equals(action)) {
            success = dao.removeHoliday(date);
        }
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        out.print("{\"success\": " + success + "}");
        out.flush();
    }
}
