package mapper;

import model.OrderHeader;
import model.OrderSummary;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

@Mapper
public interface OrderMapper {

    List<OrderSummary> selectOrdersByUser(@Param("userId") Long userId,
                                          @Param("offset") int offset,
                                          @Param("limit") int limit);

    int countOrdersByUser(@Param("userId") Long userId);

    OrderHeader selectOrderHeader(@Param("orderId") Long orderId,
                                  @Param("userId") Long userId);
}
