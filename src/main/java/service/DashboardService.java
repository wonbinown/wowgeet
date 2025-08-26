package service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import dto.DayAmount;
import dto.LowStockRow;
import mapper.DashboardMapper;

@Service   // 얘를 붙여서 스프링 빈으로 등록
public class DashboardService {

    @Autowired
    private DashboardMapper mapper;

    // 최근 N일 매출
    public List<DayAmount> revenueLastNDays(int days) {
        return mapper.selectRevenueLastNDays(days);
    }

    // 임계 이하 재고
    public List<LowStockRow> lowStock(int threshold, int days) {
        return mapper.selectLowStock(threshold, days);
    }

    // PAID 24h 이상 미출고 건수
    public int paidUnshippedOverHours(int hours) {
        return mapper.countPaidUnshippedOverHours(hours);
    }

    // 임계 이하 개수
    public int lowStockCount(int threshold) {
        return mapper.countLowStock(threshold);
    }

    // 최근 N시간 신규가입자
    public int newUsersLastHours(int hours) {
        return mapper.countNewUsersLastHours(hours);
    }
}
