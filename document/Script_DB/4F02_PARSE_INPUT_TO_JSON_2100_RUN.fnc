SELECT ReguestClientParsing_2100('0100200034567890123456789012345608400000000012000000001234567890123456') FROM DUAL;

SELECT JSON_VALUE(ReguestClientParsing_2100('0100200034567890123456789012345608400000000012000000001234567890123456'), '$.dtl_trans') 
AS dtl_trans 
FROM DUAL;

--------------- ambil pariable 
DECLARE
    -- Deklarasi variabel untuk parsing
    v_mti VARCHAR2(4);
    v_bit_map VARCHAR2(16);
    v_pan_len VARCHAR2(2);
    v_pan VARCHAR2(5);
    v_switcher_tan VARCHAR2(12);
    v_dtl_trans VARCHAR2(14);
    v_merchant VARCHAR2(4);
    v_bank_len VARCHAR2(2);
    v_bank_id VARCHAR2(7);
    v_apd_len VARCHAR2(3);
    v_switcher_id VARCHAR2(7);
    v_register_num VARCHAR2(13);
    v_trans_code VARCHAR2(3);

    -- Variabel JSON
    json_data JSON_OBJECT_T := JSON_OBJECT_T();
    
    -- Daftar field
    field_names DBMS_SQL.VARCHAR2_TABLE := DBMS_SQL.VARCHAR2_TABLE(
        'mti', 'bit_map', 'pan_len', 'pan', 'switcher_tan', 'dtl_trans', 'merchant',
        'bank_len', 'bank_id', 'apd_len', 'switcher_id', 'register_num', 'trans_code'
    );

    -- Panjang masing-masing field
    field_lengths DBMS_SQL.NUMBER_TABLE := DBMS_SQL.NUMBER_TABLE(
        4, 16, 2, 5, 12, 14, 4, 2, 7, 3, 7, 13, 3
    );

    start_pos NUMBER := 1;
    field_value VARCHAR2(50);
BEGIN
    -- Loop untuk memproses setiap field
    FOR i IN 1 .. field_names.COUNT LOOP
        -- Pastikan tidak membaca melebihi panjang string
        IF start_pos <= LENGTH(p_input_message) THEN
            field_value := TRIM(SUBSTR(p_input_message, start_pos, field_lengths(i)));
            json_data.PUT(field_names(i), field_value);
            
            -- Menyimpan data ke variabel yang sesuai
            CASE field_names(i)
                WHEN 'mti' THEN v_mti := field_value;
                WHEN 'bit_map' THEN v_bit_map := field_value;
                WHEN 'pan_len' THEN v_pan_len := field_value;
                WHEN 'pan' THEN v_pan := field_value;
                WHEN 'switcher_tan' THEN v_switcher_tan := field_value;
                WHEN 'dtl_trans' THEN v_dtl_trans := field_value;
                WHEN 'merchant' THEN v_merchant := field_value;
                WHEN 'bank_len' THEN v_bank_len := field_value;
                WHEN 'bank_id' THEN v_bank_id := field_value;
                WHEN 'apd_len' THEN v_apd_len := field_value;
                WHEN 'switcher_id' THEN v_switcher_id := field_value;
                WHEN 'register_num' THEN v_register_num := field_value;
                WHEN 'trans_code' THEN v_trans_code := field_value;
            END CASE;

            -- Pindahkan posisi ke field berikutnya
            start_pos := start_pos + field_lengths(i);
        ELSE
            json_data.PUT(field_names(i), '');
            EXIT;
        END IF;
    END LOOP;

    -- Debug: Cetak nilai variabel hasil parsing
    DBMS_OUTPUT.PUT_LINE('MTI: ' || v_mti);
    DBMS_OUTPUT.PUT_LINE('Bit Map: ' || v_bit_map);
    DBMS_OUTPUT.PUT_LINE('PAN Length: ' || v_pan_len);
    DBMS_OUTPUT.PUT_LINE('PAN: ' || v_pan);
    DBMS_OUTPUT.PUT_LINE('Switcher TAN: ' || v_switcher_tan);
    DBMS_OUTPUT.PUT_LINE('Detail Transaksi: ' || v_dtl_trans);
    DBMS_OUTPUT.PUT_LINE('Merchant: ' || v_merchant);
    DBMS_OUTPUT.PUT_LINE('Bank Length: ' || v_bank_len);
    DBMS_OUTPUT.PUT_LINE('Bank ID: ' || v_bank_id);
    DBMS_OUTPUT.PUT_LINE('APD Length: ' || v_apd_len);
    DBMS_OUTPUT.PUT_LINE('Switcher ID: ' || v_switcher_id);
    DBMS_OUTPUT.PUT_LINE('Register Number: ' || v_register_num);
    DBMS_OUTPUT.PUT_LINE('Transaction Code: ' || v_trans_code);
END;

