package com.example.socketserver;

import java.nio.charset.Charset;
import java.nio.charset.StandardCharsets;

import com.google.gson.GsonBuilder;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;

public class ParingPayment_22 {
    //-----------------------------------------------------------------
    // Parsing Request Client 2200
    //-----------------------------------------------------------------
    public static String ReguestClientParsing_2200(String inputMessage) {
        JsonArray jsonArray = new JsonArray();
        JsonObject parsedObject = new JsonObject();
    
        try {
            // Daftar nama field
            String[] fields = {
                                "mti", "bit_map",  "pan_len", "pan", "CurrISOCode", "CurrMinorUnit", "CurrValueAmount",
                                "switcher_tan", "dtl_trans", "merchant", "bank_len", "bank_id", "apd_Len",
                                "switcher_id", "register_num", "trans_code", "trans_name", "register_date",
                                "register_expiredate", "Subscriber_id", "Subscriber_name", "refnum_srv",
                                "refnum_switcher", "service_unit", "service_unitaddress", "service_unitphone",
                                "trans_amount_minorunit", "trans_amount", "servbill_minorunit", "servbill_value",
                                "servbill_ChargeAdminMinorUnit", "servbill_ChargeAdminValue", "apd2_Len",
                                "apd2_BillCompType", "apd2_BillCompMinorunit", "apd2_BillCompValue"
                              };
    
            // Panjang masing-masing field
            int[] fieldLengths = {
                                   4, 16, 2, 5, 3, 1, 12, 12, 14, 4, 2, 7, 3,
                                   7, 13, 3, 25, 8, 8, 12, 25, 32, 32, 5, 35,
                                   15, 1, 17, 1, 17, 1, 10, 3, 2, 1, 19
                              };
            int currentIndex = 0;
    
            // Parsing data awal
            for (int i = 0; i < fields.length; i++) {
                if (inputMessage.length() >= currentIndex + fieldLengths[i]) {
                    String value = inputMessage.substring(currentIndex, currentIndex + fieldLengths[i]);
                    parsedObject.addProperty(fields[i], value);
                    currentIndex += fieldLengths[i];
                } else {
                    parsedObject.addProperty(fields[i], "");
                    break;
                }
            }
    
            // Tambahkan objek yang telah diparsing ke JsonArray
            jsonArray.add(parsedObject);
    
        } catch (Exception e) {
            // Tangani error dengan menambahkan objek error ke JsonArray
            JsonObject errorObject = new JsonObject();
            errorObject.addProperty("status", "ERROR");
            errorObject.addProperty("message", "Terjadi kesalahan saat memproses inputMessage: " + e.getMessage());
            jsonArray.add(errorObject);
        }
    
        // Kembalikan JSON dalam bentuk String
        return new GsonBuilder().setPrettyPrinting().create().toJson(jsonArray);
    }
    
    //-----------------------------------------------------------------
    // Parsing respon server netman 2210
    //-----------------------------------------------------------------
    public static String ResponServerParsing_2210(String inputMessage) {
        JsonArray jsonArray = new JsonArray();
        JsonObject parsedObject = new JsonObject();
    
        try {
            // Daftar nama field
            String[] fields = {
                "mti", "bitMap", "pan_len", "pan", "CurrISOCode", "CurrMinorUnit", "CurrValueAmount", "switcher_tan", "dtl_trans",
                "date_settlement", "merchant", "bank_len", "bank_id", "RC", "apd_Len", "switcher_id", "register_num", "trans_code", 
                "trans_name", "register_date", "register_expiredate", "Subscriber_id", "Subscriber_name", "refnum_srv", "refnum_switcher",
                "service_unit", "v_service_unitaddress", "v_service_unitphone", "trans_amount_minorunit", "trans_amount", "servbill_minorunit",
                "servbill_value", "servbill_ChargeAdminMinorUnit", "servbill_ChargeAdminValue", "apd2_Len", "apd2_BillCompType",
                "apd2_BillCompMinorunit", "apd2_BillCompValue", "info_text_len" // Hilangkan "info_text" dari daftar awal
            };
    
            // Panjang masing-masing field
            int[] fieldLengths = {
                4, 16, 2, 5, 3, 1, 12, 12, 14, 8, 4, 2, 7, 4, 3, 7, 13, 3, 25, 8,
                8, 12, 25, 32, 32, 5, 35, 15, 1, 17, 1, 17, 1, 10, 3, 2, 1, 17, 5
            };
    
            int currentIndex = 0;
            int infoTextLength = 0; // Untuk menyimpan panjang info_text
    
            // Parsing data awal
            for (int i = 0; i < fields.length; i++) {
                if (inputMessage.length() >= currentIndex + fieldLengths[i]) {
                    String value = inputMessage.substring(currentIndex, currentIndex + fieldLengths[i]);
                    parsedObject.addProperty(fields[i], value);
                    
                    // Jika field adalah "info_text_len", simpan panjangnya
                    if (fields[i].equals("info_text_len")) {
                        infoTextLength = Integer.parseInt(value.trim()); // Konversi ke integer
                    }
                    
                    currentIndex += fieldLengths[i];
                } else {
                    parsedObject.addProperty(fields[i], "");
                    break;
                }
            }
    
            // Parsing info_text berdasarkan info_text_len
            if (infoTextLength > 0 && inputMessage.length() >= currentIndex + infoTextLength) {
                String infoText = inputMessage.substring(currentIndex, currentIndex + infoTextLength);
            
                // 1️⃣ Konversi Encoding dari Windows-1252 ke UTF-8 (jika perlu)
                byte[] bytes = infoText.getBytes(Charset.forName("Windows-1252"));
                String fixedInfoText = new String(bytes, StandardCharsets.UTF_8);
            
                // 2️⃣ Hapus karakter aneh seperti � dan ubah Non-breaking Space (U+00A0) menjadi spasi biasa
                fixedInfoText = fixedInfoText.replaceAll("[\uFFFD\u00A0]", " ");
            
                // 3️⃣ Hapus petik tunggal di awal & akhir jika ada
                if (fixedInfoText.startsWith("'") && fixedInfoText.endsWith("'")) {
                    fixedInfoText = fixedInfoText.substring(1, fixedInfoText.length() - 1);
                }
            
                // 4️⃣ Hapus backslash sebelum petik ganda agar tidak di-*escape* dalam JSON
                fixedInfoText = fixedInfoText.replace("\\\"", "\"");
            
                parsedObject.addProperty("info_text", fixedInfoText.trim());
            } else {
                parsedObject.addProperty("info_text", "");
            }
    
            jsonArray.add(parsedObject);
        } catch (Exception e) {
            JsonObject errorObject = new JsonObject();
            errorObject.addProperty("status", "ERROR");
            errorObject.addProperty("message", "Terjadi kesalahan saat memproses inputMessage: " + e.getMessage());
            jsonArray.add(errorObject);
        }
    
        // Kembalikan JSON dalam bentuk String
        return new GsonBuilder().setPrettyPrinting().create().toJson(jsonArray);
    }    
}
