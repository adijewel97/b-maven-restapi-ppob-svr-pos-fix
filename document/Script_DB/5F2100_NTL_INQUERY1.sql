CREATE OR REPLACE FUNCTION USERADISPPOBNTL.F2100_NTL_INQUERY(
    inquery IN VARCHAR2, vipclient IN VARCHAR2
) RETURN VARCHAR2 
IS 
    -- Deklarasi variabel
    mti           VARCHAR2(4);
    bit_map       VARCHAR2(16);
    pan_len       VARCHAR2(2);
    pan           VARCHAR2(5);
    switcher_tan  VARCHAR2(12);
    dtl_trans     VARCHAR2(14);
    merchant      VARCHAR2(4);
    bank_len      VARCHAR2(2);
    bank_id       VARCHAR2(7);
    apd_len       VARCHAR2(3) := '235';
    switcher_id   VARCHAR2(7);
    register_num  VARCHAR2(13);
    

    return_message VARCHAR2(4000);
    respon_code    VARCHAR2(4);
    vada            int := 0;
    
--    Transaksi
    mti_2110                 VARCHAR2(4) := '2110';
    bit_map_2110             VARCHAR2(16):= '5030004102010004';
    vKD_DIST                 VARCHAR2(2);
    vservice_unit            VARCHAR2(5);
    vNOMOR_REGISTRASI        VARCHAR2(13); 
    vregister_date           VARCHAR2(8); 
    vtrans_code              VARCHAR2(3); -- vKODE_TRANSAKSI       VARCHAR2(3);
    vtrans_name              VARCHAR2(25);
    vregister_expiredate     VARCHAR2(8);
    vSubscriber_id           VARCHAR2(12); 
    vSubscriber_name         VARCHAR2(25);
    vKDGERAK                 VARCHAR2(2);
    vRPTAG                   VARCHAR2(17);
    ISOCurrCode              VARCHAR2(3)  := 360;
    vCurrMinorUnit           VARCHAR2(1)  := 0;
    vCurrValueAmount         VARCHAR2(12) := 0;
    vtrans_amount            VARCHAR2(12) := 0;
    vservbill_minorunit      VARCHAR2(1)  := 0;
    vservbill_value          VARCHAR2(12) := 0;
    vChargeAdminMinorUnit    VARCHAR2(1)  := 0;
    vservice_unitaddress     VARCHAR2(35);
    vservice_unitphone       VARCHAR2(15);
    vtrans_amount_minorunit  VARCHAR2(1) := 0;
    vservbill_ChargeAdminMinorUnit VARCHAR2(1) := 0;
    vservbill_ChargeAdminValue     VARCHAR2(12) := 0;
    vapd2_Len                VARCHAR2(3) := 0;
    vapd2_BillCompType       VARCHAR2(2) := 0;
    vapd2_BillCompMinorunit  VARCHAR2(1) := 0;
    vvapd2_BillCompValue     VARCHAR2(19) := 0;
    info_text                VARCHAR2(999) := '';    
    
--    Log DB
    vCDM_LT_ID           VARCHAR2(32) := '';
    vCDM_LT_MLPO_REFNUM  VARCHAR2(32) := '';
    vCDM_LT_REFNUM       VARCHAR2(12) := '';
    vCDM_LT_WID          VARCHAR2(11) := '47';
       
    v_start_time TIMESTAMP;
    v_end_time TIMESTAMP;
    v_elapsed_time INTERVAL DAY TO SECOND;
BEGIN
    -- Input: 2800001000000101000020241216135329001007008CA01
    -- Input: 2800-0010000001010000-20241216135329-001-007-008CA01
    -- Parsing data berdasarkan posisi substring
    mti                := LPAD(NVL(SUBSTR(inquery, 1,4), '0'),4,'0');
    bit_map            := LPAD(NVL(SUBSTR(inquery, 5,16), '0'),16,'0');
    pan_len            := LPAD(NVL(SUBSTR(inquery, 21,2), '0'),2,'0');
    pan                := LPAD(NVL(SUBSTR(inquery, 23,5), '0'),5,'0');
    switcher_tan       := LPAD(NVL(SUBSTR(inquery, 28,12), '0'),12,'0');
    dtl_trans          := LPAD(NVL(SUBSTR(inquery, 40,14), '0'),14,'0');
    merchant           := LPAD(NVL(SUBSTR(inquery, 54,4), '0'),4,'0');
    bank_len           := LPAD(NVL(SUBSTR(inquery, 58,2), '0'),2,'0');
    bank_id            := LPAD(NVL(SUBSTR(inquery, 60,7), '0'),7,'0');
    switcher_id        := LPAD(NVL(SUBSTR(inquery, 70,7), '0'),7,'0');
    register_num       := LPAD(NVL(SUBSTR(inquery, 77,13), '0'),13,'0');
    
    select F0001_RANDOM_HEX_32 into vCDM_LT_ID  from dual;
    select F0001_RANDOM_HEX_32 into vCDM_LT_MLPO_REFNUM  from dual;
    select TRUNC(DBMS_RANDOM.VALUE(1, 999999999999)) into vCDM_LT_REFNUM  from dual;
    
    vCurrMinorUnit          := 0;
    vtrans_amount_minorunit := 2;
    vservbill_minorunit     := 2;
    vservbill_ChargeAdminMinorUnit := 2;
    vapd2_Len               := '022';
    vapd2_BillCompType      := '01';
    
    --chek log inquery 2800
    --Insert lOG DB dan TRANS MAIN
    INSERT INTO TRN_EL_NTL_LOG_TRAN
    select
         vCDM_LT_ID CDM_LT_ID, mti CDM_LT_CMD, switcher_id CDM_LT_SID
        , ( select a.CDC_B_ID 
            from MST_BANK a, MST_SWITCHER b
            where substr(a.CDC_B_ID,1,3) = substr(b.CDC_S_ID,1,3) 
            and b.CDC_S_ID = switcher_id
            and rownum = 1
           ) CDM_LT_CA
        , null CDM_LT_SUBID, 0 CDM_LT_AMOUNT
        , vCDM_LT_REFNUM  CDM_LT_REFNUM
        , vCDM_LT_MLPO_REFNUM CDM_LT_MLPO_REFNUM
        , TO_CLOB( REPLACE(inquery, 'ÿ', '') ) as CDM_LT_STREAM
        , TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS.FF3') CDM_LT_LOGGED
        , vCDM_LT_WID CDM_LT_WID, respon_code CDM_LT_RC
        , register_num CDM_LT_REG_NUMBER
    from dual;
    commit;

    IF (mti = '2100') THEN
        BEGIN
            v_start_time := SYSTIMESTAMP;
            select KD_DIST, UNITUP, NOMOR_REGISTRASI, substr(TANGGAL_REGISTRASI,1,8) TANGGAL_REGISTRASI, KODE_TRANSAKSI, NAMA_TRANSAKSI, TGLJTTEMPO, IDPEL, NAMA, KDGERAK, RPTAG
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
                into vKD_DIST, vservice_unit, vNOMOR_REGISTRASI, vregister_date, vtrans_code
                     , vtrans_name, vregister_expiredate, vSubscriber_id, vSubscriber_name, vKDGERAK, vCurrValueAmount, respon_code
            from TRN_TRANSAKSI_NONTAGLIS 
            where NOMOR_REGISTRASI = register_num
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
            respon_code := '0015';
        END IF;
                
        BEGIN
            select upper(NAMA_UNIT) NAMA_UNIT, TELEPON, TAG_INFO
                   into  vservice_unitaddress, vservice_unitphone, info_text
            from MST_UNIT
            where UNITUP = vservice_unit;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
            vservice_unitaddress:= '';
            vservice_unitphone  := '';
            info_text           := '';
        END;
        --0005 = ERROR - Other 
        --0011 = ERROR - Need to sign-on
        select count(*) into vada
        from TRN_SWITCHER_SESSION
        where CDC_SS_SID = switcher_id
        and to_char(to_date(CDC_SS_LASTSESSION,'YYYY-MM-DD HH24:MI:SS'),'YYYYMMDD') = to_char(SYSDATE,'YYYYMMDD');
        IF ( nvl(vada,0) = 0) THEN
            respon_code := '0011';
        END IF; 
              
        --0017 = ERROR - Subscriber still have bills to pay 
        --0030 = ERROR - Invalid message
        IF ((LENGTH(inquery) <> 92) and (LENGTH(inquery) <> 93) )THEN
            respon_code := '0030'; 
        END IF;
        
        --0031 = ERROR - Unregistered Bank Code 
        select count(*) into vada
        from MST_BANK a, MST_SWITCHER b
        where substr(a.CDC_B_ID,1,3) = substr(b.CDC_S_ID,1,3) 
        and b.CDC_S_ID = switcher_id
        and a.CDC_B_ID = bank_id
        and rownum = 1;
        IF ( nvl(vada,0) = 0) THEN
            respon_code := '0031';
        END IF;
          
        --0032 = ERROR - Unregistered Switching 
        select count(*) into vada
        from MST_SWITCHER
        where CDC_S_ID = switcher_id;    
        IF ( nvl(vada,0) = 0) THEN
            respon_code := '0032';
        END IF;   
        
        --0033 = ERROR - Unregistered Product
        IF ( substr(pan,-3) <> '504' ) THEN
            respon_code := '0033';
        END IF;
        
        --0034 = ERROR - Unregistered Terminal 
        --0045 = ERROR - Invalid admin charges
         
        --0068 = ERROR - Timeout in Switching
        -- Jika eksekusi lebih dari 2 detik, set respon_code menjadi '0068'
        IF EXTRACT(SECOND FROM v_elapsed_time) > 2 THEN
            respon_code := '0068';  -- Timeout
        END IF;
        
        --0090 = ERROR - Cut-off is in progress
        SELECT count(*) into vada
        FROM MST_EL_NTL_CUTOFF
        WHERE TO_DATE(CDM_CO_END, 'YYYY-MM-DD HH24:MI:SS') <= SYSDATE; 
        IF ( nvl(vada,0) > 0 )  THEN 
            respon_code := '0090';
        END IF;    

--         Menggabungkan hasil parsing menjadi satu string
        IF (respon_code = '0000') then
            vtrans_amount   := vCurrValueAmount;
            vservbill_value := vCurrValueAmount;
            
            return_message :=    mti_2110|| bit_map_2110|| LPAD(pan_len,2,'0') || pan
                                || ISOCurrCode || LPAD(vCurrMinorUnit,1,'0')|| LPAD(vCurrValueAmount,12,'0')
                                || switcher_tan|| dtl_trans || merchant
                                || bank_len|| bank_id|| respon_code || apd_Len
                                || switcher_id
                                || register_num
                                || LPAD(vtrans_code,3,'0')|| RPAD(vtrans_name,25,' ')  || vregister_date
                                || vregister_expiredate || LPAD(nvl(vSubscriber_id,' '),12,' ') || RPAD(nvl(vSubscriber_name,' '),25,' ') || RPAD(vCDM_LT_MLPO_REFNUM,32,' ')
                                || vservice_unit || RPAD(NVL(vservice_unitaddress,' '),35,' ')  || RPAD(nvl(vservice_unitphone,' '),15, ' ')
                                || LPAD(vtrans_amount_minorunit,1,'0')      || LPAD( (vtrans_amount || RPAD('0', TO_NUMBER(LPAD(vtrans_amount_minorunit,1,'0')), '0')), 17,'0')
                                || LPAD(vservbill_minorunit,1,'0') || LPAD( (vservbill_value|| RPAD('0', TO_NUMBER(LPAD(vservbill_minorunit,1,'0')), '0')), 17,'0') 
                                || LPAD(vservbill_ChargeAdminMinorUnit,1,'0') || LPAD( vservbill_ChargeAdminValue, 10,'0' )
                                || LPAD(vapd2_Len,3,'0')|| LPAD(vapd2_BillCompType,2,'0')|| LPAD( vapd2_BillCompMinorunit,1,'0')|| '12'||LPAD(vvapd2_BillCompValue,17,'0')
                                  ; 
        ELSIF ( respon_code = '0048' ) THEN
            return_message :=  mti_2110|| bit_map_2110|| LPAD(pan_len,2,'0') || pan
                                || ISOCurrCode || LPAD(vCurrMinorUnit,1,'0')|| LPAD(vCurrValueAmount,12,'0')
                                || switcher_tan|| dtl_trans || merchant
                                || bank_len|| bank_id|| respon_code || apd_Len
                                || switcher_id
                                || register_num
                                || LPAD(vtrans_code,3,'0')|| RPAD(vtrans_name,25,' ')  || vregister_date
                                || vregister_expiredate
                                ;   
        ELSIF ( respon_code = '0088' ) THEN
            return_message :=  mti_2110|| bit_map_2110|| LPAD(pan_len,2,'0') || pan
                                || ISOCurrCode || LPAD(vCurrMinorUnit,1,'0')|| LPAD(vCurrValueAmount,12,'0')
                                || switcher_tan|| dtl_trans || merchant
                                || bank_len|| bank_id|| respon_code || apd_Len
                                || switcher_id
                                || register_num
                                || LPAD(vtrans_code,3,'0')|| RPAD(vtrans_name,25,' ')  || vregister_date
                                || vregister_expiredate || LPAD(nvl(vSubscriber_id,' '),12,' ') || RPAD(nvl(vSubscriber_name,' '),25,' ') || RPAD(vCDM_LT_MLPO_REFNUM,32,' ')                           
                                || LPAD(length(info_text),3,'0') || info_text
                                ;   
        ELSE
            return_message :=   mti_2110|| bit_map_2110|| LPAD(pan_len,2,'0') || pan
                                || ISOCurrCode || vCurrMinorUnit|| LPAD(vCurrValueAmount,12,'0')
                                || switcher_tan|| dtl_trans || merchant
                                || bank_len|| bank_id
                                || respon_code 
                                || apd_Len || switcher_id || register_num || LPAD(vtrans_code,3,'0')
                                ;                             
        END IF;
        
--        Insert lOG DB dan TRANS MAIN
        INSERT INTO TRN_EL_NTL_LOG_TRAN
        select
             vCDM_LT_ID CDM_LT_ID, mti_2110 CDM_LT_CMD, switcher_id CDM_LT_SID
            , ( select a.CDC_B_ID 
                from MST_BANK a, MST_SWITCHER b
                where substr(a.CDC_B_ID,1,3) = substr(b.CDC_S_ID,1,3) 
                and b.CDC_S_ID = switcher_id
                and rownum = 1
               ) CDM_LT_CA
            , null CDM_LT_SUBID, 0 CDM_LT_AMOUNT
            , vCDM_LT_REFNUM CDM_LT_REFNUM
            , vCDM_LT_MLPO_REFNUM CDM_LT_MLPO_REFNUM
            , TO_CLOB(return_message) as CDM_LT_STREAM
            , TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS.FF3') CDM_LT_LOGGED
            , vCDM_LT_WID CDM_LT_WID, respon_code CDM_LT_RC
            , register_num CDM_LT_REG_NUMBER
        from dual;
        commit;
        
        --Insert TRAN MAIN
        IF (respon_code = '0000') then
            insert into TRN_EL_NTL_TRAN_MAIN
            select vCDM_LT_ID CDM_TM_ID, bank_id CDM_TM_CA, merchant CDM_TM_MERCHANT
                , to_number(nvl(vCDM_LT_REFNUM,0)) CDM_TM_REFNUM, switcher_id CDM_TM_SID
                , register_num CDM_TM_REG_NUMBER, vtrans_code CDM_TM_TRANSACTION_CODE, vtrans_name CDM_TM_TRANSACTION_NAME
                , vregister_date CDM_TM_REG_DATE, vregister_expiredate CDM_TM_EXPIRE_DATE, vSubscriber_id CDM_TM_SUBID, vSubscriber_name CDM_TM_NAME
                , RPAD(vCDM_LT_MLPO_REFNUM,32,' ') CDM_TM_MLPO_REFNUM, null CDM_TM_SWITCH_REFNUM, vservice_unit CDM_TM_UP, vservice_unitphone CDM_TM_UP_PHONE
                , round(nvl(vtrans_amount,0)) as CDM_TM_TRANSACT_AMOUNT
                , round(nvl(vservbill_value,0)) as CDM_TM_BILL_AMOUNT
                , round(nvl(vservbill_ChargeAdminValue,0)) as CDM_TM_ADMIN_CHARGE
                , null CDM_TM_PAID
                , TO_CHAR(SYSTIMESTAMP, 'YYYYMMDDHH24MISS') CDM_TM_TRAN_DT
                , null CDM_TM_SETTLE_D
                , TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS') CDM_TM_SAVED
                , null CDM_TM_LOCKED, null CDM_TM_RECONCIL_ID
                , 0 CDM_TM_FLAG, null CDM_TM_ORIGINAL_DT, null CDM_TM_REVERSED
            from dual;
            commit;
        end if;

        RETURN return_message;
    ELSE
        RETURN inquery;
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        respon_code := '0030'; --0030 = ERROR - Invalid message
        return_message :=   mti_2110|| bit_map_2110|| LPAD(pan_len,2,'0') || pan
                                || ISOCurrCode || vCurrMinorUnit|| LPAD(vCurrValueAmount,12,'0')
                                || switcher_tan|| dtl_trans || merchant
                                || bank_len|| bank_id
                                || respon_code 
                                || apd_Len || switcher_id || register_num || LPAD(vtrans_code,3,'0')
                                ;    
        --Insert lOG DB dan TRANS MAIN
        INSERT INTO TRN_EL_NTL_LOG_TRAN
        select
             vCDM_LT_ID CDM_LT_ID, mti_2110 CDM_LT_CMD, switcher_id CDM_LT_SID
            , ( select a.CDC_B_ID 
                from MST_BANK a, MST_SWITCHER b
                where substr(a.CDC_B_ID,1,3) = substr(b.CDC_S_ID,1,3) 
                and b.CDC_S_ID = switcher_id
                and rownum = 1
               ) CDM_LT_CA
            , null CDM_LT_SUBID, 0 CDM_LT_AMOUNT
            , vCDM_LT_REFNUM CDM_LT_REFNUM
            , vCDM_LT_MLPO_REFNUM CDM_LT_MLPO_REFNUM
            , TO_CLOB(return_message) as CDM_LT_STREAM
            , TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS.FF3') CDM_LT_LOGGED
            , vCDM_LT_WID CDM_LT_WID, respon_code CDM_LT_RC
            , register_num CDM_LT_REG_NUMBER
        from dual;
        commit;
        RETURN return_message;
    WHEN OTHERS THEN
        respon_code := '0005'; --0005 = ERROR - Other
        return_message :=   mti_2110|| bit_map_2110|| LPAD(pan_len,2,'0') || pan
                            || ISOCurrCode || vCurrMinorUnit|| LPAD(vCurrValueAmount,12,'0')
                            || switcher_tan|| dtl_trans || merchant
                            || bank_len|| bank_id
                            || respon_code 
                            || apd_Len || switcher_id || register_num || LPAD(vtrans_code,3,'0')
                            ;    
--        Insert lOG DB dan TRANS MAIN
        INSERT INTO TRN_EL_NTL_LOG_TRAN
        select
             vCDM_LT_ID CDM_LT_ID, mti_2110 CDM_LT_CMD, switcher_id CDM_LT_SID
            , ( select a.CDC_B_ID 
                from MST_BANK a, MST_SWITCHER b
                where substr(a.CDC_B_ID,1,3) = substr(b.CDC_S_ID,1,3) 
                and b.CDC_S_ID = switcher_id
                and rownum = 1
               ) CDM_LT_CA
            , null CDM_LT_SUBID, 0 CDM_LT_AMOUNT
            , TRUNC(DBMS_RANDOM.VALUE(1, 9999999)) CDM_LT_REFNUM
            , vCDM_LT_MLPO_REFNUM CDM_LT_MLPO_REFNUM
            , TO_CLOB(return_message) as CDM_LT_STREAM
            , TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS.FF3') CDM_LT_LOGGED
            , vCDM_LT_WID CDM_LT_WID, respon_code CDM_LT_RC
            , register_num CDM_LT_REG_NUMBER
        from dual;
        commit;
        RETURN return_message;
END F2100_NTL_INQUERY;
/