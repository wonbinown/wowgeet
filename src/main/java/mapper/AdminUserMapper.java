package mapper;

import java.util.List;
import model.RecentUserDTO;

public interface AdminUserMapper {

    // 최근 N일 신규가입자 수
    int countNewUsers(int days);

    // 최근 가입자 N명 목록 (아이디, 이메일, 첫 주문 여부)
    List<RecentUserDTO> selectRecentUsers(int limit);

}
