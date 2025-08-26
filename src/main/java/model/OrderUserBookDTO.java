package model;

import java.sql.Date;

import lombok.Data;
@Data
public class OrderUserBookDTO {
    private Long orderId;
    private String userName;
    private String bookTitle;
    private Integer quantity;
    private Integer totalAmount;
    private Date orderDate;
    private String status;
    // getter/setter
}
