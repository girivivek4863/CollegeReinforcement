package com.college.dao;

import com.college.model.Timetable;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class TimetableDAO {
    private Connection conn;

    public TimetableDAO(Connection conn) {
        this.conn = conn;
    }

    // 1. Admin: Add new timetable entry
    public boolean addTimetableEntry(Timetable t) {
        boolean f = false;
        try {
            String sql = "INSERT INTO timetable(day_of_week, start_time, subject_name, location) VALUES(?,?,?,?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, t.getDayOfWeek());
            ps.setString(2, t.getStartTime());
            ps.setString(3, t.getSubjectName());
            ps.setString(4, t.getLocation());
            
            int i = ps.executeUpdate();
            if (i == 1) { f = true; }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return f;
    }

    // 2. Admin: Get all entries to show in admin panel
    public List<Timetable> getAllTimetableEntries() {
        List<Timetable> list = new ArrayList<>();
        try {
            String sql = "SELECT * FROM timetable ORDER BY FIELD(day_of_week, 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'), start_time ASC";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Timetable t = new Timetable(
                    rs.getInt("id"),
                    rs.getString("day_of_week"),
                    rs.getString("start_time"),
                    rs.getString("subject_name"),
                    rs.getString("location")
                );
                list.add(t);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 3. Student: Get entries strictly for today
    public List<Timetable> getTimetableByDay(String day) {
        List<Timetable> list = new ArrayList<>();
        try {
            String sql = "SELECT * FROM timetable WHERE day_of_week = ? ORDER BY start_time ASC";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, day);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Timetable t = new Timetable(
                    rs.getInt("id"),
                    rs.getString("day_of_week"),
                    rs.getString("start_time"),
                    rs.getString("subject_name"),
                    rs.getString("location")
                );
                list.add(t);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 4. Admin: Delete entry
    public boolean deleteTimetableEntry(int id) {
        boolean f = false;
        try {
            String sql = "DELETE FROM timetable WHERE id=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            int i = ps.executeUpdate();
            if (i == 1) { f = true; }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return f;
    }
}