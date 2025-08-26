package dto;

import java.sql.Date;

import lombok.Data;

@Data
public class UserRow {
	private String loginId;
    private String email;
    private Date createdAt;
    private String firstOrderYn;
}
