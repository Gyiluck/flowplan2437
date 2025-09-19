package com.flowplan.project.repository;

import com.flowplan.entity.Project;
import com.flowplan.entity.enums.ProjectStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 项目数据访问层
 */
@Repository
public interface ProjectRepository extends JpaRepository<Project, Long> {
    
    /**
     * 根据创建人查找项目
     */
    Page<Project> findByCreatorId(Long creatorId, Pageable pageable);
    
    /**
     * 根据状态查找项目
     */
    Page<Project> findByStatus(ProjectStatus status, Pageable pageable);
    
    /**
     * 根据项目名称模糊查询
     */
    @Query("SELECT p FROM Project p WHERE p.projectName LIKE %:keyword% OR p.description LIKE %:keyword%")
    Page<Project> findByKeyword(@Param("keyword") String keyword, Pageable pageable);
    
    /**
     * 根据多个条件查询项目
     */
    @Query("SELECT p FROM Project p WHERE " +
           "(:status IS NULL OR p.status = :status) AND " +
           "(:creatorId IS NULL OR p.creatorId = :creatorId) AND " +
           "(:keyword IS NULL OR p.projectName LIKE %:keyword% OR p.description LIKE %:keyword%)")
    Page<Project> findByConditions(@Param("status") ProjectStatus status,
                                  @Param("creatorId") Long creatorId,
                                  @Param("keyword") String keyword,
                                  Pageable pageable);
    
    /**
     * 统计各状态项目数量
     */
    @Query("SELECT p.status, COUNT(p) FROM Project p GROUP BY p.status")
    List<Object[]> countByStatus();
    
    /**
     * 查找即将到期的项目
     */
    @Query("SELECT p FROM Project p WHERE p.deadline BETWEEN :startTime AND :endTime AND p.status != 'COMPLETED'")
    List<Project> findProjectsNearDeadline(@Param("startTime") LocalDateTime startTime,
                                          @Param("endTime") LocalDateTime endTime);
}