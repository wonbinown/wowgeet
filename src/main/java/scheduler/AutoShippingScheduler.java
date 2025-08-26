package scheduler;

import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import service.ShipmentService;

@Component
@RequiredArgsConstructor
@Slf4j
public class AutoShippingScheduler {

    private final ShipmentService shipmentService;

    /**
     * 매일 새벽 2시: 오래된 PENDING 만료 + 자동 출고
     * - expireAfterHours: 24h
     * - autoShipAfterPaidHours: 결제 후 1h 경과
     * - batchLimit: 한 번에 최대 500건 처리
     */
    
    @Scheduled(cron = "0 50 10 * * *", zone = "Asia/Seoul")
    public void nightly() {
    	log.info("✅ [Scheduler] nightly 실행됨!");
        shipmentService.runNightlyJobs(24, 1, 500);
    }
    @Scheduled(cron = "0 56 20 * * *", zone = "Asia/Seoul")
    public void nightly2() {
        shipmentService.runNightlyJobs(24, 1, 500);
    }

    /**
     * 보조 루프: 10분마다 소량 자동 출고(운영상 필요하면 유지, 아니면 주석 처리)
     * 결제 후 2h 지난 건 50건씩 처리
     */
    @Scheduled(fixedDelay = 600_000) // 10분
    public void every10min() {
        shipmentService.runNightlyJobs(24, 2, 50);
    }
}
