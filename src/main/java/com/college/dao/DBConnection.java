package com.college.dao;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBConnection {
    private static Connection conn;

    // Yahan maine naam wapas 'getConnection' kar diya hai taaki baaki errors hat jayein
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

            // Local Fallback (Jab laptop par chalaye)
            if (dbUrl == null) {
                dbUrl = "jdbc:mysql://gateway01.ap-southeast-1.prod.aws.tidbcloud.com:4000/college_reinforcement?sslMode=VERIFY_IDENTITY&tls=true";
                dbUser = "Tera_TiDB_Username"; // Apna TiDB username daal
                dbPassword = "Tera_TiDB_Password"; // Apna TiDB password daal
            }

            conn = DriverManager.getConnection(dbUrl, dbUser, dbPassword);

        } catch (Exception e) {
            e.printStackTrace();
        }
        return conn;
    }
}