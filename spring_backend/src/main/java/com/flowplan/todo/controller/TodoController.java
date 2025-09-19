package com.flowplan.todo.controller;

import com.flowplan.common.dto.ApiResponse;
import com.flowplan.entity.enums.TodoStatus;
import com.flowplan.todo.dto.TodoCreateRequest;
import com.flowplan.todo.dto.TodoResponse;
import com.flowplan.todo.dto.TodoUpdateRequest;
import com.flowplan.todo.service.TodoService;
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
 * 待办任务管理控制器
 */
@Slf4j
@RestController
@RequestMapping("/todos")
@CrossOrigin(origins = "*", maxAge = 3600)
public class TodoController {
    
    private final TodoService todoService;
    
    public TodoController(TodoService todoService) {
        this.todoService = todoService;
    }
    
    /**
     * 创建待办任务
     */
    @PostMapping
    @PreAuthorize("hasRole('ADMIN') or hasRole('DEVELOPER') or hasRole('DEMANDER') or hasRole('TESTER')")
    public ResponseEntity<ApiResponse<TodoResponse>> createTodo(@Valid @RequestBody TodoCreateRequest request) {
        try {
            TodoResponse response = todoService.createTodo(request);
            return ResponseEntity.ok(ApiResponse.success("待办任务创建成功", response));
        } catch (Exception e) {
            log.error("创建待办任务失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error("创建待办任务失败: " + e.getMessage()));
        }
    }
    
    /**
     * 更新待办任务
     */
    @PutMapping("/{todoId}")
    @PreAuthorize("hasRole('ADMIN') or hasRole('DEVELOPER') or hasRole('DEMANDER') or hasRole('TESTER')")
    public ResponseEntity<ApiResponse<TodoResponse>> updateTodo(
            @PathVariable Long todoId,
            @Valid @RequestBody TodoUpdateRequest request) {
        try {
            TodoResponse response = todoService.updateTodo(todoId, request);
            return ResponseEntity.ok(ApiResponse.success("待办任务更新成功", response));
        } catch (Exception e) {
            log.error("更新待办任务失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error("更新待办任务失败: " + e.getMessage()));
        }
    }
    
    /**
     * 删除待办任务
     */
    @DeleteMapping("/{todoId}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<Void>> deleteTodo(@PathVariable Long todoId) {
        try {
            todoService.deleteTodo(todoId);
            return ResponseEntity.ok(ApiResponse.success("待办任务删除成功"));
        } catch (Exception e) {
            log.error("删除待办任务失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error("删除待办任务失败: " + e.getMessage()));
        }
    }
    
    /**
     * 获取待办任务详情
     */
    @GetMapping("/{todoId}")
    public ResponseEntity<ApiResponse<TodoResponse>> getTodo(@PathVariable Long todoId) {
        try {
            TodoResponse response = todoService.getTodo(todoId);
            return ResponseEntity.ok(ApiResponse.success("查询成功", response));
        } catch (Exception e) {
            log.error("查询待办任务失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error("查询待办任务失败: " + e.getMessage()));
        }
    }
    
    /**
     * 分页查询待办任务列表
     */
    @GetMapping
    public ResponseEntity<ApiResponse<Page<TodoResponse>>> getTodos(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(defaultValue = "createTime") String sortBy,
            @RequestParam(defaultValue = "desc") String sortDir,
            @RequestParam(required = false) Long projectId,
            @RequestParam(required = false) TodoStatus status,
            @RequestParam(required = false) Long assigneeId,
            @RequestParam(required = false) String keyword) {
        try {
            Sort sort = sortDir.equalsIgnoreCase("desc") 
                    ? Sort.by(sortBy).descending() 
                    : Sort.by(sortBy).ascending();
            Pageable pageable = PageRequest.of(page, size, sort);
            
            Page<TodoResponse> response = todoService.getTodos(projectId, status, assigneeId, keyword, pageable);
            return ResponseEntity.ok(ApiResponse.success("查询成功", response));
        } catch (Exception e) {
            log.error("查询待办任务列表失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error("查询待办任务列表失败: " + e.getMessage()));
        }
    }
    
    /**
     * 获取即将到期的待办任务
     */
    @GetMapping("/near-deadline")
    public ResponseEntity<ApiResponse<List<TodoResponse>>> getTodosNearDeadline(
            @RequestParam(defaultValue = "7") int days) {
        try {
            List<TodoResponse> response = todoService.getTodosNearDeadline(days);
            return ResponseEntity.ok(ApiResponse.success("查询成功", response));
        } catch (Exception e) {
            log.error("查询即将到期待办任务失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error("查询即将到期待办任务失败: " + e.getMessage()));
        }
    }
}