package com.college.servlet;

import java.io.IOException;
import com.college.dao.DBConnection;
import com.college.dao.UserDAO;
import com.college.utils.CloudinaryHelper;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

@WebServlet("/AddAnnouncementServlet")
@MultipartConfig
public class AddAnnouncementServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        try {
            String title = request.getParameter("title");
            String subtitle = request.getParameter("subtitle");
            Part part = request.getPart("image");

            // Cloudinary par upload karo
            String imageUrl = CloudinaryHelper.uploadFile(part); 

            HttpSession session = request.getSession();

            if (imageUrl != null) {
                UserDAO dao = new UserDAO(DBConnection.getConnection());
                boolean f = dao.addAnnouncement(title, subtitle, imageUrl);

                if (f) {
                    session.setAttribute("succMsg", "Announcement Live Now!");
                } else {
                    session.setAttribute("failedMsg", "Database Error!");
                }
            } else {
                session.setAttribute("failedMsg", "Image Upload Failed!");
            }

            response.sendRedirect("admin_dashboard.jsp");

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}