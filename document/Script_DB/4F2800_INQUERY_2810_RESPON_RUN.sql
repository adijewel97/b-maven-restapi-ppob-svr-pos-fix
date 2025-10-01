SET SERVEROUTPUT ON;

DECLARE
   -- Deklarasi variabel
   var_RetVal    VARCHAR2(32767);
   var_INQUERY   VARCHAR2(32767);
   var_IP        VARCHAR2(32767);
   var_dt        varchar2(32767);
BEGIN
   -- Inisialisasi nilai input
   var_dt      := to_char(sysdate,'YYYYMMDDHH24MISS');
   var_INQUERY := '28000010000001010000'||var_dt||'001007008CA01';
   var_IP      := '10.14.79.45';

   -- Memanggil fungsi
   var_RetVal := USERADISPPOBNTL.F2800_NTL_INQUERY(var_INQUERY, var_IP);

   -- Menampilkan hasil output
   DBMS_OUTPUT.PUT_LINE('Input: ' || var_INQUERY);
   
   -- Menampilkan hasil output
   DBMS_OUTPUT.PUT_LINE('Hasil: ' || var_RetVal);

   -- Commit transaksi (opsional, jika memang ada transaksi)
   COMMIT;
END;
/
