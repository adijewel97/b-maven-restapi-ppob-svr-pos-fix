package com.example.socketserver;

import java.io.*;
import java.net.*;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.SQLException;
import java.sql.Types;
import java.util.logging.Logger;

import com.example.utils.ConfigReader;
import com.example.utils.DBUtil;
import com.example.utils.LoggerUtil;

public class SocketServer1 {
    private int port; // Port untuk server
    
    // Mendapatkan logger dari LoggerUtil
    private static final Logger logger = LoggerUtil.getLogger(SocketServer.class);

    // Konstruktor
    public SocketServer1(int port) {
        this.port = port;
    }

    // Memulai server
    public void startServer() {
        try (ServerSocket serverSocket = new ServerSocket()) {
            // Bind server ke 127.0.0.1 (loopback address)
            String ipAddress = ConfigReader.getIp();
            serverSocket.bind(new InetSocketAddress(ipAddress, port));
            logger.info(" - Server socket berjalan di " + ipAddress + ":" + port);

            while (true) {
                Socket clientSocket = serverSocket.accept();
                logger.info(" - Client terhubung: " + clientSocket.getInetAddress());

                // Tangani client di thread baru
                new Thread(() -> handleClient(clientSocket)).start();
            }
        } catch (Exception e) {
            logger.severe(" - Error saat memulai server: " + e.getMessage());
        }
    }

    // Menangani koneksi client
    private void handleClient(Socket clientSocket) {
        try (BufferedReader in = new BufferedReader(new InputStreamReader(clientSocket.getInputStream()));
             PrintWriter out = new PrintWriter(clientSocket.getOutputStream(), true)) {

            logger.info(" - Menunggu pesan dari client...");
            StringBuilder clientMessage = new StringBuilder();

            // Baca data hingga baris kosong atau akhir stream
            int ch;
            while ((ch = in.read()) != -1) {
                char currentChar = (char) ch;
                clientMessage.append(currentChar);
                // logger.info(" - Karakter diterima: " + currentChar);

                // Hentikan jika karakter EOF (ASCII 255) diterima
                if (currentChar == 255) {
                    break;
                }
            }

            // Proses pesan yang diterima
            String message = clientMessage.toString().trim();
            logger.info(" - Pesan lengkap diterima: " + message);
            
            // Dapatkan IP Client dari koneksi yang sedang berlangsung
            String IpClient = clientSocket.getInetAddress().getHostAddress();
            logger.info(" - IP Client yang terkoneksi: " + IpClient);

            // Logika untuk pesan yang dimulai dengan MTI = "2800"
            if (message.startsWith("2800")) {
                // String response = "28100010000003010000202412161353290000001007008CA01";
                logger.info(" - Inquery Parsing 2800 : " + ParsingNetman_28.ReguestClientParsing_2800(message));
                String response = callOracleFunction_2800(message, IpClient);
                response += (char) 255;
                logger.info(" - IpClient: " + IpClient);
                logger.info(" - Mengirim respons ke client 2810: " + response);
                logger.info(" - Respons Parsing 2810 : " + (ParsingNetman_28.ResponServerParsing_2810(response)));
                out.print(response);
                out.flush();
            } else if (message.startsWith("2100")) {
                // String response = "210040300041000100000511504000000000001202501080113106017070080061023008CA011122112005828000";
                String response = callOracleFunction_2100(message, IpClient);
                response += (char) 255;
                logger.info(" - IpClient: " + IpClient);
                logger.info(" - Mengirim respons ke client 2110: " + response);
                out.print(response);
                out.flush();
            } else if (message.startsWith("2200")) {
                // String response = "2200503000410001000405115043600000000866000000000000001202501091610126017070080061267008CA011122112005828012PENYAMBUNGAN BARU        2016041202022222            UMAR ABDI                9B990B3B680C48F0B6E6586427094104CD5AE684AD124DBE9CAA8F1F0444444411221                                   123            200000000086600000200000000086600000200000000000220101200000000000000000";
                String response = callOracleFunction_2200(message, IpClient);
                response += (char) 255;
                logger.info(" - IpClient: " + IpClient);
                logger.info(" - Mengirim respons ke client 2110: " + response);
                out.print(response);
                out.flush();
            } else if  ( (message.startsWith("2400")) || (message.startsWith("2401")) )  {
                // String response = "2200503000410001000405115043600000000866000000000000001202501091610126017070080061267008CA011122112005828012PENYAMBUNGAN BARU        2016041202022222            UMAR ABDI                9B990B3B680C48F0B6E6586427094104CD5AE684AD124DBE9CAA8F1F0444444411221                                   123            200000000086600000200000000086600000200000000000220101200000000000000000";
                String response = callOracleFunction_2400(message, IpClient);
                response += (char) 255;
                logger.info(" - IpClient: " + IpClient);
                logger.info(" - Mengirim respons ke client 2410/2411: " + response);
                out.print(response);
                out.flush();
            } else {
                out.print(message);
                out.flush();
                logger.warning(" - Pesan tidak valid: " + message);
            }

        } catch (Exception e) {
            logger.severe(" - Error saat menangani client: " + e.getMessage());
        } finally {
            try {
                clientSocket.close();
            } catch (Exception e) {
                logger.severe(" - Error saat menutup koneksi client: " + e.getMessage());
            }
        }
    }

    // 1) Netmant : 2800 
    public static String callOracleFunction_2800(String input, String ipclient) {
        String result = null;
        String sql = "{ ? = call USERADISPPOBNTL.F2800_NTL_INQUERY(?,?) }";

        try (Connection conn = DBUtil.getConnection();
             CallableStatement stmt = conn.prepareCall(sql)) {

            stmt.registerOutParameter(1, Types.VARCHAR);
            stmt.setString(2, input);
            stmt.setString(3, ipclient);
            stmt.execute();

            logger.info("ipclient: " + ipclient);
            result = stmt.getString(1);
        } catch (SQLException e) {
            logger.severe("Database error: " + e.getMessage());
            e.printStackTrace();
        }
        return result;
    }

    // 2) Inquery : 2100 
    public static String callOracleFunction_2100(String input, String ipclient) {
        String result = null;
        String sql = "{ ? = call USERADISPPOBNTL.F2100_NTL_INQUERY(?,?) }";

        try (Connection conn = DBUtil.getConnection();
             CallableStatement stmt = conn.prepareCall(sql)) {

            stmt.registerOutParameter(1, Types.VARCHAR);
            stmt.setString(2, input);
            stmt.setString(3, ipclient);
            stmt.execute();

            logger.info("ipclient: " + ipclient);
            result = stmt.getString(1);
        } catch (SQLException e) {
            logger.severe("Database error: " + e.getMessage());
            e.printStackTrace();
        }
        return result;
    }

    // 3) PAYMENT : 2200 
    public static String callOracleFunction_2200(String input, String ipclient) {
        String result = null;
        String sql = "{ ? = call USERADISPPOBNTL.F2200_NTL_PAYMENT(?,?) }";

        try (Connection conn = DBUtil.getConnection();
             CallableStatement stmt = conn.prepareCall(sql)) {

            stmt.registerOutParameter(1, Types.VARCHAR);
            stmt.setString(2, input);
            stmt.setString(3, ipclient);
            stmt.execute();

            logger.info("ipclient: " + ipclient);
            result = stmt.getString(1);
        } catch (SQLException e) {
            logger.severe("Database error: " + e.getMessage());
            e.printStackTrace();
        }
        return result;
    }

    // 3) PAYMENT : 2400/2401 Reversal/ReveatReversal 
    public static String callOracleFunction_2400(String input, String ipclient) {
        String result = null;
        String sql = "{ ? = call USERADISPPOBNTL.F2400_NTL_REVERSAL(?,?) }";

        try (Connection conn = DBUtil.getConnection();
             CallableStatement stmt = conn.prepareCall(sql)) {

            stmt.registerOutParameter(1, Types.VARCHAR);
            stmt.setString(2, input);
            stmt.setString(3, ipclient);
            stmt.execute();

            logger.info("ipclient: " + ipclient);
            result = stmt.getString(1);
        } catch (SQLException e) {
            logger.severe("Database error: " + e.getMessage());
            e.printStackTrace();
        }
        return result;
    }

    public static void main(String[] args) {
        int port = ConfigReader.getPort(); // Ambil port dari konfigurasi
        SocketServer server = new SocketServer(port);
        server.startServer();
    }
}
