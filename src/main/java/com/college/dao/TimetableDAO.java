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

    // 1. Admin: Add new timetable entry (UPDATED)
    public boolean addTimetableEntry(Timetable t) {
        boolean f = false;
        try {
            String sql = "INSERT INTO timetable(day_of_week, start_time, end_time, subject_name, professor_name, location, course, year, section) VALUES(?,?,?,?,?,?,?,?,?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, t.getDayOfWeek());
            ps.setString(2, t.getStartTime());
            ps.setString(3, t.getEndTime());
            ps.setString(4, t.getSubjectName());
            ps.setString(5, t.getProfessorName());
            ps.setString(6, t.getLocation());
            ps.setString(7, t.getCourse());
            ps.setString(8, t.getYear());
            ps.setString(9, t.getSection());
            
            int i = ps.executeUpdate();
            if (i == 1) { f = true; }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return f;
    }

    // 2. Admin: Get entries by exact batch filter (NEW)
    public List<Timetable> getTimetableByFilter(String course, String year, String section) {
        List<Timetable> list = new ArrayList<>();
        try {
            String sql = "SELECT * FROM timetable WHERE course=? AND year=? AND section=? ORDER BY FIELD(day_of_week, 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'), STR_TO_DATE(start_time, '%h:%i %p') ASC";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, course);
            ps.setString(2, year);
            ps.setString(3, section);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Timetable t = new Timetable(
                    rs.getInt("id"),
                    rs.getString("day_of_week"),
                    rs.getString("start_time"),
                    rs.getString("end_time"),
                    rs.getString("subject_name"),
                    rs.getString("professor_name"),
                    rs.getString("location"),
                    rs.getString("course"),
                    rs.getString("year"),
                    rs.getString("section")
                );
                list.add(t);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 3. Student: Get entries strictly for today and their specific batch (UPDATED)
    public List<Timetable> getTimetableByDayAndBatch(String day, String course, String year, String section) {
        List<Timetable> list = new ArrayList<>();
        try {
            String sql = "SELECT * FROM timetable WHERE day_of_week = ? AND course = ? AND year = ? AND section = ? ORDER BY STR_TO_DATE(start_time, '%h:%i %p') ASC";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, day);
            ps.setString(2, course);
            ps.setString(3, year);
            ps.setString(4, section);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Timetable t = new Timetable(
                    rs.getInt("id"),
                    rs.getString("day_of_week"),
                    rs.getString("start_time"),
                    rs.getString("end_time"),
                    rs.getString("subject_name"),
                    rs.getString("professor_name"),
                    rs.getString("location"),
                    rs.getString("course"),
                    rs.getString("year"),
                    rs.getString("section")
                );
                list.add(t);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 4. Admin: Delete entry (REMAINS SAME, ID IS PRIMARY KEY)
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