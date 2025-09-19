package com.flowplan.todo.service;

import com.flowplan.todo.dto.CreateTodoRequest;
import com.flowplan.todo.dto.TodoDTO;
import com.flowplan.todo.dto.UpdateTodoRequest;
import com.flowplan.todo.entity.Todo;
import com.flowplan.todo.entity.TodoStatus;
import com.flowplan.todo.entity.TodoType;
import com.flowplan.todo.entity.Priority;
import com.flowplan.todo.repository.TodoRepository;
import com.flowplan.project.entity.Project;
import com.flowplan.project.repository.ProjectRepository;
import com.flowplan.auth.entity.User;
import com.flowplan.auth.repository.UserRepository;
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
    private UserRepository userRepository;

    @InjectMocks
    private TodoService todoService;

    private User testUser;
    private Project testProject;
    private Todo testTodo;
    private CreateTodoRequest createRequest;
    private UpdateTodoRequest updateRequest;

    @BeforeEach
    void setUp() {
        testUser = new User();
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

        createRequest = new CreateTodoRequest();
        createRequest.setTitle("New Todo");
        createRequest.setDescription("New Description");
        createRequest.setPriority(Priority.MEDIUM);
        createRequest.setTodoType(TodoType.DEVELOP);
        createRequest.setProjectId(1L);

        updateRequest = new UpdateTodoRequest();
        updateRequest.setTitle("Updated Todo");
        updateRequest.setDescription("Updated Description");
        updateRequest.setStatus(TodoStatus.IN_PROGRESS);
    }

    @Test
    void createTodo_Success() {
        // Given
        when(projectRepository.findById(1L))
                .thenReturn(Optional.of(testProject));
        when(userRepository.findByUsername("testuser"))
                .thenReturn(Optional.of(testUser));
        when(todoRepository.save(any(Todo.class)))
                .thenAnswer(invocation -> {
                    Todo todo = invocation.getArgument(0);
                    todo.setId(1L);
                    return todo;
                });

        // When
        TodoDTO result = todoService.createTodo(createRequest, "testuser");

        // Then
        assertNotNull(result);
        assertEquals(createRequest.getTitle(), result.getTitle());
        assertEquals(createRequest.getDescription(), result.getDescription());
        assertEquals(createRequest.getPriority(), result.getPriority());
        assertEquals(createRequest.getTodoType(), result.getTodoType());
        assertEquals(TodoStatus.TODO, result.getStatus());

        verify(projectRepository).findById(1L);
        verify(userRepository).findByUsername("testuser");
        verify(todoRepository).save(any(Todo.class));
    }

    @Test
    void createTodo_ProjectNotFound() {
        // Given
        when(projectRepository.findById(1L))
                .thenReturn(Optional.empty());

        // When & Then
        assertThrows(RuntimeException.class, () -> {
            todoService.createTodo(createRequest, "testuser");
        });

        verify(projectRepository).findById(1L);
        verify(userRepository, never()).findByUsername(anyString());
        verify(todoRepository, never()).save(any(Todo.class));
    }

    @Test
    void getTodo_Success() {
        // Given
        when(todoRepository.findById(1L))
                .thenReturn(Optional.of(testTodo));

        // When
        TodoDTO result = todoService.getTodo(1L);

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

        // When
        TodoDTO result = todoService.updateTodo(1L, updateRequest);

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
        TodoDTO result = todoService.updateTodoStatus(1L, TodoStatus.IN_PROGRESS);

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
        todoService.deleteTodo(1L);

        // Then
        verify(todoRepository).findById(1L);
        verify(todoRepository).delete(testTodo);
    }

    @Test
    void getTodoList_Success() {
        // Given
        Pageable pageable = PageRequest.of(0, 10);
        List<Todo> todos = Arrays.asList(testTodo);
        Page<Todo> todoPage = new PageImpl<>(todos, pageable, 1);

        when(todoRepository.findAll(pageable))
                .thenReturn(todoPage);

        // When
        Page<TodoDTO> result = todoService.getTodoList(pageable);

        // Then
        assertNotNull(result);
        assertEquals(1, result.getTotalElements());
        assertEquals(1, result.getContent().size());
        
        TodoDTO todoDTO = result.getContent().get(0);
        assertEquals(testTodo.getId(), todoDTO.getId());
        assertEquals(testTodo.getTitle(), todoDTO.getTitle());

        verify(todoRepository).findAll(pageable);
    }

    @Test
    void getTodosByProject_Success() {
        // Given
        Pageable pageable = PageRequest.of(0, 10);
        List<Todo> todos = Arrays.asList(testTodo);
        Page<Todo> todoPage = new PageImpl<>(todos, pageable, 1);

        when(todoRepository.findByProject_Id(1L, pageable))
                .thenReturn(todoPage);

        // When
        Page<TodoDTO> result = todoService.getTodosByProject(1L, pageable);

        // Then
        assertNotNull(result);
        assertEquals(1, result.getTotalElements());
        assertEquals(1, result.getContent().size());

        verify(todoRepository).findByProject_Id(1L, pageable);
    }

    @Test
    void getTodosByStatus_Success() {
        // Given
        Pageable pageable = PageRequest.of(0, 10);
        List<Todo> todos = Arrays.asList(testTodo);
        Page<Todo> todoPage = new PageImpl<>(todos, pageable, 1);

        when(todoRepository.findByStatus(TodoStatus.TODO, pageable))
                .thenReturn(todoPage);

        // When
        Page<TodoDTO> result = todoService.getTodosByStatus(TodoStatus.TODO, pageable);

        // Then
        assertNotNull(result);
        assertEquals(1, result.getTotalElements());
        assertEquals(1, result.getContent().size());
        
        TodoDTO todoDTO = result.getContent().get(0);
        assertEquals(testTodo.getStatus(), todoDTO.getStatus());

        verify(todoRepository).findByStatus(TodoStatus.TODO, pageable);
    }

    @Test
    void getTodosByAssignee_Success() {
        // Given
        Pageable pageable = PageRequest.of(0, 10);
        List<Todo> todos = Arrays.asList(testTodo);
        Page<Todo> todoPage = new PageImpl<>(todos, pageable, 1);

        when(todoRepository.findByAssignee_Username("testuser", pageable))
                .thenReturn(todoPage);

        // When
        Page<TodoDTO> result = todoService.getTodosByAssignee("testuser", pageable);

        // Then
        assertNotNull(result);
        assertEquals(1, result.getTotalElements());
        assertEquals(1, result.getContent().size());

        verify(todoRepository).findByAssignee_Username("testuser", pageable);
    }

    @Test
    void countTodosByStatus_Success() {
        // Given
        when(todoRepository.countByStatus(TodoStatus.TODO))
                .thenReturn(5L);

        // When
        long result = todoService.countTodosByStatus(TodoStatus.TODO);

        // Then
        assertEquals(5L, result);
        verify(todoRepository).countByStatus(TodoStatus.TODO);
    }
}