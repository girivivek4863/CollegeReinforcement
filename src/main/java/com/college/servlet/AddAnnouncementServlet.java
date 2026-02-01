package com.college.servlet;

import java.io.File;
import java.io.IOException;

// Tomcat 10 ke liye 'jakarta' zaroori hai ('javax' ki jagah)
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import jakarta.servlet.http.HttpSession;

import com.college.dao.DBConnection;
import com.college.dao.UserDAO;

@WebServlet("/AddAnnouncementServlet")
@MultipartConfig
public class AddAnnouncementServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        try {
            // 1. Form se data nikalna
            String title = request.getParameter("title");
            String subtitle = request.getParameter("subtitle");
            Part part = request.getPart("image"); 
            String fileName = part.getSubmittedFileName();

            // 2. Database mein save karna
            // Dhyan dein: DBConnection aur UserDAO wahi purane rahenge
            UserDAO dao = new UserDAO(DBConnection.getConnection());
            boolean f = dao.addAnnouncement(title, subtitle, fileName);

            HttpSession session = request.getSession();

            if (f) {
                // 3. Image ko folder mein save karna
                String path = getServletContext().getRealPath("") + "images" + File.separator + fileName;
                
                File file = new File(path);
                // Folder nahi hai toh bana lo
                if (!file.getParentFile().exists()) {
                    file.getParentFile().mkdirs();
                }
                
                part.write(path);
                System.out.println("Image Saved at: " + path);

                session.setAttribute("succMsg", "Announcement Added Successfully!");
                response.sendRedirect("admin_dashboard.jsp");
            } else {
                session.setAttribute("failedMsg", "Something went wrong on server!");
                response.sendRedirect("admin_dashboard.jsp");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}