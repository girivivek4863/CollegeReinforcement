package com.college.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import com.college.model.Announcement;

public class AnnouncementDAO {
    private Connection conn;

    public AnnouncementDAO(Connection conn) {
        this.conn = conn;
    }

    public List<Announcement> getAllAnnouncements() {
        List<Announcement> list = new ArrayList<>();
        try {
            String sql = "SELECT * FROM announcements ORDER BY id DESC"; // Table name check karlena
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                Announcement ann = new Announcement();
                ann.setId(rs.getInt("id"));
                ann.setTitle(rs.getString("title"));
                // Model ke hisab se subtitle set kar rahe hain
                ann.setSubtitle(rs.getString("subtitle")); 
                // Model ke hisab se imageName set kar rahe hain
                ann.setImageName(rs.getString("image_name")); 
                list.add(ann);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}