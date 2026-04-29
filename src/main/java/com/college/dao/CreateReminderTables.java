package com.college.dao;

import java.sql.Connection;
import java.sql.Statement;

public class CreateReminderTables {
    public static void main(String[] args) {
        try {
            Connection conn = DBConnection.getConnection();
            if (conn != null) {
                Statement stmt = conn.createStatement();
                
                String createRemindersTable = "CREATE TABLE IF NOT EXISTS reminders (" +
                        "id INT AUTO_INCREMENT PRIMARY KEY," +
                        "title VARCHAR(255) NOT NULL," +
                        "deadline VARCHAR(100)," +
                        "type VARCHAR(50)," + // 'PERSONAL', 'ADMIN'
                        "user_email VARCHAR(100)," +
                        "course VARCHAR(50)," +
                        "year VARCHAR(50)," +
                        "section VARCHAR(50)" +
                        ")";
                stmt.execute(createRemindersTable);
                System.out.println("Reminders table created.");

                String createStatusTable = "CREATE TABLE IF NOT EXISTS reminder_status (" +
                        "id INT AUTO_INCREMENT PRIMARY KEY," +
                        "reminder_id INT," +
                        "user_email VARCHAR(100)," +
                        "status VARCHAR(50)" + // 'COMPLETED', 'HIDDEN'
                        ")";
                stmt.execute(createStatusTable);
                System.out.println("Reminder status table created.");
                
                conn.close();
            } else {
                System.out.println("Failed to get DB connection.");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
