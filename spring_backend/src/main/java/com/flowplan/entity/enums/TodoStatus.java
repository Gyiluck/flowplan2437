package com.flowplan.entity.enums;

import lombok.Getter;

/**
 * 待办任务状态枚举
 */
@Getter
public enum TodoStatus {
    
    /**
     * 待办
     */
    TODO("TODO", "待办"),
    
    /**
     * 进行中
     */
    IN_PROGRESS("IN_PROGRESS", "进行中"),
    
    /**
     * 已完成
     */
    DONE("DONE", "已完成"),
    
    /**
     * 阻塞
     */
    BLOCKED("BLOCKED", "阻塞");
    
    private final String code;
    private final String description;
    
    TodoStatus(String code, String description) {
        this.code = code;
        this.description = description;
    }
}