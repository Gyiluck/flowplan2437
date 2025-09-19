package com.flowplan.todo.dto;

import com.flowplan.entity.enums.Priority;
import com.flowplan.entity.enums.TodoType;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 创建待办任务请求DTO
 */
@Data
public class TodoCreateRequest {
    
    /**
     * 关联项目ID
     */
    @NotNull(message = "项目ID不能为空")
    private Long projectId;
    
    /**
     * 待办标题
     */
    @NotBlank(message = "待办标题不能为空")
    @Size(max = 200, message = "标题长度不能超过200字符")
    private String title;
    
    /**
     * 待办描述
     */
    @Size(max = 5000, message = "描述长度不能超过5000字符")
    private String description;
    
    /**
     * 优先级
     */
    private Priority priority = Priority.MEDIUM;
    
    /**
     * 任务类型
     */
    @NotNull(message = "任务类型不能为空")
    private TodoType todoType;
    
    /**
     * 负责人ID
     */
    private Long assigneeId;
    
    /**
     * 到期时间
     */
    private LocalDateTime dueDate;
    
    /**
     * 预估工时
     */
    private BigDecimal estimatedHours;
}