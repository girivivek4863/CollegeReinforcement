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

        } catch (Exception e) {
            e.printStackTrace();
        }
        return conn;
    }
}