package service;

import dto.PageCriteria;
import dto.PageResult;
import lombok.RequiredArgsConstructor;
import mapper.OrderItemMapper;
import mapper.OrderMapper;
import model.OrderHeader;
import model.OrderItemView;
import model.OrderSummary;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class OrderService {

    private final OrderMapper orderMapper;
    private final OrderItemMapper orderItemMapper;

    public PageResult<OrderSummary> getMyOrders(Long userId, PageCriteria criteria) {
        int offset = criteria.offset();
        int page   = criteria.getPage();
        int size   = criteria.getSize();

        List<OrderSummary> content = orderMapper.selectOrdersByUser(userId, offset, size);
        int total = orderMapper.countOrdersByUser(userId);
        System.out.println("DEBUG >>> page=" + criteria.getPage()
        + ", offset=" + criteria.offset()
        + ", size=" + criteria.getSize());

        return new PageResult<>(content, page, size, total);

    }

    public OrderHeader getOrderHeader(Long orderId, Long userId) {
        return orderMapper.selectOrderHeader(orderId, userId);
    }

	
	  public List<OrderItemView> getOrderItems(Long orderId, Long userId) { return
	  orderItemMapper.selectOrderItems(orderId, userId); }
	 
 // 기존: Map<Integer, List<OrderItemView>>
    public Map<Long, List<OrderItemView>> getItemsForOrderIds(List<Long> orderIds, Long userId) {
        List<OrderItemView> items = orderItemMapper.selectItemsByOrderIds(orderIds, userId);
        return items.stream().collect(Collectors.groupingBy(OrderItemView::getOrderId));
    }
    
    /** (옵션) 상세화면 금액 박스용 소계 */
    public Long getOrderSubtotal(Long orderId) {
        return orderItemMapper.calcOrderSubtotal(orderId);
    }

    /** 상세 보기에서 헤더+아이템을 한 번에 세팅하고 싶을 때 */
    public Map<String, Object> getOrderDetail(Long orderId, Long userId) {
        Map<String, Object> m = new HashMap<>();
        m.put("header", orderMapper.selectOrderHeader(orderId, userId)); // null일 수 있음
        m.put("items", orderItemMapper.selectOrderItems(orderId, userId));
        // subtotal이 필요한 화면이면 주석 해제
        // m.put("subtotal", orderItemMapper.calcOrderSubtotal(orderId));
        return m;
    }
   

}
