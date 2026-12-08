# Enterprise Competitor Monitoring – n8n

## About This Project

Enterprise Competitor Monitoring adalah workflow automation berbasis n8n yang dibuat untuk memantau aktivitas kompetitor dan keluhan pelanggan di berbagai platform media sosial.

Sistem ini mengumpulkan data postingan, mendeteksi keluhan pelanggan, mengelompokkan masalah yang sama, menganalisis tren, sampai menghasilkan insight dan rekomendasi yang bisa digunakan sebagai bahan evaluasi bisnis.

Semua proses berjalan secara otomatis, mulai dari scraping data sampai pengiriman hasil monitoring melalui WhatsApp.

Platform yang dimonitor:

- Threads
- X (Twitter)
- Instagram
- TikTok
- Facebook

Daftar kompetitor:

- XL
- AXIS
- IM3
- Tri (3)
- Smartfren
- Indosat

## Workflow Overview

Secara garis besar, workflow ini punya beberapa tahapan:

1. Mengambil data dari berbagai platform media sosial.
2. Membersihkan dan merapikan data hasil scraping.
3. Mengidentifikasi brand yang dibicarakan.
4. Mendeteksi postingan yang berisi keluhan pelanggan.
5. Mengelompokkan keluhan berdasarkan kategori dan masalah spesifik.
6. Menggabungkan postingan yang membahas masalah serupa.
7. Menghitung engagement setiap postingan.
8. Menganalisis tren keluhan berdasarkan data historis.
9. Mengidentifikasi customer impact dan pain point.
10. Menganalisis kelemahan kompetitor.
11. Mencari peluang untuk brand internal.
12. Menghasilkan rekomendasi melalui AI.
13. Membuat executive summary.
14. Mengirimkan laporan otomatis melalui WhatsApp.
15. Memantau status pengiriman laporan.

## Main Features

### 1. Automated Scraping

Pengambilan data menggunakan Apify Actor dengan sistem asynchronous.

Prosesnya dimulai dari menjalankan Actor, mengecek status scraping secara berkala, kemudian mengambil hasilnya setelah proses selesai.

Dengan cara ini, workflow tidak bergantung pada satu request scraping yang berjalan terlalu lama.

### 2. Data Cleaning & Normalization

Data dari setiap platform memiliki format yang berbeda. Karena itu, semua data akan dirapikan ke dalam satu struktur standar.

Proses ini mencakup:

- Menyamakan format field.
- Merapikan tanggal postingan.
- Membersihkan engagement metrics.
- Memvalidasi isi postingan.
- Memisahkan data yang tidak valid.

### 3. Brand Classification

Sistem akan mengidentifikasi brand yang dibicarakan menggunakan keyword-based classification.

Brand yang masuk dalam monitoring:

- XL
- AXIS
- IM3
- Tri
- Smartfren
- Indosat

### 4. AI Complaint Detection

Tidak semua postingan merupakan keluhan pelanggan. Karena itu, sistem menggunakan dua tahap AI classification.

Stage 1 – Complaint Detection

AI memeriksa apakah sebuah postingan benar-benar berisi keluhan pelanggan atau hanya berupa pertanyaan, informasi, pujian, promosi, maupun konten yang tidak relevan.

Stage 2 – Complaint Analysis

Post yang lolos tahap pertama akan dianalisis lebih dalam untuk mendapatkan:

- Complaint Category
- Specific Issue
- Normalized Issue Key
- Complaint Summary
- Customer Impact
- Customer Pain Point
- Competitor Weakness
- Impact Level
- Service Stage
- Confidence Score

### 5. Manual Review

Untuk menjaga kualitas hasil analisis, sistem menyediakan fitur manual review.

Post dengan confidence score di bawah 0.80 akan masuk ke antrean review.

Reviewer bisa memberikan keputusan approve atau reject. Post yang disetujui akan diproses kembali oleh AI untuk melengkapi hasil analisisnya.

### 6. Engagement Analytics

Sistem menghitung total interaksi dari setiap postingan.

Rumus:

Total Engagement = Likes + Replies + Reposts + Shares + Quotes

Views tetap disimpan secara terpisah.

Jika data views tersedia, sistem juga menghitung engagement rate berdasarkan total interaksi dibandingkan jumlah views.

### 7. Semantic Grouping

Salah satu fitur utama workflow ini adalah kemampuan menggabungkan keluhan yang membahas masalah serupa.

Sistem menggunakan OpenAI Embeddings dengan model text-embedding-3-small dan PostgreSQL pgvector.

Dengan semantic grouping, beberapa postingan yang menggunakan kalimat berbeda tetapi membahas masalah yang sama bisa dimasukkan ke dalam satu kelompok isu.

Default threshold: 0.22.

### 8. Trend Analysis

Sistem tidak hanya melihat keluhan yang muncul hari ini, tetapi juga membandingkannya dengan data sebelumnya.

Periode analisis:

- 24 jam terakhir.
- 7 hari terakhir.
- 30 hari terakhir.
- Historical data hingga 90 hari.

Analisis digunakan untuk menemukan:

- Recurring Issues: masalah yang terus muncul.
- Emerging Issues: masalah baru yang mulai muncul.
- Increasing Issues: masalah yang mengalami peningkatan.
- Complaint Volume Growth: pertumbuhan jumlah keluhan.
- Priority Level: tingkat prioritas P1, P2, dan P3.

### 9. Customer Impact & Competitor Analysis

Setiap keluhan dianalisis untuk mengetahui dampaknya terhadap pelanggan dan bagaimana hal tersebut dapat menjadi kelemahan kompetitor.

Sistem juga melakukan pemetaan peluang terhadap brand internal:

- by.U
- Telkomsel
- Kartu Halo
- simPATI

Hasil analisis ini dapat digunakan sebagai bahan evaluasi produk, layanan, harga, maupun strategi komunikasi.

### 10. AI Recommendation

Setelah seluruh data dianalisis, AI akan menghasilkan rekomendasi berdasarkan masalah yang ditemukan.

Jenis rekomendasi yang tersedia:

- Pricing Review
- Package Improvement
- Product Improvement
- Marketing Campaign
- Acquisition Strategy
- Communication Strategy
- Service Improvement

### 11. Automated WhatsApp Reporting

Hasil monitoring akan dibuat menjadi executive summary dan dikirim secara otomatis melalui WhatsApp Cloud API.

Fitur yang tersedia:

- Automatic report generation.
- Automatic WhatsApp delivery.
- Message chunking untuk laporan panjang.
- Delivery status tracking.
- Read receipt tracking.
- Failed delivery monitoring.

### 12. Error Handling

Workflow juga dilengkapi error handler terpisah untuk mencatat kegagalan proses dan mengirimkan notifikasi kepada admin.

Hal ini membantu proses monitoring dan troubleshooting ketika terjadi kendala pada API, database, maupun workflow execution.

## Tech Stack

Teknologi yang digunakan dalam project ini:

- n8n – Menjalankan seluruh workflow automation.
- Apify – Mengambil data dari media sosial.
- OpenAI API – Melakukan classification, summarization, dan recommendation.
- OpenAI Embeddings – Mengidentifikasi kemiripan antar-keluhan.
- PostgreSQL – Menyimpan data monitoring.
- pgvector – Mendukung semantic grouping.
- WhatsApp Cloud API – Mengirimkan hasil laporan.

## Project Files

Terdapat tiga file utama dalam project ini:

1. competitor_monitoring_n8n_enterprise.json

   Berisi workflow utama untuk proses scraping, data processing, AI analysis, trend analysis, dan report generation.

2. competitor_monitoring_n8n_error_handler.json

   Berisi workflow khusus untuk menangani error dan mengirimkan notifikasi kepada admin.

3. competitor_monitoring_schema.sql

   Berisi struktur database PostgreSQL, tabel, index, pgvector, dan function untuk semantic grouping.

## Requirements

Sebelum menjalankan workflow, pastikan sudah memiliki:

- n8n instance.
- PostgreSQL versi 15 atau lebih baru.
- PostgreSQL extension pgvector.
- Apify account.
- OpenAI API key.
- WhatsApp Cloud API.
- Public webhook endpoint untuk callback.

## Configuration

Beberapa environment variables yang perlu disiapkan:

APIFY_ACTOR_ID – ID Actor yang digunakan untuk scraping.

APIFY_API_TOKEN – Token API Apify.

OPENAI_API_KEY – API key OpenAI.

OPENAI_MODEL – Model AI untuk classification dan summarization. Default: gpt-4o-mini.

OPENAI_EMBEDDING_MODEL – Model embedding. Default: text-embedding-3-small.

WHATSAPP_GRAPH_API_VERSION – Versi Graph API Meta.

WHATSAPP_PHONE_NUMBER_ID – ID nomor WhatsApp Business.

WHATSAPP_ACCESS_TOKEN – Token akses WhatsApp Cloud API.

WHATSAPP_TO – Nomor tujuan laporan dalam format internasional tanpa tanda +.

WHATSAPP_ADMIN_TO – Nomor admin untuk menerima notifikasi error.

Pastikan semua API key dan token disimpan dengan aman melalui environment variables atau secrets management, bukan ditulis langsung di dalam workflow.

## Database Setup

Database menggunakan PostgreSQL 15+ dengan extension pgvector.

Jalankan file competitor_monitoring_schema.sql satu kali sebelum workflow digunakan.

Konfigurasi embedding default:

- Model: text-embedding-3-small
- Dimension: 1536
- Similarity: Cosine Distance
- Threshold: 0.22

Pastikan dimensi vector pada database sesuai dengan model embedding yang digunakan.

## Installation Guide

Langkah untuk menjalankan project:

1. Import competitor_monitoring_n8n_enterprise.json ke n8n melalui menu Workflows → Import from File.
2. Jalankan competitor_monitoring_schema.sql pada PostgreSQL.
3. Hubungkan PostgreSQL credentials ke seluruh node database.
4. Masukkan environment variables yang dibutuhkan.
5. Konfigurasikan Apify Actor dan sesuaikan input schema.
6. Jalankan pengujian scraping dengan jumlah data kecil.
7. Uji webhook ingestion menggunakan beberapa contoh postingan.
8. Periksa hasil brand classification dan AI classification.
9. Validasi hasil semantic grouping dan trend analysis.
10. Uji manual review callback.
11. Uji pengiriman laporan melalui WhatsApp.
12. Import workflow error handler.
13. Hubungkan error handler ke workflow utama melalui pengaturan Error Workflow.
14. Aktifkan workflow setelah semua konfigurasi selesai.

## Default Configuration

Berikut beberapa konfigurasi awal yang digunakan:

| Parameter | Default |
|---|---|
| AI Confidence Threshold | 0.80 |
| Semantic Distance Threshold | 0.22 |
| Apify Poll Attempts | 18 |
| Apify Poll Interval | 15 seconds |
| Processing Batch Size | 20 posts |
| Daily Report Period | 24 hours |
| Historical Analysis | 7/30/90 days |
| WhatsApp Chunk Size | ±3,300 characters |

Priority score menggunakan komposisi:

- Volume: 35%
- Growth/Trend: 25%
- Engagement: 15%
- Customer Impact: 25%

Seluruh konfigurasi tersebut masih bisa disesuaikan dengan kebutuhan monitoring.

## Notes & Limitations

Ada beberapa hal yang perlu diperhatikan sebelum workflow digunakan:

- Scraping baru bisa berjalan setelah Apify Actor ID, token, dan input schema dikonfigurasikan.
- Setiap Apify Actor memiliki kemampuan dan format input yang berbeda.
- Brand classification masih menggunakan keyword sehingga perlu penyesuaian jika ditemukan variasi nama brand.
- Semantic grouping perlu dievaluasi secara berkala agar tidak terlalu banyak menggabungkan isu yang berbeda.
- Hasil AI seperti customer impact, competitor weakness, dan rekomendasi tetap perlu divalidasi.
- Untuk analisis yang lebih akurat, sistem dapat dikembangkan dengan tambahan data internal perusahaan.
- API rate limit dan penggunaan kuota layanan eksternal perlu dipantau.
- Jika scraping gagal, sistem akan mencatat kegagalan tersebut. Jadi, kegagalan scraping tidak boleh dianggap sebagai kondisi tanpa keluhan pelanggan.

## Expected Results

Jika seluruh konfigurasi sudah berjalan dengan baik, sistem dapat menghasilkan:

- Data monitoring dari berbagai platform.
- Daftar keluhan pelanggan berdasarkan brand.
- Kategori dan detail permasalahan.
- Pengelompokan keluhan yang serupa.
- Analisis engagement.
- Monitoring tren keluhan.
- Deteksi isu baru dan isu berulang.
- Customer pain point analysis.
- Competitor weakness analysis.
- Brand opportunity mapping.
- AI-generated recommendations.
- Executive summary.
- Automated WhatsApp reports.
- Workflow execution logs.

## Project Goal

Project ini dibuat untuk membantu proses competitor monitoring menjadi lebih terstruktur dan otomatis.

Dengan menggabungkan social media scraping, AI analysis, semantic grouping, dan historical trend monitoring, data percakapan pelanggan bisa diolah menjadi insight yang lebih mudah dipahami dan digunakan sebagai bahan evaluasi strategi produk, layanan, dan bisnis.
