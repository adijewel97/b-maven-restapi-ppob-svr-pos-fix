CREATE OR REPLACE FUNCTION USERADISPPOBNTL.F2800_NTL_INQUERY(
    inquery IN VARCHAR2, vipclient IN VARCHAR2
) RETURN VARCHAR2 
IS 
    -- Deklarasi variabel
    mti            VARCHAR2(4);
    bit_map        VARCHAR2(16);
    dtl_trans      VARCHAR2(14);
    respon_code    VARCHAR2(4);
    action_code    VARCHAR2(3);
    mti_len        VARCHAR2(3);
    switcher_id    VARCHAR2(7);
    return_message VARCHAR2(4000);
    vada            int := 0;
    
    mti_2810       VARCHAR2(4) := '2810';
    bit_map_2810   VARCHAR2(16):= '4030004100010000';
    vCDM_LT_ID           VARCHAR2(32) := '';
    vCDM_LT_MLPO_REFNUM  VARCHAR2(32) := '';
    vCDM_LT_REFNUM       VARCHAR2(12) := '';
    vCDM_LT_WID          VARCHAR2(11) := '47';
BEGIN
    -- Input: 2800001000000101000020241216135329001007008CA01
    -- Input: 2800-0010000001010000-20241216135329-001-007-008CA01
    -- Parsing data berdasarkan posisi substring
    mti         := NVL(SUBSTR(inquery, 1, 4), '0000');
    bit_map     := NVL(SUBSTR(inquery, 5, 16), '0000000000000000');
    dtl_trans   := NVL(SUBSTR(inquery, 21, 14), '00000000000000');
    action_code := NVL(SUBSTR(inquery, 35, 3), '000');
    mti_len     := NVL(SUBSTR(inquery, 38, 3), '000');
    switcher_id := NVL(SUBSTR(inquery, 41, 7), '0000000');
    
    select F0001_RANDOM_HEX_32 into vCDM_LT_ID  from dual;
    select F0001_RANDOM_HEX_32 into vCDM_LT_MLPO_REFNUM  from dual;
    select TRUNC(DBMS_RANDOM.VALUE(1, 999999999999)) into vCDM_LT_REFNUM  from dual;
    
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
        , vCDM_LT_WID CDM_LT_WID, null CDM_LT_RC, null CDM_LT_REG_NUMBER
    from dual;
    commit;

    IF (mti = '2800') THEN
        respon_code := '0000';  -- Hardcoded response code
        --    Inquery = 28100010000003010000202412161353290000001007008CA01
        --    0030 = ERROR - Invalid message
        IF ((LENGTH(inquery) <> 47) and (action_code not in ('001','002','301')) )THEN
            respon_code := '0030'; 
        END IF;        
        
        --    0032 = ERROR - Unregistered Switching
        select count(*) into vada
        from MST_SWITCHER
        where CDC_S_ID = switcher_id;    
        IF ( nvl(vada,0) = 0) THEN
            respon_code := '0032';
        END IF;   
        
        select count(*) into vada
        from MST_BANK a, MST_SWITCHER b
        where substr(a.CDC_B_ID,1,3) = substr(b.CDC_S_ID,1,3) 
        and b.CDC_S_ID = switcher_id
        and rownum = 1;
        IF ( nvl(vada,0) = 0) THEN
            respon_code := '0032';
        END IF;
        
        --    0090 = ERROR - Cut-off is in progress
        SELECT count(*) into vada
        FROM MST_EL_NTL_CUTOFF
        WHERE TO_DATE(CDM_CO_END, 'YYYY-MM-DD HH24:MI:SS') <= SYSDATE;   
        
        IF ( nvl(vada,0) > 0 )  THEN 
            respon_code := '0090';
        END IF;
        
        -- netman login
        IF ( action_code = '001' ) THEN
            select count(*) into vada
            from TRN_SWITCHER_SESSION
            where CDC_SS_SID = switcher_id
            and to_char(to_date(CDC_SS_LASTSESSION,'YYYY-MM-DD HH24:MI:SS'), 'YYYYMMDD') = to_char(sysdate,'YYYYMMDD');
            
            IF ( (nvl(vada,0) = 0) and (respon_code = '0000') ) THEN
                --lakukan insert ke table session
                insert into TRN_SWITCHER_SESSION (CDC_SS_SID, CDC_S_ID, CDC_SS_SESSION, CDC_SS_LASTSESSION, CDC_SS_IP)
                values (switcher_id, null, switcher_id||vipclient, to_char(sysdate,'YYYY-MM-DD HH24:MI:SS'), vipclient );
                commit;
            else 
                --udpdate CDC_SS_LASTSESSION tanggal login terkahir
                update TRN_SWITCHER_SESSION
                set CDC_SS_LASTSESSION = to_char(sysdate,'YYYY-MM-DD HH24:MI:SS')
                where CDC_SS_SID = switcher_id
                and to_char(to_date(CDC_SS_LASTSESSION,'YYYY-MM-DD HH24:MI:SS'),'YYYYMMDD') = to_char(SYSDATE,'YYYYMMDD');
                commit;
            END IF; 
        END IF;
        
        IF ( action_code = '002' ) THEN
            select count(*) into vada
            from TRN_SWITCHER_SESSION
            where CDC_SS_SID = switcher_id
            and to_char(to_date(CDC_SS_LASTSESSION,'YYYY-MM-DD HH24:MI:SS'),'YYYYMMDD') = to_char(SYSDATE,'YYYYMMDD');
            IF ( nvl(vada,0) > 0) THEN
                 --Delete CDC_SS_LASTSESSION tanggal login terkahir
                delete TRN_SWITCHER_SESSION a
                where CDC_SS_SID = switcher_id
                and to_char(to_date(CDC_SS_LASTSESSION,'YYYY-MM-DD HH24:MI:SS'),'YYYYMMDD') = to_char(SYSDATE,'YYYYMMDD');
                commit;
            END IF; 
        END IF;
        
    --    0011 = ERROR - Need to sign-on
        -- jika netman echo
        IF ( action_code = '301' ) THEN
            select count(*) into vada
            from TRN_SWITCHER_SESSION
            where CDC_SS_SID = switcher_id
            and to_char(to_date(CDC_SS_LASTSESSION,'YYYY-MM-DD HH24:MI:SS'),'YYYYMMDD') = to_char(SYSDATE,'YYYYMMDD');
            IF ( nvl(vada,0) = 0) THEN
                respon_code := '0011';
            END IF; 
        END IF;
        
        -- Menggabungkan hasil parsing menjadi satu string
        return_message := mti_2810 || bit_map_2810 || dtl_trans || respon_code || action_code || mti_len || switcher_id;
        
        --Insert lOG DB dan TRANS MAIN
        INSERT INTO TRN_EL_NTL_LOG_TRAN
        select
             vCDM_LT_ID CDM_LT_ID, mti_2810 CDM_LT_CMD, switcher_id CDM_LT_SID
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
            , vCDM_LT_WID CDM_LT_WID, respon_code CDM_LT_RC, null CDM_LT_REG_NUMBER
        from dual;
        commit;

        RETURN return_message;
    ELSE
        RETURN inquery;
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        respon_code := '0030'; --0030 = ERROR - Invalid message
        return_message := mti || bit_map || dtl_trans || respon_code || action_code || mti_len || switcher_id;
        --Insert lOG DB dan TRANS MAIN
        INSERT INTO TRN_EL_NTL_LOG_TRAN
        select
             vCDM_LT_ID CDM_LT_ID, mti_2810 CDM_LT_CMD, switcher_id CDM_LT_SID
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
            , vCDM_LT_WID CDM_LT_WID, respon_code CDM_LT_RC, null CDM_LT_REG_NUMBER
        from dual;
        commit;
        RETURN return_message;
    WHEN OTHERS THEN
        respon_code := '0005'; --0005 = ERROR - Other
        return_message := mti || bit_map || dtl_trans || respon_code || action_code || mti_len || switcher_id;
        --Insert lOG DB dan TRANS MAIN
        INSERT INTO TRN_EL_NTL_LOG_TRAN
        select
             vCDM_LT_ID CDM_LT_ID, mti_2810 CDM_LT_CMD, switcher_id CDM_LT_SID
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
            , vCDM_LT_WID CDM_LT_WID, respon_code CDM_LT_RC, null CDM_LT_REG_NUMBER
        from dual;
        commit;
        RETURN return_message;
END F2800_NTL_INQUERY;
/