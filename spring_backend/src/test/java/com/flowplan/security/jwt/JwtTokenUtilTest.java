package com.flowplan.security.jwt;

import com.flowplan.auth.util.JwtTokenUtil;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.test.util.ReflectionTestUtils;

import java.util.Date;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

/**
 * JwtTokenUtil单元测试
 */
class JwtTokenUtilTest {

    private JwtTokenUtil jwtTokenUtil;
    private final String testSecret = "test-secret-key-for-jwt-token-generation-and-validation-process";
    private final long accessTokenExpiration = 86400000L; // 24小时
    private final long refreshTokenExpiration = 604800000L; // 7天

    @BeforeEach
    void setUp() {
        jwtTokenUtil = new JwtTokenUtil();
        ReflectionTestUtils.setField(jwtTokenUtil, "secret", testSecret);
        ReflectionTestUtils.setField(jwtTokenUtil, "expiration", accessTokenExpiration);
        ReflectionTestUtils.setField(jwtTokenUtil, "refreshExpiration", refreshTokenExpiration);
    }

    @Test
    void generateToken_Success() {
        // Given
        UserDetails userDetails = mock(UserDetails.class);
        when(userDetails.getUsername()).thenReturn("testuser");

        // When
        String token = jwtTokenUtil.generateToken(userDetails);

        // Then
        assertNotNull(token);
        assertFalse(token.isEmpty());
        
        // 验证token包含正确的用户名
        String extractedUsername = jwtTokenUtil.getUsernameFromToken(token);
        assertEquals("testuser", extractedUsername);
    }

    @Test
    void generateRefreshToken_Success() {
        // Given
        UserDetails userDetails = mock(UserDetails.class);
        when(userDetails.getUsername()).thenReturn("testuser");

        // When
        String refreshToken = jwtTokenUtil.generateRefreshToken(userDetails);

        // Then
        assertNotNull(refreshToken);
        assertFalse(refreshToken.isEmpty());
        
        // 验证refresh token包含正确的用户名
        String extractedUsername = jwtTokenUtil.getUsernameFromToken(refreshToken);
        assertEquals("testuser", extractedUsername);
    }

    @Test
    void generateTokenWithUserId_Success() {
        // Given
        String username = "testuser";
        Long userId = 123L;

        // When
        String token = jwtTokenUtil.generateTokenWithUserId(username, userId);

        // Then
        assertNotNull(token);
        assertFalse(token.isEmpty());
        
        // 验证token包含正确的用户名
        String extractedUsername = jwtTokenUtil.getUsernameFromToken(token);
        assertEquals(username, extractedUsername);
    }

    @Test
    void getUserIdFromToken_Success() {
        // Given
        String username = "testuser";
        Long userId = 123L;
        String token = jwtTokenUtil.generateTokenWithUserId(username, userId);

        // When
        Long extractedUserId = jwtTokenUtil.getUserIdFromToken(token);

        // Then
        assertEquals(userId, extractedUserId);
    }

    @Test
    void getUsernameFromToken_Success() {
        // Given
        UserDetails userDetails = mock(UserDetails.class);
        when(userDetails.getUsername()).thenReturn("testuser");
        String token = jwtTokenUtil.generateToken(userDetails);

        // When
        String extractedUsername = jwtTokenUtil.getUsernameFromToken(token);

        // Then
        assertEquals("testuser", extractedUsername);
    }

    @Test
    void getExpirationDateFromToken_Success() {
        // Given
        UserDetails userDetails = mock(UserDetails.class);
        when(userDetails.getUsername()).thenReturn("testuser");
        String token = jwtTokenUtil.generateToken(userDetails);

        // When
        Date expirationDate = jwtTokenUtil.getExpirationDateFromToken(token);

        // Then
        assertNotNull(expirationDate);
        assertTrue(expirationDate.after(new Date()));
    }

    @Test
    void validateToken_ValidToken() {
        // Given
        UserDetails userDetails = mock(UserDetails.class);
        when(userDetails.getUsername()).thenReturn("testuser");
        String token = jwtTokenUtil.generateToken(userDetails);

        // When
        boolean isValid = jwtTokenUtil.validateToken(token, userDetails);

        // Then
        assertTrue(isValid);
    }

    @Test
    void validateRefreshToken_ValidToken() {
        // Given
        UserDetails userDetails = mock(UserDetails.class);
        when(userDetails.getUsername()).thenReturn("testuser");
        String refreshToken = jwtTokenUtil.generateRefreshToken(userDetails);

        // When
        boolean isValid = jwtTokenUtil.validateRefreshToken(refreshToken);

        // Then
        assertTrue(isValid);
    }

    @Test
    void validateToken_InvalidSignature() {
        // Given
        String invalidToken = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJ0ZXN0dXNlciIsImlhdCI6MTYzOTU2MDAwMCwiZXhwIjoxNjM5NjQ2NDAwfQ.invalid-signature";

        // When
        UserDetails userDetails = mock(UserDetails.class);
        when(userDetails.getUsername()).thenReturn("testuser");
        boolean isValid = jwtTokenUtil.validateToken(invalidToken, userDetails);

        // Then
        assertFalse(isValid);
    }

    @Test
    void validateToken_ExpiredToken() {
        // Given
        // 创建一个已过期的token
        String expiredToken = Jwts.builder()
                .subject("testuser")
                .issuedAt(new Date(System.currentTimeMillis() - 86400000L)) // 1天前签发
                .expiration(new Date(System.currentTimeMillis() - 3600000L)) // 1小时前过期
                .signWith(Keys.hmacShaKeyFor(testSecret.getBytes()))
                .compact();

        // When
        UserDetails userDetails = mock(UserDetails.class);
        when(userDetails.getUsername()).thenReturn("testuser");
        boolean isValid = jwtTokenUtil.validateToken(expiredToken, userDetails);

        // Then
        assertFalse(isValid);
    }

    @Test
    void validateRefreshToken_ExpiredToken() {
        // Given
        // 创建一个已过期的refresh token
        String expiredRefreshToken = Jwts.builder()
                .claim("type", "refresh")
                .subject("testuser")
                .issuedAt(new Date(System.currentTimeMillis() - 604800000L)) // 7天前签发
                .expiration(new Date(System.currentTimeMillis() - 3600000L)) // 1小时前过期
                .signWith(Keys.hmacShaKeyFor(testSecret.getBytes()))
                .compact();

        // When
        boolean isValid = jwtTokenUtil.validateRefreshToken(expiredRefreshToken);

        // Then
        assertFalse(isValid);
    }

    @Test
    void validateToken_MalformedToken() {
        // Given
        String malformedToken = "invalid.token.format";

        // When
        UserDetails userDetails = mock(UserDetails.class);
        when(userDetails.getUsername()).thenReturn("testuser");
        boolean isValid = jwtTokenUtil.validateToken(malformedToken, userDetails);

        // Then
        assertFalse(isValid);
    }

    @Test
    void validateToken_NullToken() {
        // When
        UserDetails userDetails = mock(UserDetails.class);
        when(userDetails.getUsername()).thenReturn("testuser");
        boolean isValid = jwtTokenUtil.validateToken(null, userDetails);

        // Then
        assertFalse(isValid);
    }

    @Test
    void validateToken_EmptyToken() {
        // When
        UserDetails userDetails = mock(UserDetails.class);
        when(userDetails.getUsername()).thenReturn("testuser");
        boolean isValid = jwtTokenUtil.validateToken("", userDetails);

        // Then
        assertFalse(isValid);
    }

    @Test
    void isTokenExpired_NotExpired() {
        // Given
        UserDetails userDetails = mock(UserDetails.class);
        when(userDetails.getUsername()).thenReturn("testuser");
        String token = jwtTokenUtil.generateToken(userDetails);

        // When
        boolean isExpired = jwtTokenUtil.isTokenExpired(token);

        // Then
        assertFalse(isExpired);
    }

    @Test
    void isTokenExpired_Expired() {
        // Given
        String expiredToken = Jwts.builder()
                .subject("testuser")
                .issuedAt(new Date(System.currentTimeMillis() - 86400000L))
                .expiration(new Date(System.currentTimeMillis() - 3600000L)) // 1小时前过期
                .signWith(Keys.hmacShaKeyFor(testSecret.getBytes()))
                .compact();

        // When
        boolean isExpired = jwtTokenUtil.isTokenExpired(expiredToken);

        // Then
        assertTrue(isExpired);
    }

    @Test
    void getClaimsFromToken_Success() {
        // Given
        UserDetails userDetails = mock(UserDetails.class);
        when(userDetails.getUsername()).thenReturn("testuser");
        String token = jwtTokenUtil.generateToken(userDetails);

        // When
        // 使用反射调用私有方法进行测试
        Claims claims = null;
        try {
            java.lang.reflect.Method method = JwtTokenUtil.class.getDeclaredMethod("getAllClaimsFromToken", String.class);
            method.setAccessible(true);
            claims = (Claims) method.invoke(jwtTokenUtil, token);
        } catch (Exception e) {
            fail("获取Claims失败: " + e.getMessage());
        }

        // Then
        assertNotNull(claims);
        assertEquals("testuser", claims.getSubject());
        assertNotNull(claims.getIssuedAt());
        assertNotNull(claims.getExpiration());
    }

    @Test
    void getClaimsFromToken_InvalidToken() {
        // Given
        String invalidToken = "invalid.token.format";

        // When & Then
        assertThrows(Exception.class, () -> {
            java.lang.reflect.Method method = JwtTokenUtil.class.getDeclaredMethod("getAllClaimsFromToken", String.class);
            method.setAccessible(true);
            method.invoke(jwtTokenUtil, invalidToken);
        });
    }

    @Test
    void tokenValidation_WithUserDetails() {
        // Given
        UserDetails userDetails = mock(UserDetails.class);
        when(userDetails.getUsername()).thenReturn("testuser");
        String token = jwtTokenUtil.generateToken(userDetails);

        // When
        boolean isValid = jwtTokenUtil.validateToken(token, userDetails);

        // Then
        assertTrue(isValid);
    }

    @Test
    void tokenValidation_WithWrongUserDetails() {
        // Given
        UserDetails userDetails = mock(UserDetails.class);
        when(userDetails.getUsername()).thenReturn("testuser");
        UserDetails differentUserDetails = mock(UserDetails.class);
        when(differentUserDetails.getUsername()).thenReturn("differentuser");
        String token = jwtTokenUtil.generateToken(userDetails);

        // When
        boolean isValid = jwtTokenUtil.validateToken(token, differentUserDetails);

        // Then
        assertFalse(isValid);
    }
    
    @Test
    void validateRefreshToken_InvalidType() {
        // Given
        // 创建一个access token而非refresh token
        UserDetails userDetails = mock(UserDetails.class);
        when(userDetails.getUsername()).thenReturn("testuser");
        String accessToken = jwtTokenUtil.generateToken(userDetails);

        // When
        boolean isValid = jwtTokenUtil.validateRefreshToken(accessToken);

        // Then
        assertFalse(isValid);
    }
    
    @Test
    void getTokenRemainingTime_Success() {
        // Given
        UserDetails userDetails = mock(UserDetails.class);
        when(userDetails.getUsername()).thenReturn("testuser");
        String token = jwtTokenUtil.generateToken(userDetails);

        // When
        Long remainingTime = jwtTokenUtil.getTokenRemainingTime(token);

        // Then
        assertNotNull(remainingTime);
        assertTrue(remainingTime > 0);
    }
    
    @Test
    void getTokenRemainingTime_ExpiredToken() {
        // Given
        String expiredToken = Jwts.builder()
                .subject("testuser")
                .issuedAt(new Date(System.currentTimeMillis() - 86400000L))
                .expiration(new Date(System.currentTimeMillis() - 3600000L)) // 1小时前过期
                .signWith(Keys.hmacShaKeyFor(testSecret.getBytes()))
                .compact();

        // When
        Long remainingTime = jwtTokenUtil.getTokenRemainingTime(expiredToken);

        // Then
        assertEquals(0L, remainingTime.longValue());
    }
}