package com.flowplan.websocket.service;

import com.flowplan.websocket.dto.CollaborationMessage;
import com.flowplan.websocket.dto.UserStatusMessage;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.concurrent.TimeUnit;

/**
 * 协作服务
 * 处理实时协作的核心业务逻辑
 * 利用Java 21虚拟线程和模式匹配优化性能
 */
@Slf4j
@Service
public class CollaborationService {

    @Autowired
    private RedisTemplate<String, Object> redisTemplate;

    private static final String USER_ONLINE_KEY = "collaboration:online:project:%d";
    private static final String RESOURCE_LOCK_KEY = "collaboration:lock:project:%d:resource:%s";
    private static final String COLLABORATION_LOG_KEY = "collaboration:log:project:%d";

    /**
     * 更新用户在线状态
     */
    public void updateUserOnlineStatus(Long projectId, String userId, boolean online) {
        Thread.startVirtualThread(() -> {
            try {
                String key = String.format(USER_ONLINE_KEY, projectId);
                
                if (online) {
                    // 用户上线
                    UserStatusMessage statusMessage = new UserStatusMessage(userId, projectId, true);
                    statusMessage.setStatus("ACTIVE");
                    statusMessage.setLastActivity(LocalDateTime.now());
                    
                    redisTemplate.opsForHash().put(key, userId, statusMessage);
                    redisTemplate.expire(key, 24, TimeUnit.HOURS);
                    
                    log.info("用户 {} 在项目 {} 中上线", userId, projectId);
                } else {
                    // 用户下线
                    redisTemplate.opsForHash().delete(key, userId);
                    
                    // 释放用户持有的所有锁
                    releaseAllUserLocks(projectId, userId);
                    
                    log.info("用户 {} 在项目 {} 中下线", userId, projectId);
                }
            } catch (Exception e) {
                log.error("更新用户在线状态异常: projectId={}, userId={}, online={}", 
                         projectId, userId, online, e);
            }
        });
    }

    /**
     * 冲突检测
     * 使用Java 21模式匹配优化条件判断
     */
    public boolean detectConflict(Long projectId, CollaborationMessage message) {
        try {
            // 使用模式匹配简化操作类型判断
            return switch (message.getOperationType()) {
                case "UPDATE", "DELETE" -> {
                    // 检查资源是否被其他用户锁定
                    String lockKey = String.format(RESOURCE_LOCK_KEY, projectId, message.getResourceId());
                    String lockHolder = (String) redisTemplate.opsForValue().get(lockKey);
                    
                    yield lockHolder != null && !lockHolder.equals(message.getUserId());
                }
                case "CREATE" -> {
                    // 创建操作通常不会冲突，除非是同名资源
                    yield false;
                }
                case "MOVE" -> {
                    // 移动操作需要检查目标位置是否冲突
                    yield checkPositionConflict(projectId, message);
                }
                default -> {
                    log.warn("未知的操作类型: {}", message.getOperationType());
                    yield false;
                }
            };
        } catch (Exception e) {
            log.error("冲突检测异常: projectId={}, message={}", projectId, message, e);
            return true; // 异常情况下认为有冲突，保证数据安全
        }
    }

    /**
     * 检查位置冲突
     */
    private boolean checkPositionConflict(Long projectId, CollaborationMessage message) {
        // 实现位置冲突检测逻辑
        // 这里可以根据具体业务需求实现
        return false;
    }

    /**
     * 应用数据变更
     */
    public void applyDataChange(Long projectId, CollaborationMessage message) {
        Thread.startVirtualThread(() -> {
            try {
                // 使用模式匹配处理不同类型的数据变更
                switch (message.getOperationType()) {
                    case "CREATE" -> handleCreateOperation(projectId, message);
                    case "UPDATE" -> handleUpdateOperation(projectId, message);
                    case "DELETE" -> handleDeleteOperation(projectId, message);
                    case "MOVE" -> handleMoveOperation(projectId, message);
                    default -> log.warn("不支持的操作类型: {}", message.getOperationType());
                }
                
                log.info("数据变更应用成功: projectId={}, operation={}, resourceId={}", 
                        projectId, message.getOperationType(), message.getResourceId());
                
            } catch (Exception e) {
                log.error("应用数据变更异常: projectId={}, message={}", projectId, message, e);
                throw new RuntimeException("数据变更失败: " + e.getMessage());
            }
        });
    }

    /**
     * 处理创建操作
     */
    private void handleCreateOperation(Long projectId, CollaborationMessage message) {
        // 实现创建操作逻辑
        // 根据resourceId类型调用相应的创建服务
        log.debug("处理创建操作: projectId={}, resourceId={}", projectId, message.getResourceId());
    }

    /**
     * 处理更新操作
     */
    private void handleUpdateOperation(Long projectId, CollaborationMessage message) {
        // 实现更新操作逻辑
        log.debug("处理更新操作: projectId={}, resourceId={}", projectId, message.getResourceId());
    }

    /**
     * 处理删除操作
     */
    private void handleDeleteOperation(Long projectId, CollaborationMessage message) {
        // 实现删除操作逻辑
        log.debug("处理删除操作: projectId={}, resourceId={}", projectId, message.getResourceId());
    }

    /**
     * 处理移动操作
     */
    private void handleMoveOperation(Long projectId, CollaborationMessage message) {
        // 实现移动操作逻辑
        log.debug("处理移动操作: projectId={}, resourceId={}", projectId, message.getResourceId());
    }

    /**
     * 获取资源锁
     */
    public boolean acquireLock(Long projectId, String resourceId, String userId) {
        try {
            String lockKey = String.format(RESOURCE_LOCK_KEY, projectId, resourceId);
            
            // 使用Redis的SET NX EX命令原子性获取锁
            Boolean lockAcquired = redisTemplate.opsForValue().setIfAbsent(lockKey, userId, 30, TimeUnit.MINUTES);
            
            if (Boolean.TRUE.equals(lockAcquired)) {
                log.info("用户 {} 成功获取项目 {} 资源 {} 的锁", userId, projectId, resourceId);
                return true;
            } else {
                String lockHolder = (String) redisTemplate.opsForValue().get(lockKey);
                log.warn("用户 {} 获取项目 {} 资源 {} 的锁失败，当前持有者: {}", 
                        userId, projectId, resourceId, lockHolder);
                return false;
            }
        } catch (Exception e) {
            log.error("获取资源锁异常: projectId={}, resourceId={}, userId={}", 
                     projectId, resourceId, userId, e);
            return false;
        }
    }

    /**
     * 释放资源锁
     */
    public boolean releaseLock(Long projectId, String resourceId, String userId) {
        try {
            String lockKey = String.format(RESOURCE_LOCK_KEY, projectId, resourceId);
            String lockHolder = (String) redisTemplate.opsForValue().get(lockKey);
            
            if (userId.equals(lockHolder)) {
                redisTemplate.delete(lockKey);
                log.info("用户 {} 成功释放项目 {} 资源 {} 的锁", userId, projectId, resourceId);
                return true;
            } else {
                log.warn("用户 {} 无权释放项目 {} 资源 {} 的锁，当前持有者: {}", 
                        userId, projectId, resourceId, lockHolder);
                return false;
            }
        } catch (Exception e) {
            log.error("释放资源锁异常: projectId={}, resourceId={}, userId={}", 
                     projectId, resourceId, userId, e);
            return false;
        }
    }

    /**
     * 释放用户的所有锁
     */
    private void releaseAllUserLocks(Long projectId, String userId) {
        Thread.startVirtualThread(() -> {
            try {
                String pattern = String.format("collaboration:lock:project:%d:resource:*", projectId);
                var keys = redisTemplate.keys(pattern);
                
                if (keys != null) {
                    for (String key : keys) {
                        String lockHolder = (String) redisTemplate.opsForValue().get(key);
                        if (userId.equals(lockHolder)) {
                            redisTemplate.delete(key);
                            log.info("释放用户 {} 在项目 {} 中的锁: {}", userId, projectId, key);
                        }
                    }
                }
            } catch (Exception e) {
                log.error("释放用户所有锁异常: projectId={}, userId={}", projectId, userId, e);
            }
        });
    }

    /**
     * 记录协作活动日志
     */
    public void logCollaborationActivity(Long projectId, String userId, String action, String description) {
        Thread.startVirtualThread(() -> {
            try {
                String logKey = String.format(COLLABORATION_LOG_KEY, projectId);
                
                var logEntry = new Object() {
                    public final String userId = CollaborationService.this.getUserId(userId);
                    public final String action = CollaborationService.this.getAction(action);
                    public final String description = CollaborationService.this.getDescription(description);
                    public final LocalDateTime timestamp = LocalDateTime.now();
                    
                    private String getUserId(String userId) { return userId; }
                    private String getAction(String action) { return action; }
                    private String getDescription(String description) { return description; }
                };
                
                // 使用List数据结构存储日志，限制最大长度
                redisTemplate.opsForList().leftPush(logKey, logEntry);
                redisTemplate.opsForList().trim(logKey, 0, 999); // 保留最近1000条日志
                redisTemplate.expire(logKey, 7, TimeUnit.DAYS); // 日志保留7天
                
                log.debug("记录协作活动: projectId={}, userId={}, action={}", projectId, userId, action);
                
            } catch (Exception e) {
                log.error("记录协作活动异常: projectId={}, userId={}, action={}", 
                         projectId, userId, action, e);
            }
        });
    }

    // Getter方法，用于支持匿名内部类
    private String getUserId(String userId) { return userId; }
    private String getAction(String action) { return action; }
    private String getDescription(String description) { return description; }
}