package com.flowplan.todo.repository;

import com.flowplan.entity.Todo;
import com.flowplan.entity.enums.TodoStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 待办任务Repository
 */
@Repository
public interface TodoRepository extends JpaRepository<Todo, Long> {
    
    /**
     * 根据项目ID查询待办任务
     */
    Page<Todo> findByProjectId(Long projectId, Pageable pageable);
    
    /**
     * 根据负责人ID查询待办任务
     */
    Page<Todo> findByAssigneeId(Long assigneeId, Pageable pageable);
    
    /**
     * 根据条件查询待办任务
     */
    @Query("SELECT t FROM Todo t WHERE " +
           "(:projectId IS NULL OR t.projectId = :projectId) AND " +
           "(:status IS NULL OR t.status = :status) AND " +
           "(:assigneeId IS NULL OR t.assigneeId = :assigneeId) AND " +
           "(:keyword IS NULL OR t.title LIKE %:keyword% OR t.description LIKE %:keyword%)")
    Page<Todo> findByConditions(@Param("projectId") Long projectId,
                               @Param("status") TodoStatus status,
                               @Param("assigneeId") Long assigneeId,
                               @Param("keyword") String keyword,
                               Pageable pageable);
    
    /**
     * 查询即将到期的待办任务
     */
    @Query("SELECT t FROM Todo t WHERE " +
           "t.dueDate IS NOT NULL AND " +
           "t.dueDate BETWEEN :startTime AND :endTime AND " +
           "t.status != 'DONE'")
    List<Todo> findTodosNearDeadline(@Param("startTime") LocalDateTime startTime,
                                    @Param("endTime") LocalDateTime endTime);
    
    /**
     * 统计项目下各状态的待办任务数量
     */
    @Query("SELECT t.status, COUNT(t) FROM Todo t WHERE t.projectId = :projectId GROUP BY t.status")
    List<Object[]> countByProjectIdGroupByStatus(@Param("projectId") Long projectId);
    
    /**
     * 统计用户的待办任务数量
     */
    @Query("SELECT COUNT(t) FROM Todo t WHERE t.assigneeId = :assigneeId AND t.status != 'DONE'")
    Long countActiveByAssigneeId(@Param("assigneeId") Long assigneeId);
}