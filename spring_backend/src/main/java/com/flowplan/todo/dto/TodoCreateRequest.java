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
 * 待办创建请求DTO
 * 
 * @author FlowPlan Team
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
    @Size(max = 200, message = "待办标题长度不能超过200个字符")
    private String title;
    
    /**
     * 待办描述
     */
    @Size(max = 5000, message = "待办描述长度不能超过5000个字符")
    private String description;
    
    /**
     * 优先级
     */
    private Priority priority = Priority.MEDIUM;
    
    /**
     * 待办类型
     */
    @NotNull(message = "待办类型不能为空")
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