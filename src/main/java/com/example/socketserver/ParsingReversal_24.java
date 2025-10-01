package com.example.socketserver;

import com.google.gson.GsonBuilder;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;

public class ParsingReversal_24 {
    //-----------------------------------------------------------------
    // Parsing Request Client 2800
    //-----------------------------------------------------------------
    public static String ReguestClientParsing_2400(String inputMessage) {
        JsonArray jsonArray = new JsonArray();
        JsonObject parsedObject = new JsonObject();
    
        try {
            // Daftar nama field
            String[] fields = {
                                "mti", "bit_map", "pan_len", "pan", "CurrISOCode", "CurrMinorUnit", "CurrValueAmount",
                                "switcher_tan", "dtl_trans", "merchant", "bank_len", "bank_id", "apd_len", "switcher_id",
                                "register_num", "trans_code", "trans_name", "register_date", "register_expiredate",
                                "Subscriber_id", "Subscriber_name", "refnum_svr", "refnum_switcher", "service_unit",
                                "service_unitaddress", "service_unitphone", "trans_amount_minorunit", "trans_amount",
                                "servbill_minorunit", "servbill_value", "servbill_ChargeAdminMinorUnit", "servbill_ChargeAdminValue",
                                "apd_len_2200", "mti_2200", "switcher_tan_2200", "date_settlement_2200", "bank_id_2200",
                                "apd2_len", "apd2_BillCompType", "apd2_BillCompMinorunit", "apd2_BillCompValue"
                              };
    
            // Panjang masing-masing field
            int[] fieldLengths = {
                                    4, 16, 2, 5, 3, 1, 12, 12, 14, 4, 2, 7, 3, 7, 13, 3, 25, 8, 8, 12, 25, 
                                    32, 32, 5, 35, 15, 1, 17, 1, 17, 1, 10, 2, 4, 12, 14, 7, 3, 2, 1, 19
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
    // Parsing respon server netman 2410
    //-----------------------------------------------------------------
    public static String ResponServerParsing_2410(String inputMessage) {
        JsonArray jsonArray = new JsonArray();
        JsonObject parsedObject = new JsonObject();
    
        try {
            // Daftar nama field
            String[] fields = {
                "mti", "bitMap", "pan_len", "pan", "CurrISOCode", "CurrMinorUnit", "CurrValueAmount", "switcher_tan", "dtl_trans",
                "merchant", "bank_len", "bank_id", "rc", "apd_len", "switcher_id", "register_num", "trans_code", "trans_name",
                "register_date", "register_expiredate", "subscriber_id", "subscriber_name", "refnum_svr", "refnum_switcher",
                "service_unit", "service_unitaddress", "service_unitphone", "trans_amount_minorunit", "trans_amount",
                "servbill_minorunit", "servbill_value", "servbill_ChargeAdminMinorUnit", "servbill_ChargeAdminValue",
                "apd_len_2200", "mti_2200", "switcher_tan_2200", "date_settlement_2200", "bank_id_2200", "apd2_len",
                "apd2_BillCompType", "apd2_BillCompMinorunit", "apd2_BillCompValue"
            };
    
            // Panjang masing-masing field
            int[] fieldLengths = {
                    4, 16, 2, 5, 3, 1, 12, 12, 14, 4, 2, 7, 4, 3, 7, 13, 3, 25, 8, 8, 12, 25, 32, 32,
                    5, 35, 15, 1, 17, 1, 17, 1, 10, 2, 4, 12, 14, 7, 3, 2, 1,19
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
