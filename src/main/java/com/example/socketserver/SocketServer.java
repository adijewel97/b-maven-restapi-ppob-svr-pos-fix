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

public class SocketServer {
    private int port; // Port untuk server
    
    // Mendapatkan logger dari LoggerUtil
    private static final Logger logger = LoggerUtil.getLogger(SocketServer.class);

    // Konstruktor
    public SocketServer(int port) {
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
        try (
            BufferedReader in = new BufferedReader(new InputStreamReader(clientSocket.getInputStream()));
            PrintWriter out = new PrintWriter(clientSocket.getOutputStream(), true)
        ) {
            logger.info("[CLIENT] - Menunggu pesan dari client...");
    
            // Membaca data dari client
            StringBuilder clientMessage = new StringBuilder();
            int ch;
            while ((ch = in.read()) != -1) {
                char currentChar = (char) ch;
                clientMessage.append(currentChar);
    
                // Hentikan jika karakter EOF (ASCII 255) diterima
                if (currentChar == 255) {
                    break;
                }
            }
    
            // Konversi ke string & hapus karakter EOF jika ada
            String message = clientMessage.toString().trim().replace(String.valueOf((char) 255), "");
            
            // Dapatkan IP Client
            String ipClient = clientSocket.getInetAddress().getHostAddress();
            logger.info(String.format("[CLIENT] - IP Client: %s", ipClient));
    
            // Log pesan yang diterima
            logger.info(String.format("[REQUEST] - Pesan lengkap diterima:\n  %s", message));
    
            // Cek pesan berdasarkan MTI
            String response = "";
            boolean isValidMessage = true;
    
            if (message.startsWith("2800")) {
                String parsedRequest = ParsingNetman_28.ReguestClientParsing_2800(message);
                logger.info("[PARSING] - Inquery 2800:\n" + parsedRequest);
    
                response = callOracleFunction_2800(message, ipClient);
                response += (char) 255;
    
                logger.info(String.format("[RESPONSE] - Mengirim respons ke client 2810:\n  %s", response));    
                String parsedResponse = ParsingNetman_28.ResponServerParsing_2810(response);
                logger.info("[PARSING] - Respons 2810:\n" + parsedResponse);
            } else if (message.startsWith("2100")) {
                String parsedRequest = ParsingInquery_21.ReguestClientParsing_2100(message);
                logger.info("[PARSING] - Inquery 2100:\n" + parsedRequest);

                response = callOracleFunction_2100(message, ipClient);
                response += (char) 255;
    
                logger.info(String.format("[RESPONSE] - Mengirim respons ke client 2110:\n  %s", response));
                String parsedResponse = ParsingInquery_21.ResponServerParsing_2110(response);
                logger.info("[PARSING] - Respons 2110:\n" + parsedResponse);

            } else if (message.startsWith("2200")) {
                String parsedRequest = ParingPayment_22.ReguestClientParsing_2200(message);
                logger.info("[PARSING] - Inquery 2200:\n" + parsedRequest);
                
                response = callOracleFunction_2200(message, ipClient);
                response += (char) 255;
    
                logger.info(String.format("[RESPONSE] - Mengirim respons ke client 2210:\n  %s", response));
                String parsedResponse = ParingPayment_22.ReguestClientParsing_2200(response);
                logger.info("[PARSING] - Respons 2210:\n" + parsedResponse);
            } else if (message.startsWith("2400") || message.startsWith("2401")) {
                String parsedRequest = ParsingReversal_24.ReguestClientParsing_2400(message);
                logger.info("[PARSING] - Inquery 2400/2401:\n" + parsedRequest);
                
                response = callOracleFunction_2400(message, ipClient);
                response += (char) 255;
    
                logger.info(String.format("[RESPONSE] - Mengirim respons ke client 2410/2411:\n  %s", response));
                String parsedResponse = ParsingReversal_24.ResponServerParsing_2410(response);
                logger.info("[PARSING] - Respons 2410/2411:\n" + parsedResponse);
            } else {
                isValidMessage = false;
                logger.warning("[CLIENT] - Pesan tidak valid: " + message);
            }
    
            // Kirim respons jika pesan valid
            if (isValidMessage) {
                out.print(response);
                out.flush();
            }
    
        } catch (Exception e) {
            logger.severe("[CLIENT] - Error saat menangani client: " + e.getMessage());
        } finally {
            try {
                clientSocket.close();
            } catch (Exception e) {
                logger.severe("[CLIENT] - Error saat menutup koneksi client: " + e.getMessage());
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
