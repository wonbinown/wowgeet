package mapper;

import java.util.List;
import java.util.Map;

import model.Review;
import model.ReviewSummary;

public interface ReviewMapper {
    int insertReview(Review review);
    int updateReview(Review review);
    int deleteReview(long reviewId);

    List<Review> findReviewsByBookId(long bookId);
    List<Review> findReviewsByUserId(long userId);

    int countUserReview(Map<String, Object> params);

    ReviewSummary getReviewSummary(long bookId);       // 평균, 총 리뷰 수
    List<Map<String, Object>> getRatingDistribution(long bookId); // 별점 분포
    int hasDeliveredPurchase(Map<String, Object> params); // userId, bookId
}
