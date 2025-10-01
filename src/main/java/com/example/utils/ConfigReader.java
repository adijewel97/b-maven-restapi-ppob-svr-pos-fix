package com.example.utils;

import java.io.FileInputStream;
import java.io.IOException;
import java.util.Properties;

public class ConfigReader {
    private static Properties properties;

    static {
        properties = new Properties();
        try (FileInputStream fis = new FileInputStream("src/main/resources/setting.properties")) {
            properties.load(fis);
        } catch (IOException e) {
            throw new RuntimeException("Gagal membaca file konfigurasi: " + e.getMessage(), e);
        }
    }

    public static String getIp() {
        return properties.getProperty("server.ip", "127.0.0.1"); // Default ke 127.0.0.1 jika tidak ditemukan
    }

    public static int getPort() {
        return Integer.parseInt(properties.getProperty("server.port", "55101")); // Default ke 12345 jika tidak ditemukan
    }
}
