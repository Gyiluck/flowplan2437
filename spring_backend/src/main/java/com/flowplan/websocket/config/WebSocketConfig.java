package com.flowplan.websocket.config;

import com.flowplan.auth.filter.JwtAuthenticationFilter;
import com.flowplan.auth.util.JwtTokenUtil;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Configuration;
import org.springframework.messaging.Message;
import org.springframework.messaging.MessageChannel;
import org.springframework.messaging.simp.config.ChannelRegistration;
import org.springframework.messaging.simp.config.MessageBrokerRegistry;
import org.springframework.messaging.simp.stomp.StompCommand;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;
import org.springframework.messaging.support.ChannelInterceptor;
import org.springframework.messaging.support.MessageHeaderAccessor;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.web.socket.config.annotation.EnableWebSocketMessageBroker;
import org.springframework.web.socket.config.annotation.StompEndpointRegistry;
import org.springframework.web.socket.config.annotation.WebSocketMessageBrokerConfigurer;

import java.util.concurrent.Executors;

/**
 * WebSocket配置类
 * 利用Java 21虚拟线程特性优化并发处理能力
 * 支持10,000+并发WebSocket连接
 */
@Slf4j
@Configuration
@EnableWebSocketMessageBroker
public class WebSocketConfig implements WebSocketMessageBrokerConfigurer {

    @Autowired
    private JwtTokenUtil jwtTokenUtil;

    @Autowired
    private UserDetailsService userDetailsService;

    /**
     * 配置消息代理
     * 启用内存消息代理，支持实时协作场景
     */
    @Override
    public void configureMessageBroker(MessageBrokerRegistry config) {
        // 启用简单消息代理
        config.enableSimpleBroker("/topic", "/queue")
              .setTaskScheduler(Executors.newScheduledThreadPool(
                  Runtime.getRuntime().availableProcessors() * 2,
                  Thread.ofVirtual().name("websocket-broker-", 1).factory()
              ));
        
        // 设置应用程序前缀
        config.setApplicationDestinationPrefixes("/app");
        
        // 设置用户目的地前缀
        config.setUserDestinationPrefix("/user");
    }

    /**
     * 注册STOMP端点
     * 支持SockJS降级处理
     */
    @Override
    public void registerStompEndpoints(StompEndpointRegistry registry) {
        registry.addEndpoint("/ws/collaboration")
                .setAllowedOriginPatterns("*")
                .withSockJS()
                .setTaskScheduler(Executors.newScheduledThreadPool(
                    Runtime.getRuntime().availableProcessors(),
                    Thread.ofVirtual().name("websocket-endpoint-", 1).factory()
                ));
    }

    /**
     * 配置客户端入站通道
     * 添加JWT认证拦截器
     */
    @Override
    public void configureClientInboundChannel(ChannelRegistration registration) {
        registration.interceptors(new ChannelInterceptor() {
            @Override
            public Message<?> preSend(Message<?> message, MessageChannel channel) {
                StompHeaderAccessor accessor = MessageHeaderAccessor.getAccessor(message, StompHeaderAccessor.class);
                
                if (StompCommand.CONNECT.equals(accessor.getCommand())) {
                    // 提取JWT Token进行认证
                    String token = accessor.getFirstNativeHeader("Authorization");
                    if (token != null && token.startsWith("Bearer ")) {
                        token = token.substring(7);
                        try {
                            // 验证Token
                            if (jwtTokenUtil.validateToken(token)) {
                                String username = jwtTokenUtil.getUsernameFromToken(token);
                                UserDetails userDetails = userDetailsService.loadUserByUsername(username);
                                
                                UsernamePasswordAuthenticationToken authToken = 
                                    new UsernamePasswordAuthenticationToken(
                                        userDetails, null, userDetails.getAuthorities());
                                
                                SecurityContextHolder.getContext().setAuthentication(authToken);
                                accessor.setUser(authToken);
                                
                                log.info("WebSocket用户认证成功: {}", username);
                            } else {
                                log.warn("WebSocket认证失败: Token无效");
                                return null;
                            }
                        } catch (Exception e) {
                            log.error("WebSocket认证异常: {}", e.getMessage());
                            return null;
                        }
                    } else {
                        log.warn("WebSocket认证失败: 缺少Authorization头");
                        return null;
                    }
                }
                
                return message;
            }
        });
    }
}