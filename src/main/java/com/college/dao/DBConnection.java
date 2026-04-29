package com.college.dao;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBConnection {
    private static Connection conn;

    
    public static Connection getConnection() {
        try {
            if (conn != null && !conn.isClosed()) {
                return conn;
            }

            Class.forName("com.mysql.cj.jdbc.Driver");

            // Environment Variables for Render
            String dbUrl = System.getenv("DB_URL");
            String dbUser = System.getenv("DB_USER");
            String dbPassword = System.getenv("DB_PASSWORD");

            //For Local Hosting
            if (dbUrl == null) {
                //dbUrl = "jdbc:mysql://gateway01.ap-southeast-1.prod.aws.tidbcloud.com:4000/college_reinforcement?sslMode=VERIFY_IDENTITY&tls=true";
            	dbUrl = "jdbc:mysql://gateway01.ap-southeast-1.prod.aws.tidbcloud.com:4000/college_reinforcement?sslMode=VERIFY_IDENTITY&autoReconnect=true";
            	dbUser = "3eMLvrt7NMcr7hs.root"; // 
                dbPassword = "F9US0EffLzMvzPU1"; // 
            }

            conn = DriverManager.getConnection(dbUrl, dbUser, dbPassword);

            try {
                java.sql.Statement stmt = conn.createStatement();
                String createRemindersTable = "CREATE TABLE IF NOT EXISTS reminders (" +
                        "id INT AUTO_INCREMENT PRIMARY KEY," +
                        "title VARCHAR(255) NOT NULL," +
                        "deadline VARCHAR(100)," +
                        "type VARCHAR(50)," + 
                        "user_email VARCHAR(100)," +
                        "course VARCHAR(50)," +
                        "year VARCHAR(50)," +
                        "section VARCHAR(50)" +
                        ")";
                stmt.execute(createRemindersTable);

                String createStatusTable = "CREATE TABLE IF NOT EXISTS reminder_status (" +
                        "id INT AUTO_INCREMENT PRIMARY KEY," +
                        "reminder_id INT," +
                        "user_email VARCHAR(100)," +
                        "status VARCHAR(50)" + 
                        ")";
                stmt.execute(createStatusTable);
            } catch (Exception e) {}

        } catch (Exception e) {
            e.printStackTrace();
        }
        return conn;
    }
}