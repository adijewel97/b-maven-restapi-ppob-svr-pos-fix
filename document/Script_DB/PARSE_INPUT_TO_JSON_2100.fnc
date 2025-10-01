CREATE OR REPLACE FUNCTION ReguestClientParsing_2100(p_input_message VARCHAR2) RETURN CLOB IS
    json_output CLOB;
    json_data JSON_OBJECT_T := JSON_OBJECT_T();
    json_array JSON_ARRAY_T := JSON_ARRAY_T();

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

    -- Masukkan JSON object ke dalam array
    json_array.APPEND(json_data);

    -- Konversi JSON array ke CLOB untuk output
    json_output := json_array.TO_CLOB;
    RETURN json_output;
EXCEPTION
    WHEN OTHERS THEN
        json_data := JSON_OBJECT_T();
        json_data.PUT('status', 'ERROR');
        json_data.PUT('message', 'Terjadi kesalahan saat memproses inputMessage: ' || SQLERRM);
        json_array := JSON_ARRAY_T();
        json_array.APPEND(json_data);
        RETURN json_array.TO_CLOB;
END ReguestClientParsing_2100;
/
