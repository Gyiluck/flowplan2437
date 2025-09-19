package com.flowplan.project.controller;

import com.flowplan.auth.util.JwtTokenUtil;
import com.flowplan.common.dto.ApiResponse;
import com.flowplan.entity.enums.ProjectStatus;
import com.flowplan.project.dto.ProjectCreateRequest;
import com.flowplan.project.dto.ProjectResponse;
import com.flowplan.project.dto.ProjectUpdateRequest;
import com.flowplan.project.service.ProjectService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.domain.Page;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 项目管理控制器
 * 
 * @author FlowPlan Team
 */
@Slf4j
@RestController
@RequestMapping("/projects")
@Tag(name = "项目管理", description = "项目相关接口")
public class ProjectController {
    
    @Autowired
    private ProjectService projectService;
    
    @Autowired
    private JwtTokenUtil jwtTokenUtil;
    
    @Value("${jwt.header}")
    private String tokenHeader;
    
    @Value("${jwt.prefix}")
    private String tokenPrefix;
    
    /**
     * 创建项目
     */
    @PostMapping
    @Operation(summary = "创建项目", description = "创建新的项目")
    @PreAuthorize("hasRole('ADMIN') or hasRole('DEVELOPER') or hasRole('DEMANDER')")
    public ResponseEntity<ApiResponse<ProjectResponse>> createProject(
            @Valid @RequestBody ProjectCreateRequest request,
            HttpServletRequest httpRequest) {
        try {
            Long userId = getUserIdFromToken(httpRequest);
            ProjectResponse response = projectService.createProject(request, userId);
            return ResponseEntity.ok(ApiResponse.success("项目创建成功", response));
        } catch (Exception e) {
            log.error("创建项目失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "创建项目失败: " + e.getMessage()));
        }
    }
    
    /**
     * 更新项目
     */
    @PutMapping("/{projectId}")
    @Operation(summary = "更新项目", description = "更新指定项目的信息")
    @PreAuthorize("hasRole('ADMIN') or hasRole('DEVELOPER') or hasRole('DEMANDER')")
    public ResponseEntity<ApiResponse<ProjectResponse>> updateProject(
            @PathVariable Long projectId,
            @Valid @RequestBody ProjectUpdateRequest request,
            HttpServletRequest httpRequest) {
        try {
            Long userId = getUserIdFromToken(httpRequest);
            ProjectResponse response = projectService.updateProject(projectId, request, userId);
            return ResponseEntity.ok(ApiResponse.success("项目更新成功", response));
        } catch (Exception e) {
            log.error("更新项目失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "更新项目失败: " + e.getMessage()));
        }
    }
    
    /**
     * 删除项目
     */
    @DeleteMapping("/{projectId}")
    @Operation(summary = "删除项目", description = "删除指定的项目")
    @PreAuthorize("hasRole('ADMIN') or hasRole('DEVELOPER') or hasRole('DEMANDER')")
    public ResponseEntity<ApiResponse<Void>> deleteProject(
            @PathVariable Long projectId,
            HttpServletRequest httpRequest) {
        try {
            Long userId = getUserIdFromToken(httpRequest);
            projectService.deleteProject(projectId, userId);
            return ResponseEntity.ok(ApiResponse.success("项目删除成功"));
        } catch (Exception e) {
            log.error("删除项目失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "删除项目失败: " + e.getMessage()));
        }
    }
    
    /**
     * 获取项目详情
     */
    @GetMapping("/{projectId}")
    @Operation(summary = "获取项目详情", description = "根据ID获取项目的详细信息")
    public ResponseEntity<ApiResponse<ProjectResponse>> getProject(@PathVariable Long projectId) {
        try {
            ProjectResponse response = projectService.getProject(projectId);
            return ResponseEntity.ok(ApiResponse.success("获取项目详情成功", response));
        } catch (Exception e) {
            log.error("获取项目详情失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "获取项目详情失败: " + e.getMessage()));
        }
    }
    
    /**
     * 分页查询项目列表
     */
    @GetMapping
    @Operation(summary = "分页查询项目", description = "根据条件分页查询项目列表")
    public ResponseEntity<ApiResponse<Page<ProjectResponse>>> getProjects(
            @Parameter(description = "项目状态") @RequestParam(required = false) ProjectStatus status,
            @Parameter(description = "创建人ID") @RequestParam(required = false) Long creatorId,
            @Parameter(description = "关键词搜索") @RequestParam(required = false) String keyword,
            @Parameter(description = "页码，从0开始") @RequestParam(defaultValue = "0") int page,
            @Parameter(description = "每页大小") @RequestParam(defaultValue = "10") int size) {
        try {
            Page<ProjectResponse> response = projectService.getProjects(status, creatorId, keyword, page, size);
            return ResponseEntity.ok(ApiResponse.success("查询项目列表成功", response));
        } catch (Exception e) {
            log.error("查询项目列表失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "查询项目列表失败: " + e.getMessage()));
        }
    }
    
    /**
     * 获取当前用户的项目列表
     */
    @GetMapping("/my")
    @Operation(summary = "获取我的项目", description = "获取当前用户创建的所有项目")
    public ResponseEntity<ApiResponse<List<ProjectResponse>>> getMyProjects(HttpServletRequest httpRequest) {
        try {
            Long userId = getUserIdFromToken(httpRequest);
            List<ProjectResponse> response = projectService.getUserProjects(userId);
            return ResponseEntity.ok(ApiResponse.success("获取我的项目成功", response));
        } catch (Exception e) {
            log.error("获取我的项目失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "获取我的项目失败: " + e.getMessage()));
        }
    }
    
    /**
     * 获取即将到期的项目
     */
    @GetMapping("/near-deadline")
    @Operation(summary = "即将到期项目", description = "获取7天内即将到期的项目列表")
    public ResponseEntity<ApiResponse<List<ProjectResponse>>> getProjectsNearDeadline() {
        try {
            List<ProjectResponse> response = projectService.getProjectsNearDeadline();
            return ResponseEntity.ok(ApiResponse.success("获取即将到期项目成功", response));
        } catch (Exception e) {
            log.error("获取即将到期项目失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "获取即将到期项目失败: " + e.getMessage()));
        }
    }
    
    /**
     * 获取已过期的项目
     */
    @GetMapping("/overdue")
    @Operation(summary = "已过期项目", description = "获取已经过期的项目列表")
    public ResponseEntity<ApiResponse<List<ProjectResponse>>> getOverdueProjects() {
        try {
            List<ProjectResponse> response = projectService.getOverdueProjects();
            return ResponseEntity.ok(ApiResponse.success("获取已过期项目成功", response));
        } catch (Exception e) {
            log.error("获取已过期项目失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "获取已过期项目失败: " + e.getMessage()));
        }
    }
    
    /**
     * 从Token中获取用户ID
     */
    private Long getUserIdFromToken(HttpServletRequest request) {
        String bearerToken = request.getHeader(tokenHeader);
        if (bearerToken != null && bearerToken.startsWith(tokenPrefix)) {
            String token = bearerToken.substring(tokenPrefix.length());
            return jwtTokenUtil.getUserIdFromToken(token);
        }
        throw new RuntimeException("无效的Token");
    }
}