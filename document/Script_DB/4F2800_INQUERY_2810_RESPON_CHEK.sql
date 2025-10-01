--------------------------------------------------------------------------------
--1) cjek rc 0090 = ERROR - Cut-off is in progress
-- update 2023-01-30 20:37:00 menjadi now+1 : 2025-02-13 00:37:00
SELECT a.*, rowid
--   ,TO_DATE(CDM_CO_END, 'YYYY-MM-DD HH24:MI:SS') end
--   ,TO_CHAR(SYSDATE, 'YYYY-MM-DD ')||'23:59:59' now 
--   ,CASE 
--    WHEN TO_DATE(CDM_CO_END, 'YYYY-MM-DD HH24:MI:SS') > SYSDATE THEN '0000'
--    WHEN TO_DATE(CDM_CO_END, 'YYYY-MM-DD HH24:MI:SS') <= SYSDATE THEN '0090'
--   END rc-- into respon_code
FROM MST_EL_NTL_CUTOFF a;

update MST_EL_NTL_CUTOFF
set CDM_CO_END = TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS')

SELECT count(*) --into vada
FROM MST_EL_NTL_CUTOFF
WHERE TO_DATE(CDM_CO_END, 'YYYY-MM-DD HH24:MI:SS') <= SYSDATE;  
 

--------------------------------------------------------------------------------
--2) berhasil login sert ke session
-- ActionCode = 001 = Login
select a.*, rowid 
from TRN_SWITCHER_SESSION a
where CDC_SS_SID = :switcher_id
and to_char(to_date(CDC_SS_LASTSESSION,'YYYY-MM-DD HH24:MI:SS'),'YYYYMMDD') = to_char(SYSDATE,'YYYYMMDD');

select count(*) --into vada
from MST_SWITCHER
where CDC_S_ID = :switcher_id; 

-- logi ke 1 last ses : 2025-02-13 07:18:56
-- logi ke 2 last ses : 2025-02-13 07:21:18 (ok Done)

--------------------------------------------------------------------------------
--3) ECHO berhasil login ke session rc = 0000 jika belum ada sesion = rc = 0011
-- ActionCode = 301 = echo
select a.*, rowid 
from TRN_SWITCHER_SESSION a
where CDC_SS_SID = :switcher_id
and to_char(to_date(CDC_SS_LASTSESSION,'YYYY-MM-DD HH24:MI:SS'),'YYYYMMDD') = to_char(SYSDATE,'YYYYMMDD');

-- 1       ada Sesion Date Now RC = 0000 (Replay) --> ok done
-- 2 Tidak ada Sesion Date Now RC = 0011 (Belum sign IN/udah sign out) --> ok done



--------------------------------------------------------------------------------
--4) berhasil login sert ke session
-- ActionCode = 002 = Sign Off delete syst date now

select a.*, rowid
       , to_char(to_date(CDC_SS_LASTSESSION,'YYYY-MM-DD HH24:MI:SS'),'YYYYMMDD')  a
       , to_char(SYSDATE,'YYYYMMDD')  b
from TRN_SWITCHER_SESSION a
where CDC_SS_SID = :switcher_id
and to_char(to_date(CDC_SS_LASTSESSION,'YYYY-MM-DD HH24:MI:SS'),'YYYYMMDD') = to_char(SYSDATE,'YYYYMMDD');



--------------------------------------------------------------------------------
--5) log 001, 002 dan 301
-- Log dan tran main
--SET DEFINE OFF;
--Insert into GAPURA.CDCMOD_EL_POST_LOG_TRAN
--   (CDM_LT_CMD, CDM_LT_SID, CDM_LT_CA, CDM_LT_AMOUNT, CDM_LT_REFNUM, 
--    CDM_LT_LOGGED, CDM_LT_WID, CDM_LT_ID)
-- Values
--   ('2800', '008CA01', '0000000', 0, 0, 
--    '2025-02-12 10:34:08', '893', 'ED5D10BD134F49769FAD3D54DC8D490B');
--Insert into GAPURA.CDCMOD_EL_POST_LOG_TRAN
--   (CDM_LT_CMD, CDM_LT_SID, CDM_LT_CA, CDM_LT_AMOUNT, CDM_LT_REFNUM, 
--    CDM_LT_LOGGED, CDM_LT_RC, CDM_LT_WID, CDM_LT_ID)
-- Values
--   ('2810', '008CA01', '0000000', 0, 0, 
--    '2025-02-12 10:34:08', '0011', '893', '451E1B2B38584D99B9B7BC077E165DD3');
--COMMIT;

SELECT 
    CDM_LT_LOGGED
    , to_char(TO_TIMESTAMP(CDM_LT_LOGGED, 'YYYY-MM-DD HH24:MI:SS.FF3'),'YYYY-MM-DD HH24:MI:SS') AS CONVERTED_TIMESTAMP
    , to_char(TO_TIMESTAMP('2025-02-13 13:14:17.711', 'YYYY-MM-DD HH24:MI:SS.FF3'),'YYYY-MM-DD HH24:MI:SS') AS CONVERTED_TIMESTAMP
FROM TRN_EL_NTL_LOG_TRAN a;

select a.*, rowid
from TRN_EL_NTL_LOG_TRAN a
order by CDM_LT_LOGGED desc, CDM_LT_CMD  desc;

--INSERT INTO TRN_EL_NTL_LOG_TRAN
--    (
--    CDM_LT_ID, CDM_LT_CMD, CDM_LT_SID, CDM_LT_CA, CDM_LT_SUBID, CDM_LT_AMOUNT, CDM_LT_REFNUM, CDM_LT_MLPO_REFNUM, CDM_LT_STREAM, CDM_LT_LOGGED, CDM_LT_WID, CDM_LT_RC, CDM_LT_REG_NUMBER
--    )
select
     RANDOM_HEX_32 CDM_LT_ID, :mti_2810 CDM_LT_CMD, :switcher_id CDM_LT_SID
    , ( select a.CDC_B_ID 
        from MST_BANK a, MST_SWITCHER b
        where substr(a.CDC_B_ID,1,3) = substr(b.CDC_S_ID,1,3) 
        and b.CDC_S_ID = :switcher_id
        and rownum = 1
       ) CDM_LT_CA
    , null CDM_LT_SUBID, 0 CDM_LT_AMOUNT
    , TRUNC(DBMS_RANDOM.VALUE(1, 9999999)) CDM_LT_REFNUM
    , RANDOM_HEX_32 CDM_LT_MLPO_REFNUM
    , TO_CLOB(:return_message) as CDM_LT_STREAM
    , To_CHAR(sysdate,'YYYY-MM-DD HH24:MI:SS') CDM_LT_LOGGED
    , '893' CDM_LT_WID, :respon_code CDM_LT_RC, null CDM_LT_REG_NUMBER
from dual
union all
select CDM_LT_ID, CDM_LT_CMD, CDM_LT_SID, CDM_LT_CA, CDM_LT_SUBID, CDM_LT_AMOUNT, CDM_LT_REFNUM, CDM_LT_MLPO_REFNUM, CDM_LT_STREAM, CDM_LT_LOGGED, CDM_LT_WID, CDM_LT_RC, CDM_LT_REG_NUMBER
from TRN_EL_NTL_LOG_TRAN a
where rownum < 2;

