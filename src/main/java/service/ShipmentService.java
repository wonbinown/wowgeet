package service;

import java.time.LocalDateTime;
import java.util.Arrays;
import java.util.List;
import java.util.Random;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import mapper.AdminOrderMapper;

@Service
@RequiredArgsConstructor
@Slf4j   // ✅ 추가: Lombok 로그 어노테이션
public class ShipmentService {

    private final AdminOrderMapper adminOrderMapper;

    // 임의 택배사 
    private static final List<String> CARRIERS =
            Arrays.asList("CJ대한통운", "한진택배", "로젠택배", "롯데택배", "우체국");
    private final Random rnd = new Random();

    private String pickRandomCarrier() {
        return CARRIERS.get(rnd.nextInt(CARRIERS.size()));
    }

    /**
     * 1) 오래된 PENDING 만료
     * 2) PAID 주문 자동 출고 (AUTO-YYYYMMDD-####, 랜덤 택배사)
     */
    @Transactional
    public int runNightlyJobs(int expireAfterHours, int autoShipAfterPaidHours, int batchLimit) {
        log.info("🚚 [ShipmentService] runNightlyJobs 시작: {}, expire={}h, autoShip={}h, limit={}",
                LocalDateTime.now(), expireAfterHours, autoShipAfterPaidHours, batchLimit);

        int expired = adminOrderMapper.expireOldPendings(expireAfterHours);

        List<Long> targets = adminOrderMapper.findPaidOrdersToAutoShip(autoShipAfterPaidHours, batchLimit);
        int shipped = 0;
        for (Long orderId : targets) {
            shipped += adminOrderMapper.markAsShippedAuto(orderId, pickRandomCarrier());
        }

        log.info("✅ 만료 처리 {}건, 자동 출고 {}건, 합계 {}건", expired, shipped, expired + shipped);

        return expired + shipped;
    }

    /**
     * 수동 송장 등록/수정
     */
    @Transactional
    public boolean manualShip(Long orderId, String courier, String trackingNo) {
        log.info("✍ 수동 출고 처리 요청: orderId={}, courier={}, trackingNo={}",
                orderId, courier, trackingNo);
        boolean result = adminOrderMapper.upsertManualShipment(orderId, courier, trackingNo) > 0;
        log.info("➡ 결과: {}", result ? "성공" : "실패");
        return result;
    }
}