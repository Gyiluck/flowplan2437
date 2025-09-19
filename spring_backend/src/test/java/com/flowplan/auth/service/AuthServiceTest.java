package com.flowplan.auth.service;

import com.flowplan.auth.dto.LoginRequest;
import com.flowplan.auth.dto.LoginResponse;
import com.flowplan.auth.entity.User;
import com.flowplan.auth.repository.UserRepository;
import com.flowplan.security.jwt.JwtTokenUtil;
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
import org.springframework.security.crypto.password.PasswordEncoder;

import java.time.LocalDateTime;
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
    private UserRepository userRepository;

    @Mock
    private PasswordEncoder passwordEncoder;

    @Mock
    private JwtTokenUtil jwtTokenUtil;

    @Mock
    private AuthenticationManager authenticationManager;

    @InjectMocks
    private AuthService authService;

    private User testUser;
    private LoginRequest loginRequest;

    @BeforeEach
    void setUp() {
        testUser = new User();
        testUser.setId(1L);
        testUser.setUsername("testuser");
        testUser.setEmail("test@example.com");
        testUser.setPassword("$2a$10$encoded.password");
        testUser.setRole("USER");
        testUser.setOrgName("Test Org");
        testUser.setIsActive(true);
        testUser.setCreateTime(LocalDateTime.now());
        testUser.setUpdateTime(LocalDateTime.now());

        loginRequest = new LoginRequest();
        loginRequest.setUsername("testuser");
        loginRequest.setPassword("password123");
    }

    @Test
    void login_Success() {
        // Given
        Authentication mockAuth = mock(Authentication.class);
        when(authenticationManager.authenticate(any(UsernamePasswordAuthenticationToken.class)))
                .thenReturn(mockAuth);
        when(userRepository.findByUsername("testuser"))
                .thenReturn(Optional.of(testUser));
        when(jwtTokenUtil.generateToken("testuser"))
                .thenReturn("mock.jwt.token");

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
        verify(jwtTokenUtil).generateToken("testuser");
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
        verify(jwtTokenUtil, never()).generateToken(anyString());
    }

    @Test
    void login_UserNotFound() {
        // Given
        Authentication mockAuth = mock(Authentication.class);
        when(authenticationManager.authenticate(any(UsernamePasswordAuthenticationToken.class)))
                .thenReturn(mockAuth);
        when(userRepository.findByUsername("testuser"))
                .thenReturn(Optional.empty());

        // When & Then
        assertThrows(RuntimeException.class, () -> {
            authService.login(loginRequest);
        });
        
        verify(authenticationManager).authenticate(any(UsernamePasswordAuthenticationToken.class));
        verify(userRepository).findByUsername("testuser");
        verify(jwtTokenUtil, never()).generateToken(anyString());
    }

    @Test
    void getCurrentUser_Success() {
        // Given
        when(userRepository.findByUsername("testuser"))
                .thenReturn(Optional.of(testUser));

        // When
        User result = authService.getCurrentUser("testuser");

        // Then
        assertNotNull(result);
        assertEquals(testUser.getUsername(), result.getUsername());
        assertEquals(testUser.getEmail(), result.getEmail());
        
        verify(userRepository).findByUsername("testuser");
    }

    @Test
    void getCurrentUser_UserNotFound() {
        // Given
        when(userRepository.findByUsername("testuser"))
                .thenReturn(Optional.empty());

        // When & Then
        assertThrows(RuntimeException.class, () -> {
            authService.getCurrentUser("testuser");
        });
        
        verify(userRepository).findByUsername("testuser");
    }

    @Test
    void validateToken_ValidToken() {
        // Given
        String token = "valid.jwt.token";
        when(jwtTokenUtil.validateToken(token))
                .thenReturn(true);

        // When
        boolean result = authService.validateToken(token);

        // Then
        assertTrue(result);
        verify(jwtTokenUtil).validateToken(token);
    }

    @Test
    void validateToken_InvalidToken() {
        // Given
        String token = "invalid.jwt.token";
        when(jwtTokenUtil.validateToken(token))
                .thenReturn(false);

        // When
        boolean result = authService.validateToken(token);

        // Then
        assertFalse(result);
        verify(jwtTokenUtil).validateToken(token);
    }

    @Test
    void refreshToken_Success() {
        // Given
        String oldToken = "old.jwt.token";
        String username = "testuser";
        String newToken = "new.jwt.token";
        
        when(jwtTokenUtil.getUsernameFromToken(oldToken))
                .thenReturn(username);
        when(jwtTokenUtil.validateToken(oldToken))
                .thenReturn(true);
        when(userRepository.findByUsername(username))
                .thenReturn(Optional.of(testUser));
        when(jwtTokenUtil.generateToken(username))
                .thenReturn(newToken);

        // When
        LoginResponse response = authService.refreshToken(oldToken);

        // Then
        assertNotNull(response);
        assertEquals(newToken, response.getToken());
        assertEquals("Bearer", response.getTokenType());
        assertEquals(testUser.getUsername(), response.getUser().getUsername());
        
        verify(jwtTokenUtil).getUsernameFromToken(oldToken);
        verify(jwtTokenUtil).validateToken(oldToken);
        verify(userRepository).findByUsername(username);
        verify(jwtTokenUtil).generateToken(username);
    }

    @Test
    void refreshToken_InvalidToken() {
        // Given
        String invalidToken = "invalid.jwt.token";
        
        when(jwtTokenUtil.validateToken(invalidToken))
                .thenReturn(false);

        // When & Then
        assertThrows(RuntimeException.class, () -> {
            authService.refreshToken(invalidToken);
        });
        
        verify(jwtTokenUtil).validateToken(invalidToken);
        verify(jwtTokenUtil, never()).getUsernameFromToken(anyString());
        verify(userRepository, never()).findByUsername(anyString());
    }
}