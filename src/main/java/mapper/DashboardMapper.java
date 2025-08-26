package mapper;

import java.util.List;

import org.apache.ibatis.annotations.Param;


import dto.DayAmount;
import dto.LowStockRow;

public interface DashboardMapper {
	
       // ===== 새로 추가 (더미 제거용) =====
    List<DayAmount> selectRevenueLastNDays(@Param("days") int days); // 최근 N일 일매출
    List<LowStockRow> selectLowStock(
            @Param("threshold") int threshold,
            @Param("days") int days);                                // 임계 이하 + 7일 판매량

    int countPaidUnshippedOverHours(@Param("hours") int hours);      // PAID 24h 경과 미출고
    int countLowStock(@Param("threshold") int threshold);            // 임계 이하 개수
    int countNewUsersLastHours(@Param("hours") int hours);           // 최근 N시간 신규가입 수
}