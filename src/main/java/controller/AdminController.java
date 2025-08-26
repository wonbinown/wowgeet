package controller;

import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import dto.StatusCount;
import model.OrderUserBookDTO;
import model.RecentUserDTO;
import service.AdminOrderService;
import service.AdminUserService;
import service.DashboardService;
import service.ShipmentService;

@Controller
public class AdminController {

    @Autowired
    private AdminOrderService adminOrderService;
    @Autowired
    private AdminUserService adminUserService;
    @Autowired
    private DashboardService dashboardService;
    @Autowired
    private ShipmentService shipmentService;

    // 대시보드
    @GetMapping("/bookstore/admin/dashboard")
    public String showDashboard(Model model) {
        int todayOrders = adminOrderService.getTodayValidOrderCount();
        BigDecimal todaySales = adminOrderService.getTodaySalesAmount();
        List<StatusCount> statusCounts = adminOrderService.getTodayOrderStatusCounts();
        Map<String, Object> todayVsYesterday = adminOrderService.todayVsYesterday();

        int newUserCount = adminUserService.countNewUsers(7);
        List<RecentUserDTO> users = adminUserService.getRecentUsers(10);

        model.addAttribute("todayOrders", todayOrders);
        model.addAttribute("todaySales", todaySales != null ? todaySales : BigDecimal.ZERO);
        model.addAttribute("statusCounts", statusCounts);
        model.addAttribute("todayVsYesterday", todayVsYesterday);
        model.addAttribute("newUserCount", newUserCount);
        model.addAttribute("users", users);

        // DashboardService 지표
        model.addAttribute("revenueLast7d", dashboardService.revenueLastNDays(7));
        model.addAttribute("lowStockRows", dashboardService.lowStock(20, 7));
        model.addAttribute("paidUnshipped24h", dashboardService.paidUnshippedOverHours(24));
        model.addAttribute("lowStockCount", dashboardService.lowStockCount(20));
        model.addAttribute("newUsers24h", dashboardService.newUsersLastHours(24));

        return "admin/dashboard";
    }

    // 주문 관리
    @GetMapping("/bookstore/admin/orders")
    public String orders(Model model) {
        List<OrderUserBookDTO> orders = adminOrderService.getRecentOrders(30, 500, null);

        int todayValidOrders = adminOrderService.getTodayValidOrderCount();
        BigDecimal todayRevenue = adminOrderService.getTodaySalesAmount();
        int todayCancels = adminOrderService.countTodayCancels();
        int todayNewUsers = adminOrderService.countTodayNewUsers();

        Map<String,Object> kpi = new HashMap<>();
        kpi.put("todayValidOrders", todayValidOrders);
        kpi.put("todayRevenue", todayRevenue);
        kpi.put("todayCancels", todayCancels);
        kpi.put("todayNewUsers", todayNewUsers);

        List<StatusCount> statusCounts = adminOrderService.getTodayOrderStatusCounts();

        model.addAttribute("orders", orders);
        model.addAttribute("kpi", kpi);
        model.addAttribute("statusCounts", statusCounts);

        return "admin/orders";
    }
    @PostMapping("/bookstore/admin/{orderId}/ship")
    @ResponseBody
    public String manualShip(@PathVariable Long orderId,
                             @RequestParam(required=false) String courier,
                             @RequestParam(required=false) String trackingNo) {
        boolean ok = shipmentService.manualShip(orderId, courier, trackingNo);
        return ok ? "OK" : "FAIL";
    }

    @GetMapping("/bookstore/admin/test/ship")
    public String testShip() {
        int processed = shipmentService.runNightlyJobs(24, 1, 500);
        return "자동 출고 처리된 건수 = " + processed;
    }
    // 사용자 관리
    @GetMapping("/bookstore/admin/users")
    public String manageUsers(Model model) {
        model.addAttribute("title", "회원 관리");
        return "admin/users";
    }

    // 도서 관리
    @GetMapping("/bookstore/admin/books")
    public String manageBooks(Model model) {
        model.addAttribute("title", "도서 관리");
        return "admin/books";
    }

    // 리뷰 관리
    @GetMapping("/bookstore/admin/reviews")
    public String manageReviews(Model model) {
        model.addAttribute("title", "리뷰 관리");
        return "admin/reviews";
    }

    // 설정
    @GetMapping("/bookstore/admin/settings")
    public String manageSettings(Model model) {
        model.addAttribute("title", "설정");
        return "admin/settings";
    }
}
