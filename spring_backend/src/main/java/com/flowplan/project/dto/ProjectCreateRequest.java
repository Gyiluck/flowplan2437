package com.flowplan.project.dto;

import com.flowplan.entity.enums.Priority;
import com.flowplan.entity.enums.ProjectStatus;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 项目创建请求DTO
 */
@Data
public class ProjectCreateRequest {
    
    @NotBlank(message = "项目名称不能为空")
    @Size(max = 200, message = "项目名称长度不能超过200字符")
    private String projectName;
    
    @Size(max = 1000, message = "项目描述长度不能超过1000字符")
    private String description;
    
    private Priority priority = Priority.MEDIUM;
    
    private LocalDateTime deadline;
}