package com.college.servlet;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import com.college.utils.CloudinaryHelper;
import com.college.dao.DBConnection;
import com.college.dao.UserDAO;
import com.college.model.User;

@WebServlet("/UploadProfilePicServlet")
@MultipartConfig
public class UploadProfilePicServlet extends HttpServlet {
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Part filePart = req.getPart("profileImage");
        HttpSession session = req.getSession();
        User currentUser = (User) session.getAttribute("userObj");
        
        if (currentUser != null && filePart != null && filePart.getSize() > 0) {
            String imageUrl = CloudinaryHelper.uploadFile(filePart);
            if (imageUrl != null) {
                UserDAO dao = new UserDAO(DBConnection.getConnection());
                if (dao.updateProfilePic(currentUser.getId(), imageUrl)) {
                    currentUser.setProfilePic(imageUrl);
                    session.setAttribute("userObj", currentUser);
                }
            }
        }
        resp.sendRedirect("student_home.jsp?section=profile");
    }
}