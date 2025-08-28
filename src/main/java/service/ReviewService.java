package service;

import java.util.List;
import java.util.Map;
import model.Review;
import model.ReviewSummary;

public interface ReviewService {

    boolean addReview(Review review);                // 리뷰 등록
    boolean updateReview(Review review);             // 리뷰 수정
    boolean deleteReview(long reviewId, long userId);// 리뷰 삭제 (본인만)

    List<Review> getReviewsByBookId(long bookId);    // 책별 리뷰 목록
    List<Review> getReviewsByUserId(long userId);    // 특정 유저 리뷰 목록

    ReviewSummary getReviewSummary(long bookId);// 평균 별점 + 리뷰 수
    List<Map<String,Object>> getRatingDistribution(long bookId); // 별점 분포

    boolean hasUserReviewed(long bookId, long userId); // 특정 책에 리뷰 여부
    boolean canWriteReview(long bookId, long userId); // DELIVERED + 미작성
}
