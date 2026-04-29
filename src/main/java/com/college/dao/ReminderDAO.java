package com.college.dao;

import com.college.model.Reminder;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class ReminderDAO {
    private Connection conn;

    public ReminderDAO(Connection conn) {
        this.conn = conn;
    }

    public boolean addPersonalReminder(Reminder r) {
        boolean f = false;
        try {
            String sql = "INSERT INTO reminders(title, deadline, type, user_email) VALUES(?,?,?,?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, r.getTitle());
            ps.setString(2, r.getDeadline());
            ps.setString(3, "PERSONAL");
            ps.setString(4, r.getUserEmail());
            int i = ps.executeUpdate();
            if (i == 1) { f = true; }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return f;
    }

    public boolean addAdminReminder(Reminder r) {
        boolean f = false;
        try {
            String sql = "INSERT INTO reminders(title, deadline, type, course, year, section) VALUES(?,?,?,?,?,?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, r.getTitle());
            ps.setString(2, r.getDeadline());
            ps.setString(3, "ADMIN");
            ps.setString(4, r.getCourse());
            ps.setString(5, r.getYear());
            ps.setString(6, r.getSection());
            int i = ps.executeUpdate();
            if (i == 1) { f = true; }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return f;
    }

    public List<Reminder> getRemindersForUser(String email, String course, String year, String section) {
        List<Reminder> list = new ArrayList<>();
        try {
            // Get personal + applicable admin reminders
            // Exclude deleted ones
            String sql = "SELECT r.*, s.status FROM reminders r " +
                         "LEFT JOIN reminder_status s ON r.id = s.reminder_id AND s.user_email = ? " +
                         "WHERE (r.type = 'PERSONAL' AND r.user_email = ?) OR " +
                         "(r.type = 'ADMIN' AND " +
                         "(r.course = 'All' OR r.course = ? OR r.course IS NULL OR r.course = '') AND " +
                         "(r.year = 'All' OR r.year = ? OR r.year IS NULL OR r.year = '') AND " +
                         "(r.section = 'All' OR r.section = ? OR r.section IS NULL OR r.section = ''))";
                         
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, email);
            ps.setString(2, email);
            ps.setString(3, course);
            ps.setString(4, year);
            ps.setString(5, section);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                String status = rs.getString("status");
                if ("DELETED".equals(status)) {
                    continue; // Skip deleted
                }
                Reminder r = new Reminder(
                    rs.getInt("id"),
                    rs.getString("title"),
                    rs.getString("deadline"),
                    rs.getString("type"),
                    rs.getString("user_email"),
                    rs.getString("course"),
                    rs.getString("year"),
                    rs.getString("section")
                );
                r.setStatus(status == null ? "PENDING" : status);
                list.add(r);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean markAsCompleted(int id, String email) {
        return updateStatus(id, email, "COMPLETED");
    }

    public boolean markAsDeleted(int id, String email) {
        return updateStatus(id, email, "DELETED");
    }

    public boolean markAsPending(int id, String email) {
        boolean f = false;
        try {
            String sql = "DELETE FROM reminder_status WHERE reminder_id=? AND user_email=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            ps.setString(2, email);
            int i = ps.executeUpdate();
            if (i > 0) { f = true; }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return f;
    }

    private boolean updateStatus(int id, String email, String status) {
        boolean f = false;
        try {
            // check if exists
            String checkSql = "SELECT * FROM reminder_status WHERE reminder_id=? AND user_email=?";
            PreparedStatement checkPs = conn.prepareStatement(checkSql);
            checkPs.setInt(1, id);
            checkPs.setString(2, email);
            ResultSet rs = checkPs.executeQuery();
            if (rs.next()) {
                String updateSql = "UPDATE reminder_status SET status=? WHERE reminder_id=? AND user_email=?";
                PreparedStatement ps = conn.prepareStatement(updateSql);
                ps.setString(1, status);
                ps.setInt(2, id);
                ps.setString(3, email);
                int i = ps.executeUpdate();
                if (i == 1) { f = true; }
            } else {
                String insertSql = "INSERT INTO reminder_status(reminder_id, user_email, status) VALUES(?,?,?)";
                PreparedStatement ps = conn.prepareStatement(insertSql);
                ps.setInt(1, id);
                ps.setString(2, email);
                ps.setString(3, status);
                int i = ps.executeUpdate();
                if (i == 1) { f = true; }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return f;
    }
}
