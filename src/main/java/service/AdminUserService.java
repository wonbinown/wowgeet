package service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import mapper.AdminUserMapper;
import model.RecentUserDTO;
@Service
public class AdminUserService {

    @Autowired
    private AdminUserMapper adminUserMapper;

    public int countNewUsers(int days) {
        return adminUserMapper.countNewUsers(days);
    }

    public List<RecentUserDTO> getRecentUsers(int limit) {
        return adminUserMapper.selectRecentUsers(limit);
    }
}