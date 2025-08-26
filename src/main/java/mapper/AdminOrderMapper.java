package mapper;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

import org.apache.ibatis.annotations.Param;

import dto.StatusCount;
import model.OrderUserBookDTO;

public interface AdminOrderMapper {

    /** 오늘 전체 유효 주문 수 (PENDING 제외) */
    int countTodayValidOrders();

    /** 오늘 상태별 주문 수 */
    List<StatusCount> countTodayOrdersGrouped();

    /** 오늘 매출 합계 (PAID, SHIPPED, DELIVERED만 합산) */
    BigDecimal sumTodayPaidAmount();

    /** 특정 상태의 오늘 주문 수 */
    int countTodayOrdersByStatus(@Param("status") String status);

    /** 어제 대비 오늘 매출 */
    Map<String, Object> selectTodayYesterdaySummary();

    /** 사용자 + 주문 + 대표도서 정보 */
    List<OrderUserBookDTO> getOrdersWithUsers();

    /** 최근 N일 주문 (status가 null이면 전체) */
    List<OrderUserBookDTO> getRecentOrders(@Param("days") int days,
                                           @Param("max") int max,
                                           @Param("status") String status);

    // ===== 자동 만료 / 자동 출고 =====
    int expireOldPendings(@Param("hours") int hours);

    // 자동 출고 대상 조회 (오래된 결제부터)
    List<Long> findPaidOrdersToAutoShip(@Param("minHours") int minHours,
                                        @Param("limit") int limit);

    // 건별 자동 출고(송장번호는 DB에서 seq_awb로 생성)
    int markAsShippedAuto(@Param("orderId") Long orderId,
                          @Param("courier") String courier);

    // ===== 수동 송장 등록/수정 =====
    // (PAID면 SHIPPED로 올리고, 이미 SHIPPED면 송장/택배사만 교체)
    int upsertManualShipment(@Param("orderId") Long orderId,
                             @Param("courier") String courier,
                             @Param("trackingNo") String trackingNo);
    /** 오늘 취소/환불 수 */
    int countTodayCancels();

    /** 오늘 신규 가입자 수 */
    int countTodayNewUsers();
}
