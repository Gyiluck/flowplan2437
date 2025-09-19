package com.flowplan.entity;

import jakarta.persistence.*;
import lombok.Data;
import lombok.EqualsAndHashCode;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import lombok.experimental.SuperBuilder;

import java.net.InetAddress;

/**
 * 审计日志实体类
 */
@Entity
@Table(name = "audit_log")
@Data
@SuperBuilder
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode(callSuper = true)
public class AuditLog extends BaseEntity {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    /**
     * 操作人ID
     */
    @Column(name = "operator_id", nullable = false)
    private Long operatorId;
    
    /**
     * 操作人
     */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "operator_id", insertable = false, updatable = false)
    private SysUser operator;
    
    /**
     * 操作类型：CREATE/UPDATE/DELETE/LOGIN/LOGOUT
     */
    @Column(name = "operation_type", nullable = false, length = 30)
    private String operationType;
    
    /**
     * 资源类型：PROJECT/TODO/USER/EXCEL_PLAN
     */
    @Column(name = "resource_type", nullable = false, length = 30)
    private String resourceType;
    
    /**
     * 资源ID
     */
    @Column(name = "resource_id")
    private Long resourceId;
    
    /**
     * 变更前值(JSON格式)
     */
    @Column(name = "old_value", columnDefinition = "jsonb")
    private String oldValue;
    
    /**
     * 变更后值(JSON格式)
     */
    @Column(name = "new_value", columnDefinition = "jsonb")
    private String newValue;
    
    /**
     * IP地址
     */
    @Column(name = "ip_address")
    private String ipAddress;
    
    /**
     * 用户代理
     */
    @Column(name = "user_agent", columnDefinition = "TEXT")
    private String userAgent;
}