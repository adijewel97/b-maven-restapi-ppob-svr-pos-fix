package com.example.utils;

import java.io.InputStream;
import java.util.Properties;
import java.util.logging.Logger;
import java.sql.Connection;
import java.sql.DriverManager;

public class DBUtil {
    private static final Logger logger = Logger.getLogger(DBUtil.class.getName());
    
    public static Connection getConnection() {
        Connection connection = null;
        try {
            Properties props = new Properties();
            InputStream input = DBUtil.class.getClassLoader().getResourceAsStream("db.properties");
            if (input == null) {
                throw new RuntimeException("File db.properties tidak ditemukan!");
            }
            props.load(input);

            String url = props.getProperty("db.url");
            String username = props.getProperty("db.username");
            String password = props.getProperty("db.password");

            // Load Oracle JDBC driver
            Class.forName("oracle.jdbc.OracleDriver");

            // Buat koneksi baru ke database
            connection = DriverManager.getConnection(url, username, password);

        } catch (Exception e) {
            logger.severe("Gagal membuat koneksi ke database: " + e.getMessage());
            throw new RuntimeException("Gagal membuat koneksi ke database!", e);
        }
        return connection;
    }

    // Metode main untuk testing koneksi
    public static void main(String[] args) {
        try (Connection testConn = DBUtil.getConnection()) {
            if (testConn != null) {
                System.out.println("Koneksi ke database berhasil!");
            } else {
                System.out.println("Koneksi ke database gagal!");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
