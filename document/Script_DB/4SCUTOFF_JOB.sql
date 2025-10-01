--1) Create job
GRANT CREATE JOB TO USERADISPPOBNTL;

--2) Buat scheduled job menggunakan DBMS_SCHEDULER:
BEGIN
    DBMS_SCHEDULER.create_job (
        job_name        => 'UPDATE_MST_EL_NTL_CUTOFF',
        job_type        => 'PLSQL_BLOCK',
        job_action      => 'BEGIN 
                               UPDATE MST_EL_NTL_CUTOFF 
                               SET CDM_CO_END = TO_CHAR(SYSDATE, ''YYYY-MM-DD'')||'' 23:59:59''; 
                               COMMIT; 
                            END;',
        start_date      => SYSTIMESTAMP,
        repeat_interval => 'FREQ=DAILY; BYHOUR=7; BYMINUTE=0; BYSECOND=0',
        enabled         => TRUE
    );
END;
/


--3) Cek apakah job sudah dibuat dengan benar
SELECT job_name, enabled, next_run_date
FROM dba_scheduler_jobs
WHERE job_name = 'UPDATE_MST_EL_NTL_CUTOFF';

--Jika tidak memiliki akses ke DBA_SCHEDULER_JOBS, gunakan:
SELECT job_name, enabled, next_run_date
FROM user_scheduler_jobs
WHERE job_name = 'UPDATE_MST_EL_NTL_CUTOFF';

--4 ika perlu menghapus atau memperbarui job, gunakan perintah ini:
--Hapus job:
BEGIN
    DBMS_SCHEDULER.drop_job('UPDATE_MST_EL_NTL_CUTOFF');
END;
/

--Nonaktifkan job tanpa menghapusnya:
BEGIN
    DBMS_SCHEDULER.disable('UPDATE_MST_EL_NTL_CUTOFF');
END;
/

--Aktifkan kembali job jika sebelumnya dinonaktifkan: 
BEGIN
    DBMS_SCHEDULER.enable('UPDATE_MST_EL_NTL_CUTOFF');
END;
/
