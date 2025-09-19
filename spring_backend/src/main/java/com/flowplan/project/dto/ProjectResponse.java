package com.flowplan.project.dto;

import com.flowplan.entity.enums.Priority;
import com.flowplan.entity.enums.ProjectStatus;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * 项目响应DTO
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ProjectResponse {
    
    private Long id;
    
    private String projectName;
    
    private String description;
    
    private ProjectStatus status;
    
    private Priority priority;
    
    private String creatorName;
    
    private LocalDateTime deadline;
    
    private LocalDateTime createTime;
    
    private LocalDateTime updateTime;
    
    /**
     * 待办任务统计
     */
    private TodoStats todoStats;
    
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class TodoStats {
        private Integer total;
        private Integer completed;
        private Integer inProgress;
        private Integer todo;
        private Integer blocked;
    }
}