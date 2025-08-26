package dto;

import lombok.Data;

@Data
public class LowStockRow {
	 private Long bookId;
	    private String title;
	    private Integer stockQty;
	    private Integer sold7d;
	    private Double etaDays; // 예상 소진일
}
