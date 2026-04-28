package com.college.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class HolidayDAO {
    private Connection conn;

    public HolidayDAO(Connection conn) {
        this.conn = conn;
    }

    public boolean addHoliday(String date) {
        boolean f = false;
        try {
            String sql = "INSERT INTO holidays(holiday_date) VALUES(?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, date);
            int i = ps.executeUpdate();
            if (i == 1) {
                f = true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return f;
    }

    public boolean removeHoliday(String date) {
        boolean f = false;
        try {
            String sql = "DELETE FROM holidays WHERE holiday_date=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, date);
            int i = ps.executeUpdate();
            if (i > 0) {
                f = true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return f;
    }

    public boolean isHoliday(String date) {
        boolean f = false;
        try {
            String sql = "SELECT * FROM holidays WHERE holiday_date=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, date);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                f = true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return f;
    }

    public List<String> getAllHolidays() {
        List<String> list = new ArrayList<>();
        try {
            String sql = "SELECT holiday_date FROM holidays";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(rs.getString("holiday_date"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}
