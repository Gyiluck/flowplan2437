package com.flowplan.todo.controller;

import com.flowplan.auth.util.JwtTokenUtil;
import com.flowplan.common.dto.ApiResponse;
import com.flowplan.entity.enums.TodoStatus;
import com.flowplan.entity.enums.TodoType;
import com.flowplan.todo.dto.TodoCreateRequest;
import com.flowplan.todo.dto.TodoResponse;
import com.flowplan.todo.dto.TodoUpdateRequest;
import com.flowplan.todo.service.TodoService;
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
 * 待办管理控制器
 * 
 * @author FlowPlan Team
 */
@Slf4j
@RestController
@RequestMapping("/todos")
@Tag(name = "待办管理", description = "待办任务相关接口")
public class TodoController {
    
    @Autowired
    private TodoService todoService;
    
    @Autowired
    private JwtTokenUtil jwtTokenUtil;
    
    @Value("${jwt.header}")
    private String tokenHeader;
    
    @Value("${jwt.prefix}")
    private String tokenPrefix;
    
    /**
     * 创建待办
     */
    @PostMapping
    @Operation(summary = "创建待办", description = "创建新的待办任务")
    public ResponseEntity<ApiResponse<TodoResponse>> createTodo(
            @Valid @RequestBody TodoCreateRequest request,
            HttpServletRequest httpRequest) {
        try {
            Long userId = getUserIdFromToken(httpRequest);
            TodoResponse response = todoService.createTodo(request, userId);
            return ResponseEntity.ok(ApiResponse.success("待办创建成功", response));
        } catch (Exception e) {
            log.error("创建待办失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "创建待办失败: " + e.getMessage()));
        }
    }
    
    /**
     * 更新待办
     */
    @PutMapping("/{todoId}")
    @Operation(summary = "更新待办", description = "更新指定待办任务的信息")
    public ResponseEntity<ApiResponse<TodoResponse>> updateTodo(
            @PathVariable Long todoId,
            @Valid @RequestBody TodoUpdateRequest request,
            HttpServletRequest httpRequest) {
        try {
            Long userId = getUserIdFromToken(httpRequest);
            TodoResponse response = todoService.updateTodo(todoId, request, userId);
            return ResponseEntity.ok(ApiResponse.success("待办更新成功", response));
        } catch (Exception e) {
            log.error("更新待办失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "更新待办失败: " + e.getMessage()));
        }
    }
    
    /**
     * 删除待办
     */
    @DeleteMapping("/{todoId}")
    @Operation(summary = "删除待办", description = "删除指定的待办任务")
    public ResponseEntity<ApiResponse<Void>> deleteTodo(
            @PathVariable Long todoId,
            HttpServletRequest httpRequest) {
        try {
            Long userId = getUserIdFromToken(httpRequest);
            todoService.deleteTodo(todoId, userId);
            return ResponseEntity.ok(ApiResponse.success("待办删除成功"));
        } catch (Exception e) {
            log.error("删除待办失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "删除待办失败: " + e.getMessage()));
        }
    }
    
    /**
     * 获取待办详情
     */
    @GetMapping("/{todoId}")
    @Operation(summary = "获取待办详情", description = "根据ID获取待办任务的详细信息")
    public ResponseEntity<ApiResponse<TodoResponse>> getTodo(@PathVariable Long todoId) {
        try {
            TodoResponse response = todoService.getTodo(todoId);
            return ResponseEntity.ok(ApiResponse.success("获取待办详情成功", response));
        } catch (Exception e) {
            log.error("获取待办详情失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "获取待办详情失败: " + e.getMessage()));
        }
    }
    
    /**
     * 分页查询待办列表
     */
    @GetMapping
    @Operation(summary = "分页查询待办", description = "根据条件分页查询待办任务列表")
    public ResponseEntity<ApiResponse<Page<TodoResponse>>> getTodos(
            @Parameter(description = "项目ID") @RequestParam(required = false) Long projectId,
            @Parameter(description = "待办状态") @RequestParam(required = false) TodoStatus status,
            @Parameter(description = "负责人ID") @RequestParam(required = false) Long assigneeId,
            @Parameter(description = "待办类型") @RequestParam(required = false) TodoType todoType,
            @Parameter(description = "关键词搜索") @RequestParam(required = false) String keyword,
            @Parameter(description = "页码，从0开始") @RequestParam(defaultValue = "0") int page,
            @Parameter(description = "每页大小") @RequestParam(defaultValue = "10") int size) {
        try {
            Page<TodoResponse> response = todoService.getTodos(projectId, status, assigneeId, todoType, keyword, page, size);
            return ResponseEntity.ok(ApiResponse.success("查询待办列表成功", response));
        } catch (Exception e) {
            log.error("查询待办列表失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "查询待办列表失败: " + e.getMessage()));
        }
    }
    
    /**
     * 获取当前用户相关的待办列表
     */
    @GetMapping("/my")
    @Operation(summary = "获取我的待办", description = "获取当前用户分配或创建的所有待办任务")
    public ResponseEntity<ApiResponse<List<TodoResponse>>> getMyTodos(HttpServletRequest httpRequest) {
        try {
            Long userId = getUserIdFromToken(httpRequest);
            List<TodoResponse> response = todoService.getUserTodos(userId);
            return ResponseEntity.ok(ApiResponse.success("获取我的待办成功", response));
        } catch (Exception e) {
            log.error("获取我的待办失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "获取我的待办失败: " + e.getMessage()));
        }
    }
    
    /**
     * 获取项目下的待办列表
     */
    @GetMapping("/project/{projectId}")
    @Operation(summary = "获取项目待办", description = "获取指定项目下的所有待办任务")
    public ResponseEntity<ApiResponse<List<TodoResponse>>> getProjectTodos(@PathVariable Long projectId) {
        try {
            List<TodoResponse> response = todoService.getProjectTodos(projectId);
            return ResponseEntity.ok(ApiResponse.success("获取项目待办成功", response));
        } catch (Exception e) {
            log.error("获取项目待办失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "获取项目待办失败: " + e.getMessage()));
        }
    }
    
    /**
     * 获取即将到期的待办
     */
    @GetMapping("/near-deadline")
    @Operation(summary = "即将到期待办", description = "获取24小时内即将到期的待办任务列表")
    public ResponseEntity<ApiResponse<List<TodoResponse>>> getTodosNearDeadline() {
        try {
            List<TodoResponse> response = todoService.getTodosNearDeadline();
            return ResponseEntity.ok(ApiResponse.success("获取即将到期待办成功", response));
        } catch (Exception e) {
            log.error("获取即将到期待办失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "获取即将到期待办失败: " + e.getMessage()));
        }
    }
    
    /**
     * 获取已过期的待办
     */
    @GetMapping("/overdue")
    @Operation(summary = "已过期待办", description = "获取已经过期的待办任务列表")
    public ResponseEntity<ApiResponse<List<TodoResponse>>> getOverdueTodos() {
        try {
            List<TodoResponse> response = todoService.getOverdueTodos();
            return ResponseEntity.ok(ApiResponse.success("获取已过期待办成功", response));
        } catch (Exception e) {
            log.error("获取已过期待办失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "获取已过期待办失败: " + e.getMessage()));
        }
    }
    
    /**
     * 更新待办状态
     */
    @PatchMapping("/{todoId}/status")
    @Operation(summary = "更新待办状态", description = "更新指定待办任务的状态")
    public ResponseEntity<ApiResponse<TodoResponse>> updateTodoStatus(
            @PathVariable Long todoId,
            @Parameter(description = "新状态") @RequestParam TodoStatus status,
            HttpServletRequest httpRequest) {
        try {
            Long userId = getUserIdFromToken(httpRequest);
            TodoResponse response = todoService.updateTodoStatus(todoId, status, userId);
            return ResponseEntity.ok(ApiResponse.success("待办状态更新成功", response));
        } catch (Exception e) {
            log.error("待办状态更新失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "待办状态更新失败: " + e.getMessage()));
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