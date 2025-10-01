CREATE OR REPLACE FUNCTION USERADISPPOBNTL.F2100_NTL_INQUERY(
    inquery IN VARCHAR2, vipclient IN VARCHAR2
) RETURN VARCHAR2 
IS 
    -- Deklarasi variabel untuk parsing
    v_mti          			VARCHAR2(4);
    v_bit_map      			VARCHAR2(16);
    v_pan_len      			VARCHAR2(2);
    v_pan          			VARCHAR2(5);
    v_switcher_tan 			VARCHAR2(12);
    v_dtl_trans    			VARCHAR2(14);
    v_merchant     			VARCHAR2(4);
    v_bank_len     			VARCHAR2(2);
    v_bank_id      			VARCHAR2(7);
    v_apd_len      			VARCHAR2(3);
    v_switcher_id  			VARCHAR2(7);
    v_register_num 			VARCHAR2(13);
    v_trans_code   			VARCHAR2(3);    
    v_return_message 		CLOB; -- Menyimpan hasil JSON untuk dikembalikan

    -- Variabel JSON
    json_data JSON_OBJECT_T := JSON_OBJECT_T();
    
    -- Daftar field menggunakan SYS.ODCIVARCHAR2LIST
    field_names SYS.ODCIVARCHAR2LIST := SYS.ODCIVARCHAR2LIST(
        'mti', 'bit_map', 'pan_len', 'pan', 'switcher_tan', 'dtl_trans', 'merchant',
        'bank_len', 'bank_id', 'apd_len', 'switcher_id', 'register_num', 'trans_code'
    );

    -- Panjang masing-masing field menggunakan SYS.ODCINUMBERLIST
    field_lengths SYS.ODCINUMBERLIST := SYS.ODCINUMBERLIST(
        4 , 16, 2 , 5 , 12, 14, 4 , 2 ,
        7 , 3 , 7 , 13, 3 
    );

    start_pos NUMBER := 1;
    field_value VARCHAR2(50);
    
    -- Respon 2110
    v_mti_2110                      VARCHAR2(4)     := '2110';
    v_bit_map_2110                  VARCHAR2(16)    := '5030004102010004';
    v_rc                            VARCHAR2(4)     := '0000';
    v_ISOCurrCode                   VARCHAR2(3);
    v_CurrMinorUnit                 VARCHAR2(1);
    v_CurrValueAmount               VARCHAR2(12);
    v_trans_name                    VARCHAR2(25);
    v_register_date                 VARCHAR2(8);
    v_register_expiredate           VARCHAR2(8);
    v_Subscriber_id                 VARCHAR2(12);
    v_Subscriber_name               VARCHAR2(25);
    v_service_unit                  VARCHAR2(5);
    v_service_unitaddress           VARCHAR2(35);
    v_service_unitphone             VARCHAR2(15);
    v_trans_amount_minorunit        VARCHAR2(1);
    v_trans_amount                  VARCHAR2(17);
    v_servbill_minorunit            VARCHAR2(1);
    v_servbill_value                VARCHAR2(17);
    v_servbill_ChargeAdminMinorUnit VARCHAR2(1);
    v_servbill_ChargeAdminValue     VARCHAR2(10) := '0';
    v_apd2_Len                      VARCHAR2(3);
    v_apd2_BillCompType             VARCHAR2(2);
    v_apd2_BillCompMinorunit        VARCHAR2(1)  := '0';
    v_apd2_BillCompValue            VARCHAR2(19) := '0';
    v_info_text_len                 VARCHAR2(3) := '000';
    v_info_text                     VARCHAR2(999);

    v_width_msg                     int := 123;
        
    --LOG
    v_refnum_id                     VARCHAR2(50)    := '';
    v_refnum_sys                    VARCHAR2(12)    := '';
    v_refnum_svr                    VARCHAR2(32)    := '';
    v_kdgerak                       VARCHAR2(2)     := '';
    vada                            int :=0;
       
    v_start_time TIMESTAMP;
    v_end_time TIMESTAMP;
    v_elapsed_time INTERVAL DAY TO SECOND;
BEGIN
    -- Input: 2800001000000101000020241216135329001007008CA01
    -- Input: 2800-0010000001010000-20241216135329-001-007-008CA01
    -- Parsing data berdasarkan posisi substring
    --1) abil input parsing Loop untuk memproses setiap field
    FOR i IN 1 .. field_names.COUNT LOOP
        -- Pastikan tidak membaca melebihi panjang string
        IF start_pos + field_lengths(i) - 1 <= LENGTH(inquery) THEN
            field_value := (SUBSTR(inquery, start_pos, field_lengths(i)));
            json_data.PUT(field_names(i), field_value);
            
            -- Menyimpan data ke variabel yang sesuai
            CASE field_names(i)
                WHEN 'mti'          THEN v_mti          := field_value;
                WHEN 'bit_map'      THEN v_bit_map      := field_value;
                WHEN 'pan_len'      THEN v_pan_len      := field_value;
                WHEN 'pan'          THEN v_pan          := field_value;
                WHEN 'switcher_tan' THEN v_switcher_tan := field_value;
                WHEN 'dtl_trans'    THEN v_dtl_trans    := field_value;
                WHEN 'merchant'     THEN v_merchant     := field_value;
                WHEN 'bank_len'     THEN v_bank_len     := field_value;
                WHEN 'bank_id'      THEN v_bank_id      := field_value;
                WHEN 'apd_len'      THEN v_apd_len      := field_value;
                WHEN 'switcher_id'  THEN v_switcher_id  := field_value;
                WHEN 'register_num' THEN v_register_num := field_value;
                WHEN 'trans_code'   THEN v_trans_code   := field_value;
            END CASE;

            -- Pindahkan posisi ke field berikutnya
            start_pos := start_pos + field_lengths(i);
        ELSE
            json_data.PUT(field_names(i), '');
            EXIT;
        END IF;
    END LOOP;
    
    -- inisisilisasi data konstanta
    select F0001_RANDOM_HEX_32 into v_refnum_id   from dual;
    select F0001_RANDOM_HEX_32 into v_refnum_svr  from dual;
    select TRUNC(DBMS_RANDOM.VALUE(1, 999999999999)) into v_refnum_sys from dual;
        
    v_ISOCurrCode  := 360;
    v_CurrMinorUnit          := 0;
    v_trans_amount_minorunit := 2;
    v_servbill_minorunit     := 2;
    v_servbill_ChargeAdminMinorUnit := 2;
    v_apd2_Len               := '022';
    v_apd2_BillCompType      := '01';
    
    --chek log inquery 2100
    BEGIN
        --Insert lOG DB dan TRANS MAIN
        INSERT INTO TRN_EL_NTL_LOG_TRAN (
            CDM_LT_ID, CDM_LT_CMD, CDM_LT_SID, CDM_LT_CA, CDM_LT_SUBID, CDM_LT_AMOUNT,
            CDM_LT_REFNUM, CDM_LT_MLPO_REFNUM, CDM_LT_STREAM, CDM_LT_LOGGED, CDM_LT_WID,
            CDM_LT_RC, CDM_LT_REG_NUMBER
        )
        SELECT 
            v_refnum_id, v_mti, v_switcher_id,
            (SELECT a.CDC_B_ID 
             FROM MST_BANK a, MST_SWITCHER b
             WHERE SUBSTR(a.CDC_B_ID,1,3) = SUBSTR(b.CDC_S_ID,1,3) 
               AND b.CDC_S_ID = v_switcher_id
               AND ROWNUM = 1),
            NULL, v_CurrValueAmount, v_refnum_sys, v_refnum_svr,
            TO_CLOB(REPLACE(inquery, 'ÿ', '')), TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS.FF3'),
            v_width_msg, null v_rc, v_register_num
        FROM DUAL
        WHERE NOT EXISTS (
            SELECT 1 FROM TRN_EL_NTL_LOG_TRAN 
            WHERE CDM_LT_MLPO_REFNUM   = v_refnum_svr
            AND   CDM_LT_REG_NUMBER    = v_register_num
            AND   CDM_LT_CMD           = '2100'
        );
        COMMIT;
    EXCEPTION
       WHEN OTHERS THEN
        ROLLBACK;
    END;

    IF (v_mti = '2100') THEN
        BEGIN
            v_start_time := SYSTIMESTAMP;
            select UNITUP, NOMOR_REGISTRASI, substr(TANGGAL_REGISTRASI,1,8) TANGGAL_REGISTRASI, LPAD(KODE_TRANSAKSI,3,'0') KODE_TRANSAKSI, NAMA_TRANSAKSI, TGLJTTEMPO, IDPEL, NAMA, KDGERAK, RPTAG
            --      , to_char(to_date(substr(TGLJTTEMPO, 5,4)||substr(TGLJTTEMPO, 3,2)||substr(TGLJTTEMPO, 1,2),'YYYYMMDD'),'YYYYMMDD') TGLJTTEMPO_B 
            --      , to_char(sysdate,'YYYYMMDD') now
                , CASE 
                    --0016 = ERROR - PRR Subscriber 
                    WHEN KDGERAK in('41','31')
                    THEN '0016'
                    --0048 = ERROR - Registration is expired 
                    WHEN round(to_char(to_date(substr(TGLJTTEMPO, 5,4)||substr(TGLJTTEMPO, 3,2)||substr(TGLJTTEMPO, 1,2),'YYYYMMDD'),'YYYYMMDD')) < round(to_char(sysdate,'YYYYMMDD'))
                    THEN '0048'
                    --0088 = ERROR - Bill already paid 
                    WHEN KDGERAK in('22')
                    THEN '0088'
                    --0015 = ERROR - Unknown Registration Number 
                     WHEN KDGERAK in('21','24')
                    THEN '0015'
                    WHEN NVL(PRAQTIS,1) = 0
                    THEN '0077'
                    WHEN KDGERAK in('11','12','13') 
                    THEN '0000'
                    ELSE '0005'
                END RC
                into  v_service_unit, v_register_num, v_register_date, v_trans_code
                     , v_trans_name, v_register_expiredate, v_subscriber_id, v_subscriber_name
                     , v_kdgerak, v_CurrValueAmount, v_rc
            from TRN_TRANSAKSI_NONTAGLIS 
            where NOMOR_REGISTRASI = v_register_num
            and rownum = 1;
            vada := 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                vada := 0;  -- Jika tidak ada data, tetap lanjutkan
        END;
        
        v_end_time := SYSTIMESTAMP;
        v_elapsed_time := v_end_time - v_start_time;
        
        --0015 = ERROR - Unknown Registration Number 
        IF ( nvl(vada,0) = 0 )  THEN
            v_rc := '0015';
        END IF;
                
        BEGIN
            select upper(NAMA_UNIT) NAMA_UNIT, TELEPON, TAG_INFO
                   into  v_service_unitaddress, v_service_unitphone, v_info_text
            from MST_UNIT
            where UNITUP = v_service_unit;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
            v_service_unitaddress:= '';
            v_service_unitphone  := '';
            v_info_text           := '';
        END;
        --0005 = ERROR - Other 
        --0011 = ERROR - Need to sign-on
        select count(*) into vada
        from TRN_SWITCHER_SESSION
        where CDC_SS_SID = v_switcher_id
        and to_char(to_date(CDC_SS_LASTSESSION,'YYYY-MM-DD HH24:MI:SS'),'YYYYMMDD') = to_char(SYSDATE,'YYYYMMDD');
        IF ( nvl(vada,0) = 0) THEN
            v_rc := '0011';
        END IF; 
              
        --0017 = ERROR - Subscriber still have bills to pay 
        --0030 = ERROR - Invalid message
        IF ((LENGTH(inquery) <> 92) and (LENGTH(inquery) <> 93) )THEN
            v_rc := '0030'; 
        END IF;
        
        --0031 = ERROR - Unregistered Bank Code 
        select count(*) into vada
        from MST_BANK a, MST_SWITCHER b
        where substr(a.CDC_B_ID,1,3) = substr(b.CDC_S_ID,1,3) 
        and b.CDC_S_ID = v_switcher_id
        and a.CDC_B_ID = v_bank_id
        and rownum = 1;
        IF ( nvl(vada,0) = 0) THEN
            v_rc := '0031';
        END IF;
          
        --0032 = ERROR - Unregistered Switching 
        select count(*) into vada
        from MST_SWITCHER
        where CDC_S_ID = v_switcher_id;    
        IF ( nvl(vada,0) = 0) THEN
            v_rc := '0032';
        END IF;   
        
        --0033 = ERROR - Unregistered Product
        IF ( substr(v_pan,-3) <> '504' ) THEN
            v_rc := '0033';
        END IF;
        
        --0034 = ERROR - Unregistered Terminal 
        --0045 = ERROR - Invalid admin charges
         
        --0068 = ERROR - Timeout in Switching
        -- Jika eksekusi lebih dari 2 detik, set respon_code menjadi '0068'
        IF EXTRACT(SECOND FROM v_elapsed_time) > 2 THEN
            v_rc := '0068';  -- Timeout
        END IF;
        
        --0090 = ERROR - Cut-off is in progress
        SELECT count(*) into vada
        FROM MST_EL_NTL_CUTOFF
        WHERE TO_DATE(CDM_CO_END, 'YYYY-MM-DD HH24:MI:SS') <= SYSDATE; 
        IF ( nvl(vada,0) > 0 )  THEN 
            v_rc := '0090';
        END IF;    

        v_trans_amount   := v_CurrValueAmount;
        v_servbill_value := v_CurrValueAmount;
        -- Menggabungkan hasil parsing menjadi satu string
        IF (v_rc = '0000') then   
            v_return_message := v_mti_2110|| v_bit_map_2110|| LPAD(v_pan_len,2,'0') || v_pan
                                || v_ISOCurrCode || LPAD(v_CurrMinorUnit,1,'0')|| LPAD(v_CurrValueAmount,12,'0')
                                || v_switcher_tan|| v_dtl_trans || v_merchant
                                || v_bank_len|| v_bank_id|| v_rc || v_apd_Len
                                || v_switcher_id
                                || v_register_num
                                || LPAD(v_trans_code,3,'0')|| RPAD(v_trans_name,25,' ')  || v_register_date
                                || v_register_expiredate || LPAD(nvl(v_subscriber_id,' '),12,' ') || RPAD(nvl(v_subscriber_name,' '),25,' ') || LPAD(nvl(v_refnum_svr,'0'),32,'0')
                                || v_service_unit || RPAD(NVL(v_service_unitaddress,' '),35,' ')  || RPAD(nvl(v_service_unitphone,' '),15, ' ')
                                || LPAD(v_trans_amount_minorunit,1,'0')        || LPAD( (v_trans_amount || RPAD('0', TO_NUMBER(LPAD(v_trans_amount_minorunit,1,'0')), '0')), 17,'0')
                                || LPAD(v_servbill_minorunit,1,'0')            || LPAD( (v_servbill_value|| RPAD('0', TO_NUMBER(LPAD(v_servbill_minorunit,1,'0')), '0')), 17,'0') 
                                || LPAD(v_servbill_ChargeAdminMinorUnit,1,'0') || LPAD( (v_servbill_ChargeAdminValue|| RPAD('0', TO_NUMBER(LPAD(v_servbill_ChargeAdminMinorUnit,1,'0')), '0')), 10,'0') 
                                || LPAD(v_apd2_Len,3,'0')|| LPAD(v_apd2_BillCompType,2,'0')|| LPAD( v_apd2_BillCompMinorunit,1,'0')|| '12'||LPAD(v_apd2_BillCompValue,17,'0')
                                  ; 
        ELSIF ( v_rc = '0048' ) THEN
            v_return_message := v_mti_2110|| v_bit_map_2110|| LPAD(v_pan_len,2,'0') || v_pan
                                || v_ISOCurrCode || LPAD(v_CurrMinorUnit,1,'0')|| LPAD(v_CurrValueAmount,12,'0')
                                || v_switcher_tan|| v_dtl_trans || v_merchant
                                || v_bank_len|| v_bank_id|| v_rc || v_apd_Len
                                || v_switcher_id
                                || v_register_num
                                || LPAD(v_trans_code,3,'0')|| RPAD(v_trans_name,25,' ')  || v_register_date
                                || v_register_expiredate
                                ;   
        ELSIF ( v_rc = '0088' ) THEN
            v_return_message := v_mti_2110|| v_bit_map_2110|| LPAD(v_pan_len,2,'0') || v_pan
                                || v_ISOCurrCode || LPAD(v_CurrMinorUnit,1,'0')|| LPAD(v_CurrValueAmount,12,'0')
                                || v_switcher_tan|| v_dtl_trans || v_merchant
                                || v_bank_len|| v_bank_id|| v_rc || v_apd_Len
                                || v_switcher_id
                                || v_register_num
                                || LPAD(v_trans_code,3,'0')|| RPAD(v_trans_name,25,' ')  || v_register_date
                                || v_register_expiredate || LPAD(nvl(v_Subscriber_id,' '),12,' ') || RPAD(nvl(v_Subscriber_name,' '),25,' ') || LPAD(nvl(v_refnum_svr,'0'),32,'0')                           
                                || LPAD(length(v_info_text),3,'0') || v_info_text
                                ;   
        ELSE
            v_return_message := v_mti_2110|| v_bit_map_2110|| LPAD(v_pan_len,2,'0') || v_pan
                                || v_ISOCurrCode || v_CurrMinorUnit|| LPAD(v_CurrValueAmount,12,'0')
                                || v_switcher_tan|| v_dtl_trans || v_merchant
                                || v_bank_len|| v_bank_id
                                || v_rc 
                                || v_apd_Len || v_switcher_id || v_register_num || LPAD(v_trans_code,3,'0')
                                ;                             
        END IF;
        
        BEGIN
            --Insert lOG DB dan TRANS MAIN
            INSERT INTO TRN_EL_NTL_LOG_TRAN (
                CDM_LT_ID, CDM_LT_CMD, CDM_LT_SID, CDM_LT_CA, CDM_LT_SUBID, CDM_LT_AMOUNT,
                CDM_LT_REFNUM, CDM_LT_MLPO_REFNUM, CDM_LT_STREAM, CDM_LT_LOGGED, CDM_LT_WID,
                CDM_LT_RC, CDM_LT_REG_NUMBER
            )
            SELECT 
                v_refnum_id, v_mti_2110, v_switcher_id,
                (SELECT a.CDC_B_ID 
                 FROM MST_BANK a, MST_SWITCHER b
                 WHERE SUBSTR(a.CDC_B_ID,1,3) = SUBSTR(b.CDC_S_ID,1,3) 
                   AND b.CDC_S_ID = v_switcher_id
                   AND ROWNUM = 1),
                NULL, v_CurrValueAmount, v_refnum_sys, v_refnum_svr,
                TO_CLOB(REPLACE(v_return_message, 'ÿ', '')), TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS.FF3'),
                v_width_msg, v_rc, v_register_num
            FROM DUAL
            WHERE NOT EXISTS (
                SELECT 1 FROM TRN_EL_NTL_LOG_TRAN 
                WHERE CDM_LT_MLPO_REFNUM   = v_refnum_svr
                AND   CDM_LT_REG_NUMBER    = v_register_num
                AND   CDM_LT_CMD           = '2110'
            );
            COMMIT;
        EXCEPTION
            WHEN OTHERS THEN
                rollback;           
        END;
        
        BEGIN
            --Insert TRAN MAIN
            IF (v_rc = '0000') then
                insert into TRN_EL_NTL_TRAN_MAIN
                select v_refnum_id CDM_TM_ID, v_bank_id CDM_TM_CA, v_merchant CDM_TM_MERCHANT
                    , to_number(nvl(v_refnum_sys,0)) CDM_TM_REFNUM, v_switcher_id CDM_TM_SID
                    , v_register_num CDM_TM_REG_NUMBER, LPAD(v_trans_code,3,'0') CDM_TM_TRANSACTION_CODE, v_trans_name CDM_TM_TRANSACTION_NAME
                    , v_register_date CDM_TM_REG_DATE, v_register_expiredate CDM_TM_EXPIRE_DATE, v_subscriber_id CDM_TM_SUBID, v_subscriber_name CDM_TM_NAME
                    , RPAD(v_refnum_svr,32,' ') CDM_TM_MLPO_REFNUM, null CDM_TM_SWITCH_REFNUM, v_service_unit CDM_TM_UP, v_service_unitphone CDM_TM_UP_PHONE
                    , round(LPAD( (v_trans_amount || RPAD('0', TO_NUMBER(LPAD(v_trans_amount_minorunit,1,'0')), '0')), 17,'0')) as CDM_TM_TRANSACT_AMOUNT
                    , round(LPAD( (v_servbill_value|| RPAD('0', TO_NUMBER(LPAD(v_servbill_minorunit,1,'0')), '0')), 17,'0')) as CDM_TM_BILL_AMOUNT
                    , round(LPAD( (v_servbill_ChargeAdminValue|| RPAD('0', TO_NUMBER(LPAD(v_servbill_ChargeAdminMinorUnit,1,'0')), '0')), 10,'0')) as CDM_TM_ADMIN_CHARGE
                    , null CDM_TM_PAID
                    , v_dtl_trans CDM_TM_TRAN_DT
                    , null CDM_TM_SETTLE_D
                    , TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS') CDM_TM_SAVED
                    , null CDM_TM_LOCKED, null CDM_TM_RECONCIL_ID
                    , 0 CDM_TM_FLAG, null CDM_TM_ORIGINAL_DT, null CDM_TM_REVERSED
                from dual;
                commit;
            end if;
        EXCEPTION
            WHEN OTHERS THEN
                rollback;           
        END;

        RETURN v_return_message;
    ELSE
        RETURN inquery;
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        v_rc := '0030'; --0030 = ERROR - Invalid message
        v_return_message :=  v_mti_2110|| v_bit_map_2110
                            || LPAD(v_pan_len,2,'0') || v_pan
                            || v_ISOCurrCode || v_CurrMinorUnit|| LPAD(v_CurrValueAmount,12,'0')
                            || v_switcher_tan|| v_dtl_trans || v_merchant
                            || v_bank_len|| v_bank_id
                            || v_rc 
                            || v_apd_Len || v_switcher_id || v_register_num || LPAD(v_trans_code,3,'0')
                            ;    
        --Insert lOG DB dan TRANS MAIN
        INSERT INTO TRN_EL_NTL_LOG_TRAN (
            CDM_LT_ID, CDM_LT_CMD, CDM_LT_SID, CDM_LT_CA, CDM_LT_SUBID, CDM_LT_AMOUNT,
            CDM_LT_REFNUM, CDM_LT_MLPO_REFNUM, CDM_LT_STREAM, CDM_LT_LOGGED, CDM_LT_WID,
            CDM_LT_RC, CDM_LT_REG_NUMBER
        )
        SELECT 
            v_refnum_id, v_mti, v_switcher_id,
            (SELECT a.CDC_B_ID 
             FROM MST_BANK a, MST_SWITCHER b
             WHERE SUBSTR(a.CDC_B_ID,1,3) = SUBSTR(b.CDC_S_ID,1,3) 
               AND b.CDC_S_ID = v_switcher_id
               AND ROWNUM = 1),
            NULL, v_CurrValueAmount, v_refnum_sys, v_refnum_svr,
            TO_CLOB(REPLACE(v_return_message, 'ÿ', '')), TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS.FF3'),
            v_width_msg, v_rc, v_register_num
        FROM DUAL
        WHERE NOT EXISTS (
            SELECT 1 FROM TRN_EL_NTL_LOG_TRAN 
            WHERE CDM_LT_MLPO_REFNUM   = v_refnum_svr
            AND   CDM_LT_REG_NUMBER    = v_register_num
            AND   CDM_LT_CMD           = '2110'
        );
        COMMIT;
        RETURN v_return_message;
    WHEN OTHERS THEN
        v_rc := '0005'; --0005 = ERROR - Other
        v_return_message :=   v_mti_2110|| v_bit_map_2110
                            || LPAD(v_pan_len,2,'0') || v_pan
                            || v_ISOCurrCode || LPAD(v_CurrMinorUnit,1,'0')|| LPAD(nvl(v_CurrValueAmount,0),12,'0')
                            || v_switcher_tan|| v_dtl_trans || v_merchant
                            || v_bank_len|| v_bank_id
                            || v_rc 
                            || v_apd_Len || v_switcher_id || v_register_num || LPAD(v_trans_code,3,'0')
                            || '-'||SQLERRM
                            ;    
        -- nsert lOG DB dan TRANS MAIN
        INSERT INTO TRN_EL_NTL_LOG_TRAN (
            CDM_LT_ID, CDM_LT_CMD, CDM_LT_SID, CDM_LT_CA, CDM_LT_SUBID, CDM_LT_AMOUNT,
            CDM_LT_REFNUM, CDM_LT_MLPO_REFNUM, CDM_LT_STREAM, CDM_LT_LOGGED, CDM_LT_WID,
            CDM_LT_RC, CDM_LT_REG_NUMBER
        )
        SELECT 
            v_refnum_id, v_mti, v_switcher_id,
            (SELECT a.CDC_B_ID 
             FROM MST_BANK a, MST_SWITCHER b
             WHERE SUBSTR(a.CDC_B_ID,1,3) = SUBSTR(b.CDC_S_ID,1,3) 
               AND b.CDC_S_ID = v_switcher_id
               AND ROWNUM = 1),
            NULL, v_CurrValueAmount, v_refnum_sys, v_refnum_svr,
            TO_CLOB(REPLACE(v_return_message, 'ÿ', '')), TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS.FF3'),
            v_width_msg, v_rc, v_register_num
        FROM DUAL
        WHERE NOT EXISTS (
            SELECT 1 FROM TRN_EL_NTL_LOG_TRAN 
            WHERE CDM_LT_MLPO_REFNUM   = v_refnum_svr
            AND   CDM_LT_REG_NUMBER    = v_register_num
            AND   CDM_LT_CMD           = '2110'
        );
        COMMIT;
        RETURN v_return_message;
END F2100_NTL_INQUERY;
/