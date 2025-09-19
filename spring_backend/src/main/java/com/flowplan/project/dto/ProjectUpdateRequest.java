package com.flowplan.project.dto;

import com.flowplan.entity.enums.Priority;
import com.flowplan.entity.enums.ProjectStatus;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 项目更新请求DTO
 */
@Data
public class ProjectUpdateRequest {
    
    private String projectName;
    
    private String description;
    
    private ProjectStatus status;
    
    private Priority priority;
    
    private LocalDateTime deadline;
}