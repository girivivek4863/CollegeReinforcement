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

@WebServlet("/DeleteTimeTableServlet")
public class DeleteTimeTableServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        TimetableDAO dao = new TimetableDAO(DBConnection.getConnection());
        boolean f = dao.deleteTimetableEntry(id);

        HttpSession session = request.getSession();
        if (f) {
            session.setAttribute("succMsg", "Time table entry deleted.");
        } else {
            session.setAttribute("failedMsg", "Failed to delete entry.");
        }
        response.sendRedirect("admin_dashboard.jsp");
    }
}