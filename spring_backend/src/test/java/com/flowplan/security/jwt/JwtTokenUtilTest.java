package com.flowplan.security.jwt;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;

import java.util.Date;

import static org.junit.jupiter.api.Assertions.*;

/**
 * JwtTokenUtil单元测试
 */
class JwtTokenUtilTest {

    private JwtTokenUtil jwtTokenUtil;
    private final String testSecret = "test-secret-key-for-jwt-token-generation-and-validation-process";
    private final long testExpiration = 86400000L; // 24小时

    @BeforeEach
    void setUp() {
        jwtTokenUtil = new JwtTokenUtil();
        ReflectionTestUtils.setField(jwtTokenUtil, "secret", testSecret);
        ReflectionTestUtils.setField(jwtTokenUtil, "expiration", testExpiration);
    }

    @Test
    void generateToken_Success() {
        // Given
        String username = "testuser";

        // When
        String token = jwtTokenUtil.generateToken(username);

        // Then
        assertNotNull(token);
        assertFalse(token.isEmpty());
        
        // 验证token包含正确的用户名
        String extractedUsername = jwtTokenUtil.getUsernameFromToken(token);
        assertEquals(username, extractedUsername);
    }

    @Test
    void getUsernameFromToken_Success() {
        // Given
        String username = "testuser";
        String token = jwtTokenUtil.generateToken(username);

        // When
        String extractedUsername = jwtTokenUtil.getUsernameFromToken(token);

        // Then
        assertEquals(username, extractedUsername);
    }

    @Test
    void getExpirationDateFromToken_Success() {
        // Given
        String username = "testuser";
        String token = jwtTokenUtil.generateToken(username);

        // When
        Date expirationDate = jwtTokenUtil.getExpirationDateFromToken(token);

        // Then
        assertNotNull(expirationDate);
        assertTrue(expirationDate.after(new Date()));
    }

    @Test
    void validateToken_ValidToken() {
        // Given
        String username = "testuser";
        String token = jwtTokenUtil.generateToken(username);

        // When
        boolean isValid = jwtTokenUtil.validateToken(token);

        // Then
        assertTrue(isValid);
    }

    @Test
    void validateToken_InvalidSignature() {
        // Given
        String invalidToken = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJ0ZXN0dXNlciIsImlhdCI6MTYzOTU2MDAwMCwiZXhwIjoxNjM5NjQ2NDAwfQ.invalid-signature";

        // When
        boolean isValid = jwtTokenUtil.validateToken(invalidToken);

        // Then
        assertFalse(isValid);
    }

    @Test
    void validateToken_ExpiredToken() {
        // Given
        // 创建一个已过期的token
        String expiredToken = Jwts.builder()
                .setSubject("testuser")
                .setIssuedAt(new Date(System.currentTimeMillis() - 86400000L)) // 1天前签发
                .setExpiration(new Date(System.currentTimeMillis() - 3600000L)) // 1小时前过期
                .signWith(Keys.hmacShaKeyFor(testSecret.getBytes()))
                .compact();

        // When
        boolean isValid = jwtTokenUtil.validateToken(expiredToken);

        // Then
        assertFalse(isValid);
    }

    @Test
    void validateToken_MalformedToken() {
        // Given
        String malformedToken = "invalid.token.format";

        // When
        boolean isValid = jwtTokenUtil.validateToken(malformedToken);

        // Then
        assertFalse(isValid);
    }

    @Test
    void validateToken_NullToken() {
        // When
        boolean isValid = jwtTokenUtil.validateToken(null);

        // Then
        assertFalse(isValid);
    }

    @Test
    void validateToken_EmptyToken() {
        // When
        boolean isValid = jwtTokenUtil.validateToken("");

        // Then
        assertFalse(isValid);
    }

    @Test
    void isTokenExpired_NotExpired() {
        // Given
        String username = "testuser";
        String token = jwtTokenUtil.generateToken(username);

        // When
        boolean isExpired = jwtTokenUtil.isTokenExpired(token);

        // Then
        assertFalse(isExpired);
    }

    @Test
    void isTokenExpired_Expired() {
        // Given
        String expiredToken = Jwts.builder()
                .setSubject("testuser")
                .setIssuedAt(new Date(System.currentTimeMillis() - 86400000L))
                .setExpiration(new Date(System.currentTimeMillis() - 3600000L)) // 1小时前过期
                .signWith(Keys.hmacShaKeyFor(testSecret.getBytes()))
                .compact();

        // When
        boolean isExpired = jwtTokenUtil.isTokenExpired(expiredToken);

        // Then
        assertTrue(isExpired);
    }

    @Test
    void refreshToken_Success() {
        // Given
        String username = "testuser";
        String originalToken = jwtTokenUtil.generateToken(username);

        // When
        String refreshedToken = jwtTokenUtil.refreshToken(originalToken);

        // Then
        assertNotNull(refreshedToken);
        assertNotEquals(originalToken, refreshedToken);
        
        // 验证新token包含相同的用户名
        String extractedUsername = jwtTokenUtil.getUsernameFromToken(refreshedToken);
        assertEquals(username, extractedUsername);
        
        // 验证新token有效
        assertTrue(jwtTokenUtil.validateToken(refreshedToken));
    }

    @Test
    void getClaimsFromToken_Success() {
        // Given
        String username = "testuser";
        String token = jwtTokenUtil.generateToken(username);

        // When
        Claims claims = jwtTokenUtil.getClaimsFromToken(token);

        // Then
        assertNotNull(claims);
        assertEquals(username, claims.getSubject());
        assertNotNull(claims.getIssuedAt());
        assertNotNull(claims.getExpiration());
    }

    @Test
    void getClaimsFromToken_InvalidToken() {
        // Given
        String invalidToken = "invalid.token.format";

        // When & Then
        assertThrows(Exception.class, () -> {
            jwtTokenUtil.getClaimsFromToken(invalidToken);
        });
    }

    @Test
    void tokenValidation_WithUserDetails() {
        // Given
        String username = "testuser";
        String token = jwtTokenUtil.generateToken(username);

        // When
        boolean isValid = jwtTokenUtil.validateToken(token, username);

        // Then
        assertTrue(isValid);
    }

    @Test
    void tokenValidation_WithWrongUserDetails() {
        // Given
        String username = "testuser";
        String differentUsername = "differentuser";
        String token = jwtTokenUtil.generateToken(username);

        // When
        boolean isValid = jwtTokenUtil.validateToken(token, differentUsername);

        // Then
        assertFalse(isValid);
    }
}