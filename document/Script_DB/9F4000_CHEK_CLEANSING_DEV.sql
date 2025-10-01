--- DEV pln
--------------------------------------------------------------------------------
select a.*, rowid
from GAPURA.CDCMOD_EL_NTAG_LOG_TRAN a
where CDM_LT_REG_NUMBER = '1122112005828'
--and CDM_LT_MLPO_REFNUM  = 'C5072146190C3A54401C594A663A540F'

select a.*, rowid
from GAPURA.CDCMOD_EL_NTAG_TRAN_MAIN a
where CDM_TM_REG_NUMBER = '1122112005828'
--and CDM_TM_MLPO_REFNUM  = 'C5072146190C3A54401C594A663A540F'


--- cleansing manjadi saldo agar bisa dilakukan lunas
UPDATE TRANSAKSI_NONTAGLIS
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


Select *
from TRANSAKSI_NONTAGLIS
WHERE NOMOR_REGISTRASI = :v_register_num;