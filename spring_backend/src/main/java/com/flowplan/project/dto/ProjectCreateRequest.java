package com.flowplan.project.dto;

import com.flowplan.entity.enums.Priority;
import com.flowplan.entity.enums.ProjectStatus;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 项目创建请求DTO
 * 
 * @author FlowPlan Team
 */
@Data
public class ProjectCreateRequest {
    
    /**
     * 项目名称
     */
    @NotBlank(message = "项目名称不能为空")
    @Size(max = 200, message = "项目名称长度不能超过200个字符")
    private String projectName;
    
    /**
     * 项目描述
     */
    @Size(max = 5000, message = "项目描述长度不能超过5000个字符")
    private String description;
    
    /**
     * 优先级
     */
    private Priority priority = Priority.MEDIUM;
    
    /**
     * 截止时间
     */
    private LocalDateTime deadline;
}