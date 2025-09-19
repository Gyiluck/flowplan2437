package com.flowplan.auth.service;

import com.flowplan.auth.dto.LoginRequest;
import com.flowplan.auth.dto.LoginResponse;
import com.flowplan.auth.repository.SysUserRepository;
import com.flowplan.auth.util.JwtTokenUtil;
import com.flowplan.entity.SysUser;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * 认证服务实现
 */
@Slf4j
@Service
public class AuthService {
    
    private final AuthenticationManager authenticationManager;
    private final SysUserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtTokenUtil jwtTokenUtil;
    private final UserDetailsServiceImpl userDetailsService;
    
    public AuthService(AuthenticationManager authenticationManager,
                      SysUserRepository userRepository,
                      PasswordEncoder passwordEncoder,
                      JwtTokenUtil jwtTokenUtil,
                      UserDetailsServiceImpl userDetailsService) {
        this.authenticationManager = authenticationManager;
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtTokenUtil = jwtTokenUtil;
        this.userDetailsService = userDetailsService;
    }
    
    /**
     * 用户登录
     */
    @Transactional(readOnly = true)
    public LoginResponse login(LoginRequest request) {
        // 认证用户
        Authentication authentication = authenticationManager.authenticate(
            new UsernamePasswordAuthenticationToken(request.getUsername(), request.getPassword())
        );
        
        // 获取用户详情
        UserDetails userDetails = (UserDetails) authentication.getPrincipal();
        SysUser user = userRepository.findByUsernameAndIsActiveTrue(userDetails.getUsername())
                .orElseThrow(() -> new RuntimeException("用户不存在"));
        
        // 生成令牌
        String token = jwtTokenUtil.generateToken(userDetails);
        String refreshToken = jwtTokenUtil.generateRefreshToken(userDetails);
        
        // 构建响应
        return LoginResponse.builder()
                .token(token)
                .refreshToken(refreshToken)
                .expiresIn(86400L) // 24小时
                .user(LoginResponse.UserInfo.builder()
                        .id(user.getId())
                        .username(user.getUsername())
                        .email(user.getEmail())
                        .role(user.getRole().getDescription())
                        .orgName(user.getOrg() != null ? user.getOrg().getOrgName() : null)
                        .avatarUrl(user.getAvatarUrl())
                        .build())
                .build();
    }
    
    /**
     * 刷新令牌
     */
    public LoginResponse refreshToken(String refreshToken) {
        try {
            // 验证刷新令牌
            String username = jwtTokenUtil.getUsernameFromToken(refreshToken);
            UserDetails userDetails = userDetailsService.loadUserByUsername(username);
            
            if (jwtTokenUtil.validateToken(refreshToken, userDetails)) {
                // 生成新的访问令牌
                String newToken = jwtTokenUtil.generateToken(userDetails);
                
                SysUser user = userRepository.findByUsernameAndIsActiveTrue(username)
                        .orElseThrow(() -> new RuntimeException("用户不存在"));
                
                return LoginResponse.builder()
                        .token(newToken)
                        .refreshToken(refreshToken) // 刷新令牌保持不变
                        .expiresIn(86400L)
                        .user(LoginResponse.UserInfo.builder()
                                .id(user.getId())
                                .username(user.getUsername())
                                .email(user.getEmail())
                                .role(user.getRole().getDescription())
                                .orgName(user.getOrg() != null ? user.getOrg().getOrgName() : null)
                                .avatarUrl(user.getAvatarUrl())
                                .build())
                        .build();
            } else {
                throw new RuntimeException("刷新令牌无效");
            }
        } catch (Exception e) {
            log.error("刷新令牌失败: {}", e.getMessage());
            throw new RuntimeException("刷新令牌失败: " + e.getMessage());
        }
    }
}