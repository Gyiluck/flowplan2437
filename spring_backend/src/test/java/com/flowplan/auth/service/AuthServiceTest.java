package com.flowplan.auth.service;

import com.flowplan.auth.dto.LoginRequest;
import com.flowplan.auth.dto.LoginResponse;
import com.flowplan.entity.SysUser;
import com.flowplan.auth.repository.SysUserRepository;
import com.flowplan.auth.util.JwtTokenUtil;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.util.ArrayList;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * AuthService单元测试
 */
@ExtendWith(MockitoExtension.class)
class AuthServiceTest {

    @Mock
    private SysUserRepository userRepository;

    @Mock
    private PasswordEncoder passwordEncoder;

    @Mock
    private JwtTokenUtil jwtTokenUtil;

    @Mock
    private AuthenticationManager authenticationManager;

    @InjectMocks
    private AuthService authService;

    private SysUser testUser;
    private UserDetails userDetails;
    private LoginRequest loginRequest;

    @BeforeEach
    void setUp() {
        testUser = new SysUser();
        testUser.setId(1L);
        testUser.setUsername("testuser");
        testUser.setEmail("test@example.com");
        testUser.setPasswordHash("$2a$10$encoded.password");
        testUser.setRole(com.flowplan.entity.enums.UserRole.DEVELOPER);
        testUser.setIsActive(true);

        userDetails = User.builder()
                .username("testuser")
                .password("$2a$10$encoded.password")
                .authorities(new ArrayList<>())
                .build();

        loginRequest = new LoginRequest();
        loginRequest.setUsername("testuser");
        loginRequest.setPassword("password123");
    }

    @Test
    void login_Success() {
        // Given
        Authentication mockAuth = mock(Authentication.class);
        when(mockAuth.getPrincipal()).thenReturn(userDetails);
        when(authenticationManager.authenticate(any(UsernamePasswordAuthenticationToken.class)))
                .thenReturn(mockAuth);
        when(userRepository.findByUsername("testuser"))
                .thenReturn(Optional.of(testUser));
        when(jwtTokenUtil.generateTokenWithUserId("testuser", 1L))
                .thenReturn("mock.jwt.token");
        when(jwtTokenUtil.generateRefreshToken(any(UserDetails.class)))
                .thenReturn("mock.refresh.token");

        // When
        LoginResponse response = authService.login(loginRequest);

        // Then
        assertNotNull(response);
        assertEquals("mock.jwt.token", response.getToken());
        assertEquals("Bearer", response.getTokenType());
        assertEquals(testUser.getUsername(), response.getUser().getUsername());
        assertEquals(testUser.getEmail(), response.getUser().getEmail());
        
        verify(authenticationManager).authenticate(any(UsernamePasswordAuthenticationToken.class));
        verify(userRepository).findByUsername("testuser");
        verify(jwtTokenUtil).generateTokenWithUserId("testuser", 1L);
    }

    @Test
    void login_InvalidCredentials() {
        // Given
        when(authenticationManager.authenticate(any(UsernamePasswordAuthenticationToken.class)))
                .thenThrow(new BadCredentialsException("Invalid credentials"));

        // When & Then
        assertThrows(BadCredentialsException.class, () -> {
            authService.login(loginRequest);
        });
        
        verify(authenticationManager).authenticate(any(UsernamePasswordAuthenticationToken.class));
        verify(userRepository, never()).findByUsername(anyString());
        verify(jwtTokenUtil, never()).generateTokenWithUserId(anyString(), anyLong());
    }

    @Test
    void login_UserNotFound() {
        // Given
        Authentication mockAuth = mock(Authentication.class);
        when(mockAuth.getPrincipal()).thenReturn(userDetails);
        when(authenticationManager.authenticate(any(UsernamePasswordAuthenticationToken.class)))
                .thenReturn(mockAuth);
        when(userRepository.findByUsername("testuser"))
                .thenReturn(Optional.empty());

        // When & Then
        assertThrows(BadCredentialsException.class, () -> {
            authService.login(loginRequest);
        });
        
        verify(authenticationManager).authenticate(any(UsernamePasswordAuthenticationToken.class));
        verify(userRepository).findByUsername("testuser");
        verify(jwtTokenUtil, never()).generateTokenWithUserId(anyString(), anyLong());
    }

    @Test
    void validateToken_ValidToken() {
        // Given
        String token = "valid.jwt.token";
        when(jwtTokenUtil.getUsernameFromToken(token))
                .thenReturn("testuser");
        when(userRepository.findByUsername("testuser"))
                .thenReturn(Optional.of(testUser));
        when(jwtTokenUtil.isTokenExpired(token))
                .thenReturn(false);

        // When
        boolean result = authService.validateToken(token);

        // Then
        assertTrue(result);
    }

    @Test
    void validateToken_InvalidToken() {
        // Given
        String token = "invalid.jwt.token";
        when(jwtTokenUtil.getUsernameFromToken(token))
                .thenReturn("testuser");
        when(userRepository.findByUsername("testuser"))
                .thenReturn(Optional.of(testUser));
        when(jwtTokenUtil.isTokenExpired(token))
                .thenReturn(true);

        // When
        boolean result = authService.validateToken(token);

        // Then
        assertFalse(result);
    }

    @Test
    void refreshToken_Success() {
        // Given
        String refreshToken = "refresh.jwt.token";
        String username = "testuser";
        String newToken = "new.jwt.token";
        
        when(jwtTokenUtil.validateRefreshToken(refreshToken))
                .thenReturn(true);
        when(jwtTokenUtil.getUsernameFromToken(refreshToken))
                .thenReturn(username);
        when(userRepository.findByUsername(username))
                .thenReturn(Optional.of(testUser));
        when(jwtTokenUtil.generateTokenWithUserId(username, 1L))
                .thenReturn(newToken);

        // When
        LoginResponse response = authService.refreshToken(refreshToken);

        // Then
        assertNotNull(response);
        assertEquals(newToken, response.getToken());
        assertEquals("Bearer", response.getTokenType());
        assertEquals(refreshToken, response.getRefreshToken());
        
        verify(jwtTokenUtil).validateRefreshToken(refreshToken);
        verify(jwtTokenUtil).getUsernameFromToken(refreshToken);
        verify(userRepository).findByUsername(username);
        verify(jwtTokenUtil).generateTokenWithUserId(username, 1L);
    }

    @Test
    void refreshToken_InvalidToken() {
        // Given
        String invalidToken = "invalid.refresh.token";
        
        when(jwtTokenUtil.validateRefreshToken(invalidToken))
                .thenReturn(false);

        // When & Then
        assertThrows(BadCredentialsException.class, () -> {
            authService.refreshToken(invalidToken);
        });
        
        verify(jwtTokenUtil).validateRefreshToken(invalidToken);
        verify(jwtTokenUtil, never()).getUsernameFromToken(anyString());
        verify(userRepository, never()).findByUsername(anyString());
    }
}