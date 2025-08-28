package controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;

import model.Review;
import model.User;
import service.ReviewService;
import service.UserService;

import java.security.Principal;

import javax.servlet.http.HttpSession;

@Controller
@RequestMapping("/reviews")   // 기본 prefix: /reviews
public class ReviewController {

    @Autowired
    private ReviewService reviewService;

    @Autowired
    private UserService userservice;

    // POST /reviews/add
    @PostMapping("/add")
    public String addReview(Review review, HttpSession session, Principal principal) {
        // 로그인 유저 확인
        User loginUser = (User) session.getAttribute("loginUser");
        if (loginUser == null && principal != null) {
            // Security Principal에서 loginId 꺼내기
            String loginId = principal.getName();
            loginUser = userservice.findByLoginId(loginId); // ✅ UserService 통해 DB 조회
            session.setAttribute("loginUser", loginUser);    // 세션 저장
        }

        if (loginUser == null) {
            return "redirect:/loginForm?error=needLogin";
        }

        // userId 세팅
        review.setUserId(loginUser.getUserId());

        // 실제 저장
        boolean ok = reviewService.addReview(review);
        if (!ok) {
            return "redirect:/bookstore/book/" + review.getBookId() + "?error=review";
        }

        return "redirect:/bookstore/book/" + review.getBookId();
    }
}
