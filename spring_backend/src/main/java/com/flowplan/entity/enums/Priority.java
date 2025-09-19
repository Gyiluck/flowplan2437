package com.flowplan.entity.enums;

import lombok.Getter;

/**
 * 优先级枚举
 */
@Getter
public enum Priority {
    
    /**
     * 高优先级
     */
    HIGH("HIGH", "高"),
    
    /**
     * 中优先级
     */
    MEDIUM("MEDIUM", "中"),
    
    /**
     * 低优先级
     */
    LOW("LOW", "低");
    
    private final String code;
    private final String description;
    
    Priority(String code, String description) {
        this.code = code;
        this.description = description;
    }
}