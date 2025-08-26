package service;

import dto.StatusCount;
import mapper.AdminOrderMapper;
import model.OrderUserBookDTO;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

@Service
public class AdminOrderService {

    @Autowired
    private AdminOrderMapper adminOrderMapper;

    public int getTodayValidOrderCount() {
        return adminOrderMapper.countTodayValidOrders();
    }

    public List<StatusCount> getTodayOrderStatusCounts() {
        return adminOrderMapper.countTodayOrdersGrouped();
    }

    public BigDecimal getTodaySalesAmount() {
        return adminOrderMapper.sumTodayPaidAmount();
    }

    public int getTodayOrderCountByStatus(String status) {
        return adminOrderMapper.countTodayOrdersByStatus(status);
    }
    public Map<String, Object> todayVsYesterday(){
    	return adminOrderMapper.selectTodayYesterdaySummary();
    }
    
    public List<OrderUserBookDTO> getOrdersWithUsers() {
        return adminOrderMapper.getOrdersWithUsers();
    }

    public List<OrderUserBookDTO> getRecentOrders(int days, int max, String status) {
        return adminOrderMapper.getRecentOrders(days, max, status);
    }

    public int countTodayValidOrders() {
        return adminOrderMapper.countTodayValidOrders();
    }

    public BigDecimal sumTodayPaidAmount() {
        return adminOrderMapper.sumTodayPaidAmount();
    }

    public int countTodayCancels() {
        return adminOrderMapper.countTodayCancels();
    }

    public int countTodayNewUsers() {
        return adminOrderMapper.countTodayNewUsers();
    }

    public List<StatusCount> countTodayOrdersGrouped(){
        return adminOrderMapper.countTodayOrdersGrouped();
    }
}
