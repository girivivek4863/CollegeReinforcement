package com.college.dao;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBConnection {
    // Database ki location
	private static final String URL = "jdbc:mysql://gateway01.ap-southeast-1.prod.aws.tidbcloud.com:4000/college_reinforcement?sslMode=VERIFY_IDENTITY&useSSL=true";
	// Sahi Username (NM Capital hai)
	private static final String USER = "3eMLvrt7NMcr7hs.root";
    
    // 🔴 IMPORTANT: Yahan apna MySQL password daal
    private static final String PASS = "F9US0EffLzMvzPU1"; 

    public static Connection getConnection() {
        Connection con = null;
        try {
            // Driver Load karna
            Class.forName("com.mysql.cj.jdbc.Driver");
            // Connection establish karna
            con = DriverManager.getConnection(URL, USER, PASS);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return con;
    }

    // 🧪 Test karne ke liye chota sa main method
    public static void main(String[] args) {
        Connection con = getConnection();
        if(con != null) {
            System.out.println("Bhai, Connection Successful! 🚀 Database jud gaya.");
        } else {
            System.out.println("Connection Failed ❌ Password check kar le.");
        }
    }
}