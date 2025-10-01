CREATE OR REPLACE FUNCTION USERADISPPOBNTL.ReguestClientParsing_2100(p_input_message VARCHAR2) RETURN CLOB IS
    json_output CLOB;
    json_data JSON_OBJECT_T := JSON_OBJECT_T();

    -- Menggunakan tipe data COLLECTION sebagai pengganti DBMS_SQL.VARCHAR2_TABLE
    TYPE varchar_table IS TABLE OF VARCHAR2(100);
    TYPE number_table IS TABLE OF NUMBER;

    -- Daftar field
    field_names varchar_table := varchar_table(
        'mti', 'bit_map', 'pan_len', 'pan', 'switcher_tan', 'dtl_trans', 'merchant',
        'bank_len', 'bank_id', 'apd_len', 'switcher_id', 'register_num', 'trans_code'
    );

    -- Panjang masing-masing field
    field_lengths number_table := number_table(
        4, 16, 2, 5, 12, 14, 4, 2, 7, 3, 7, 13, 3
    );

    start_pos NUMBER := 1;
    field_value VARCHAR2(100);
BEGIN
    -- Loop untuk parsing field
    FOR i IN 1 .. field_names.COUNT LOOP
        -- Pastikan tidak membaca melebihi panjang string
        IF start_pos <= LENGTH(p_input_message) THEN
            field_value := TRIM(SUBSTR(p_input_message, start_pos, field_lengths(i)));
            json_data.PUT(field_names(i), field_value);
            start_pos := start_pos + field_lengths(i);
        ELSE
            json_data.PUT(field_names(i), '');
            EXIT;
        END IF;
    END LOOP;

    -- Konversi JSON object ke CLOB untuk output
    json_output := json_data.TO_CLOB;
    RETURN json_output;
EXCEPTION
    WHEN OTHERS THEN
        json_data := JSON_OBJECT_T();
        json_data.PUT('status', 'ERROR');
        json_data.PUT('message', 'Terjadi kesalahan saat memproses inputMessage: ' || SQLERRM);
        RETURN json_data.TO_CLOB;
END ReguestClientParsing_2100;
/