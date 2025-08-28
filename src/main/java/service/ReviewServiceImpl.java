package service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import mapper.ReviewMapper;
import model.Review;
import model.ReviewSummary;

@Service
public class ReviewServiceImpl implements ReviewService {

    @Autowired
    private ReviewMapper reviewMapper;

    @Override
    public boolean updateReview(Review review) {
        return reviewMapper.updateReview(review) > 0;
    }

    @Override
    public boolean deleteReview(long reviewId, long userId) {
        // TODO: 필요하면 본인 소유 검증 로직 추가 (reviewId+userId 매칭)
        return reviewMapper.deleteReview(reviewId) > 0;
    }

    @Override
    public List<Review> getReviewsByBookId(long bookId) {
        return reviewMapper.findReviewsByBookId(bookId);
    }

    @Override
    public List<Review> getReviewsByUserId(long userId) {
        return reviewMapper.findReviewsByUserId(userId);
    }

    @Override
    public ReviewSummary getReviewSummary(long bookId) {
        return reviewMapper.getReviewSummary(bookId);
    }



    @Override
    public List<Map<String, Object>> getRatingDistribution(long bookId) {
        return reviewMapper.getRatingDistribution(bookId);
    }

    @Override
    public boolean hasUserReviewed(long bookId, long userId) {
        Map<String,Object> p = Map.of("bookId", bookId, "userId", userId);
        return reviewMapper.countUserReview(p) > 0;
    }

    @Override
    public boolean canWriteReview(long bookId, long userId) {
        if (userId <= 0) {
            return false; // 비회원은 리뷰 작성 불가
        }

        Map<String,Object> params = new HashMap<>();
        params.put("userId", userId);
        params.put("bookId", bookId);
        

        // 배송완료된 주문이 있는가?
        int deliveredCount = reviewMapper.hasDeliveredPurchase(params);
        if (deliveredCount <= 0) {
            return false; // 구매했어도 아직 배송 전이면 불가
        }

        // 이미 작성한 리뷰가 있는가?
        int reviewCount = reviewMapper.countUserReview(params);
        if (reviewCount > 0) {
            return false; // 리뷰는 1회만 작성 가능
        }
        System.out.println("check bookId=" + bookId + ", userId=" + userId);
        System.out.println("deliveredCount=" + deliveredCount);

        return true;
    }


    @Override
    public boolean addReview(Review review) {
        // 최종 차단: DELIVERED + 미작성만 통과
        if (!canWriteReview(review.getBookId(), review.getUserId())) {
            return false;
        }
        return reviewMapper.insertReview(review) > 0;
    }
}
