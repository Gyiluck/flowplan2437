package com.flowplan.project.service;

import com.flowplan.project.dto.ProjectCreateRequest;
import com.flowplan.project.dto.ProjectResponse;
import com.flowplan.project.dto.ProjectUpdateRequest;
import com.flowplan.entity.Project;
import com.flowplan.entity.enums.ProjectStatus;
import com.flowplan.entity.enums.Priority;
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
 * ProjectService单元测试
 */
@ExtendWith(MockitoExtension.class)
class ProjectServiceTest {

    @Mock
    private ProjectRepository projectRepository;

    @Mock
    private SysUserRepository userRepository;

    @InjectMocks
    private ProjectService projectService;

    private SysUser testUser;
    private Project testProject;
    private ProjectCreateRequest createRequest;
    private ProjectUpdateRequest updateRequest;

    @BeforeEach
    void setUp() {
        testUser = new SysUser();
        testUser.setId(1L);
        testUser.setUsername("testuser");
        testUser.setEmail("test@example.com");

        testProject = new Project();
        testProject.setId(1L);
        testProject.setProjectName("Test Project");
        testProject.setDescription("Test Description");
        testProject.setStatus(ProjectStatus.PLANNING);
        testProject.setPriority(Priority.HIGH);
        testProject.setCreator(testUser);
        testProject.setCreateTime(LocalDateTime.now());
        testProject.setUpdateTime(LocalDateTime.now());

        createRequest = new ProjectCreateRequest();
        createRequest.setProjectName("New Project");
        createRequest.setDescription("New Description");
        createRequest.setPriority(Priority.MEDIUM);

        updateRequest = new ProjectUpdateRequest();
        updateRequest.setProjectName("Updated Project");
        updateRequest.setDescription("Updated Description");
        updateRequest.setStatus(ProjectStatus.IN_PROGRESS);
    }

    @Test
    void createProject_Success() {
        // Given
        when(userRepository.findById(1L))
                .thenReturn(Optional.of(testUser));
        when(projectRepository.findByProjectName("New Project"))
                .thenReturn(Optional.empty());
        when(projectRepository.save(any(Project.class)))
                .thenAnswer(invocation -> {
                    Project project = invocation.getArgument(0);
                    project.setId(1L);
                    return project;
                });

        // When
        ProjectResponse result = projectService.createProject(createRequest, 1L);

        // Then
        assertNotNull(result);
        assertEquals(createRequest.getProjectName(), result.getProjectName());
        assertEquals(createRequest.getDescription(), result.getDescription());
        assertEquals(createRequest.getPriority(), result.getPriority());
        assertEquals(ProjectStatus.PLANNING, result.getStatus());
        assertEquals("testuser", result.getCreatorName());

        verify(userRepository).findById(1L);
        verify(projectRepository).findByProjectName("New Project");
        verify(projectRepository).save(any(Project.class));
    }

    @Test
    void createProject_UserNotFound() {
        // Given
        when(userRepository.findById(1L))
                .thenReturn(Optional.empty());

        // When & Then
        assertThrows(RuntimeException.class, () -> {
            projectService.createProject(createRequest, 1L);
        });

        verify(userRepository).findById(1L);
        verify(projectRepository, never()).save(any(Project.class));
    }

    @Test
    void getProject_Success() {
        // Given
        when(projectRepository.findById(1L))
                .thenReturn(Optional.of(testProject));

        // When
        ProjectResponse result = projectService.getProject(1L);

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
        ProjectResponse result = projectService.updateProject(1L, updateRequest, 1L);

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
            projectService.updateProject(1L, updateRequest, 1L);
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
        projectService.deleteProject(1L, 1L);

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
            projectService.deleteProject(1L, 1L);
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

        when(projectRepository.findProjectsWithConditions(null, null, null, pageable))
                .thenReturn(projectPage);

        // When
        Page<ProjectResponse> result = projectService.getProjects(null, null, null, 0, 10);

        // Then
        assertNotNull(result);
        assertEquals(1, result.getTotalElements());
        assertEquals(1, result.getContent().size());
        
        ProjectResponse projectResponse = result.getContent().get(0);
        assertEquals(testProject.getId(), projectResponse.getId());
        assertEquals(testProject.getProjectName(), projectResponse.getProjectName());

        verify(projectRepository).findProjectsWithConditions(null, null, null, pageable);
    }

    @Test
    void getProjectsByUser_Success() {
        // Given
        List<Project> projects = Arrays.asList(testProject);

        when(projectRepository.findByCreatorIdOrderByCreateTimeDesc(1L))
                .thenReturn(projects);

        // When
        List<ProjectResponse> result = projectService.getUserProjects(1L);

        // Then
        assertNotNull(result);
        assertEquals(1, result.size());
        
        ProjectResponse projectResponse = result.get(0);
        assertEquals(testProject.getId(), projectResponse.getId());
        assertEquals(testProject.getProjectName(), projectResponse.getProjectName());

        verify(projectRepository).findByCreatorIdOrderByCreateTimeDesc(1L);
    }

    @Test
    void getProjectsByStatus_Success() {
        // Given
        Pageable pageable = PageRequest.of(0, 10);
        List<Project> projects = Arrays.asList(testProject);
        Page<Project> projectPage = new PageImpl<>(projects, pageable, 1);

        when(projectRepository.findProjectsWithConditions(ProjectStatus.PLANNING, null, null, pageable))
                .thenReturn(projectPage);

        // When
        Page<ProjectResponse> result = projectService.getProjects(ProjectStatus.PLANNING, null, null, 0, 10);

        // Then
        assertNotNull(result);
        assertEquals(1, result.getTotalElements());
        assertEquals(1, result.getContent().size());
        
        ProjectResponse projectResponse = result.getContent().get(0);
        assertEquals(testProject.getStatus(), projectResponse.getStatus());

        verify(projectRepository).findProjectsWithConditions(ProjectStatus.PLANNING, null, null, pageable);
    }
}