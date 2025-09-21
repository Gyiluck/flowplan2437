package com.flowplan.todo.service;

import com.flowplan.todo.dto.TodoCreateRequest;
import com.flowplan.todo.dto.TodoResponse;
import com.flowplan.todo.dto.TodoUpdateRequest;
import com.flowplan.entity.Todo;
import com.flowplan.entity.enums.TodoStatus;
import com.flowplan.entity.enums.TodoType;
import com.flowplan.entity.enums.Priority;
import com.flowplan.todo.repository.TodoRepository;
import com.flowplan.entity.Project;
import com.flowplan.project.repository.ProjectRepository;
import com.flowplan.entity.SysUser;
import com.flowplan.auth.repository.SysUserRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;

import java.time.LocalDateTime;
import java.util.Arrays;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * TodoService单元测试
 */
@ExtendWith(MockitoExtension.class)
class TodoServiceTest {

    @Mock
    private TodoRepository todoRepository;

    @Mock
    private ProjectRepository projectRepository;

    @Mock
    private SysUserRepository userRepository;

    @InjectMocks
    private TodoService todoService;

    private SysUser testUser;
    private Project testProject;
    private Todo testTodo;
    private TodoCreateRequest createRequest;
    private TodoUpdateRequest updateRequest;

    @BeforeEach
    void setUp() {
        testUser = new SysUser();
        testUser.setId(1L);
        testUser.setUsername("testuser");
        testUser.setEmail("test@example.com");

        testProject = new Project();
        testProject.setId(1L);
        testProject.setProjectName("Test Project");

        testTodo = new Todo();
        testTodo.setId(1L);
        testTodo.setTitle("Test Todo");
        testTodo.setDescription("Test Description");
        testTodo.setStatus(TodoStatus.TODO);
        testTodo.setPriority(Priority.HIGH);
        testTodo.setTodoType(TodoType.DEVELOP);
        testTodo.setProject(testProject);
        testTodo.setAssignee(testUser);
        testTodo.setReporter(testUser);
        testTodo.setCreateTime(LocalDateTime.now());
        testTodo.setUpdateTime(LocalDateTime.now());

        createRequest = new TodoCreateRequest();
        createRequest.setTitle("New Todo");
        createRequest.setDescription("New Description");
        createRequest.setPriority(Priority.MEDIUM);
        createRequest.setTodoType(TodoType.DEVELOP);
        createRequest.setProjectId(1L);

        updateRequest = new TodoUpdateRequest();
        updateRequest.setTitle("Updated Todo");
        updateRequest.setDescription("Updated Description");
        updateRequest.setStatus(TodoStatus.IN_PROGRESS);
    }

    @Test
    void createTodo_Success() {
        // Given
        when(projectRepository.existsById(1L))
                .thenReturn(true);
        when(userRepository.existsById(1L))
                .thenReturn(true);
        when(todoRepository.save(any(Todo.class)))
                .thenAnswer(invocation -> {
                    Todo todo = invocation.getArgument(0);
                    todo.setId(1L);
                    return todo;
                });

        // When
        TodoResponse result = todoService.createTodo(createRequest, 1L);

        // Then
        assertNotNull(result);
        assertEquals(createRequest.getTitle(), result.getTitle());
        assertEquals(createRequest.getDescription(), result.getDescription());
        assertEquals(createRequest.getPriority(), result.getPriority());
        assertEquals(createRequest.getTodoType(), result.getTodoType());
        assertEquals(TodoStatus.TODO, result.getStatus());

        verify(projectRepository).existsById(1L);
        verify(userRepository).existsById(1L);
        verify(todoRepository).save(any(Todo.class));
    }

    @Test
    void createTodo_ProjectNotFound() {
        // Given
        when(projectRepository.existsById(1L))
                .thenReturn(false);

        // When & Then
        assertThrows(RuntimeException.class, () -> {
            todoService.createTodo(createRequest, 1L);
        });

        verify(projectRepository).existsById(1L);
        verify(userRepository, never()).existsById(anyLong());
        verify(todoRepository, never()).save(any(Todo.class));
    }

    @Test
    void getTodo_Success() {
        // Given
        when(todoRepository.findById(1L))
                .thenReturn(Optional.of(testTodo));

        // When
        TodoResponse result = todoService.getTodo(1L);

        // Then
        assertNotNull(result);
        assertEquals(testTodo.getId(), result.getId());
        assertEquals(testTodo.getTitle(), result.getTitle());
        assertEquals(testTodo.getDescription(), result.getDescription());
        assertEquals(testTodo.getStatus(), result.getStatus());
        assertEquals(testTodo.getPriority(), result.getPriority());

        verify(todoRepository).findById(1L);
    }

    @Test
    void getTodo_NotFound() {
        // Given
        when(todoRepository.findById(1L))
                .thenReturn(Optional.empty());

        // When & Then
        assertThrows(RuntimeException.class, () -> {
            todoService.getTodo(1L);
        });

        verify(todoRepository).findById(1L);
    }

    @Test
    void updateTodo_Success() {
        // Given
        when(todoRepository.findById(1L))
                .thenReturn(Optional.of(testTodo));
        when(todoRepository.save(any(Todo.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));
        when(userRepository.existsById(1L))
                .thenReturn(true);

        // When
        TodoResponse result = todoService.updateTodo(1L, updateRequest, 1L);

        // Then
        assertNotNull(result);
        assertEquals(updateRequest.getTitle(), result.getTitle());
        assertEquals(updateRequest.getDescription(), result.getDescription());
        assertEquals(updateRequest.getStatus(), result.getStatus());

        verify(todoRepository).findById(1L);
        verify(todoRepository).save(testTodo);
    }

    @Test
    void updateTodoStatus_Success() {
        // Given
        when(todoRepository.findById(1L))
                .thenReturn(Optional.of(testTodo));
        when(todoRepository.save(any(Todo.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));

        // When
        TodoResponse result = todoService.updateTodoStatus(1L, TodoStatus.IN_PROGRESS, 1L);

        // Then
        assertNotNull(result);
        assertEquals(TodoStatus.IN_PROGRESS, result.getStatus());

        verify(todoRepository).findById(1L);
        verify(todoRepository).save(testTodo);
    }

    @Test
    void deleteTodo_Success() {
        // Given
        when(todoRepository.findById(1L))
                .thenReturn(Optional.of(testTodo));

        // When
        todoService.deleteTodo(1L, 1L);

        // Then
        verify(todoRepository).findById(1L);
        verify(todoRepository).delete(testTodo);
    }

    @Test
    void getTodos_Success() {
        // Given
        Pageable pageable = PageRequest.of(0, 10);
        List<Todo> todos = Arrays.asList(testTodo);
        Page<Todo> todoPage = new PageImpl<>(todos, pageable, 1);

        when(todoRepository.findAllByOrderByCreateTimeDesc(pageable))
                .thenReturn(todoPage);

        // When
        Page<TodoResponse> result = todoService.getTodos(null, null, null, null, null, 0, 10);

        // Then
        assertNotNull(result);
        assertEquals(1, result.getTotalElements());
        assertEquals(1, result.getContent().size());
        
        TodoResponse todoResponse = result.getContent().get(0);
        assertEquals(testTodo.getId(), todoResponse.getId());
        assertEquals(testTodo.getTitle(), todoResponse.getTitle());

        verify(todoRepository).findAllByOrderByCreateTimeDesc(pageable);
    }
}