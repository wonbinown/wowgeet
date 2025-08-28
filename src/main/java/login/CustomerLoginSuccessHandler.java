package login;

import java.io.IOException;
import java.util.Collection;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.web.authentication.AuthenticationSuccessHandler;

import mapper.UserMapper;
import model.User;

public class CustomerLoginSuccessHandler implements AuthenticationSuccessHandler {

    @Autowired
    private UserMapper usermapper;

    @Override
    public void onAuthenticationSuccess(HttpServletRequest req, HttpServletResponse res, Authentication auth)
            throws IOException {

        // 로그인한 사용자 이름
        String loginId = auth.getName();
        User user = usermapper.findByUsername(loginId);

        // 세션 저장
        req.getSession().setAttribute("loginId", loginId);
        req.getSession().setAttribute("loginName", user.getName());
        
        req.getSession().setAttribute("loginUser", user);

        // 기본 redirect는 일반 사용자 페이지
        String redirectUrl = req.getContextPath() + "/welcome";

        // 권한 체크
        Collection<? extends GrantedAuthority> authorities = auth.getAuthorities();
        for (GrantedAuthority authority : authorities) {
            if ("ROLE_ADMIN".equals(authority.getAuthority())) {
                redirectUrl = req.getContextPath() + "/bookstore/admin/dashboard";
                break;
            }
        }

        // 리다이렉트 실행
        res.sendRedirect(redirectUrl);

        System.out.println("[로그인 성공] 사용자 ID: " + loginId + 
                           ", 이름: " + user.getName() +
                           ", redirect: " + redirectUrl);
    }
}
