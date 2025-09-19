package com.flowplan.project.controller;

import com.flowplan.common.dto.ApiResponse;
import com.flowplan.entity.enums.ProjectStatus;
import com.flowplan.project.dto.ProjectCreateRequest;
import com.flowplan.project.dto.ProjectResponse;
import com.flowplan.project.dto.ProjectUpdateRequest;
import com.flowplan.project.service.ProjectService;
import jakarta.validation.Valid;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 项目管理控制器
 */
@Slf4j
@RestController
@RequestMapping("/projects")
@CrossOrigin(origins = "*", maxAge = 3600)
public class ProjectController {
    
    private final ProjectService projectService;
    
    public ProjectController(ProjectService projectService) {
        this.projectService = projectService;
    }
    
    /**
     * 创建项目
     */
    @PostMapping
    @PreAuthorize("hasRole('ADMIN') or hasRole('DEVELOPER') or hasRole('DEMANDER')")
    public ResponseEntity<ApiResponse<ProjectResponse>> createProject(@Valid @RequestBody ProjectCreateRequest request) {
        try {
            ProjectResponse response = projectService.createProject(request);
            return ResponseEntity.ok(ApiResponse.success("项目创建成功", response));
        } catch (Exception e) {
            log.error("创建项目失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error("创建项目失败: " + e.getMessage()));
        }
    }
    
    /**
     * 更新项目
     */
    @PutMapping("/{projectId}")
    @PreAuthorize("hasRole('ADMIN') or hasRole('DEVELOPER') or hasRole('DEMANDER')")
    public ResponseEntity<ApiResponse<ProjectResponse>> updateProject(
            @PathVariable Long projectId,
            @Valid @RequestBody ProjectUpdateRequest request) {
        try {
            ProjectResponse response = projectService.updateProject(projectId, request);
            return ResponseEntity.ok(ApiResponse.success("项目更新成功", response));
        } catch (Exception e) {
            log.error("更新项目失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error("更新项目失败: " + e.getMessage()));
        }
    }
    
    /**
     * 删除项目
     */
    @DeleteMapping("/{projectId}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<Void>> deleteProject(@PathVariable Long projectId) {
        try {
            projectService.deleteProject(projectId);
            return ResponseEntity.ok(ApiResponse.success("项目删除成功"));
        } catch (Exception e) {
            log.error("删除项目失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error("删除项目失败: " + e.getMessage()));
        }
    }
    
    /**
     * 获取项目详情
     */
    @GetMapping("/{projectId}")
    public ResponseEntity<ApiResponse<ProjectResponse>> getProject(@PathVariable Long projectId) {
        try {
            ProjectResponse response = projectService.getProject(projectId);
            return ResponseEntity.ok(ApiResponse.success("查询成功", response));
        } catch (Exception e) {
            log.error("查询项目失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error("查询项目失败: " + e.getMessage()));
        }
    }
    
    /**
     * 分页查询项目列表
     */
    @GetMapping
    public ResponseEntity<ApiResponse<Page<ProjectResponse>>> getProjects(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "createTime") String sortBy,
            @RequestParam(defaultValue = "desc") String sortDir,
            @RequestParam(required = false) ProjectStatus status,
            @RequestParam(required = false) Long creatorId,
            @RequestParam(required = false) String keyword) {
        try {
            Sort sort = sortDir.equalsIgnoreCase("desc") 
                    ? Sort.by(sortBy).descending() 
                    : Sort.by(sortBy).ascending();
            Pageable pageable = PageRequest.of(page, size, sort);
            
            Page<ProjectResponse> response = projectService.getProjects(status, creatorId, keyword, pageable);
            return ResponseEntity.ok(ApiResponse.success("查询成功", response));
        } catch (Exception e) {
            log.error("查询项目列表失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error("查询项目列表失败: " + e.getMessage()));
        }
    }
    
    /**
     * 获取即将到期的项目
     */
    @GetMapping("/near-deadline")
    public ResponseEntity<ApiResponse<List<ProjectResponse>>> getProjectsNearDeadline(
            @RequestParam(defaultValue = "7") int days) {
        try {
            List<ProjectResponse> response = projectService.getProjectsNearDeadline(days);
            return ResponseEntity.ok(ApiResponse.success("查询成功", response));
        } catch (Exception e) {
            log.error("查询即将到期项目失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error("查询即将到期项目失败: " + e.getMessage()));
        }
    }
}