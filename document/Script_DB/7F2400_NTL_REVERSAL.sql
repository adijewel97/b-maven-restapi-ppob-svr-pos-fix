CREATE OR REPLACE FUNCTION USERADISPPOBNTL.F2400_NTL_REVERSAL (
    inquery IN VARCHAR2, vipclient IN VARCHAR2
) RETURN VARCHAR2 
IS 
    -- Deklarasi variabel untuk parsing
    v_mti                           VARCHAR2(4);
    v_bit_map                       VARCHAR2(16);
    v_pan_len                       VARCHAR2(2);
    v_pan                           VARCHAR2(5);
    v_CurrISOCode                   VARCHAR2(3);
    v_CurrMinorUnit                 VARCHAR2(1);
    v_CurrValueAmount               VARCHAR2(12);
    v_switcher_tan                  VARCHAR2(12);
    v_dtl_trans                     VARCHAR2(14);
    v_merchant                      VARCHAR2(4);
    v_bank_len                      VARCHAR2(2);
    v_bank_id                       VARCHAR2(7);
    v_apd_len                       VARCHAR2(3);
    v_switcher_id                   VARCHAR2(7);
    v_register_num                  VARCHAR2(13);
    v_trans_code                    VARCHAR2(3);
    v_trans_name                    VARCHAR2(25);
    v_register_date                 VARCHAR2(8);
    v_register_expiredate           VARCHAR2(8);
    v_Subscriber_id                 VARCHAR2(12);
    v_Subscriber_name               VARCHAR2(25);
    v_refnum_svr                    VARCHAR2(32);
    v_refnum_switcher               VARCHAR2(32);
    v_service_unit                  VARCHAR2(5);
    v_service_unitaddress           VARCHAR2(35);
    v_service_unitphone             VARCHAR2(15);
    v_trans_amount_minorunit        VARCHAR2(1);
    v_trans_amount                  VARCHAR2(17);
    v_servbill_minorunit            VARCHAR2(1);
    v_servbill_value                VARCHAR2(17);
    v_servbill_ChargeAdminMinorUnit VARCHAR2(1);
    v_servbill_ChargeAdminValue     VARCHAR2(10);
    v_apd_len_2200                  VARCHAR2(2);
    v_mti_2200                      VARCHAR2(4);
    v_switcher_tan_2200             VARCHAR2(12);
    v_date_settlement_2200          VARCHAR2(14);
    v_bank_id_2200                  VARCHAR2(7);
    v_apd2_len                      VARCHAR2(3);
    v_apd2_BillCompType             VARCHAR2(2);
    v_apd2_BillCompMinorunit        VARCHAR2(1);
    v_apd2_BillCompValue            VARCHAR2(19);
    v_return_message CLOB; -- Menyimpan hasil JSON untuk dikembalikan

    -- Variabel JSON
    json_data JSON_OBJECT_T := JSON_OBJECT_T();
    
    -- Daftar field menggunakan SYS.ODCIVARCHAR2LIST
    field_names SYS.ODCIVARCHAR2LIST := SYS.ODCIVARCHAR2LIST(
        'mti', 'bit_map', 'pan_len', 'pan', 'CurrISOCode', 'CurrMinorUnit', 'CurrValueAmount',
        'switcher_tan', 'dtl_trans', 'merchant', 'bank_len', 'bank_id', 'apd_len', 'switcher_id',
        'register_num', 'trans_code', 'trans_name', 'register_date', 'register_expiredate',
        'Subscriber_id', 'Subscriber_name', 'refnum_svr', 'refnum_switcher', 'service_unit',
        'service_unitaddress', 'service_unitphone', 'trans_amount_minorunit', 'trans_amount',
        'servbill_minorunit', 'servbill_value', 'servbill_ChargeAdminMinorUnit', 'servbill_ChargeAdminValue',
        'apd_len_2200', 'mti_2200', 'switcher_tan_2200', 'date_settlement_2200', 'bank_id_2200',
        'apd2_len', 'apd2_BillCompType', 'apd2_BillCompMinorunit', 'apd2_BillCompValue'
    );

    -- Panjang masing-masing field menggunakan SYS.ODCINUMBERLIST
    field_lengths SYS.ODCINUMBERLIST := SYS.ODCINUMBERLIST(
        4, 16, 2, 5, 3, 1, 12, 12, 14, 4, 2, 7, 3, 7, 13, 3, 25, 8, 8, 12, 25, 
        32, 32, 5, 35, 15, 1, 17, 1, 17, 1, 10, 2, 4, 12, 14, 7, 3, 2, 1, 19
    );

    start_pos NUMBER := 1;
    field_value VARCHAR2(50);
    
    -- Respon 2410
    v_mti_2410        VARCHAR2(4)     := '2410';
    v_bit_map_2410    VARCHAR2(16)    := '5030004102010104';
    v_date_settlement VARCHAR2(8)     := to_char(sysdate,'YYYYMMDD');
    v_rc              VARCHAR2(4)     := '0000';
    v_info_text_len   VARCHAR2(3)     := '000';
    v_info_text       VARCHAR2(999)   := '';
    v_width_msg       int             := 123;
    --LOG
    v_refnum_id       VARCHAR2(50)    := '';
    v_refnum_sys      VARCHAR2(12)    := '';
    v_kdgerak         VARCHAR2(2)     := '';
    v_rptag           VARCHAR2(12)    := 0;
    vada              int             := 0;

    v_start_time TIMESTAMP;
    v_end_time   TIMESTAMP;
    v_elapsed_time INTERVAL DAY TO SECOND;   
BEGIN       
    --1) abil input parsing Loop untuk memproses setiap field
    FOR i IN 1 .. field_names.COUNT LOOP
        -- Pastikan tidak membaca melebihi panjang string
        IF start_pos + field_lengths(i) - 1 <= LENGTH(inquery) THEN
            field_value := (SUBSTR(inquery, start_pos, field_lengths(i)));
            json_data.PUT(field_names(i), field_value);
            
            -- Menyimpan data ke variabel yang sesuai
            CASE field_names(i)
                WHEN 'mti'                           THEN v_mti                           := field_value;
                WHEN 'bit_map'                       THEN v_bit_map                       := field_value;
                WHEN 'pan_len'                       THEN v_pan_len                       := field_value;
                WHEN 'pan'                           THEN v_pan                           := field_value;
                WHEN 'CurrISOCode'                   THEN v_CurrISOCode                   := field_value;
                WHEN 'CurrMinorUnit'                 THEN v_CurrMinorUnit                 := field_value;
                WHEN 'CurrValueAmount'               THEN v_CurrValueAmount               := field_value;
                WHEN 'switcher_tan'                  THEN v_switcher_tan                  := field_value;
                WHEN 'dtl_trans'                     THEN v_dtl_trans                     := field_value;
                WHEN 'merchant'                      THEN v_merchant                      := field_value;
                WHEN 'bank_len'                      THEN v_bank_len                      := field_value;
                WHEN 'bank_id'                       THEN v_bank_id                       := field_value;
                WHEN 'apd_len'                       THEN v_apd_len                       := field_value;
                WHEN 'switcher_id'                   THEN v_switcher_id                   := field_value;
                WHEN 'register_num'                  THEN v_register_num                  := field_value;
                WHEN 'trans_code'                    THEN v_trans_code                    := field_value;
                WHEN 'trans_name'                    THEN v_trans_name                    := field_value;
                WHEN 'register_date'                 THEN v_register_date                 := field_value;
                WHEN 'register_expiredate'           THEN v_register_expiredate           := field_value;
                WHEN 'Subscriber_id'                 THEN v_Subscriber_id                 := field_value;
                WHEN 'Subscriber_name'               THEN v_Subscriber_name               := field_value;
                WHEN 'refnum_svr'                    THEN v_refnum_svr                    := field_value;
                WHEN 'refnum_switcher'               THEN v_refnum_switcher               := field_value;
                WHEN 'service_unit'                  THEN v_service_unit                  := field_value;
                WHEN 'service_unitaddress'           THEN v_service_unitaddress           := field_value;
                WHEN 'service_unitphone'             THEN v_service_unitphone             := field_value;
                WHEN 'trans_amount_minorunit'        THEN v_trans_amount_minorunit        := field_value;
                WHEN 'trans_amount'                  THEN v_trans_amount                  := field_value;
                WHEN 'servbill_minorunit'            THEN v_servbill_minorunit            := field_value;
                WHEN 'servbill_value'                THEN v_servbill_value                := field_value;
                WHEN 'servbill_ChargeAdminMinorUnit' THEN v_servbill_ChargeAdminMinorUnit := field_value;
                WHEN 'servbill_ChargeAdminValue'     THEN v_servbill_ChargeAdminValue     := field_value;
                WHEN 'apd_len_2200'                  THEN v_apd_len_2200                  := field_value;
                WHEN 'mti_2200'                      THEN v_mti_2200                      := field_value;
                WHEN 'switcher_tan_2200'             THEN v_switcher_tan_2200             := field_value;
                WHEN 'date_settlement_2200'          THEN v_date_settlement_2200          := field_value;
                WHEN 'bank_id_2200'                  THEN v_bank_id_2200                  := field_value;
                WHEN 'apd2_len'                      THEN v_apd2_len                      := field_value;
                WHEN 'apd2_BillCompType'             THEN v_apd2_BillCompType             := field_value;
                WHEN 'apd2_BillCompMinorunit'        THEN v_apd2_BillCompMinorunit        := field_value;
                WHEN 'apd2_BillCompValue'            THEN v_apd2_BillCompValue            := field_value;
            END CASE;

            -- Pindahkan posisi ke field berikutnya
            start_pos := start_pos + field_lengths(i);
        ELSE
            json_data.PUT(field_names(i), '');
            EXIT;
        END IF;
    END LOOP;
    
    --2) chek log inquery 2400
    IF (v_mti = '2400') or (v_mti = '2401') THEN
         IF (v_mti = '2400') THEN
         v_mti_2410        := '2410';
         v_bit_map_2410     := '5030004102010104';
        ELSIF  (v_mti = '2401') THEN
         v_mti_2410         := '2411';
         v_bit_map_2410     := '5030004102010104';
        END IF;
        
        v_start_time := SYSTIMESTAMP;  
        --chek sumber data transaksi
        -------------------------------------------------------------------------      
        BEGIN
            select UNITUP, NOMOR_REGISTRASI, substr(TANGGAL_REGISTRASI,1,8) TANGGAL_REGISTRASI, KODE_TRANSAKSI, NAMA_TRANSAKSI, TGLJTTEMPO, IDPEL, NAMA, KDGERAK, RPTAG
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
                     , v_kdgerak, v_rptag, v_rc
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
        
        -- cari log 2100
        -- v_refnum_id    := ''; v_refnum_sys   := '';    
        -- 0098 = ERROR - PLN Reference Number is not valid
        BEGIN
            select  CDM_LT_ID, CDM_LT_REFNUM into v_refnum_id, v_refnum_sys
            from TRN_EL_NTL_LOG_TRAN
            where  CDM_LT_MLPO_REFNUM   = v_refnum_svr
            and    CDM_LT_REG_NUMBER    = v_register_num
            and    CDM_LT_CMD           = '2210';
            
--            Insert lOG DB dan TRANS MAIN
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
                WHERE CDM_LT_ID = v_refnum_id
                AND   CDM_LT_CMD           = v_mti
            );
            COMMIT;
        EXCEPTION
        WHEN NO_DATA_FOUND THEN
            v_RC := '0098';
        END;
    END IF;
    
--    3)  Pengolahan proses lunas
    BEGIN
            select upper(NAMA_UNIT) NAMA_UNIT, TELEPON, TAG_INFO
                   into  v_service_unitaddress, v_service_unitphone, v_info_text
            from MST_UNIT
            where UNITUP = v_service_unit;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
            v_service_unitaddress:= '';
            v_service_unitphone  := '';
            v_info_text          := '';
        END;        
        v_info_text_len := LPAD(length(v_info_text),3,'0');
    
--    1)  update dan RC Chek
--    0000 = successful 0005 = ERROR - Other
--    0011 = ERROR - Need to sign-on
    select count(*) into vada
    from TRN_SWITCHER_SESSION
    where CDC_SS_SID = v_switcher_id
    and to_char(to_date(CDC_SS_LASTSESSION,'YYYY-MM-DD HH24:MI:SS'),'YYYYMMDD') = to_char(SYSDATE,'YYYYMMDD');
    IF ( nvl(vada,0) = 0) THEN
        v_rc := '0011';
    END IF; 
--0012 = ERROR - Settlement had been done
--jika reveprsal misal lebih 5 dari stle_date payment TRAN_MAIN CDM_TM_PAID > 5 menit
    SELECT count(*) into vada
    FROM TRN_EL_NTL_TRAN_MAIN
    WHERE  CDM_TM_MLPO_REFNUM = v_refnum_svr
    and (SYSDATE - TO_DATE(CDM_TM_PAID, 'YYYY-MM-DD HH24:MI:SS')) * 24 * 60 > 5;
    IF ( nvl(vada,0) > 0) THEN
        v_rc := '0012';
    END IF; 
--    0013 = ERROR - Invalid Transaction Amount
    IF (v_rptag <> round(substr(v_CurrValueAmount, 1, length(v_CurrValueAmount)-round(v_CurrMinorUnit)))) THEN
        v_rc := '0013';    
    END iF;    
--    0030 = ERROR - Invalid message 0031 = ERROR - Unregistered Bank Code
    IF ((LENGTH(inquery) <> 416) and (LENGTH(inquery) <> 417) )THEN
        v_rc := '0030'; 
    END IF;
--    0032 = ERROR - Unregistered Switching
    select count(*) into vada
    from MST_SWITCHER
    where CDC_S_ID = v_switcher_id;    
    IF ( nvl(vada,0) = 0) THEN
        v_rc := '0032';
    END IF; 
--    0033 = ERROR - Unregistered Product 0048 = ERROR - Registration is expired
    IF ( substr(v_pan,-3) <> '504' ) THEN
        v_rc := '0033';
    END IF;
--    0063 = ERROR - No payment 
    IF (v_rc = '0000') THEN
        v_rc := '0063';
    END IF;
--    0068 = ERROR - Timeout
    IF EXTRACT(SECOND FROM v_elapsed_time) > 2 THEN
        v_rc := '0068';  -- Timeout
    END IF;
--    0088  data harus lunas
    IF (v_rc = '0088') THEN
       v_rc := '0000';
    END iF;
--    0090 = ERROR - Cut-off is in progress 
    SELECT count(*) into vada
    FROM MST_EL_NTL_CUTOFF
    WHERE TO_DATE(CDM_CO_END, 'YYYY-MM-DD HH24:MI:SS') <= SYSDATE; 
    IF ( nvl(vada,0) > 0 )  THEN 
        v_rc := '0090';
    END IF;
--    0093 = ERROR - Invalid Switcher Trace Audit Number
    select  count(*) into vada
    from TRN_EL_NTL_TRAN_MAIN
    where  CDM_TM_MLPO_REFNUM   = v_refnum_svr
    and    CDM_TM_REG_NUMBER    = v_register_num
--    and    CDM_TM_SWITCH_REFNUM = v_refnum_switcher
    and    CDM_TM_FLAG          = 1;   
    IF ( nvl(vada,0) = 0 or nvl(v_refnum_switcher,'X') = 'X')  THEN 
        v_rc := '0093';
    END IF;
--    0094 = ERROR - Reversal had been done
    select count(*) into vada
    from TRN_EL_NTL_LOG_TRAN
    where CDM_LT_MLPO_REFNUM = v_refnum_svr
    and CDM_LT_SID           = v_switcher_id
    and CDM_LT_CMD           = '2410'
    and CDM_LT_RC            = '0000';
    IF ( (nvl(vada,0) > 0) and (v_mti = '2400') ) THEN
        v_rc := '0094';
    END IF;
    select count(*) into vada
    from TRN_EL_NTL_LOG_TRAN
    where CDM_LT_MLPO_REFNUM = v_refnum_svr
    and CDM_LT_SID           = v_switcher_id
    and CDM_LT_CMD           = '2411';
    IF ( (nvl(vada,0) > 0) and (v_mti = '2401') ) THEN
        v_rc := '0094';
    END IF;
--    0097 = ERROR - Invalid original data element
    select count(*) into vada
    from TRN_EL_NTL_LOG_TRAN
    where CDM_LT_MLPO_REFNUM = v_refnum_svr
    and CDM_LT_SID           = v_switcher_id
    and CDM_LT_CMD           = v_mti_2200;
    IF round(v_apd_len_2200) <> round(length(v_mti_2200||v_switcher_tan_2200||v_date_settlement_2200||v_bank_id_2200)) THEN
        v_rc := '0097';
    END IF;
--0032 = ERROR - Unregistered Switching
    select count(*) into vada
    from MST_BANK a, MST_SWITCHER b
    where substr(a.CDC_B_ID,1,3) = substr(b.CDC_S_ID,1,3) 
    and b.CDC_S_ID = v_switcher_id
    and a.CDC_B_ID = v_bank_id
    and rownum = 1;
    IF ( nvl(vada,0) = 0) THEN
        v_rc := '0032';
    END IF;
--    0098 = ERROR - PLN Reference Number is not valid
    select count(*) into vada
    from TRN_EL_NTL_LOG_TRAN
    where CDM_LT_MLPO_REFNUM = v_refnum_svr
    and CDM_LT_CMD = '2110'
    and CDM_LT_RC <> '0000';
    IF ( nvl(vada,0) > 0) THEN
        v_rc := '0098';
    END IF;
--    4) Konversi JSON ke CLOB --    json_data.TO_CLOB();
    IF (v_RC = '0000') THEN
        v_return_message :=  
                            v_mti_2410 || v_bit_map_2410 || v_pan_len  || v_pan  
                            || v_CurrISOCode  || v_CurrMinorUnit  || v_CurrValueAmount  
                            || v_switcher_tan  || v_dtl_trans  || v_merchant  || v_bank_len 
                            || v_bank_id  || v_rc  || v_apd_len  || v_switcher_id  || v_register_num  || LPAD(v_trans_code,3,'0')
                            || RPAD(v_trans_name,25,' ')  || v_register_date  || v_register_expiredate  
                            || LPAD(nvl(v_subscriber_id,' '),12,' ') || RPAD(nvl(v_subscriber_name,' '),25,' ')  
                            || v_refnum_svr  || v_refnum_switcher  
                            || v_service_unit ||  RPAD(NVL(v_service_unitaddress,' '),35,' ')  || RPAD(nvl(v_service_unitphone,' '),15, ' ')  
                            || v_trans_amount_minorunit || v_trans_amount || v_servbill_minorunit  || v_servbill_value  
                            || v_servbill_ChargeAdminMinorUnit  || v_servbill_ChargeAdminValue  
                            || v_apd_len_2200 || v_mti_2200  || v_switcher_tan_2200  || v_date_settlement_2200  || v_bank_id_2200 
                            || v_apd2_len  || v_apd2_BillCompType  || v_apd2_BillCompMinorunit  || v_apd2_BillCompValue
                            ;
    ELSE
        v_info_text     := '';        
        v_info_text_len := LPAD(length(v_info_text),3,'0');
        
        v_return_message := 
                            v_mti_2410 || v_bit_map_2410 || v_pan_len  || v_pan  
                            || v_CurrISOCode  || v_CurrMinorUnit  || v_CurrValueAmount  
                            || v_switcher_tan  || v_dtl_trans  || v_merchant  || v_bank_len 
                            || v_bank_id  || v_rc  || v_apd_len  || v_switcher_id  || v_register_num  || LPAD(v_trans_code,3,'0')
                            || RPAD(v_trans_name,25,' ')  || v_register_date  || v_register_expiredate  
                            || LPAD(nvl(v_subscriber_id,' '),12,' ') || RPAD(nvl(v_subscriber_name,' '),25,' ')  
                            || v_refnum_svr  || v_refnum_switcher  
                            || v_service_unit ||  RPAD(NVL(v_service_unitaddress,' '),35,' ')  || RPAD(nvl(v_service_unitphone,' '),15, ' ')  
                            || v_trans_amount_minorunit || v_trans_amount || v_servbill_minorunit  || v_servbill_value  
                            || v_servbill_ChargeAdminMinorUnit  || v_servbill_ChargeAdminValue  
                            || v_apd_len_2200 || v_mti_2200  || v_switcher_tan_2200  || v_date_settlement_2200  || v_bank_id_2200 
                            || v_apd2_len  || v_apd2_BillCompType  || v_apd2_BillCompMinorunit  || v_apd2_BillCompValue
                    ;
    END IF;
    
    BEGIN
--        Insert lOG DB dan TRANS MAIN
        INSERT INTO TRN_EL_NTL_LOG_TRAN (
            CDM_LT_ID, CDM_LT_CMD, CDM_LT_SID, CDM_LT_CA, CDM_LT_SUBID, CDM_LT_AMOUNT,
            CDM_LT_REFNUM, CDM_LT_MLPO_REFNUM, CDM_LT_STREAM, CDM_LT_LOGGED, CDM_LT_WID,
            CDM_LT_RC, CDM_LT_REG_NUMBER
        )
        SELECT 
            v_refnum_id, v_mti_2410, v_switcher_id,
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
            AND   CDM_LT_CMD           = v_mti_2410
        );
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            rollback;           
    END;
    
    BEGIN
        --Insert TRAN MAIN
        IF (v_rc = '0000') then
            -- jika berhasil flag lunas table sumber data
            -------------------------------------------------------------------------
            UPDATE TRN_TRANSAKSI_NONTAGLIS
            SET   KDGERAK    = '12'
                , TGLBAYAR   = null
                , JAMBAYAR   = null
                , TGLTRANS   = null
                , USERID     = null
                , REFNUM     = null
                , SREFNUM    = null
                , MERCHANT   = null
                , TGLSETTLE  = null
            WHERE NOMOR_REGISTRASI = v_register_num;
            commit;
            
--            update train main
            update TRN_EL_NTL_TRAN_MAIN
            SET    CDM_TM_SETTLE_D      = '00000000', CDM_TM_FLAG = '2',
                   CDM_TM_SWITCH_REFNUM = v_refnum_switcher,
                   CDM_TM_PAID          = to_char(SYSDATE,'YYYY-MM-DD HH24:MI:SS'),
                   CDM_TM_REVERSED      = to_char(SYSDATE,'YYYY-MM-DD HH24:MI:SS')
            where  CDM_TM_MLPO_REFNUM   = v_refnum_svr
            and    CDM_TM_ID            = v_refnum_id;            
            commit; 
        end if;
    EXCEPTION
        WHEN OTHERS THEN
            rollback;           
    END;
                       
    -- Return hasil parsing dalam format JSON
    RETURN v_return_message;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        v_rc := '0030'; --0030 = ERROR - Invalid message
        v_return_message := v_mti_2410 || v_bit_map_2410
                            || v_pan_len || v_pan || v_CurrISOCode || LPAD(v_CurrMinorUnit,1,'0')|| LPAD(v_CurrValueAmount,12,'0') || v_switcher_tan 
                            || v_dtl_trans || v_date_settlement || v_merchant || v_bank_len || v_bank_id || v_RC 
                            || v_apd_Len || v_switcher_id || v_register_num || LPAD(v_trans_code,3,'0') || RPAD(v_trans_name,25,' ') 
                            || v_register_date || v_register_expiredate || LPAD(nvl(v_subscriber_id,' '),12,' ') || RPAD(nvl(v_subscriber_name,' '),25,' ') 
                            || v_refnum_svr || v_refnum_switcher 
                            || v_service_unit || RPAD(NVL(v_service_unitaddress,' '),35,' ')  || RPAD(nvl(v_service_unitphone,' '),15, ' ')
                            || v_trans_amount_minorunit || v_trans_amount 
                            || v_servbill_minorunit || v_servbill_value || v_servbill_ChargeAdminMinorUnit 
                            || v_servbill_ChargeAdminValue || v_apd2_Len || v_apd2_BillCompType 
                            || v_apd2_BillCompMinorunit || v_apd2_BillCompValue 
                            || v_info_text_len || v_info_text
                            ;
                             
--        Insert lOG DB dan TRANS MAIN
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
            AND   CDM_LT_CMD           = v_mti_2410
        );
        COMMIT;
        RETURN v_return_message;
    WHEN OTHERS THEN
        v_rc := '0005'; --0005 = ERROR - Other
        v_return_message :=  
                            v_mti_2410 || v_bit_map_2410
                            || v_pan_len || v_pan || v_CurrISOCode || LPAD(v_CurrMinorUnit,1,'0')|| LPAD(v_CurrValueAmount,12,'0') || v_switcher_tan 
                            || v_dtl_trans || v_date_settlement || v_merchant || v_bank_len || v_bank_id || v_RC 
                            || v_apd_Len || v_switcher_id || v_register_num || LPAD(v_trans_code,3,'0') || RPAD(v_trans_name,25,' ') 
                            || v_register_date || v_register_expiredate || LPAD(nvl(v_subscriber_id,' '),12,' ') || RPAD(nvl(v_subscriber_name,' '),25,' ') 
                            || v_refnum_svr || v_refnum_switcher 
                            || v_service_unit || RPAD(NVL(v_service_unitaddress,' '),35,' ')  || RPAD(nvl(v_service_unitphone,' '),15, ' ')
                            || v_trans_amount_minorunit || v_trans_amount 
                            || v_servbill_minorunit || v_servbill_value || v_servbill_ChargeAdminMinorUnit 
                            || v_servbill_ChargeAdminValue || v_apd2_Len || v_apd2_BillCompType 
                            || v_apd2_BillCompMinorunit || v_apd2_BillCompValue 
                            || v_info_text_len || v_info_text
                            ; 
--         nsert lOG DB dan TRANS MAIN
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
            AND   CDM_LT_CMD           = v_mti_2410
        );
        COMMIT;
        RETURN v_return_message;
END F2400_NTL_REVERSAL; 
/