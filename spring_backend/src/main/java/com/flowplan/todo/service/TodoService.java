package com.flowplan.todo.service;

import com.flowplan.auth.repository.SysUserRepository;
import com.flowplan.entity.SysUser;
import com.flowplan.entity.Todo;
import com.flowplan.entity.enums.TodoStatus;
import com.flowplan.project.repository.ProjectRepository;
import com.flowplan.todo.dto.TodoCreateRequest;
import com.flowplan.todo.dto.TodoResponse;
import com.flowplan.todo.dto.TodoUpdateRequest;
import com.flowplan.todo.repository.TodoRepository;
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
 * 待办任务服务实现
 */
@Slf4j
@Service
public class TodoService {
    
    private final TodoRepository todoRepository;
    private final SysUserRepository userRepository;
    private final ProjectRepository projectRepository;
    
    public TodoService(TodoRepository todoRepository, 
                      SysUserRepository userRepository,
                      ProjectRepository projectRepository) {
        this.todoRepository = todoRepository;
        this.userRepository = userRepository;
        this.projectRepository = projectRepository;
    }
    
    /**
     * 创建待办任务
     */
    @Transactional
    public TodoResponse createTodo(TodoCreateRequest request) {
        String currentUsername = SecurityContextHolder.getContext().getAuthentication().getName();
        SysUser reporter = userRepository.findByUsernameAndIsActiveTrue(currentUsername)
                .orElseThrow(() -> new RuntimeException("用户不存在"));
        
        // 验证项目是否存在
        projectRepository.findById(request.getProjectId())
                .orElseThrow(() -> new RuntimeException("项目不存在"));
        
        // 验证负责人是否存在（如果指定了负责人）
        if (request.getAssigneeId() != null) {
            userRepository.findById(request.getAssigneeId())
                    .orElseThrow(() -> new RuntimeException("指定的负责人不存在"));
        }
        
        Todo todo = Todo.builder()
                .projectId(request.getProjectId())
                .title(request.getTitle())
                .description(request.getDescription())
                .status(TodoStatus.TODO)
                .priority(request.getPriority())
                .todoType(request.getTodoType())
                .assigneeId(request.getAssigneeId())
                .reporterId(reporter.getId())
                .dueDate(request.getDueDate())
                .estimatedHours(request.getEstimatedHours())
                .build();
        
        todo = todoRepository.save(todo);
        log.info("创建待办任务成功: {}", todo.getTitle());
        
        return convertToResponse(todo);
    }
    
    /**
     * 更新待办任务
     */
    @Transactional
    public TodoResponse updateTodo(Long todoId, TodoUpdateRequest request) {
        Todo todo = todoRepository.findById(todoId)
                .orElseThrow(() -> new RuntimeException("待办任务不存在"));
        
        if (request.getTitle() != null) {
            todo.setTitle(request.getTitle());
        }
        if (request.getDescription() != null) {
            todo.setDescription(request.getDescription());
        }
        if (request.getStatus() != null) {
            todo.setStatus(request.getStatus());
        }
        if (request.getPriority() != null) {
            todo.setPriority(request.getPriority());
        }
        if (request.getTodoType() != null) {
            todo.setTodoType(request.getTodoType());
        }
        if (request.getAssigneeId() != null) {
            // 验证负责人是否存在
            userRepository.findById(request.getAssigneeId())
                    .orElseThrow(() -> new RuntimeException("指定的负责人不存在"));
            todo.setAssigneeId(request.getAssigneeId());
        }
        if (request.getDueDate() != null) {
            todo.setDueDate(request.getDueDate());
        }
        if (request.getEstimatedHours() != null) {
            todo.setEstimatedHours(request.getEstimatedHours());
        }
        if (request.getActualHours() != null) {
            todo.setActualHours(request.getActualHours());
        }
        
        todo = todoRepository.save(todo);
        log.info("更新待办任务成功: {}", todo.getTitle());
        
        return convertToResponse(todo);
    }
    
    /**
     * 删除待办任务
     */
    @Transactional
    public void deleteTodo(Long todoId) {
        Todo todo = todoRepository.findById(todoId)
                .orElseThrow(() -> new RuntimeException("待办任务不存在"));
        
        todoRepository.delete(todo);
        log.info("删除待办任务成功: {}", todo.getTitle());
    }
    
    /**
     * 获取待办任务详情
     */
    @Transactional(readOnly = true)
    public TodoResponse getTodo(Long todoId) {
        Todo todo = todoRepository.findById(todoId)
                .orElseThrow(() -> new RuntimeException("待办任务不存在"));
        
        return convertToResponse(todo);
    }
    
    /**
     * 分页查询待办任务列表
     */
    @Transactional(readOnly = true)
    public Page<TodoResponse> getTodos(Long projectId, TodoStatus status, Long assigneeId, String keyword, Pageable pageable) {
        Page<Todo> todos = todoRepository.findByConditions(projectId, status, assigneeId, keyword, pageable);
        return todos.map(this::convertToResponse);
    }
    
    /**
     * 获取即将到期的待办任务
     */
    @Transactional(readOnly = true)
    public List<TodoResponse> getTodosNearDeadline(int days) {
        LocalDateTime now = LocalDateTime.now();
        LocalDateTime endTime = now.plusDays(days);
        
        List<Todo> todos = todoRepository.findTodosNearDeadline(now, endTime);
        return todos.stream()
                .map(this::convertToResponse)
                .collect(Collectors.toList());
    }
    
    /**
     * 转换为响应DTO
     */
    private TodoResponse convertToResponse(Todo todo) {
        return TodoResponse.builder()
                .id(todo.getId())
                .projectId(todo.getProjectId())
                .projectName(todo.getProject() != null ? todo.getProject().getProjectName() : "未知项目")
                .title(todo.getTitle())
                .description(todo.getDescription())
                .status(todo.getStatus())
                .priority(todo.getPriority())
                .todoType(todo.getTodoType())
                .assigneeName(todo.getAssignee() != null ? todo.getAssignee().getUsername() : "未分配")
                .reporterName(todo.getReporter() != null ? todo.getReporter().getUsername() : "未知")
                .dueDate(todo.getDueDate())
                .estimatedHours(todo.getEstimatedHours())
                .actualHours(todo.getActualHours())
                .createTime(todo.getCreateTime())
                .updateTime(todo.getUpdateTime())
                .isNearDeadline(isNearDeadline(todo.getDueDate()))
                .build();
    }
    
    /**
     * 判断是否即将到期
     */
    private Boolean isNearDeadline(LocalDateTime dueDate) {
        if (dueDate == null) {
            return false;
        }
        LocalDateTime now = LocalDateTime.now();
        LocalDateTime threeDaysLater = now.plusDays(3);
        return dueDate.isBefore(threeDaysLater) && dueDate.isAfter(now);
    }
}