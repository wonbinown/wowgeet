package model;

import java.sql.Date;

import lombok.Data;

@Data
public class RecentUserDTO {
    private String loginId;
    private String email;
    private Date createdAt;
    private String firstOrderYn;
}