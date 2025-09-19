package com.flowplan.entity.enums;

import lombok.Getter;

/**
 * 待办任务类型枚举
 */
@Getter
public enum TodoType {
    
    /**
     * 沟通协调
     */
    COMMUNICATION("COMMUNICATION", "沟通协调"),
    
    /**
     * 进度安排
     */
    SCHEDULE("SCHEDULE", "进度安排"),
    
    /**
     * 文档梳理
     */
    DOCUMENT("DOCUMENT", "文档梳理"),
    
    /**
     * 数据源对接
     */
    DATA_SOURCE("DATA_SOURCE", "数据源对接"),
    
    /**
     * 开发任务
     */
    DEVELOP("DEVELOP", "开发任务"),
    
    /**
     * 测试任务
     */
    TEST("TEST", "测试任务"),
    
    /**
     * 用户验收测试
     */
    UAT("UAT", "用户验收测试"),
    
    /**
     * 发布上线
     */
    RELEASE("RELEASE", "发布上线");
    
    private final String code;
    private final String description;
    
    TodoType(String code, String description) {
        this.code = code;
        this.description = description;
    }
}