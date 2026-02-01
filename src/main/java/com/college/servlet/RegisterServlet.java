package com.college.servlet;

import java.io.IOException;
import com.college.dao.DBConnection;
import com.college.dao.UserDAO;
import com.college.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

@WebServlet("/RegisterServlet")
@MultipartConfig
public class RegisterServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        try {
            // 1. Form se data nikalo (Added username & mobileNo)
            String fullName = request.getParameter("fullName");
            String email = request.getParameter("email");
            String username = request.getParameter("username"); // NEW
            String mobileNo = request.getParameter("mobileNo"); // NEW
            String password = request.getParameter("password");
            String rollNumber = request.getParameter("rollNumber");
            String course = request.getParameter("course");
            int year = Integer.parseInt(request.getParameter("year"));

         // --- NEW CLOUDINARY LOGIC START ---

            // 1. Photo nikal kar Cloudinary par bhejo
            Part part = request.getPart("idCard");
            String idCardUrl = com.college.utils.CloudinaryHelper.uploadImage(part);

            // Agar upload fail ho gaya toh user ko wapas bhejo
            if(idCardUrl == null) {
                request.getSession().setAttribute("errorMsg", "Image Upload Failed! Please try again.");
                response.sendRedirect("register.jsp");
                return;
            }

            // 2. User Object Banao (Setters use kar rahe hain taaki galti na ho)
            // Note: Make sure tumhari User class mein ye setters maujood hon
            com.college.model.User user = new com.college.model.User();
            user.setFullName(fullName);
            user.setEmail(email);
            user.setUsername(username);
            user.setMobileNo(mobileNo);
            user.setPassword(password);
            user.setRollNumber(rollNumber);
            user.setCourse(course);
            user.setYear(year); // Int ko String mein convert kar diya safety ke liye
            user.setStatus("pending"); // Default pending rahega
            
            // SABSE IMPORTANT: Ab filename nahi, balki Cloudinary ka Link set hoga
            user.setIdCardImage(idCardUrl);

            // --- NEW CLOUDINARY LOGIC END ---
            
            // 4. Database mein save karo
            UserDAO dao = new UserDAO(DBConnection.getConnection());
            
            // Check kar rahe hain ki Username pehle se toh nahi hai? (Optional Logic hum DAO mein handle karenge)
            boolean f = dao.registerUser(user);

            HttpSession session = request.getSession();
            
            if (f) {
                session.setAttribute("succMsg", "Registration Successful! Please Login.");
                response.sendRedirect("register.jsp");
            } else {
                session.setAttribute("errorMsg", "Something went wrong! Email or Username might already exist.");
                response.sendRedirect("register.jsp");
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}