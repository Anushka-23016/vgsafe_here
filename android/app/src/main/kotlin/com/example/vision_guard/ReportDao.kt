//package com.example.screentofacedistance
//
//import androidx.room.*
//
//@Dao
//interface ReportDao {
//
//    @Insert(onConflict = OnConflictStrategy.REPLACE)
//    suspend fun insertReport(report: DailyReport)
//
//    @Query("SELECT * FROM daily_reports WHERE date = :date")
//    suspend fun getReportByDate(date: String): DailyReport?
//
//    @Query("SELECT * FROM daily_reports ORDER BY date DESC")
//    suspend fun getAllReports(): List<DailyReport>
//}