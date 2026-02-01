package com.college.servlet;

import java.io.IOException;
import com.college.dao.DBConnection;
import com.college.dao.UserDAO;
import com.college.model.Announcement;
import com.college.utils.CloudinaryHelper;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

@WebServlet("/UpdateAnnouncementServlet")
@MultipartConfig
public class UpdateAnnouncementServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        try {
            // Form se data nikalo
            int id = Integer.parseInt(request.getParameter("id"));
            String title = request.getParameter("title");
            String subtitle = request.getParameter("subtitle");
            String oldImage = request.getParameter("old_image"); // Hidden field se aayega
            
            Part part = request.getPart("image"); // Nayi image (agar select ki hai)
            String imageName = oldImage; // Default maan lo purani hi hai

            // Check karo agar nayi photo upload hui hai
            if (part != null && part.getSize() > 0) {
                // Nayi photo Cloudinary pe daalo
                String uploadedUrl = CloudinaryHelper.uploadFile(part);
                if (uploadedUrl != null) {
                    imageName = uploadedUrl;
                }
            }

            // Object banao
            Announcement a = new Announcement();
            a.setId(id);
            a.setTitle(title);
            a.setSubtitle(subtitle);
            a.setImageName(imageName);

            // DAO call karo
            UserDAO dao = new UserDAO(DBConnection.getConnection());
            boolean f = dao.updateAnnouncement(a);

            HttpSession session = request.getSession();
            if (f) {
                session.setAttribute("succMsg", "Announcement Updated Successfully");
            } else {
                session.setAttribute("failedMsg", "Something went wrong on server");
            }
            response.sendRedirect("admin_dashboard.jsp");

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}