package model;

import java.util.Date;

import lombok.Data;

@Data
public class Review {
    private Long reviewId;
    private Long userId;
    private String loginId;   // admin12
    private String userName;
    private Long bookId;
    private int rating;
    private String content;
    private Date createdAt;
    private Date updatedAt;

    private int likeCount;
    private int dislikeCount;
    private String username;
    // getter/setter
}
