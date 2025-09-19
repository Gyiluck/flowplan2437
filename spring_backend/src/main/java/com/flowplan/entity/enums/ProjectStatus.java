package com.flowplan.entity.enums;

import lombok.Getter;

/**
 * 项目状态枚举
 */
@Getter
public enum ProjectStatus {
    
    /**
     * 规划中
     */
    PLANNING("PLANNING", "规划中"),
    
    /**
     * 进行中
     */
    IN_PROGRESS("IN_PROGRESS", "进行中"),
    
    /**
     * 测试中
     */
    TESTING("TESTING", "测试中"),
    
    /**
     * 已完成
     */
    COMPLETED("COMPLETED", "已完成"),
    
    /**
     * 已取消
     */
    CANCELLED("CANCELLED", "已取消");
    
    private final String code;
    private final String description;
    
    ProjectStatus(String code, String description) {
        this.code = code;
        this.description = description;
    }
}