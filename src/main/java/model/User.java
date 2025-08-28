package model;

import lombok.Data;

@Data
public class User {
    private Long userId;
    private String loginId;
    private String password;
    private String name;
    private String email;
    private String hp;
    private String role;
    private String gender; // 'M' 또는 'F'
    private Integer age;   // 0 ~ 120
}