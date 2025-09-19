package com.flowplan.project.service;

import com.flowplan.project.dto.CreateProjectRequest;
import com.flowplan.project.dto.ProjectDTO;
import com.flowplan.project.dto.UpdateProjectRequest;
import com.flowplan.project.entity.Project;
import com.flowplan.project.entity.ProjectStatus;
import com.flowplan.project.entity.Priority;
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
 * ProjectService单元测试
 */
@ExtendWith(MockitoExtension.class)
class ProjectServiceTest {

    @Mock
    private ProjectRepository projectRepository;

    @Mock
    private UserRepository userRepository;

    @InjectMocks
    private ProjectService projectService;

    private User testUser;
    private Project testProject;
    private CreateProjectRequest createRequest;
    private UpdateProjectRequest updateRequest;

    @BeforeEach
    void setUp() {
        testUser = new User();
        testUser.setId(1L);
        testUser.setUsername("testuser");
        testUser.setEmail("test@example.com");

        testProject = new Project();
        testProject.setId(1L);
        testProject.setProjectName("Test Project");
        testProject.setDescription("Test Description");
        testProject.setStatus(ProjectStatus.PLANNING);
        testProject.setPriority(Priority.HIGH);
        testProject.setCreatedBy(testUser);
        testProject.setCreateTime(LocalDateTime.now());
        testProject.setUpdateTime(LocalDateTime.now());

        createRequest = new CreateProjectRequest();
        createRequest.setProjectName("New Project");
        createRequest.setDescription("New Description");
        createRequest.setPriority(Priority.MEDIUM);

        updateRequest = new UpdateProjectRequest();
        updateRequest.setProjectName("Updated Project");
        updateRequest.setDescription("Updated Description");
        updateRequest.setStatus(ProjectStatus.IN_PROGRESS);
    }

    @Test
    void createProject_Success() {
        // Given
        when(userRepository.findByUsername("testuser"))
                .thenReturn(Optional.of(testUser));
        when(projectRepository.save(any(Project.class)))
                .thenAnswer(invocation -> {
                    Project project = invocation.getArgument(0);
                    project.setId(1L);
                    return project;
                });

        // When
        ProjectDTO result = projectService.createProject(createRequest, "testuser");

        // Then
        assertNotNull(result);
        assertEquals(createRequest.getProjectName(), result.getProjectName());
        assertEquals(createRequest.getDescription(), result.getDescription());
        assertEquals(createRequest.getPriority(), result.getPriority());
        assertEquals(ProjectStatus.PLANNING, result.getStatus());
        assertEquals("testuser", result.getCreatorName());

        verify(userRepository).findByUsername("testuser");
        verify(projectRepository).save(any(Project.class));
    }

    @Test
    void createProject_UserNotFound() {
        // Given
        when(userRepository.findByUsername("testuser"))
                .thenReturn(Optional.empty());

        // When & Then
        assertThrows(RuntimeException.class, () -> {
            projectService.createProject(createRequest, "testuser");
        });

        verify(userRepository).findByUsername("testuser");
        verify(projectRepository, never()).save(any(Project.class));
    }

    @Test
    void getProject_Success() {
        // Given
        when(projectRepository.findById(1L))
                .thenReturn(Optional.of(testProject));

        // When
        ProjectDTO result = projectService.getProject(1L);

        // Then
        assertNotNull(result);
        assertEquals(testProject.getId(), result.getId());
        assertEquals(testProject.getProjectName(), result.getProjectName());
        assertEquals(testProject.getDescription(), result.getDescription());
        assertEquals(testProject.getStatus(), result.getStatus());
        assertEquals(testProject.getPriority(), result.getPriority());

        verify(projectRepository).findById(1L);
    }

    @Test
    void getProject_NotFound() {
        // Given
        when(projectRepository.findById(1L))
                .thenReturn(Optional.empty());

        // When & Then
        assertThrows(RuntimeException.class, () -> {
            projectService.getProject(1L);
        });

        verify(projectRepository).findById(1L);
    }

    @Test
    void updateProject_Success() {
        // Given
        when(projectRepository.findById(1L))
                .thenReturn(Optional.of(testProject));
        when(projectRepository.save(any(Project.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));

        // When
        ProjectDTO result = projectService.updateProject(1L, updateRequest);

        // Then
        assertNotNull(result);
        assertEquals(updateRequest.getProjectName(), result.getProjectName());
        assertEquals(updateRequest.getDescription(), result.getDescription());
        assertEquals(updateRequest.getStatus(), result.getStatus());

        verify(projectRepository).findById(1L);
        verify(projectRepository).save(testProject);
    }

    @Test
    void updateProject_NotFound() {
        // Given
        when(projectRepository.findById(1L))
                .thenReturn(Optional.empty());

        // When & Then
        assertThrows(RuntimeException.class, () -> {
            projectService.updateProject(1L, updateRequest);
        });

        verify(projectRepository).findById(1L);
        verify(projectRepository, never()).save(any(Project.class));
    }

    @Test
    void deleteProject_Success() {
        // Given
        when(projectRepository.findById(1L))
                .thenReturn(Optional.of(testProject));

        // When
        projectService.deleteProject(1L);

        // Then
        verify(projectRepository).findById(1L);
        verify(projectRepository).delete(testProject);
    }

    @Test
    void deleteProject_NotFound() {
        // Given
        when(projectRepository.findById(1L))
                .thenReturn(Optional.empty());

        // When & Then
        assertThrows(RuntimeException.class, () -> {
            projectService.deleteProject(1L);
        });

        verify(projectRepository).findById(1L);
        verify(projectRepository, never()).delete(any(Project.class));
    }

    @Test
    void getProjectList_Success() {
        // Given
        Pageable pageable = PageRequest.of(0, 10);
        List<Project> projects = Arrays.asList(testProject);
        Page<Project> projectPage = new PageImpl<>(projects, pageable, 1);

        when(projectRepository.findAll(pageable))
                .thenReturn(projectPage);

        // When
        Page<ProjectDTO> result = projectService.getProjectList(pageable);

        // Then
        assertNotNull(result);
        assertEquals(1, result.getTotalElements());
        assertEquals(1, result.getContent().size());
        
        ProjectDTO projectDTO = result.getContent().get(0);
        assertEquals(testProject.getId(), projectDTO.getId());
        assertEquals(testProject.getProjectName(), projectDTO.getProjectName());

        verify(projectRepository).findAll(pageable);
    }

    @Test
    void getProjectsByUser_Success() {
        // Given
        Pageable pageable = PageRequest.of(0, 10);
        List<Project> projects = Arrays.asList(testProject);
        Page<Project> projectPage = new PageImpl<>(projects, pageable, 1);

        when(projectRepository.findByCreatedBy_Username("testuser", pageable))
                .thenReturn(projectPage);

        // When
        Page<ProjectDTO> result = projectService.getProjectsByUser("testuser", pageable);

        // Then
        assertNotNull(result);
        assertEquals(1, result.getTotalElements());
        assertEquals(1, result.getContent().size());
        
        ProjectDTO projectDTO = result.getContent().get(0);
        assertEquals(testProject.getId(), projectDTO.getId());
        assertEquals(testProject.getProjectName(), projectDTO.getProjectName());

        verify(projectRepository).findByCreatedBy_Username("testuser", pageable);
    }

    @Test
    void getProjectsByStatus_Success() {
        // Given
        Pageable pageable = PageRequest.of(0, 10);
        List<Project> projects = Arrays.asList(testProject);
        Page<Project> projectPage = new PageImpl<>(projects, pageable, 1);

        when(projectRepository.findByStatus(ProjectStatus.PLANNING, pageable))
                .thenReturn(projectPage);

        // When
        Page<ProjectDTO> result = projectService.getProjectsByStatus(ProjectStatus.PLANNING, pageable);

        // Then
        assertNotNull(result);
        assertEquals(1, result.getTotalElements());
        assertEquals(1, result.getContent().size());
        
        ProjectDTO projectDTO = result.getContent().get(0);
        assertEquals(testProject.getStatus(), projectDTO.getStatus());

        verify(projectRepository).findByStatus(ProjectStatus.PLANNING, pageable);
    }
}