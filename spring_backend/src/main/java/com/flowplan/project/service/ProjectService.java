package com.flowplan.project.service;

import com.flowplan.auth.repository.SysUserRepository;
import com.flowplan.entity.Project;
import com.flowplan.entity.SysUser;
import com.flowplan.entity.enums.ProjectStatus;
import com.flowplan.project.dto.ProjectCreateRequest;
import com.flowplan.project.dto.ProjectResponse;
import com.flowplan.project.dto.ProjectUpdateRequest;
import com.flowplan.project.repository.ProjectRepository;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

/**
 * 项目服务实现
 */
@Slf4j
@Service
public class ProjectService {
    
    private final ProjectRepository projectRepository;
    private final SysUserRepository userRepository;
    
    public ProjectService(ProjectRepository projectRepository, SysUserRepository userRepository) {
        this.projectRepository = projectRepository;
        this.userRepository = userRepository;
    }
    
    /**
     * 创建项目
     */
    @Transactional
    public ProjectResponse createProject(ProjectCreateRequest request) {
        String currentUsername = SecurityContextHolder.getContext().getAuthentication().getName();
        SysUser creator = userRepository.findByUsernameAndIsActiveTrue(currentUsername)
                .orElseThrow(() -> new RuntimeException("用户不存在"));
        
        Project project = Project.builder()
                .projectName(request.getProjectName())
                .description(request.getDescription())
                .status(ProjectStatus.PLANNING)
                .priority(request.getPriority())
                .creatorId(creator.getId())
                .deadline(request.getDeadline())
                .build();
        
        project = projectRepository.save(project);
        log.info("创建项目成功: {}", project.getProjectName());
        
        return convertToResponse(project);
    }
    
    /**
     * 更新项目
     */
    @Transactional
    public ProjectResponse updateProject(Long projectId, ProjectUpdateRequest request) {
        Project project = projectRepository.findById(projectId)
                .orElseThrow(() -> new RuntimeException("项目不存在"));
        
        if (request.getProjectName() != null) {
            project.setProjectName(request.getProjectName());
        }
        if (request.getDescription() != null) {
            project.setDescription(request.getDescription());
        }
        if (request.getStatus() != null) {
            project.setStatus(request.getStatus());
        }
        if (request.getPriority() != null) {
            project.setPriority(request.getPriority());
        }
        if (request.getDeadline() != null) {
            project.setDeadline(request.getDeadline());
        }
        
        project = projectRepository.save(project);
        log.info("更新项目成功: {}", project.getProjectName());
        
        return convertToResponse(project);
    }
    
    /**
     * 删除项目
     */
    @Transactional
    public void deleteProject(Long projectId) {
        Project project = projectRepository.findById(projectId)
                .orElseThrow(() -> new RuntimeException("项目不存在"));
        
        projectRepository.delete(project);
        log.info("删除项目成功: {}", project.getProjectName());
    }
    
    /**
     * 获取项目详情
     */
    @Transactional(readOnly = true)
    public ProjectResponse getProject(Long projectId) {
        Project project = projectRepository.findById(projectId)
                .orElseThrow(() -> new RuntimeException("项目不存在"));
        
        return convertToResponse(project);
    }
    
    /**
     * 分页查询项目列表
     */
    @Transactional(readOnly = true)
    public Page<ProjectResponse> getProjects(ProjectStatus status, Long creatorId, String keyword, Pageable pageable) {
        Page<Project> projects = projectRepository.findByConditions(status, creatorId, keyword, pageable);
        return projects.map(this::convertToResponse);
    }
    
    /**
     * 获取即将到期的项目
     */
    @Transactional(readOnly = true)
    public List<ProjectResponse> getProjectsNearDeadline(int days) {
        LocalDateTime now = LocalDateTime.now();
        LocalDateTime endTime = now.plusDays(days);
        
        List<Project> projects = projectRepository.findProjectsNearDeadline(now, endTime);
        return projects.stream()
                .map(this::convertToResponse)
                .collect(Collectors.toList());
    }
    
    /**
     * 转换为响应DTO
     */
    private ProjectResponse convertToResponse(Project project) {
        return ProjectResponse.builder()
                .id(project.getId())
                .projectName(project.getProjectName())
                .description(project.getDescription())
                .status(project.getStatus())
                .priority(project.getPriority())
                .creatorName(project.getCreator() != null ? project.getCreator().getUsername() : "未知")
                .deadline(project.getDeadline())
                .createTime(project.getCreateTime())
                .updateTime(project.getUpdateTime())
                .todoStats(buildTodoStats(project))
                .build();
    }
    
    /**
     * 构建待办任务统计
     */
    private ProjectResponse.TodoStats buildTodoStats(Project project) {
        // 这里暂时返回空统计，待后续实现Todo模块后完善
        return ProjectResponse.TodoStats.builder()
                .total(0)
                .completed(0)
                .inProgress(0)
                .todo(0)
                .blocked(0)
                .build();
    }
}