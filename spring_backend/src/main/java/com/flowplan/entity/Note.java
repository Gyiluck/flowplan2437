package com.flowplan.entity;

import jakarta.persistence.*;
import lombok.Data;
import lombok.EqualsAndHashCode;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import lombok.experimental.SuperBuilder;

/**
 * 笔记实体类
 */
@Entity
@Table(name = "note")
@Data
@SuperBuilder
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode(callSuper = true)
public class Note extends BaseEntity {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    /**
     * 关联项目ID
     */
    @Column(name = "project_id", nullable = false)
    private Long projectId;
    
    /**
     * 关联项目
     */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "project_id", insertable = false, updatable = false)
    private Project project;
    
    /**
     * 关联待办ID(可选)
     */
    @Column(name = "todo_id")
    private Long todoId;
    
    /**
     * 关联待办任务
     */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "todo_id", insertable = false, updatable = false)
    private Todo todo;
    
    /**
     * 笔记标题
     */
    @Column(name = "title", nullable = false, length = 200)
    private String title;
    
    /**
     * 笔记内容
     */
    @Column(name = "content", nullable = false, columnDefinition = "TEXT")
    private String content;
    
    /**
     * 笔记类型：GENERAL-通用, MEETING-会议, SOLUTION-解决方案, ISSUE-问题
     */
    @Column(name = "note_type", length = 20)
    private String noteType = "GENERAL";
    
    /**
     * 标签，逗号分隔
     */
    @Column(name = "tags", length = 500)
    private String tags;
    
    /**
     * 作者ID
     */
    @Column(name = "author_id", nullable = false)
    private Long authorId;
    
    /**
     * 作者
     */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "author_id", insertable = false, updatable = false)
    private SysUser author;
    
    /**
     * 是否公开
     */
    @Column(name = "is_public")
    private Boolean isPublic = false;
}