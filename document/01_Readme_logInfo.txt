Perubahan & Keuntungan
✅ Log yang Lebih Rapi & Jelas

[CLIENT] → Menandai informasi terkait client (IP, koneksi).
[REQUEST] → Menandai pesan yang diterima dari client.
[PARSING] → Menampilkan hasil parsing data dalam bentuk JSON agar lebih mudah dibaca.
[RESPONSE] → Menampilkan respons yang dikirim ke client.
✅ Mudah Dicari di Log File

Bisa mencari berdasarkan kategori log menggunakan perintah seperti:
lua
Copy
Edit
grep "[PARSING]" logfile.log
grep "[RESPONSE]" logfile.log
atau di Windows:
lua
Copy
Edit
findstr "[CLIENT]" logfile.log
✅ Menggunakan gson.toJson() untuk Parsing Log

Parsing data dalam bentuk JSON agar lebih mudah dibaca dan dipahami.
✅ Struktur Log Konsisten & Mudah Dikelola

Semua log menggunakan format yang seragam, sehingga memudahkan debugging dan analisis data.

contoh Windows :

C:\Windows\System32>C:\Windows\System32\findstr "[CLIENT]" D:\00_database_docker\APP_MAVEN\PRJ_JAVA_MAVEN\maven-restapi-ppob-svr-ntl\src\main\resources\logs\20250310_LogServerApp.log
2025-03-10 09:24:02.066 - INFO:  - Server socket berjalan di 127.0.0.1:55101
2025-03-10 09:24:11.688 - INFO:  - Client terhubung: /127.0.0.1
2025-03-10 09:24:11.693 - INFO: [CLIENT] - Menunggu pesan dari client...
2025-03-10 09:24:11.696 - INFO: [CLIENT] - IP Client: 127.0.0.1
2025-03-10 09:24:11.698 - INFO: [REQUEST] - Pesan lengkap diterima:
  2800001000000101000020250310092411001007008CA01
2025-03-10 09:24:11.727 - INFO: [PARSING] - Inquery 2800:
    "switcher_id": "008CA01"
2025-03-10 09:24:12.416 - INFO: ipclient: 127.0.0.1
2025-03-10 09:24:12.417 - INFO: [RESPONSE] - Mengirim respons ke client 2810:
  28104030004100010000202503100924110000001007008CA01 
2025-03-10 09:24:12.418 - INFO: [PARSING] - Respons 2810:
    "switcher_id": "008CA01"


C:\Windows\System32>findstr "2025-03-10 09:24:12.417" D:\00_database_docker\APP_MAVEN\PRJ_JAVA_MAVEN\maven-restapi-ppob-svr-ntl\src\main\resources\logs\20250310_LogServerApp.log