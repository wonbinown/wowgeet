package dto;

import lombok.Data;

@Data
public class DayAmount {
    private String day;   // 'yyyy-MM-dd'
    private Long amount;  // 일매출
}
