-- rc 11
select count(*) --into vada
from TRN_SWITCHER_SESSION
where CDC_SS_SID = :switcher_id
and to_char(to_date(CDC_SS_LASTSESSION,'YYYY-MM-DD HH24:MI:SS'),'YYYYMMDD') = to_char(SYSDATE,'YYYYMMDD');

-- RC 31
--0031 = ERROR - Unregistered Bank Code 
select count(*) --into vada
from MST_BANK a, MST_SWITCHER b
where substr(a.CDC_B_ID,1,3) = substr(b.CDC_S_ID,1,3) 
and b.CDC_S_ID = :switcher_id
and rownum = 1;

--rc 33
select count(*) --into vada
from MST_EL_NTL_REGISTRATION a
where a.CDC_S_ID        = :switcher_id
and   a.CDC_M_ID        = :merchant
and   a.CDC_D_ID||'401' = :pan;

-- table transaksi 1122112005828
select a.*, rowid
from TRN_TRANSAKSI_NONTAGLIS a
where NOMOR_REGISTRASI = :register_num;

select KD_DIST, UNITUP, NOMOR_REGISTRASI, TANGGAL_REGISTRASI, KODE_TRANSAKSI, NAMA_TRANSAKSI, TGLJTTEMPO, IDPEL, NAMA, KDGERAK, RPTAG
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
--    into vKD_DIST, vUNITUP, vNOMOR_REGISTRASI, vTANGGAL_REGISTRASI, vKODE_TRANSAKSI, vNAMA_TRANSAKSI, vTGLJTTEMPO, vIDPEL, vNAMA, vKDGERAK, vRPTAG, respon_code
from TRN_TRANSAKSI_NONTAGLIS 
where NOMOR_REGISTRASI = :register_num
and rownum = 1;

--IF SQL%ROWCOUNT > 0 THEN
--    DBMS_OUTPUT.PUT_LINE('Data ditemukan.');
--ELSE
--    DBMS_OUTPUT.PUT_LINE('Tidak ada data.');
--END IF;

--0000 = successful 
--0005 = ERROR - Other
--0011 = ERROR - Need to sign-on 

--0012 = ERROR - Settlement had been done
  --jika reveprsal misal lebih 2 menit dari stle_date payment TRAN_MAIN CDM_TM_PAID > 5 menit
    SELECT count(*) --into vada
    FROM TRN_EL_NTL_TRAN_MAIN
    WHERE  CDM_TM_MLPO_REFNUM = 'C5072146190C3A54401C594A663A540F' --:v_refnum_svr
    and (SYSDATE - TO_DATE(CDM_TM_PAID, 'YYYY-MM-DD HH24:MI:SS')) * 24 * 60 > 5 
  
--0013 = ERROR - Invalid Transaction Amount
--0015 = ERROR - Unknown Registration Number
--0030 = ERROR - Invalid message 
--0031 = ERROR - Unregistered Bank Code
--0032 = ERROR - Unregistered Switching
--0033 = ERROR - Unregistered Product 
--0048 = ERROR - Registration is expired
--0063 = ERROR - No payment 
--0068 = ERROR - Timeout
--0090 = ERROR - Cut-off is in progress 
--0092 = ERROR - Switcher Receipt Reference Number is not available 
--0093 = ERROR - Invalid Switcher Trace Audit Number
--0094 = ERROR - Reversal had been done
--0097 = ERROR - Invalid original data element
--0098 = ERROR - PLN Reference Number is not valid


select a.*, rowid
from USERADISPPOBNTL.TRN_EL_NTL_LOG_TRAN a
order by CDM_LT_LOGGED desc, CDM_LT_ID desc;

select a.*, rowid
from USERADISPPOBNTL.TRN_EL_NTL_TRAN_MAIN a
order by CDM_TM_SAVED desc;


--- insert tran main
select * from TRN_EL_NTL_LOG_TRAN
where CDM_LT_CMD = '2100'
and rownum = 1
        
select :vCDM_LT_ID CDM_TM_ID, :bank_id CDM_TM_CA, :merchant CDM_TM_MERCHANT
      , to_number(nvl(:vCDM_LT_REFNUM,0)) CDM_TM_REFNUM, :switcher_id CDM_TM_SID
      , :register_num CDM_TM_REG_NUMBER, :vtrans_code CDM_TM_TRANSACTION_CODE, :vtrans_name CDM_TM_TRANSACTION_NAME
      , :vregister_date CDM_TM_REG_DATE, :register_expiredate CDM_TM_EXPIRE_DATE, :Subscriber_id CDM_TM_SUBID, :Subscriber_name CDM_TM_NAME
      , :refnunum_srv CDM_TM_MLPO_REFNUM, null CDM_TM_SWITCH_REFNUM, :service_unit CDM_TM_UP, :service_unitphone CDM_TM_UP_PHONE
      , round(nvl(:trans_amount,0)) as CDM_TM_TRANSACT_AMOUNT
      , round(nvl(:servbill_value,0)) as CDM_TM_BILL_AMOUNT
      , round(nvl(:servbill_ChargeAdminValue,0)) as CDM_TM_ADMIN_CHARGE
      , null CDM_TM_PAID
      , TO_CHAR(SYSTIMESTAMP, 'YYYYMMDDHH24MISS') CDM_TM_TRAN_DT
      , null CDM_TM_SETTLE_D
      , TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS') CDM_TM_SAVED
      , null CDM_TM_LOCKED, null CDM_TM_RECONCIL_ID
      , 0 CDM_TM_FLAG, null CDM_TM_ORIGINAL_DT, null CDM_TM_REVERSED
from dual

union all
--1437400

select CDM_TM_ID, CDM_TM_CA, CDM_TM_MERCHANT, CDM_TM_REFNUM, CDM_TM_SID
    , CDM_TM_REG_NUMBER, CDM_TM_TRANSACTION_CODE, CDM_TM_TRANSACTION_NAME
    , CDM_TM_REG_DATE, CDM_TM_EXPIRE_DATE, CDM_TM_SUBID, CDM_TM_NAME
    , CDM_TM_MLPO_REFNUM, CDM_TM_SWITCH_REFNUM, CDM_TM_UP, CDM_TM_UP_PHONE
    , CDM_TM_TRANSACT_AMOUNT, CDM_TM_BILL_AMOUNT, CDM_TM_ADMIN_CHARGE
    , CDM_TM_PAID, CDM_TM_TRAN_DT, CDM_TM_SETTLE_D, CDM_TM_SAVED, CDM_TM_LOCKED
    , CDM_TM_RECONCIL_ID, CDM_TM_FLAG, CDM_TM_ORIGINAL_DT, CDM_TM_REVERSED
from TRN_EL_NTL_TRAN_MAIN
where CDM_TM_FLAG = '0'



select  CDM_LT_ID, CDM_LT_REFNUM --into v_refnum_id, v_refnum_sys
from TRN_EL_NTL_LOG_TRAN
where  CDM_LT_MLPO_REFNUM   = :v_refnum_srv
and    CDM_LT_REG_NUMBER    = :v_register_num
and    CDM_LT_CMD           = '2110';


select  *
from TRN_EL_NTL_LOG_TRAN
where  CDM_LT_MLPO_REFNUM   = :v_refnum_srv
and    CDM_LT_REG_NUMBER    = :v_register_num
and    CDM_LT_CMD           = '2110';


select  a.*, rowid
from TRN_EL_NTL_LOG_TRAN a
where  CDM_LT_MLPO_REFNUM   = '3A5A1502314C66C50823132621C50910'
order  by CDM_LT_LOGGED desc;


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
WHERE NOMOR_REGISTRASI = :v_register_num;

commit;