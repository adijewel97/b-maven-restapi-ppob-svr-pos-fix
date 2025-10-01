package com.example.socketserver;

import com.google.gson.GsonBuilder;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;

public class ParsingInquery_21 {
     //-----------------------------------------------------------------
    // Parsing Request Client 2100
    //-----------------------------------------------------------------
    public static String ReguestClientParsing_2100(String inputMessage) {
        JsonArray jsonArray = new JsonArray();
        JsonObject parsedObject = new JsonObject();
    
        try {
            // Daftar nama field
            String[] fields = {
                               "mti", "bit_map", "pan_len", "pan", "switcher_tan", "dtl_trans", "merchant",
                               "bank_len", "bank_id", "apd_len", "switcher_id", "register_num", "trans_code"
                              };
    
            // Panjang masing-masing field
            int[] fieldLengths = {4, 16, 2, 5, 12, 14, 4, 2, 7, 3, 7, 13, 3};
            int currentIndex = 0;
    
            // Parsing data awal
            for (int i = 0; i < fields.length; i++) {
                if (inputMessage.length() >= currentIndex + fieldLengths[i]) {
                    String value = inputMessage.substring(currentIndex, currentIndex + fieldLengths[i]);
                    parsedObject.addProperty(fields[i], value.trim());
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
    // Parsing respon server netman 2110
    //-----------------------------------------------------------------
    public static String ResponServerParsing_2110(String inputMessage) {
        JsonArray jsonArray = new JsonArray();
        JsonObject parsedObject = new JsonObject();
        String rcValue = "0000";

        try {
            // Daftar nama field
            String[] fields = {
                "mti", "bitMap", "pan_len", "pan", "ISOCurrCode", "CurrMinorUnit", "CurrValueAmount",
                "switcher_tan", "dtl_trans", "merchant", "bank_len", "bank_id", "RC", "apd_Len", "switcher_id",
                "register_num", "trans_code", "trans_name", "register_date", "register_expiredate", "Subscriber_id",
                "Subscriber_name", "refnunum_srv", "service_unit", "service_unitaddress", "service_unitphone",
                "trans_amount_minorunit", "trans_amount", "servbill_minorunit", "servbill_value",
                "servbill_ChargeAdminMinorUnit", "servbill_ChargeAdminValue", "apd2_Len", "apd2_BillCompType",
                "apd2_BillCompMinorunit", "apd2_BillCompValueAmount"
            };

            // Panjang masing-masing field
            int[] fieldLengths = {
                4, 16, 2, 5, 3, 1, 12, 12, 14, 4, 2, 7, 4, 3, 7, 13,
                3, 25, 8, 8, 12, 25, 32, 5, 35, 15, 1, 17, 1, 17,
                1, 10, 3, 2, 1, 19
            };

            int currentIndex = 0;
            // Parsing data awal
            for (int i = 0; i < fields.length; i++) {
                if (inputMessage.length() >= currentIndex + fieldLengths[i]) {
                    String value = inputMessage.substring(currentIndex, currentIndex + fieldLengths[i]);
                    parsedObject.addProperty(fields[i], value);

                    if (fields[i].equals("RC")) {
                        rcValue = value;
                    }
                    currentIndex += fieldLengths[i];

                    if (rcValue.equals("0048") && fields[i].equals("register_expiredate")) {
                        break;
                    }

                    if (rcValue.equals("0088") && fields[i].equals("refnunum_srv")) {
                        // Jika ditemukan RC = '0088', ambil sisa message setelah currentIndex
                        String sisaMessage = inputMessage.substring(currentIndex);
                        if (sisaMessage.length() >= 3) {
                            String infoTextLen = sisaMessage.substring(0, 3);
                            String infoText = sisaMessage.substring(3);
                            parsedObject.addProperty("info_text_len", infoTextLen);
                            parsedObject.addProperty("info_text", infoText);
                        }
                        break;
                    }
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
