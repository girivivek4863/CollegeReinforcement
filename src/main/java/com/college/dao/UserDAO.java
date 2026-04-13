package com.college.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.college.model.Announcement;
import com.college.model.User;

public class UserDAO {
    
    private Connection conn;

    public UserDAO(Connection conn) {
        this.conn = conn;
    }

    // 1. Register User
    public boolean registerUser(User user) {
        boolean f = false;
        try {
            String sql = "INSERT INTO users(full_name, email, username, mobile_no, password, role, roll_number, course, year, id_card_image, account_status) VALUES(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
            
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, user.getFullName());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getUsername());
            ps.setString(4, user.getMobileNo());
            ps.setString(5, user.getPassword());
            ps.setString(6, "STUDENT");
            ps.setString(7, user.getRollNumber());
            ps.setString(8, user.getCourse());
            ps.setInt(9, user.getYear());
            ps.setString(10, user.getIdCardImage());
            ps.setString(11, "PENDING");

            int i = ps.executeUpdate();
            if (i == 1) {
                f = true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return f;
    }

    // 2. Login User
    public User loginUser(String emailOrUser, String password) {
        User user = null;
        try {
            String sql = "SELECT * FROM users WHERE (email=? OR username=?) AND password=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, emailOrUser);
            ps.setString(2, emailOrUser);
            ps.setString(3, password);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                user = new User();
                user.setId(rs.getInt("id"));
                user.setFullName(rs.getString("full_name"));
                user.setEmail(rs.getString("email"));
                user.setUsername(rs.getString("username"));
                user.setMobileNo(rs.getString("mobile_no"));
                user.setPassword(rs.getString("password"));
                user.setRole(rs.getString("role"));
                user.setRollNumber(rs.getString("roll_number"));
                user.setCourse(rs.getString("course"));
                user.setYear(rs.getInt("year"));
                user.setAccountStatus(rs.getString("account_status"));
                user.setProfilePic(rs.getString("profile_pic"));
                user.setSection(rs.getString("section"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return user;
    }
    
    
	 // --- NAYE METHODS ADD KAR ---
	
	 // 2. User ka Section update karne ke liye (One-time)
	 public boolean updateUserSection(int userId, String section) {
	     boolean f = false;
	     try {
	         String sql = "UPDATE users SET section=? WHERE id=?";
	         PreparedStatement ps = conn.prepareStatement(sql);
	         ps.setString(1, section);
	         ps.setInt(2, userId);
	         if (ps.executeUpdate() == 1) f = true;
	     } catch (Exception e) { e.printStackTrace(); }
	     return f;
	 }
	
	 // 3. Profile details update karne ke liye (Username, Email, Mobile)
	 public boolean updateProfileDetails(int userId, String username, String email, String mobileNo) {
	     boolean f = false;
	     try {
	         String sql = "UPDATE users SET username=?, email=?, mobile_no=? WHERE id=?";
	         PreparedStatement ps = conn.prepareStatement(sql);
	         ps.setString(1, username);
	         ps.setString(2, email);
	         ps.setString(3, mobileNo);
	         ps.setInt(4, userId);
	         if (ps.executeUpdate() == 1) f = true;
	     } catch (Exception e) { e.printStackTrace(); }
	     return f;
	 }
	
	 // 4. Profile Picture Update
	 public boolean updateProfilePic(int userId, String picUrl) {
	     boolean f = false;
	     try {
	         String sql = "UPDATE users SET profile_pic=? WHERE id=?";
	         PreparedStatement ps = conn.prepareStatement(sql);
	         ps.setString(1, picUrl);
	         ps.setInt(2, userId);
	         if (ps.executeUpdate() == 1) f = true;
	     } catch (Exception e) { e.printStackTrace(); }
	     return f;
	 }

    // 3. Get Announcements (For Registration Page Slider)
    public List<Map<String, String>> getAnnouncements() {
        List<Map<String, String>> list = new ArrayList<>();
        try {
            String sql = "SELECT * FROM announcements ORDER BY id DESC";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            
            while(rs.next()) {
                Map<String, String> map = new HashMap<>();
                map.put("title", rs.getString("title"));
                map.put("subtitle", rs.getString("subtitle"));
                map.put("image_name", rs.getString("image_name")); 
                list.add(map);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
    
    // 4. Get Pending Users
    public List<Map<String, String>> getPendingUsers() {
        List<Map<String, String>> list = new ArrayList<>();
        try {
            String sql = "SELECT * FROM users WHERE UPPER(account_status) = 'PENDING'";
            
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Map<String, String> map = new HashMap<>();
                map.put("id", String.valueOf(rs.getInt("id")));
                map.put("full_name", rs.getString("full_name"));
                map.put("email", rs.getString("email"));
                map.put("course", rs.getString("course"));
                map.put("year", String.valueOf(rs.getInt("year"))); 
                map.put("mobile_no", rs.getString("mobile_no"));
                map.put("roll_number", rs.getString("roll_number"));
                map.put("username", rs.getString("username"));
                map.put("id_card", rs.getString("id_card_image"));
                
                list.add(map);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 5. Get Active/Approved Users
    public List<Map<String, String>> getActiveUsers() {
        List<Map<String, String>> list = new ArrayList<>();
        try {
        	String sql = "SELECT * FROM users WHERE UPPER(account_status) = 'ACTIVE' OR UPPER(account_status) = 'APPROVED'";
            
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Map<String, String> map = new HashMap<>();
                map.put("id", String.valueOf(rs.getInt("id")));
                map.put("full_name", rs.getString("full_name"));
                map.put("email", rs.getString("email"));
                map.put("course", rs.getString("course"));
                map.put("year", String.valueOf(rs.getInt("year"))); 
                map.put("mobile_no", rs.getString("mobile_no"));
                map.put("roll_number", rs.getString("roll_number"));
                map.put("username", rs.getString("username"));
                map.put("id_card", rs.getString("id_card_image"));
                
                list.add(map);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 6. Get Rejected Users
    public List<Map<String, String>> getRejectedUsers() {
        List<Map<String, String>> list = new ArrayList<>();
        try {
            String sql = "SELECT * FROM users WHERE UPPER(account_status) = 'REJECTED'";
            
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Map<String, String> map = new HashMap<>();
                map.put("id", String.valueOf(rs.getInt("id")));
                map.put("full_name", rs.getString("full_name"));
                map.put("email", rs.getString("email"));
                map.put("course", rs.getString("course"));
                map.put("year", String.valueOf(rs.getInt("year"))); 
                map.put("mobile_no", rs.getString("mobile_no"));
                map.put("roll_number", rs.getString("roll_number"));
                map.put("username", rs.getString("username"));
                map.put("id_card", rs.getString("id_card_image"));
                
                list.add(map);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // User ka status update karne ke liye (Approve/Reject)
    public boolean updateUserStatus(int id, String status) {
        boolean f = false;
        try {
            String query = "UPDATE users SET account_status=? WHERE id=?"; 
            
            PreparedStatement ps = this.conn.prepareStatement(query);
            ps.setString(1, status.toUpperCase()); // Hamesha upper case mein set karega (ACTIVE/REJECTED)
            ps.setInt(2, id);
            
            int i = ps.executeUpdate();
            if (i == 1) {
                f = true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return f;
    }

    // User ka Email nikaalne ke liye
    public String getUserEmailById(int id) {
        String email = null;
        try {
            String query = "SELECT email FROM users WHERE id=?";
            PreparedStatement ps = this.conn.prepareStatement(query);
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if(rs.next()){
                email = rs.getString("email");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return email;
    }
    
    // Add Announcement
    public boolean addAnnouncement(String title, String subtitle, String imageUrl) {
        boolean f = false;
        try {
            String sql = "INSERT INTO announcements(title, subtitle, image_name) VALUES(?,?,?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, title);
            ps.setString(2, subtitle);
            ps.setString(3, imageUrl);
            
            int i = ps.executeUpdate();
            if (i == 1) f = true;
        } catch (Exception e) { e.printStackTrace(); }
        return f;
    }

    // Get All Announcements (List dikhane ke liye)
    public List<Announcement> getAllAnnouncements() {
        List<Announcement> list = new ArrayList<>();
        Announcement a = null;
        try {
            String sql = "SELECT * FROM announcements ORDER BY id DESC";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                a = new Announcement();
                a.setId(rs.getInt("id"));
                a.setTitle(rs.getString("title"));
                a.setSubtitle(rs.getString("subtitle"));
                a.setImageName(rs.getString("image_name")); 
                list.add(a);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    // Delete Announcement
    public boolean deleteAnnouncement(int id) {
        boolean f = false;
        try {
            String sql = "DELETE FROM announcements WHERE id=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            
            int i = ps.executeUpdate();
            if (i == 1) f = true;
        } catch (Exception e) { e.printStackTrace(); }
        return f;
    }
    
    // Update Announcement
    public boolean updateAnnouncement(Announcement a) {
        boolean f = false;
        try {
            String sql = "UPDATE announcements SET title=?, subtitle=?, image_name=? WHERE id=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, a.getTitle());
            ps.setString(2, a.getSubtitle());
            ps.setString(3, a.getImageName());
            ps.setInt(4, a.getId());
            
            int i = ps.executeUpdate();
            if (i == 1) f = true;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return f;
    }
    
}